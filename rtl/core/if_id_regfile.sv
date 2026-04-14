module if_id_reg(
    input clk,
    input rst,
    input stall_i,           // 暂停信号（1 = 保持当前值）
    input flush_i,           // 冲刷信号（1 = 插入 NOP）
    input valid_i,           // 输入指令是否有效（0 = NOP）
    
    input [31:0] if_pc_i,
    output logic [31:0] if_id_pc_o,

    input [31:0] if_instr_i,
    output logic [31:0] if_id_instr_o,
 
    output logic if_id_valid_o,  // 当前输出指令是否有效（0 = NOP）

    // ================= 新增：预测结果流水线传递 =================
    input  logic        if_pred_taken_i,    // IF 阶段预测是否跳转
    input  logic [31:0] if_pred_target_i,   // IF 阶段预测的跳转目标
    output logic        if_id_pred_taken_o, // 传递给 ID 阶段
    output logic [31:0] if_id_pred_target_o // 传递给 ID 阶段
    // ============================================================
);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            // 复位：PC 回到启动地址，指令清零
            if_id_pc_o <= 32'h8000_0000;
            if_id_instr_o <= 32'h0000_0000;
            if_id_valid_o <= 1'b0;
            // 新增：预测信号复位
            if_id_pred_taken_o  <= 1'b0;
            if_id_pred_target_o <= 32'b0;
        end else if (flush_i) begin
            // 冲刷：插入 NOP，清除错误取指
            if_id_pc_o <= 32'h0000_0000;
            if_id_instr_o <= 32'h0000_0013;
            if_id_valid_o <= 1'b0;
            // 新增：冲刷时必须清除预测记录
            if_id_pred_taken_o  <= 1'b0;
            if_id_pred_target_o <= 32'b0;
        end else if (!stall_i) begin
            // 正常流动：锁存 IF 阶段输出
            if_id_pc_o <= if_pc_i;
            if_id_instr_o <= if_instr_i;
            if_id_valid_o <= valid_i;
            // 新增：预测信号随流水线流动
            if_id_pred_taken_o  <= if_pred_taken_i;
            if_id_pred_target_o <= if_pred_target_i;
        end
        // stall_i == 1 时保持原值（暂停）
    end

endmodule