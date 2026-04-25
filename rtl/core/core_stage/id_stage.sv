import cpu_pkg::*; // 引入全局结构体包

module id_stage(
    input  logic [31:0] id_pc_i,
    input  logic [31:0] id_instr_i,

    // 独立输出的操作数相关信号 (不打包，因为只在 EX 阶段用，且不会跟着流水线走到最后)
    output logic [4:0]  id_rs1_o,
    output logic [4:0]  id_rs2_o,
    output logic [31:0] id_imm_o,

    // 【打包输出】：原先的十几个控制信号和元数据全部融合进这个结构体
    output ctrl_t       id_ctrl_o,

    // 暂时保留的旧信号 (未来改握手后可删)
    output logic        id_is_nop_o 
);

    // ============================================================
    // 1. 例化指令译码器 (直接把线接到包裹里)
    // ============================================================
    decoder u_decoder(
        .opcode_i         (id_instr_i),
        
        // 直接连到结构体的各个字段上
        .exec_o           (id_ctrl_o.exec),
        .load_o           (id_ctrl_o.load),
        .store_o          (id_ctrl_o.store),
        .branch_o         (id_ctrl_o.branch),
        .rd_valid_o       (id_ctrl_o.rd_valid),
        .jump_o           (id_ctrl_o.jump),
        .jump_base_rs1_o  (id_ctrl_o.jump_base_rs1),
        .mem_size_o       (id_ctrl_o.mem_size),
        .mem_unsigned_o   (id_ctrl_o.mem_unsigned),
        .alu_op_o         (id_ctrl_o.alu_op),
        .wb_sel_o         (id_ctrl_o.wb_sel),
        .alu_rs1_sel_o    (id_ctrl_o.alu_rs1_sel),
        .alu_rs2_sel_o    (id_ctrl_o.alu_rs2_sel)
    );

    // ============================================================
    // 2. 例化立即数生成器
    // ============================================================
    imm_gen u_imm_gen(
        .instr_i          (id_instr_i),
        .imm_o            (id_imm_o)
    );

    // ============================================================
    // 3. 独立操作数提取
    // ============================================================
    assign id_rs1_o = id_instr_i[19:15];
    assign id_rs2_o = id_instr_i[24:20];

    // ============================================================
    // 4. 填充包裹的剩余字段 (元数据与其他)
    // ============================================================
    always_comb begin
        id_ctrl_o.pc      = id_pc_i;
        id_ctrl_o.instr   = id_instr_i;
        id_ctrl_o.rd      = id_instr_i[11:7];
        id_ctrl_o.br_type = id_instr_i[14:12]; // 分支类型 = funct3
    end
    
    // ============================================================
    // 5. NOP 判定逻辑
    // ============================================================
    // 直接使用打包后的控制信号进行判断
    assign id_is_nop_o = !(id_ctrl_o.exec   || id_ctrl_o.load || id_ctrl_o.store || 
                           id_ctrl_o.branch || id_ctrl_o.jump);

endmodule