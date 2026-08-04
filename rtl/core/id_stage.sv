module id_stage import cpu_id_pkg::*; import cpu_csr_pkg::*; import cpu_if_pkg::*; (
    input  if_id_data_t data_i,
    input  logic [31:0] reg_rdata1_i,
    input  logic [31:0] reg_rdata2_i,
    input  cpu_rob_pkg::phy_reg_t rs1_phy_i,
    input  cpu_rob_pkg::phy_reg_t rs2_phy_i,
    input  cpu_rob_pkg::phy_reg_t dst_phy_i,
    input  logic        rs1_producer_valid_i,
    input  cpu_rob_pkg::rob_tag_t rs1_producer_tag_i,
    input  logic        rs1_value_ready_i,
    input  logic        rs2_producer_valid_i,
    input  cpu_rob_pkg::rob_tag_t rs2_producer_tag_i,
    input  logic        rs2_value_ready_i,
    input  logic        if_id_pred_taken_i,
    input  logic [31:0] if_id_pred_target_i,
    input  cpu_rob_pkg::rob_tag_t rob_tag_i,
    input logic [1:0] current_priv_i,

    // ID 直接观察后续两个阶段的目的寄存器。只有结果不能及时前递时，
    // 才向 IF 发出 backpressure 并向 ID/EX 发送一个 bubble。
    input  logic        if_id_valid_i,
    input  logic        issue_queue_mode_i,
    input  logic        ex1_ready_i,
    input  logic        dispatch_ready_i,
    input  logic        id_ex_valid_i,
    input  logic [4:0]  id_ex_rd_i,
    input  logic        id_ex_rd_valid_i,
    input  logic        id_ex_load_i,
    input  logic        id_ex_mul_i,
    input  logic        id_ex_div_i,
    input  logic        id_ex_csr_i,
    input  logic        ex1_ex2_valid_i,
    input  logic [4:0]  ex1_ex2_rd_i,
    input  logic        ex1_ex2_rd_valid_i,
    input  logic        ex1_ex2_load_i,
    input  logic        ex1_ex2_mul_i,
    input  logic        ex1_ex2_div_i,
    input  logic        ex1_ex2_csr_i,
    // 当前 EX2 的长延迟结果能否随握手进入 EX/MEM。Load 命中也先在
    // EX/MEM 锁存，避免 DCache probe 组合反馈到前端 ready/CE。
    input  logic        ex1_ex2_load_bypassable_i,
    input  logic        ex_mem_valid_i,
    input  logic [4:0]  ex_mem_rd_i,
    input  logic        ex_mem_rd_valid_i,
    input  logic        ex_mem_load_i,
    input  logic        ex_mem_load_bypassable_i,

    output id_ex_data_t id_data_o,
    output id_ex_ctrl_t id_ctrl_o,
    output logic        allowin_o,
    output logic        issue_valid_o,
    output logic        raw_stall_o,
    output logic        raw_stall_load_o,
    output logic        raw_stall_mul_o,
    output logic        raw_stall_div_o,
    output logic        raw_stall_csr_o,
    output logic        raw_stall_other_o,
    output logic        raw_stall_ex1_ex2_load_o
);

    // ============================================================
    // decoder 输出先接到局部信号，避免一边驱动 id_ctrl_o，
    // 一边又在 always_comb 里读/写 id_ctrl_o 造成奇怪问题。
    // ============================================================

    logic        dec_exec;
    logic        dec_load;
    logic        dec_store;
    logic        dec_branch;
    logic        dec_rd_valid;
    logic        dec_jump;
    logic        dec_jump_base_rs1;

    logic        dec_mul;
    logic        dec_mul_rs1_sign;
    logic        dec_mul_rs2_sign;
    logic        dec_mul_sel_hign;

    logic        dec_div;
    logic        dec_div_signed;
    logic        dec_div_rem;

    logic [1:0]  dec_mem_size;
    logic        dec_mem_unsigned;
    logic [3:0]  dec_alu_op;
    logic [2:0]  dec_wb_sel;
    logic        dec_alu_rs1_sel;
    logic        dec_alu_rs2_sel;

    logic        dec_csr;
    logic [2:0]  dec_csr_op;
    logic        dec_csr_imm;

    logic        dec_sys_ecall;
    logic        dec_sys_ebreak;
    logic        dec_sys_mret;
    logic        dec_sys_wfi;

    logic        dec_illegal_instr;
    logic        dec_uses_rs1;
    logic        dec_uses_rs2;
    logic        dep_id_ex;
    logic        dep_ex1_ex2_late;
    logic        dep_ex_mem_load;
    logic [4:0]  rs1;
    logic [4:0]  rs2;

    assign rs1 = data_i.instr[19:15];
    assign rs2 = data_i.instr[24:20];

    always_comb begin
        dep_id_ex = if_id_valid_i && id_ex_valid_i && id_ex_rd_valid_i &&
                    (id_ex_rd_i != 5'd0) &&
                    ((dec_uses_rs1 && (id_ex_rd_i == rs1)) ||
                     (dec_uses_rs2 && (id_ex_rd_i == rs2)));
        dep_ex1_ex2_late = if_id_valid_i && ex1_ex2_valid_i &&
                            ex1_ex2_rd_valid_i &&
                            (ex1_ex2_load_i || ex1_ex2_mul_i ||
                             ex1_ex2_div_i || ex1_ex2_csr_i) &&
                            (ex1_ex2_rd_i != 5'd0) &&
                            ((dec_uses_rs1 && (ex1_ex2_rd_i == rs1)) ||
                             (dec_uses_rs2 && (ex1_ex2_rd_i == rs2)));
        dep_ex_mem_load = if_id_valid_i && ex_mem_valid_i &&
                          ex_mem_rd_valid_i && ex_mem_load_i &&
                          (ex_mem_rd_i != 5'd0) &&
                          ((dec_uses_rs1 && (ex_mem_rd_i == rs1)) ||
                           (dec_uses_rs2 && (ex_mem_rd_i == rs2)));
    end

    assign raw_stall_load_o = dep_id_ex && id_ex_load_i;
    assign raw_stall_mul_o  = dep_id_ex && !id_ex_load_i && id_ex_mul_i;
    assign raw_stall_div_o  = dep_id_ex && !id_ex_load_i && !id_ex_mul_i && id_ex_div_i;
    assign raw_stall_csr_o  = dep_id_ex && !id_ex_load_i && !id_ex_mul_i && !id_ex_div_i && id_ex_csr_i;
    assign raw_stall_other_o = dep_id_ex && !id_ex_load_i && !id_ex_mul_i &&
                               !id_ex_div_i && !id_ex_csr_i;
    // A load consumer enters ID/EX speculatively.  EX1 either forwards the
    // registered L0 hit from EX2 or holds its own one-entry bank until MEM has
    // the result.  Only non-load late producers still need an ID bubble.
    assign raw_stall_o = raw_stall_mul_o ||
                         raw_stall_div_o || raw_stall_csr_o;
    // Load 至少等待到 EX/MEM 的命中位/返回有效位已经寄存；MUL/DIV/CSR
    // 则在结果有效且 EX2 完成相邻级握手时即可解除相关。
    assign raw_stall_ex1_ex2_load_o =
                          (dep_ex1_ex2_late && !ex1_ex2_load_i &&
                           !ex1_ex2_load_bypassable_i);
    assign allowin_o = ex1_ready_i && dispatch_ready_i &&
        (issue_queue_mode_i ||
         (!raw_stall_o &&
          (!dep_ex1_ex2_late || ex1_ex2_load_i ||
           ex1_ex2_load_bypassable_i)));
    assign issue_valid_o = if_id_valid_i && dispatch_ready_i &&
        (issue_queue_mode_i ||
         (!raw_stall_o &&
          (!dep_ex1_ex2_late || ex1_ex2_load_i ||
           ex1_ex2_load_bypassable_i)));

    decoder u_decoder (
        .opcode_i          (data_i.instr),

        .exec_o            (dec_exec),
        .load_o            (dec_load),
        .store_o           (dec_store),
        .branch_o          (dec_branch),
        .rd_valid_o        (dec_rd_valid),
        .jump_o            (dec_jump),
        .jump_base_rs1_o   (dec_jump_base_rs1),

        .mul_o             (dec_mul),
        .mul_rs1_sign_o    (dec_mul_rs1_sign),
        .mul_rs2_sign_o    (dec_mul_rs2_sign),
        .mul_sel_hign_o    (dec_mul_sel_hign),

        .div_o             (dec_div),
        .div_signed_o      (dec_div_signed),
        .div_rem_o         (dec_div_rem),

        .mem_size_o        (dec_mem_size),
        .mem_unsigned_o    (dec_mem_unsigned),
        .alu_op_o          (dec_alu_op),
        .wb_sel_o          (dec_wb_sel),
        .alu_rs1_sel_o     (dec_alu_rs1_sel),
        .alu_rs2_sel_o     (dec_alu_rs2_sel),
        .uses_rs1_o        (dec_uses_rs1),
        .uses_rs2_o        (dec_uses_rs2),

        .csr_o             (dec_csr),
        .csr_op_o          (dec_csr_op),
        .csr_imm_o         (dec_csr_imm),

        .sys_ecall_o       (dec_sys_ecall),
        .sys_ebreak_o      (dec_sys_ebreak),
        .sys_mret_o        (dec_sys_mret),
        .sys_wfi_o         (dec_sys_wfi),

        .illegal_instr_o   (dec_illegal_instr)
    );

    imm_gen u_imm_gen (
        .instr_i (data_i.instr),
        .imm_o   (id_data_o.imm)
    );

    // ============================================================
    // 数据包
    // ============================================================

    assign id_data_o.pc            = data_i.pc;
    assign id_data_o.instr         = data_i.instr;
    assign id_data_o.rob_tag       = rob_tag_i;
    assign id_data_o.rs1_val       = reg_rdata1_i;
    assign id_data_o.rs2_val       = reg_rdata2_i;
    assign id_data_o.rs1_producer_valid = dec_uses_rs1 &&
                                                   rs1_producer_valid_i;
    assign id_data_o.rs1_producer_tag = rs1_producer_tag_i;
    // The active PRF busy/ready state is authoritative. Producer-valid only
    // carries the exact ROB identity used by the current blocked-token wakeup;
    // it must not make an unexpectedly busy physical mapping look ready.
    assign id_data_o.rs1_ready = !dec_uses_rs1 || rs1_value_ready_i;
    assign id_data_o.rs2_producer_valid = dec_uses_rs2 &&
                                                   rs2_producer_valid_i;
    assign id_data_o.rs2_producer_tag = rs2_producer_tag_i;
    assign id_data_o.rs2_ready = !dec_uses_rs2 || rs2_value_ready_i;
    assign id_data_o.pred_target   = data_i.pred_target;
    assign id_data_o.branch_target = data_i.pc + id_data_o.imm;
    assign id_data_o.pc_plus4      = data_i.pc + 32'd4;

    assign id_data_o.rs1           = data_i.instr[19:15];
    assign id_data_o.rs2           = data_i.instr[24:20];
    assign id_data_o.rd            = data_i.instr[11:7];
    assign id_data_o.rs1_phy       = rs1_phy_i;
    assign id_data_o.rs2_phy       = rs2_phy_i;
    assign id_data_o.dst_phy       = dst_phy_i;

    assign id_data_o.csr_addr      = data_i.instr[31:20];
    assign id_data_o.csr_zimm      = data_i.instr[19:15];

    assign id_data_o.local_pht_state  = data_i.local_pht_state;
    assign id_data_o.global_pht_state = data_i.global_pht_state;
    assign id_data_o.chooser_state    = data_i.chooser_state;
    assign id_data_o.local_pht_idx    = data_i.local_pht_idx;
    assign id_data_o.global_pht_idx   = data_i.global_pht_idx;
    assign id_data_o.chooser_idx      = data_i.chooser_idx;

    // ============================================================
    // 控制包
    // ============================================================

    always_comb begin
        id_ctrl_o = '0;

        id_ctrl_o.exec            = dec_exec;
        id_ctrl_o.load            = dec_load;
        id_ctrl_o.store           = dec_store;
        id_ctrl_o.branch          = dec_branch;
        id_ctrl_o.rd_valid        = dec_rd_valid;
        id_ctrl_o.uses_rs1        = dec_uses_rs1;
        id_ctrl_o.uses_rs2        = dec_uses_rs2;
        id_ctrl_o.jump            = dec_jump;
        id_ctrl_o.jump_base_rs1   = dec_jump_base_rs1;

        id_ctrl_o.mul             = dec_mul;
        id_ctrl_o.mul_rs1_sign    = dec_mul_rs1_sign;
        id_ctrl_o.mul_rs2_sign    = dec_mul_rs2_sign;
        id_ctrl_o.mul_sel_hign    = dec_mul_sel_hign;

        id_ctrl_o.div             = dec_div;
        id_ctrl_o.div_signed      = dec_div_signed;
        id_ctrl_o.div_rem         = dec_div_rem;

        id_ctrl_o.mem_size        = dec_mem_size;
        id_ctrl_o.mem_unsigned    = dec_mem_unsigned;
        id_ctrl_o.alu_op          = dec_alu_op;
        id_ctrl_o.wb_sel          = dec_wb_sel;
        id_ctrl_o.alu_rs1_sel     = dec_alu_rs1_sel;
        id_ctrl_o.alu_rs2_sel     = dec_alu_rs2_sel;

        id_ctrl_o.br_type         = data_i.instr[14:12];
        id_ctrl_o.pred_taken      = if_id_pred_taken_i;

        id_ctrl_o.csr             = dec_csr;
        id_ctrl_o.csr_op          = dec_csr_op;
        id_ctrl_o.csr_imm         = dec_csr_imm;

        id_ctrl_o.sys_ecall       = dec_sys_ecall;
        id_ctrl_o.sys_ebreak      = dec_sys_ebreak;
        id_ctrl_o.sys_mret        = dec_sys_mret;
        id_ctrl_o.sys_wfi         = dec_sys_wfi;

        id_ctrl_o.exc_valid       = 1'b0;
        id_ctrl_o.exc_cause       = 32'b0;
        id_ctrl_o.exc_tval        = 32'b0;

        if (dec_illegal_instr) begin
            id_ctrl_o.exc_valid = 1'b1;
            id_ctrl_o.exc_cause = CAUSE_ILLEGAL_INSN;
            id_ctrl_o.exc_tval  = data_i.instr;
        end else if (dec_sys_ecall) begin
            id_ctrl_o.exc_valid = 1'b1;
            id_ctrl_o.exc_cause = (current_priv_i == PRIV_U) ? CAUSE_ECALL_U : CAUSE_ECALL_M;
            id_ctrl_o.exc_tval  = 32'b0;
        end else if (dec_sys_ebreak) begin
            id_ctrl_o.exc_valid = 1'b1;
            id_ctrl_o.exc_cause = CAUSE_BREAKPOINT;
            id_ctrl_o.exc_tval  = 32'b0;
        end
    end

endmodule
