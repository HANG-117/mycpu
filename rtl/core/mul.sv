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

    // ==============================================================================
    // 0. 组合逻辑：输入符号扩展
    // ==============================================================================
    wire [32:0] ext_rs1 = rs1_signed_i ? {rs1_val_i[31], rs1_val_i} : {1'b0, rs1_val_i};
    wire [32:0] ext_rs2 = rs2_signed_i ? {rs2_val_i[31], rs2_val_i} : {1'b0, rs2_val_i};

    // ==============================================================================
    // 1. 握手与流水线全局控制 (250MHz 关键设计)
    // 传统的握手信号级联会产生极长的组合逻辑路径，导致时序爆炸。
    // 我们采用全局统一使能：只要后级准备好接收，或者当前输出级为空，整个流水线齐步走。
    // ==============================================================================
    wire pipe_en = ready_i || (!valid_o); 
    assign ready_o = pipe_en; 

    // ==============================================================================
    // 2. 流水线寄存器定义
    // ==============================================================================
    // 第 1 拍：输入寄存 (目标：吸收到 DSP48 的 AREG 和 BREG)
    reg [32:0] s1_rs1, s1_rs2;
    reg        s1_sel_high;
    reg        s1_valid;

    // 第 2 拍：核心乘法器中间结果 (目标：吸收到 DSP48 的 MREG)
    (* use_dsp = "yes" *) reg signed [65:0] s2_mul_res;
    reg        s2_sel_high;
    reg        s2_valid;

    // 第 3 拍：乘法器输出缓冲 (目标：吸收到 DSP48 的 PREG，并处理级联走线延迟)
    reg signed [65:0] s3_mul_res;
    reg        s3_sel_high;
    reg        s3_valid;

    // 第 4 拍：结果截取与格式化输出 (目标：Fabric 普通触发器)
    reg [31:0] s4_result;
    reg        s4_valid;

    // ==============================================================================
    // 3. 流水线数据流转
    // ==============================================================================
    always @(posedge clk) begin
        if (rst) begin
            s1_valid    <= 1'b0;
            s2_valid    <= 1'b0;
            s3_valid    <= 1'b0;
            s4_valid    <= 1'b0;
            s1_rs1      <= 33'd0;
            s1_rs2      <= 33'd0;
            s2_mul_res  <= 66'd0;
            s3_mul_res  <= 66'd0;
            s4_result   <= 32'd0;
            s1_sel_high <= 1'b0;
            s2_sel_high <= 1'b0;
            s3_sel_high <= 1'b0;
        end 
        else if (pipe_en) begin
            // --- Stage 1: 锁存输入 ---
            s1_valid    <= valid_i;
            s1_rs1      <= ext_rs1;
            s1_rs2      <= ext_rs2;
            s1_sel_high <= sel_high_i;

            // --- Stage 2: 核心乘法 (硬件自动拆分为 3~4 个 DSP) ---
            s2_valid    <= s1_valid;
            s2_mul_res  <= $signed(s1_rs1) * $signed(s1_rs2);
            s2_sel_high <= s1_sel_high;

            // --- Stage 3: DSP 级联输出延迟打拍 ---
            s3_valid    <= s2_valid;
            s3_mul_res  <= s2_mul_res;
            s3_sel_high <= s2_sel_high;

            // --- Stage 4: 截取 32 位输出 ---
            s4_valid    <= s3_valid;
            s4_result   <= s3_sel_high ? s3_mul_res[63:32] : s3_mul_res[31:0];
        end
    end

    // ==============================================================================
    // 4. 输出连接
    // ==============================================================================
    assign valid_o  = s4_valid;
    assign result_o = s4_result;

endmodule