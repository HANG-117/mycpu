// ============================================================
// 模块名称：if_id_reg
// 编码格式：UTF-8 (无乱码净化版)
// 功能描述：IF 阶段到 ID 阶段的流水线寄存器
// ============================================================

module if_id_reg(
    input  logic        clk,
    input  logic        rst,
    input  logic        stall_i,            // 停顿信号：1 = 保持当前值
    input  logic        flush_i,            // 冲刷信号：1 = 清空为 NOP
    input  logic        valid_i,            // 输入指令是否有效

    input  logic [31:0] if_pc_i,            // 来自 IF 阶段的 PC
    output logic [31:0] if_id_pc_o,         // 传给 ID 阶段的 PC

    input  logic [31:0] if_instr_i,         // 来自 IF 阶段的指令
    output logic [31:0] if_id_instr_o,      // 传给 ID 阶段的指令

    output logic        if_id_valid_o,      // 传给 ID 阶段的有效位

    // ================= 分支预测信号流水线传递 =================
    input  logic        if_pred_taken_i,    // IF 阶段预测是否跳转
    input  logic [31:0] if_pred_target_i,   // IF 阶段预测跳转目标
    output logic        if_id_pred_taken_o, // 传给 ID 阶段
    output logic [31:0] if_id_pred_target_o // 传给 ID 阶段
    // ============================================================
);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            // 复位：初始 PC 建议设为起始地址，指令设为 NOP
            if_id_pc_o          <= 32'h0000_0000;
            if_id_instr_o       <= 32'h0000_0013; // NOP: addi x0, x0, 0
            if_id_valid_o       <= 1'b0;
            if_id_pred_taken_o  <= 1'b0;
            if_id_pred_target_o <= 32'b0;
        end else if (flush_i) begin
            // 冲刷：产生一个 NOP 气泡
            // 注意：PC 建议保持输入值 if_pc_i，以便后级记录气泡发生的位置
            if_id_pc_o          <= 32'h0000_0000; 
            if_id_instr_o       <= 32'h0000_0013;
            if_id_valid_o       <= 1'b0;
            if_id_pred_taken_o  <= 1'b0;
            if_id_pred_target_o <= 32'b0;
        end else if (!stall_i) begin
            // 正常工作：采样 IF 阶段的输出
            if_id_pc_o          <= if_pc_i;
            if_id_instr_o       <= if_instr_i;
            if_id_valid_o       <= valid_i;
            if_id_pred_taken_o  <= if_pred_taken_i;
            if_id_pred_target_o <= if_pred_target_i;
        end
        // 当 stall_i == 1 时，寄存器保持原值，实现流水线 Hold
    end

endmodule
