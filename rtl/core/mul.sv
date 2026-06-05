module mul(
    input         clk,
    input         rst,
    input         valid_i,
    input         ready_i,

    input  [31:0] rs1_val_i,
    input  [31:0] rs2_val_i,

    input         rs1_signed_i,
    input         rs2_signed_i,
    input         sel_high_i,

    output        valid_o,
    output        ready_o,
    output [31:0] result_o
);

    // ==========================================================================
    // 0. 输入符号扩展
    // ==========================================================================
    wire [32:0] ext_rs1 = rs1_signed_i ? {rs1_val_i[31], rs1_val_i}
                                       : {1'b0,        rs1_val_i};

    wire [32:0] ext_rs2 = rs2_signed_i ? {rs2_val_i[31], rs2_val_i}
                                       : {1'b0,        rs2_val_i};


    // ==========================================================================
    // 1. 四级乘法流水线寄存器
    // ==========================================================================

    // Stage 1: 输入锁存
    reg [32:0] s1_rs1;
    reg [32:0] s1_rs2;
    reg        s1_sel_high;
    reg        s1_valid;

    // Stage 2: 乘法
    (* use_dsp = "yes" *) reg signed [65:0] s2_mul_res;
    reg        s2_sel_high;
    reg        s2_valid;

    // Stage 3: DSP 级联输出打一拍
    reg signed [65:0] s3_mul_res;
    reg        s3_sel_high;
    reg        s3_valid;

    // Stage 4: 输出结果
    reg [31:0] s4_result;
    reg        s4_valid;


    // ==========================================================================
    // 2. busy / accept 控制
    //
    // 原问题：
    //   EX2 stall 时 valid_i 会持续为 1。
    //   原 mul.sv 每拍都接收 valid_i，导致同一条 MUL 被重复塞入流水线。
    //
    // 修改后：
    //   当前乘法器 busy 时，忽略后续 valid_i。
    //   对 EX2 来说，这个 MUL 单元表现为“单 outstanding 的 4 拍多周期单元”。
    // ==========================================================================

    wire busy;
    wire pipe_en;
    wire accept_i;

    assign busy = s1_valid | s2_valid | s3_valid | s4_valid;

    // 输出级为空，或者输出已被后级接收，则流水线可以推进
    assign pipe_en = (!s4_valid) || ready_i;

    // 只有乘法器空闲时，才接受一次新的 valid_i
    assign accept_i = valid_i && !busy;

    // ready_o 表示当前是否能接收一条新的乘法请求
    assign ready_o = !busy;


    // ==========================================================================
    // 3. 流水线数据流转
    // ==========================================================================

    always @(posedge clk) begin
        if (rst) begin
            s1_valid    <= 1'b0;
            s2_valid    <= 1'b0;
            s3_valid    <= 1'b0;
            s4_valid    <= 1'b0;

            s1_rs1      <= 33'd0;
            s1_rs2      <= 33'd0;
            s1_sel_high <= 1'b0;

            s2_mul_res  <= 66'd0;
            s2_sel_high <= 1'b0;

            s3_mul_res  <= 66'd0;
            s3_sel_high <= 1'b0;

            s4_result   <= 32'd0;
        end else if (pipe_en) begin
            // --------------------------------------------------
            // Stage 1
            // 只在 accept_i 为 1 时接收新请求；
            // busy 期间即使 valid_i 继续为 1，也不会重复接收。
            // --------------------------------------------------
            s1_valid    <= accept_i;
            s1_rs1      <= ext_rs1;
            s1_rs2      <= ext_rs2;
            s1_sel_high <= sel_high_i;

            // --------------------------------------------------
            // Stage 2
            // --------------------------------------------------
            s2_valid    <= s1_valid;
            s2_mul_res  <= $signed(s1_rs1) * $signed(s1_rs2);
            s2_sel_high <= s1_sel_high;

            // --------------------------------------------------
            // Stage 3
            // --------------------------------------------------
            s3_valid    <= s2_valid;
            s3_mul_res  <= s2_mul_res;
            s3_sel_high <= s2_sel_high;

            // --------------------------------------------------
            // Stage 4
            // --------------------------------------------------
            s4_valid    <= s3_valid;
            s4_result   <= s3_sel_high ? s3_mul_res[63:32]
                                        : s3_mul_res[31:0];
        end
    end


    // ==========================================================================
    // 4. 输出
    // ==========================================================================

    assign valid_o  = s4_valid;
    assign result_o = s4_result;

endmodule