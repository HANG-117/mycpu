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
            // 物理复位，全部初始化
            if_id_pc_o          <= 32'h0000_0000;
            if_id_instr_o       <= 32'h0000_0013; 
            if_id_valid_o       <= 1'b0;
            if_id_pred_taken_o  <= 1'b0;
            if_id_pred_target_o <= 32'b0;
        end 
        else if (!stall_i) begin
            
            // ==========================================================
            // 1. 数据通路：无条件透传 (极大降低 flush_i 的扇出，消除长尾时序)
            // ==========================================================
            if_id_pc_o          <= if_pc_i;
            if_id_instr_o       <= if_instr_i;      // ← 图中 Path 23 违例的终点，现在不再被 flush 拖累！
            if_id_pred_target_o <= if_pred_target_i;

            // ==========================================================
            // 2. 控制通路：受 flush_i 控制
            // ==========================================================
            if (flush_i) begin
                // 遇到冲刷，只杀这两个灵魂标志位，把指令变成无害气泡
                if_id_valid_o       <= 1'b0;
                if_id_pred_taken_o  <= 1'b0;
            end 
            else begin
                // 正常流通
                if_id_valid_o       <= valid_i;
                if_id_pred_taken_o  <= if_pred_taken_i;
            end
        end
    end

endmodule