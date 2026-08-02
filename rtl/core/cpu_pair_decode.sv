module cpu_pair_decode
    import cpu_if_pkg::*;
    import cpu_id_pkg::*;
(
    input  logic          lane0_valid_i,
    input  id_ex_data_t   lane0_data_i,
    input  id_ex_ctrl_t   lane0_ctrl_i,
    input  logic          lane1_valid_i,
    input  if_id_data_t   lane1_data_i,

    output id_pair_meta_t lane1_meta_o,
    output logic          pair_valid_o,
    output logic          pair_raw_o,
    output logic          pair_waw_o,
    output logic          pair_control_o,
    output logic          pair_serialized_o,
    output logic          pair_dual_candidate_o
);

    logic       lane1_exec;
    logic       lane1_load;
    logic       lane1_store;
    logic       lane1_branch;
    logic       lane1_rd_valid;
    logic       lane1_jump;
    logic       lane1_jump_base_rs1;
    logic       lane1_mul;
    logic       lane1_mul_rs1_sign;
    logic       lane1_mul_rs2_sign;
    logic       lane1_mul_sel_high;
    logic       lane1_div;
    logic       lane1_div_signed;
    logic       lane1_div_rem;
    logic [1:0] lane1_mem_size;
    logic       lane1_mem_unsigned;
    logic [3:0] lane1_alu_op;
    logic [2:0] lane1_wb_sel;
    logic       lane1_alu_rs1_sel;
    logic       lane1_alu_rs2_sel;
    logic       lane1_uses_rs1;
    logic       lane1_uses_rs2;
    logic       lane1_csr;
    logic [2:0] lane1_csr_op;
    logic       lane1_csr_imm;
    logic       lane1_sys_ecall;
    logic       lane1_sys_ebreak;
    logic       lane1_sys_mret;
    logic       lane1_sys_wfi;
    logic       lane1_illegal;

    logic lane0_writes_gpr;
    logic lane1_writes_gpr;
    logic lane0_system;
    logic lane1_system;
    logic lane0_serialized;
    logic lane1_serialized;
    logic lane0_simple_alu;
    logic lane1_simple_alu;

    decoder u_lane1_decoder (
        .opcode_i          (lane1_data_i.instr),
        .exec_o            (lane1_exec),
        .load_o            (lane1_load),
        .store_o           (lane1_store),
        .branch_o          (lane1_branch),
        .rd_valid_o        (lane1_rd_valid),
        .jump_o            (lane1_jump),
        .jump_base_rs1_o   (lane1_jump_base_rs1),
        .mul_o             (lane1_mul),
        .mul_rs1_sign_o    (lane1_mul_rs1_sign),
        .mul_rs2_sign_o    (lane1_mul_rs2_sign),
        .mul_sel_hign_o    (lane1_mul_sel_high),
        .div_o             (lane1_div),
        .div_signed_o      (lane1_div_signed),
        .div_rem_o         (lane1_div_rem),
        .mem_size_o        (lane1_mem_size),
        .mem_unsigned_o    (lane1_mem_unsigned),
        .alu_op_o          (lane1_alu_op),
        .wb_sel_o          (lane1_wb_sel),
        .alu_rs1_sel_o     (lane1_alu_rs1_sel),
        .alu_rs2_sel_o     (lane1_alu_rs2_sel),
        .uses_rs1_o        (lane1_uses_rs1),
        .uses_rs2_o        (lane1_uses_rs2),
        .csr_o             (lane1_csr),
        .csr_op_o          (lane1_csr_op),
        .csr_imm_o         (lane1_csr_imm),
        .sys_ecall_o       (lane1_sys_ecall),
        .sys_ebreak_o      (lane1_sys_ebreak),
        .sys_mret_o        (lane1_sys_mret),
        .sys_wfi_o         (lane1_sys_wfi),
        .illegal_instr_o   (lane1_illegal)
    );

    always_comb begin
        lane1_system = lane1_sys_ecall || lane1_sys_ebreak ||
                       lane1_sys_mret || lane1_sys_wfi;
        lane0_system = lane0_ctrl_i.sys_ecall || lane0_ctrl_i.sys_ebreak ||
                       lane0_ctrl_i.sys_mret || lane0_ctrl_i.sys_wfi;

        lane0_writes_gpr = lane0_valid_i && lane0_ctrl_i.rd_valid &&
                           (lane0_data_i.rd != 5'd0);
        lane1_writes_gpr = lane1_valid_i && lane1_rd_valid &&
                           (lane1_data_i.instr[11:7] != 5'd0);

        lane0_serialized = lane0_ctrl_i.load || lane0_ctrl_i.store ||
                           lane0_ctrl_i.mul || lane0_ctrl_i.div ||
                           lane0_ctrl_i.csr || lane0_system;
        lane1_serialized = lane1_load || lane1_store || lane1_mul ||
                           lane1_div || lane1_csr || lane1_system ||
                           lane1_illegal;

        lane0_simple_alu = lane0_ctrl_i.exec && !lane0_ctrl_i.exc_valid &&
                           !lane0_serialized && !lane0_ctrl_i.branch &&
                           !lane0_ctrl_i.jump;
        lane1_simple_alu = lane1_exec && !lane1_serialized &&
                           !lane1_branch && !lane1_jump;

        lane1_meta_o = '0;
        lane1_meta_o.valid     = lane1_valid_i;
        lane1_meta_o.pc        = lane1_data_i.pc;
        lane1_meta_o.instr     = lane1_data_i.instr;
        lane1_meta_o.rs1       = lane1_data_i.instr[19:15];
        lane1_meta_o.rs2       = lane1_data_i.instr[24:20];
        lane1_meta_o.rd        = lane1_data_i.instr[11:7];
        lane1_meta_o.uses_rs1  = lane1_uses_rs1;
        lane1_meta_o.uses_rs2  = lane1_uses_rs2;
        lane1_meta_o.rd_valid  = lane1_rd_valid;
        lane1_meta_o.exec      = lane1_exec;
        lane1_meta_o.load      = lane1_load;
        lane1_meta_o.store     = lane1_store;
        lane1_meta_o.branch    = lane1_branch;
        lane1_meta_o.jump      = lane1_jump;
        lane1_meta_o.mul       = lane1_mul;
        lane1_meta_o.div       = lane1_div;
        lane1_meta_o.csr       = lane1_csr;
        lane1_meta_o.system    = lane1_system;
        lane1_meta_o.illegal   = lane1_illegal;
        lane1_meta_o.simple_alu = lane1_simple_alu;

        pair_valid_o = lane0_valid_i && lane1_valid_i;
        pair_raw_o = pair_valid_o && lane0_writes_gpr &&
                     ((lane1_uses_rs1 &&
                       (lane0_data_i.rd == lane1_data_i.instr[19:15])) ||
                      (lane1_uses_rs2 &&
                       (lane0_data_i.rd == lane1_data_i.instr[24:20])));
        pair_waw_o = pair_valid_o && lane0_writes_gpr && lane1_writes_gpr &&
                     (lane0_data_i.rd == lane1_data_i.instr[11:7]);
        pair_control_o = pair_valid_o &&
                         (lane0_ctrl_i.branch || lane0_ctrl_i.jump ||
                          lane0_ctrl_i.exc_valid);
        pair_serialized_o = pair_valid_o &&
                            (lane0_serialized || lane1_serialized);
        pair_dual_candidate_o = pair_valid_o && lane0_simple_alu &&
                                lane1_simple_alu && !pair_raw_o &&
                                !pair_waw_o && !pair_control_o &&
                                !pair_serialized_o;
    end

endmodule
