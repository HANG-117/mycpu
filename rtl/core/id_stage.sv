module id_stage(
    input [31:0] id_pc_i,
    input [31:0] id_instr_i,

    output logic [31:0] id_pc_o,
    output logic [31:0] id_instr_o,

    output logic [4:0] id_rs1_o,
    output logic [4:0] id_rs2_o,
    output logic [4:0] id_rd_o,
    output logic [31:0] id_imm_o,

    output logic id_exec_o,
    output logic id_load_o,
    output logic id_store_o,
    output logic id_branch_o,
    output logic id_rd_valid_o,
    output logic id_jump_o,
    output logic id_jump_base_rs1_o,
    output logic id_mem_unsigned_o,


    output logic [1:0] id_mem_size_o,
    output logic [2:0] id_br_type_o,
    output logic [3:0] id_alu_op_o,
    output logic [1:0] id_wb_sel_o,
    output logic id_alu_rs1_sel_o,
    output logic id_alu_rs2_sel_o,
    output logic id_is_nop_o,     // ID阶段是否为空操作（NOP）

    output logic [31:0] id_branch_target_o,
    output logic [31:0] id_pc_plus4_o       // 【本次新增】：算好的 PC+4
);
    // 例化指令译码器
    decoder u_decoder(
        .opcode_i(id_instr_i),
        .exec_o(id_exec_o),
        .load_o(id_load_o),
        .store_o(id_store_o),
        .branch_o(id_branch_o),
        .rd_valid_o(id_rd_valid_o),
        .jump_o(id_jump_o),
        .jump_base_rs1_o(id_jump_base_rs1_o),
        .mem_size_o(id_mem_size_o),
        .mem_unsigned_o(id_mem_unsigned_o),
        .alu_op_o(id_alu_op_o),
        .wb_sel_o(id_wb_sel_o),
        .alu_rs1_sel_o(id_alu_rs1_sel_o),
        .alu_rs2_sel_o(id_alu_rs2_sel_o)
    );

    // 例化立即数生成器
    imm_gen u_imm_gen(
        .instr_i(id_instr_i),
        .imm_o(id_imm_o)
    );

    // 从指令中提取寄存器字段
    assign id_rs1_o = id_instr_i[19:15];
    assign id_rs2_o = id_instr_i[24:20];
    assign id_rd_o = id_instr_i[11:7];
    assign id_br_type_o = id_instr_i[14:12]; // 分支类型 = funct3
    assign id_pc_o = id_pc_i;
    assign id_instr_o = id_instr_i;
    
    // ID 阶段是否为 NOP：如果没有任何操作则为 NOP
    assign id_is_nop_o = !(id_exec_o || id_load_o || id_store_o || 
                           id_branch_o || id_jump_o);

    // 增加这个加法，把它打入流水线寄存器传给 EX
    assign id_branch_target_o = id_pc_i + id_imm_o;

    // 专门为流水线后端准备的 PC+4，只在这里算一次！
    assign id_pc_plus4_o = id_pc_i + 32'd4;

endmodule
