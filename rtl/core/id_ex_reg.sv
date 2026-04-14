module id_ex_reg(
    input clk,
    input rst,
    input stall_i,
    input flush_i,
    input valid_i,           // 输入指令是否有效（0 = NOP）
    input [31:0] id_ex_pc_i,
    input [31:0] id_ex_instr_i,
    input [4:0] id_ex_rs1_i,
    input [4:0] id_ex_rs2_i,
    input [4:0] id_ex_rd_i,
    input [31:0] id_ex_imm_i,
    input id_ex_exec_i,
    input id_ex_load_i,
    input id_ex_store_i,
    input id_ex_branch_i,
    input id_ex_rd_valid_i,
    input id_ex_jump_i,
    input id_ex_jump_base_rs1_i,
    input id_ex_mem_unsigned_i,
    input [1:0] id_ex_mem_size_i,
    input [2:0] id_ex_br_type_i,
    input [3:0] id_ex_alu_op_i,
    input [1:0] id_ex_wb_sel_i,
    input [31:0] id_ex_rs1_val_i,
    input [31:0] id_ex_rs2_val_i,
    input id_ex_alu_rs1_sel_i,
    input id_ex_alu_rs2_sel_i,

    // ================= 新增：接收上一级预测结果并传给 EX =================
    input  logic        id_pred_taken_i,    
    input  logic [31:0] id_pred_target_i,   
    // =====================================================================

    output logic [31:0] id_ex_pc_o,
    output logic [31:0] id_ex_instr_o,
    output logic [4:0] id_ex_rs1_o,
    output logic [4:0] id_ex_rs2_o,
    output logic [4:0] id_ex_rd_o,
    output logic [31:0] id_ex_imm_o,
    output logic id_ex_exec_o,
    output logic id_ex_load_o,
    output logic id_ex_store_o,
    output logic id_ex_branch_o,
    output logic id_ex_rd_valid_o,
    output logic id_ex_jump_o,
    output logic id_ex_jump_base_rs1_o,
    output logic id_ex_mem_unsigned_o,
    output logic [1:0] id_ex_mem_size_o,
    output logic [2:0] id_ex_br_type_o,
    output logic [3:0] id_ex_alu_op_o,
    output logic [1:0] id_ex_wb_sel_o,
    output logic [31:0] id_ex_rs1_val_o,
    output logic [31:0] id_ex_rs2_val_o,
    output logic id_ex_alu_rs1_sel_o,
    output logic id_ex_alu_rs2_sel_o,
    output logic id_ex_valid_o,     // 当前输出指令是否有效（0 = NOP）

    // ================= 新增：输出给 EX 阶段的预测记录 ====================
    output logic        id_ex_pred_taken_o,
    output logic [31:0] id_ex_pred_target_o
    // =====================================================================
);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            id_ex_pc_o <= 32'h0000_0000;
            id_ex_instr_o <= 32'h0000_0000;
            id_ex_rs1_o <= 5'b00000;
            id_ex_rs2_o <= 5'b00000;
            id_ex_rd_o <= 5'b00000;
            id_ex_imm_o <= 32'h0000_0000;
            id_ex_exec_o <= 1'b0;
            id_ex_load_o <= 1'b0;
            id_ex_store_o <= 1'b0;
            id_ex_branch_o <= 1'b0;
            id_ex_rd_valid_o <= 1'b0;
            id_ex_jump_o <= 1'b0;
            id_ex_jump_base_rs1_o <= 1'b0;
            id_ex_mem_unsigned_o <= 1'b0;
            id_ex_mem_size_o <= 2'b00;
            id_ex_br_type_o <= 3'b000;
            id_ex_alu_op_o <= 4'b0000;
            id_ex_wb_sel_o <= 2'b00;
            id_ex_rs1_val_o <= 32'h0000_0000;
            id_ex_rs2_val_o <= 32'h0000_0000;
            id_ex_alu_rs1_sel_o <= 1'b0;
            id_ex_alu_rs2_sel_o <= 1'b0;
            id_ex_valid_o <= 1'b0;
            // 新增复位
            id_ex_pred_taken_o  <= 1'b0;
            id_ex_pred_target_o <= 32'b0;
        end 
        else if (flush_i) begin
            id_ex_pc_o <= 32'h0000_0000;
            id_ex_instr_o <= 32'h0000_0013; // 插入 NOP 指令
            id_ex_rs1_o <= 5'b00000;
            id_ex_rs2_o <= 5'b00000;
            id_ex_rd_o <= 5'b00000;
            id_ex_imm_o <= 32'h0000_0000;
            id_ex_exec_o <= 1'b0;
            id_ex_load_o <= 1'b0;
            id_ex_store_o <= 1'b0;
            id_ex_branch_o <= 1'b0;
            id_ex_rd_valid_o <= 1'b0;
            id_ex_jump_o <= 1'b0;
            id_ex_jump_base_rs1_o <= 1'b0;
            id_ex_mem_unsigned_o <= 1'b0;
            id_ex_mem_size_o <= 2'b00;
            id_ex_br_type_o <= 3'b000;
            id_ex_alu_op_o <= 4'b0000;
            id_ex_wb_sel_o <= 2'b00;
            id_ex_rs1_val_o <= 32'h0000_0000;
            id_ex_rs2_val_o <= 32'h0000_0000;
            id_ex_alu_rs1_sel_o <= 1'b0;
            id_ex_alu_rs2_sel_o <= 1'b0;
            id_ex_valid_o <= 1'b0;
            // 新增冲刷清零
            id_ex_pred_taken_o  <= 1'b0;
            id_ex_pred_target_o <= 32'b0;
        end 
        else if (!stall_i) begin
            id_ex_pc_o <= id_ex_pc_i;
            id_ex_instr_o <= id_ex_instr_i;
            id_ex_rs1_o <= id_ex_rs1_i;
            id_ex_rs2_o <= id_ex_rs2_i;
            id_ex_rd_o <= id_ex_rd_i;
            id_ex_imm_o <= id_ex_imm_i;
            id_ex_exec_o <= id_ex_exec_i;
            id_ex_load_o <= id_ex_load_i;
            id_ex_store_o <= id_ex_store_i;
            id_ex_branch_o <= id_ex_branch_i;
            id_ex_rd_valid_o <= id_ex_rd_valid_i;
            id_ex_jump_o <= id_ex_jump_i;
            id_ex_jump_base_rs1_o <= id_ex_jump_base_rs1_i;
            id_ex_mem_unsigned_o <= id_ex_mem_unsigned_i;
            id_ex_mem_size_o <= id_ex_mem_size_i;
            id_ex_br_type_o <= id_ex_br_type_i;
            id_ex_alu_op_o <= id_ex_alu_op_i;
            id_ex_wb_sel_o <= id_ex_wb_sel_i;
            id_ex_rs1_val_o <= id_ex_rs1_val_i;
            id_ex_rs2_val_o <= id_ex_rs2_val_i;
            id_ex_alu_rs1_sel_o <= id_ex_alu_rs1_sel_i;
            id_ex_alu_rs2_sel_o <= id_ex_alu_rs2_sel_i;
            id_ex_valid_o <= valid_i;
            // 新增预测信号打拍
            id_ex_pred_taken_o  <= id_pred_taken_i;
            id_ex_pred_target_o <= id_pred_target_i;
        end
    end
endmodule