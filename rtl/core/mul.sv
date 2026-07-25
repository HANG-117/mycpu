module mul(
    input         clk,
    input         rst,
    input         cancel_i,
    
    input         valid_i,
    input         ready_i,

    input  [31:0] rs1_val_i,
    input  [31:0] rs2_val_i,

    input         rs1_signed_i,
    input         rs2_signed_i,
    input         sel_high_i,

    output        valid_o,
    output        ready_o,
    output        busy_o,
    output [31:0] result_o
);

    // =========================================================================
    // 状态机定义：大幅简化，只需 3 个计算周期
    // =========================================================================
    localparam [1:0] S_IDLE  = 2'd0;
    localparam [1:0] S_CALC1 = 2'd1;
    localparam [1:0] S_CALC2 = 2'd2;

    reg [1:0] state;

    // =========================================================================
    // 组合逻辑：输入符号扩展
    // 通过补一位符号位，将有符号/无符号统一转化为 33 位有符号数
    // =========================================================================
    wire signed [32:0] a_ext = {(rs1_signed_i & rs1_val_i[31]), rs1_val_i};
    wire signed [32:0] b_ext = {(rs2_signed_i & rs2_val_i[31]), rs2_val_i};

    // =========================================================================
    // 寄存器定义：完美映射 Vivado DSP48 的三级寄存器
    // =========================================================================
    reg signed [32:0] a_reg;
    reg signed [32:0] b_reg;
    reg               sel_high_q;
    
    (* use_dsp = "yes" *) reg signed [65:0] mult_res_q;
    wire [31:0] result_sel = sel_high_q ? mult_res_q[63:32] : mult_res_q[31:0];

    // 输出信号直接由状态机和结果寄存器决定
    assign ready_o  = (state == S_IDLE);
    assign valid_o  = (state == S_CALC2);
    assign busy_o   = (state != S_IDLE);
    assign result_o = result_sel;

    // =========================================================================
    // 时序逻辑：状态机与数据打拍
    // =========================================================================
    always @(posedge clk) begin
        if (rst || cancel_i) begin
            state      <= S_IDLE;
            a_reg      <= 33'd0;
            b_reg      <= 33'd0;
            sel_high_q <= 1'b0;
            mult_res_q <= 66'd0;
        end else begin
            // -----------------------------------------------------------------
            // 数据路径 (Data Path)：自由流动，Vivado 会自动映射到 DSP 内部
            // -----------------------------------------------------------------
            mult_res_q <= a_reg * b_reg;

            // -----------------------------------------------------------------
            // 控制路径 (Control Path)：状态机
            // -----------------------------------------------------------------
            case (state)
                S_IDLE: begin
                    if (valid_i) begin
                        // 周期 0：捕获输入并符号扩展，打入第 1 级寄存器
                        a_reg      <= a_ext;
                        b_reg      <= b_ext;
                        sel_high_q <= sel_high_i;
                        state      <= S_CALC1;
                    end
                end

                S_CALC1: begin
                    // 周期 1：乘法运算执行中，结果正在写入 mult_res_q
                    state <= S_CALC2;
                end

                S_CALC2: begin
                    // Product is registered in mult_res_q; hold it until EX2 can advance.
                    if (ready_i) begin
                        state <= S_IDLE;
                    end
                end

                2'd3: begin
                    // 周期 3：计算完成，输出有效。等待外部读取完毕 (ready_i) 后回落
                    if (ready_i) begin
                        state <= S_IDLE;
                    end
                end

                default: begin
                    state <= S_IDLE;
                end
            endcase
        end
    end

endmodule
