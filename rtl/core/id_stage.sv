module id_stage import cpu_id_pkg::*;(
    input  logic[31:0] id_pc_i,
    input  logic[31:0] id_instr_i,
    input  logic[31:0] reg_rdata1_i,
    input  logic[31:0] reg_rdata2_i,
    input  logic       if_id_pred_taken_i, // 来自 IF/ID 的分支预测结果
    input  logic[31:0] if_id_pred_target_i,
    output id_ex_data_t id_data_o,
    output id_ex_ctrl_t id_ctrl_o
    
);
    // 例化指令译码器
    decoder u_decoder(
        .opcode_i(id_instr_i),
        .exec_o(id_ctrl_o.exec),
        .load_o(id_ctrl_o.load),
        .store_o(id_ctrl_o.store),
        .branch_o(id_ctrl_o.branch),
        .rd_valid_o(id_ctrl_o.rd_valid),
        .jump_o(id_ctrl_o.jump),
        .jump_base_rs1_o(id_ctrl_o.jump_base_rs1),
        .mul_o(id_ctrl_o.mul),
        .mul_rs1_sign_o(id_ctrl_o.mul_rs1_sign),
        .mul_rs2_sign_o(id_ctrl_o.mul_rs2_sign),
        .mul_sel_hign_o(id_ctrl_o.mul_sel_hign),
        .div_o(id_ctrl_o.div),
        .div_signed_o(id_ctrl_o.div_signed),
        .div_rem_o(id_ctrl_o.div_rem),
        .mem_size_o(id_ctrl_o.mem_size),
        .mem_unsigned_o(id_ctrl_o.mem_unsigned),
        .alu_op_o(id_ctrl_o.alu_op),
        .wb_sel_o(id_ctrl_o.wb_sel),
        .alu_rs1_sel_o(id_ctrl_o.alu_rs1_sel),
        .alu_rs2_sel_o(id_ctrl_o.alu_rs2_sel)
    );

    // 例化立即数生成器
    imm_gen u_imm_gen(
        .instr_i(id_instr_i),
        .imm_o(id_data_o.imm)
    );
    assign id_data_o.pc = id_pc_i;
    assign id_data_o.instr = id_instr_i;
    assign id_data_o.rs1_val = reg_rdata1_i;
    assign id_data_o.rs2_val = reg_rdata2_i;
    assign id_data_o.pred_target = if_id_pred_target_i;
    assign id_data_o.branch_target = id_pc_i + id_data_o.imm;
    assign id_data_o.pc_plus4 = id_pc_i + 4;
    assign id_data_o.rs1 = id_instr_i[19:15];
    assign id_data_o.rs2 = id_instr_i[24:20];
    assign id_data_o.rd = id_instr_i[11:7];

    assign id_ctrl_o.br_type = id_instr_i[14:12];
    assign id_ctrl_o.pred_taken = if_id_pred_taken_i;



endmodule
