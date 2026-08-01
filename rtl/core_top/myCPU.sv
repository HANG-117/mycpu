module myCPU(
    input  cpu_clk,
    input  cpu_rst, 
    output [31:0] pc,
    input [31:0]  inst,
    output [31:0] perip_addr,
    output        perip_wen,
    output [3:0]  perip_be,
    output [31:0] perip_wdata,
    input  [31:0] perip_rdata,

    output        dram_req_valid,
    output [31:0] dram_req_addr,
    output        dram_req_write,
    output [31:0] dram_req_wdata,
    output [3:0]  dram_req_be,
    input         dram_req_ready,
    input         dram_rsp_valid,
    input  [31:0] dram_rsp_rdata,

    // 控制状态寄存器（CSR）：来自 SoC/CLINT/PLIC 的机器态中断输入
    input         irq_soft_i,   // MSIP：机器软件中断待处理
    input         irq_timer_i,  // MTIP：机器定时器中断待处理
    input         irq_ext_i     // MEIP：机器外部中断待处理

);

    import cpu_csr_pkg::*;
    import cpu_if_pkg::*;
    import cpu_id_pkg::*;
    import cpu_ex_pkg::*;
    import cpu_mem_pkg::*;
    import cpu_retire_pkg::*;
    import cpu_rob_pkg::*;

    assign pc = pc_curr;
    // ============================================================
    // 取指（IF）阶段
    // ============================================================
    if_id_data_t if_data;
    if_id_data_t if_id_data;
    logic [31:0] pc_curr;
    logic        if_id_valid;
    logic  [1:0] if_local_pht_state;
    logic  [1:0] if_global_pht_state;
    logic  [1:0] if_chooser_state;
    logic  [7:0] if_local_pht_idx;
    logic  [7:0] if_global_pht_idx;
    logic  [7:0] if_chooser_idx;
    

    // ============================================================
    // 译码（ID）阶段
    // ============================================================
    id_ex_data_t id_ex_data;
    id_ex_ctrl_t id_ex_ctrl;
    id_ex_data_t id_data;
    id_ex_ctrl_t id_ctrl;
    logic        id_ex_valid;

    // ============================================================
    // 执行一到执行二的流水寄存信号
    // ============================================================
    ex1_ex2_data_t ex1_data;
    ex1_ex2_ctrl_t ex1_ctrl;

    ex1_ex2_data_t ex1_ex2_data;
    ex1_ex2_ctrl_t ex1_ex2_ctrl;

    logic          ex1_ex2_valid;

    // ============================================================
    // 执行二到访存的流水寄存信号
    // ============================================================
    ex_mem_data_t  ex_data;
    ex_mem_ctrl_t  ex_ctrl;

    logic          ex2_fast_bypass_valid;
    logic [31:0]   ex2_fast_bypass_value;

    ex_mem_data_t  ex_mem_data;
    ex_mem_ctrl_t  ex_mem_ctrl;

    logic          ex_mem_valid;

    // ============================================================
    // 访存（MEM）阶段
    // ============================================================
    mem_wb_data_t mem_wb_data;
    mem_wb_data_t mem_data;
    mem_wb_ctrl_t mem_wb_ctrl;
    mem_wb_ctrl_t mem_ctrl;
    logic         mem_wb_valid;

    // ============================================================
    // 各级握手。每个阶段在自己的文件内产生 allowin，顶层只做相邻连接。
    // ============================================================
    logic pc_hold;
    logic if_id_hold;
    logic if_id_flush;
    logic mem_allowin;
    logic ex2_allowin;
    logic ex1_allowin;
    logic if_id_fetch_ready;
    logic ex2_result_valid;
    logic ex1_result_valid;
    logic mem_result_valid;
    logic mem_result_forward_valid;
    logic mem_result_fire;
    logic mem_wb_ready;
    logic id_allowin;
    logic id_issue_valid;

    // ============================================================
    // 分支预测
    // ============================================================
    logic        bp_pred_taken;
    logic [31:0] bp_pred_target;
    logic        if_pred_taken, if_id_pred_taken;
    logic [31:0] if_pred_target;
    logic        bp_l1_valid;
    logic [31:0] bp_l1_pc;
    logic        bp_l1_pred_taken;
    logic [31:0] bp_l1_pred_target;
    logic [1:0]  bp_l1_local_pht_state;
    logic [1:0]  bp_l1_global_pht_state;
    logic [1:0]  bp_l1_chooser_state;
    logic [7:0]  bp_l1_local_pht_idx;
    logic [7:0]  bp_l1_global_pht_idx;
    logic [7:0]  bp_l1_chooser_idx;
    logic        bp_l1_if_id_match;
    logic        bp_l1_redirect_valid;
    logic        pc_redirect_valid;
    logic [31:0] pc_redirect_target;
    if_id_data_t if_id_data_for_id;
    logic        if_id_pred_taken_for_id;

    // ============================================================
    // 访存（MEM）停顿
    // ============================================================
    logic mem_stall_w;
    logic lsu_stall_w;
    logic mem_perip_wen;
    logic dcache_load_hit;
    logic dcache_load_miss;
    logic dcache_store_hit;
    logic dcache_store_miss;
    logic dcache_refill_wait;
    logic early_dcache_probe_hit;
    logic [31:0] early_dcache_probe_rdata;
    logic [31:0] early_dcache_probe_addr;
    (* keep = "true", max_fanout = "16" *) logic [31:0] id_ex_early_load_addr;
    logic id_ex_early_load_addr_valid;
    logic early_dcache_probe_valid;
    logic early_dcache_probe_safe;
    logic early_dcache_probe_candidate;
    logic early_dcache_probe_blocked_dependency;
    (* keep = "true" *) logic        early_store_valid_q;
    (* keep = "true" *) logic [31:0] early_store_addr_q;
    (* keep = "true" *) logic [31:0] early_store_wdata_q;
    (* keep = "true" *) logic [3:0]  early_store_be_q;
    logic if_stall_w;
    logic raw_stall_id_ex;
    logic raw_stall_id_ex_load;
    logic raw_stall_id_ex_mul;
    logic raw_stall_id_ex_div;
    logic raw_stall_id_ex_csr;
    logic raw_stall_id_ex_other;
    logic raw_stall_ex1_ex2_load;

    // ============================================================
    // 写回单元（WBU）输出
    // ============================================================
    logic [4:0]  wb_rd_addr;
    logic        wb_rd_wen;
    logic [31:0] wb_rd_wdata;

    // 阶段 C 提交迁移由 cpu_retire_ctrl 封装：顶层只保留 dispatch tag、
    // 三个架构写口和临时的外部 WB 退休包。
    logic              rob_dispatch_ready;
    rob_tag_t          rob_alloc_tag0;

    logic        gpr_commit0_wen;
    logic [4:0]  gpr_commit0_rd;
    logic [31:0] gpr_commit0_wdata;
    logic        gpr_commit1_wen;
    logic [4:0]  gpr_commit1_rd;
    logic [31:0] gpr_commit1_wdata;
    logic        gpr_irq_bridge_wen;
    logic [4:0]  gpr_irq_bridge_rd;
    logic [31:0] gpr_irq_bridge_wdata;
    logic [1:0]  rob_retire_count;

    retire_bundle_t retire_bundle;

    // ============================================================
    // 寄存器堆
    // ============================================================
    logic [31:0] reg_rdata1, reg_rdata2;

    // ============================================================
    // 影子寄存器
    // ============================================================
    logic [4:0] shadow_ex_mem_rd;
    logic       shadow_ex_mem_rd_valid;
    logic [4:0] shadow_mem_wb_rd;
    logic       shadow_mem_wb_rd_valid;

    // ============================================================
    // 分支恢复
    // ============================================================
    logic        mem_mispredict;
    logic [31:0] mem_recovery_pc;

    assign mem_result_fire = mem_result_valid && mem_wb_ready;
    assign mem_mispredict  = mem_result_fire &&
                             (ex_mem_ctrl.branch || ex_mem_ctrl.jump) &&
                             ex_mem_data.mispredict && !trap_flush;
    assign mem_recovery_pc = ex_mem_data.recovery_pc;

    // ============================================================
    logic mul_stall;
    logic div_stall;

    // ============================================================
    // 统一 PC redirect：trap/mret 优先于分支恢复
    // ============================================================
    logic        redirect_valid;
    logic [31:0] redirect_target;
    logic        trap_redirect_valid;
    logic [31:0] trap_redirect_pc;
    logic        trap_flush;

    cpu_redirect_ctrl u_cpu_redirect_ctrl (
        .trap_redirect_valid_i    (trap_redirect_valid),
        .trap_redirect_pc_i       (trap_redirect_pc),
        .trap_flush_i             (trap_flush),
        .mem_mispredict_i         (mem_mispredict),
        .mem_recovery_pc_i        (mem_recovery_pc),
        .bp_l1_valid_i            (bp_l1_valid),
        .bp_l1_pc_i               (bp_l1_pc),
        .bp_l1_pred_taken_i       (bp_l1_pred_taken),
        .bp_l1_pred_target_i      (bp_l1_pred_target),
        .bp_l1_local_pht_state_i  (bp_l1_local_pht_state),
        .bp_l1_global_pht_state_i (bp_l1_global_pht_state),
        .bp_l1_chooser_state_i    (bp_l1_chooser_state),
        .bp_l1_local_pht_idx_i    (bp_l1_local_pht_idx),
        .bp_l1_global_pht_idx_i   (bp_l1_global_pht_idx),
        .bp_l1_chooser_idx_i      (bp_l1_chooser_idx),
        .if_id_valid_i            (if_id_valid),
        .if_id_data_i             (if_id_data),
        .if_id_pred_taken_i       (if_id_pred_taken),
        .redirect_valid_o         (redirect_valid),
        .redirect_target_o        (redirect_target),
        .pc_redirect_valid_o      (pc_redirect_valid),
        .pc_redirect_target_o     (pc_redirect_target),
        .bp_l1_if_id_match_o      (bp_l1_if_id_match),
        .bp_l1_redirect_valid_o   (bp_l1_redirect_valid),
        .if_id_data_o             (if_id_data_for_id),
        .if_id_pred_taken_o       (if_id_pred_taken_for_id)
    );

    // ============================================================
    // 提交 / 退休
    // ============================================================
    logic commit_en;
    logic mem_wb_commit_pending;
    // WB has no architectural downstream stall.  It retires its resident
    // token every cycle and may accept an independent MEM result in parallel.
    assign commit_en    = mem_wb_commit_pending;
    assign mem_wb_ready = 1'b1;
    assign lsu_stall_w  = mem_stall_w;
    
    // ============================================================
    // 特权控制与退休子系统
    // ============================================================
    logic [31:0] csr_rdata_bypass;
    logic        csr_illegal_raw;
    logic        trap_kill_younger;
    logic        trap_is_irq;
    logic [1:0] current_priv;
    cpu_privileged_ctrl u_cpu_privileged_ctrl (
        .clk_i                  (cpu_clk),
        .rst_i                  (cpu_rst),
        .ex1_ex2_valid_i        (ex1_ex2_valid),
        .ex1_ex2_data_i         (ex1_ex2_data),
        .ex1_ex2_ctrl_i         (ex1_ex2_ctrl),
        .ex_mem_valid_i         (ex_mem_valid),
        .ex_mem_data_i          (ex_mem_data),
        .ex_mem_ctrl_i          (ex_mem_ctrl),
        .mem_wb_valid_i         (mem_wb_valid),
        .mem_wb_data_i          (mem_wb_data),
        .mem_wb_ctrl_i          (mem_wb_ctrl),
        .wb_complete_valid_i    (commit_en),
        .retire_count_i         (rob_retire_count),
        .irq_soft_i             (irq_soft_i),
        .irq_timer_i            (irq_timer_i),
        .irq_ext_i              (irq_ext_i),
        .csr_rdata_o            (csr_rdata_bypass),
        .csr_illegal_o          (csr_illegal_raw),
        .current_priv_o         (current_priv),
        .trap_kill_younger_o    (trap_kill_younger),
        .trap_is_irq_o          (trap_is_irq),
        .trap_redirect_valid_o  (trap_redirect_valid),
        .trap_redirect_pc_o     (trap_redirect_pc),
        .trap_flush_o           (trap_flush)
    );

    cpu_retire_ctrl u_cpu_retire_ctrl (
        .clk_i                  (cpu_clk),
        .rst_i                  (cpu_rst),
        .id_issue_valid_i       (id_issue_valid),
        .ex1_allowin_i          (ex1_allowin),
        .id_data_i              (id_data),
        .id_ctrl_i              (id_ctrl),
        .redirect_valid_i       (redirect_valid),
        .trap_flush_i           (trap_flush),
        .wb_complete_valid_i    (commit_en),
        .wb_data_i              (mem_wb_data),
        .wb_ctrl_i              (mem_wb_ctrl),
        .wb_rd_wen_i            (wb_rd_wen),
        .wb_rd_i                (wb_rd_addr),
        .wb_rd_wdata_i          (wb_rd_wdata),
        .recover_valid_i        (mem_mispredict),
        .recover_tag_i          (ex_mem_data.rob_tag),
        .trap_is_irq_i          (trap_is_irq),
        .dispatch_ready_o       (rob_dispatch_ready),
        .dispatch_tag_o         (rob_alloc_tag0),
        .gpr_commit0_wen_o      (gpr_commit0_wen),
        .gpr_commit0_rd_o       (gpr_commit0_rd),
        .gpr_commit0_wdata_o    (gpr_commit0_wdata),
        .gpr_commit1_wen_o      (gpr_commit1_wen),
        .gpr_commit1_rd_o       (gpr_commit1_rd),
        .gpr_commit1_wdata_o    (gpr_commit1_wdata),
        .gpr_irq_bridge_wen_o   (gpr_irq_bridge_wen),
        .gpr_irq_bridge_rd_o    (gpr_irq_bridge_rd),
        .gpr_irq_bridge_wdata_o (gpr_irq_bridge_wdata),
        .retire_count_o         (rob_retire_count),
        .external_retire_o      (retire_bundle)
    );

    // ============================================================
    // 程序计数器（PC）
    // ============================================================
    pc_reg u_pc_reg (
        .clk               (cpu_clk),
        .rst               (cpu_rst),
        .stall_i           (pc_hold),

        .redirect_valid_i  (pc_redirect_valid),
        .redirect_target_i (pc_redirect_target),

        .if_pred_taken_i   (if_pred_taken),
        .if_pred_target_i  (if_pred_target),

        .pc_curr_o         (pc_curr)
    );

    // ============================================================
    // 取指（IF）
    // ============================================================
    if_stage u_if_stage(
        .pc_from_reg_i     (pc_curr),
        .if_irom_data_i    (inst),
        .bp_pred_taken_i   (bp_pred_taken),
        .bp_pred_target_i  (bp_pred_target),
        .if_local_pht_state_i (if_local_pht_state),
        .if_global_pht_state_i(if_global_pht_state),
        .if_chooser_state_i   (if_chooser_state),
        .if_local_pht_idx_i   (if_local_pht_idx),
        .if_global_pht_idx_i  (if_global_pht_idx),
        .if_chooser_idx_i     (if_chooser_idx),
        .if_pred_taken_o   (if_pred_taken),
        .if_pred_target_o  (if_pred_target),
        .if_data_o         (if_data)
    );
    
    

    if_id_reg u_if_id_reg(
        .clk          (cpu_clk),
        .rst          (cpu_rst),
        .stall_i      (if_id_hold),
        .consume_i    (id_allowin),
        .flush_i      (if_id_flush),
        .front_flush_i(bp_l1_redirect_valid && !redirect_valid),
        .pred_override_i(bp_l1_if_id_match),
        .pred_override_taken_i(bp_l1_pred_taken),
        .pred_override_target_i(bp_l1_pred_target),
        .pred_override_local_state_i(bp_l1_local_pht_state),
        .pred_override_global_state_i(bp_l1_global_pht_state),
        .pred_override_chooser_state_i(bp_l1_chooser_state),
        .pred_override_local_idx_i(bp_l1_local_pht_idx),
        .pred_override_global_idx_i(bp_l1_global_pht_idx),
        .pred_override_chooser_idx_i(bp_l1_chooser_idx),
        .if_data_i         (if_data),
        .if_pred_taken_i   (if_pred_taken),
        .fetch_ready_o     (if_id_fetch_ready),
        .if_pred_taken_o   (if_id_pred_taken),
        .if_id_valid_o     (if_id_valid),
        .if_id_data_o      (if_id_data)
    );

    // ============================================================
    // 译码（ID）
    // ============================================================
    id_stage u_id(
        .data_i              (if_id_data_for_id),
        .reg_rdata1_i        (reg_rdata1),
        .reg_rdata2_i        (reg_rdata2),
        .if_id_pred_taken_i  (if_id_pred_taken_for_id),
        .if_id_pred_target_i (if_id_data_for_id.pred_target),
        .rob_tag_i           (rob_alloc_tag0),
        .id_data_o           (id_data),
        .id_ctrl_o           (id_ctrl),
        .current_priv_i      (current_priv),

        .if_id_valid_i       (if_id_valid),
        .ex1_ready_i         (ex1_allowin),
        .dispatch_ready_i    (rob_dispatch_ready),
        .id_ex_valid_i       (id_ex_valid),
        .id_ex_rd_i          (id_ex_data.rd),
        .id_ex_rd_valid_i    (id_ex_ctrl.rd_valid),
        .id_ex_load_i        (id_ex_ctrl.load),
        .id_ex_mul_i         (id_ex_ctrl.mul),
        .id_ex_div_i         (id_ex_ctrl.div),
        .id_ex_csr_i         (id_ex_ctrl.csr),
        .ex1_ex2_valid_i     (ex1_ex2_valid),
        .ex1_ex2_rd_i        (ex1_ex2_data.rd),
        .ex1_ex2_rd_valid_i  (ex1_ex2_ctrl.rd_valid),
        .ex1_ex2_load_i      (ex1_ex2_ctrl.load),
        .ex1_ex2_mul_i       (ex1_ex2_ctrl.mul),
        .ex1_ex2_div_i       (ex1_ex2_ctrl.div),
        .ex1_ex2_csr_i       (ex1_ex2_ctrl.csr),
        .ex1_ex2_load_bypassable_i
                              (ex2_allowin && ex2_result_valid),
        .ex_mem_valid_i      (ex_mem_valid),
        .ex_mem_rd_i         (ex_mem_data.rd),
        .ex_mem_rd_valid_i   (ex_mem_ctrl.rd_valid),
        .ex_mem_load_i       (ex_mem_ctrl.load),
        .ex_mem_load_bypassable_i
                              (ex_mem_data.load_hit_early ||
                               mem_result_forward_valid),

        .allowin_o           (id_allowin),
        .issue_valid_o       (id_issue_valid),
        .raw_stall_o         (raw_stall_id_ex),
        .raw_stall_load_o    (raw_stall_id_ex_load),
        .raw_stall_mul_o     (raw_stall_id_ex_mul),
        .raw_stall_div_o     (raw_stall_id_ex_div),
        .raw_stall_csr_o     (raw_stall_id_ex_csr),
        .raw_stall_other_o   (raw_stall_id_ex_other),
        .raw_stall_ex1_ex2_load_o (raw_stall_ex1_ex2_load)
    );

    id_ex_reg u_id_ex_reg(
        .clk                  (cpu_clk),
        .rst                  (cpu_rst),
        .ex1_allowin_i        (ex1_allowin),
        .redirect_i           (redirect_valid),
        .trap_flush_i         (trap_flush),
        .valid_i              (id_issue_valid),
        .wb_wen_i             (wb_rd_wen),
        .wb_rd_i              (wb_rd_addr),
        .wb_wdata_i           (wb_rd_wdata),
        .id_data_i            (id_data),
        .id_ctrl_i            (id_ctrl),
        .valid_o              (id_ex_valid),
        .id_ex_data_o         (id_ex_data),
        .id_ex_ctrl_o         (id_ex_ctrl),
        .early_load_addr_o    (id_ex_early_load_addr),
        .early_load_addr_valid_o(id_ex_early_load_addr_valid)
    );

    // ============================================================
    // 执行（EX）
    // ============================================================
    ex1_stage u_ex1_stage (
        .valid_i           (id_ex_valid),
        .data_i            (id_ex_data),
        .ctrl_i            (id_ex_ctrl),

        .fwd_ex2_data_i    (ex_data),
        .fwd_ex2_ctrl_i    (ex_ctrl),
        .fwd_ex2_valid_i   (ex1_ex2_valid),
        .fwd_ex2_bypass_valid_i(ex2_fast_bypass_valid),
        .fwd_ex2_bypass_value_i(ex2_fast_bypass_value),
        .fwd_ex_mem_data_i (ex_mem_data),
        .fwd_ex_mem_ctrl_i (ex_mem_ctrl),
        .fwd_ex_mem_valid_i(ex_mem_valid),
        .fwd_ex_mem_result_valid_i(mem_result_forward_valid),
        // Cached DRAM and uncached MMIO loads share the EX/MEM dependency
        // machinery.  Only DRAM responses are forwarded from EX/MEM; MMIO/CNT
        // data waits for the registered MEM/WB value to avoid a long board
        // peripheral -> EX1 timing path.
        .fwd_ex_mem_load_rdata_i(mem_data.dram_rdata),
        .fwd_ex_mem_load_addr_offset_i(ex_mem_data.addr_offset),
        .fwd_mem_wb_rd_i   (mem_wb_data.rd),
        .fwd_mem_wb_rd_valid_i (mem_wb_ctrl.rd_valid),
        .fwd_mem_wb_valid_i(mem_wb_valid),
        .wb_wdata_i        (wb_rd_wdata),
        .early_load_hit_i  (early_dcache_probe_hit),
        .early_load_rdata_i(early_dcache_probe_rdata),
        // Use the same WB-corrected address as the L0 probe so the EX2/EX-MEM
        // store overlays compare against exactly the word that was probed.
        .early_load_addr_i (early_dcache_probe_addr),
        .early_load_probe_safe_i(early_dcache_probe_safe),
        .fwd_ex2_lsu_base_i(ex1_ex2_data.alu_a),
        .fwd_ex2_lsu_offset_i(ex1_ex2_data.alu_b),
        .early_store_valid_i(early_store_valid_q),
        .early_store_addr_i (early_store_addr_q),
        .early_store_wdata_i(early_store_wdata_q),
        .early_store_be_i   (early_store_be_q),
        .ex2_allowin_i     (ex2_allowin),
        .allowin_o         (ex1_allowin),
        .result_valid_o    (ex1_result_valid),

        .data_o            (ex1_data),
        .ctrl_o            (ex1_ctrl)
    );

    ex1_ex2_reg u_ex1_ex2_reg (
        .clk           (cpu_clk),
        .rst           (cpu_rst),
        .ex2_allowin_i (ex2_allowin),
        .redirect_i    (redirect_valid),
        .trap_flush_i  (trap_flush),
        .valid_i       (ex1_result_valid),

        .data_i  (ex1_data),
        .ctrl_i  (ex1_ctrl),

        .valid_o (ex1_ex2_valid),
        .data_o  (ex1_ex2_data),
        .ctrl_o  (ex1_ex2_ctrl)
    );

    ex2_stage u_ex2_stage (
        .clk           (cpu_clk),
        .rst           (cpu_rst),
        .flush_i       (redirect_valid),

        .data_i        (ex1_ex2_data),
        .ctrl_i        (ex1_ex2_ctrl),
        .valid_i       (ex1_ex2_valid),

        .csr_rdata_i   (csr_rdata_bypass),
        .csr_illegal_i (csr_illegal_raw),

        .fast_bypass_valid_o(ex2_fast_bypass_valid),
        .fast_bypass_value_o(ex2_fast_bypass_value),

        .downstream_allowin_i (mem_allowin),
        .allowin_o     (ex2_allowin),
        .result_valid_o(ex2_result_valid),
        .mul_stall_o   (mul_stall),
        .div_stall_o   (div_stall),

        .data_o        (ex_data),
        .ctrl_o        (ex_ctrl)
    );

    ex_mem_reg u_ex_mem_reg (
        .clk           (cpu_clk),
        .rst           (cpu_rst),
        .ex2_allowin_i (mem_allowin),
        .redirect_i    (redirect_valid),
        .trap_flush_i  (trap_flush),

        .valid_i   (ex2_result_valid),
        .data_i    (ex_data),
        .ctrl_i    (ex_ctrl),

        .valid_o   (ex_mem_valid),
        .data_o    (ex_mem_data),
        .ctrl_o    (ex_mem_ctrl),

        .shadow_ex_mem_rd_o       (shadow_ex_mem_rd),
        .shadow_ex_mem_rd_valid_o (shadow_ex_mem_rd_valid)
    );

    // ============================================================
    // 访存（MEM）
    // ============================================================
    mem_stage u_mem(
        .clk             (cpu_clk),
        .rst             (cpu_rst),
        .ex_mem_valid_i  (ex_mem_valid),
        .request_enable_i (!trap_kill_younger),
        .store_enable_i   (!trap_kill_younger),
        .downstream_ready_i(mem_wb_ready),
        .early_probe_valid_i (early_dcache_probe_valid),
        .early_probe_addr_i  (early_dcache_probe_addr),
        .early_probe_hit_o   (early_dcache_probe_hit),
        .early_probe_rdata_o (early_dcache_probe_rdata),
        .data_i          (ex_mem_data),
        .ctrl_i          (ex_mem_ctrl),
        .data_o          (mem_data),
        .ctrl_o          (mem_ctrl),
        .result_valid_o  (mem_result_valid),
        .result_forward_valid_o(mem_result_forward_valid),
        .perip_addr_o    (perip_addr),
        .perip_wdata_o   (perip_wdata),
        .perip_wen_o     (mem_perip_wen),
        .perip_wea_o     (perip_be),
        .perip_rdata_i   (perip_rdata),
        .dram_req_valid_o (dram_req_valid),
        .dram_req_addr_o  (dram_req_addr),
        .dram_req_write_o (dram_req_write),
        .dram_req_wdata_o (dram_req_wdata),
        .dram_req_be_o    (dram_req_be),
        .dram_req_ready_i (dram_req_ready),
        .dram_rsp_valid_i (dram_rsp_valid),
        .dram_rsp_rdata_i (dram_rsp_rdata),
        .dcache_load_hit_o   (dcache_load_hit),
        .dcache_load_miss_o  (dcache_load_miss),
        .dcache_store_hit_o  (dcache_store_hit),
        .dcache_store_miss_o (dcache_store_miss),
        .dcache_refill_wait_o(dcache_refill_wait),
        .mem_stall_o     (mem_stall_w),
        .allowin_o       (mem_allowin)
    );

    assign perip_wen = mem_perip_wen;

    cpu_early_dcache_ctrl u_cpu_early_dcache_ctrl (
        .clk_i                         (cpu_clk),
        .rst_i                         (cpu_rst),
        .redirect_valid_i              (redirect_valid),
        .trap_flush_i                  (trap_flush),
        .mem_allowin_i                 (mem_allowin),
        .ex2_result_valid_i            (ex2_result_valid),
        .ex_data_i                     (ex_data),
        .ex_ctrl_i                     (ex_ctrl),
        .id_ex_valid_i                 (id_ex_valid),
        .id_ex_data_i                  (id_ex_data),
        .id_ex_ctrl_i                  (id_ex_ctrl),
        .id_ex_early_load_addr_i       (id_ex_early_load_addr),
        .id_ex_early_load_addr_valid_i (id_ex_early_load_addr_valid),
        .ex1_ex2_valid_i               (ex1_ex2_valid),
        .ex1_ex2_data_i                (ex1_ex2_data),
        .ex1_ex2_ctrl_i                (ex1_ex2_ctrl),
        .ex2_bypass_valid_i            (ex2_fast_bypass_valid),
        .ex2_bypass_value_i            (ex2_fast_bypass_value),
        .ex_mem_valid_i                (ex_mem_valid),
        .ex_mem_data_i                 (ex_mem_data),
        .ex_mem_ctrl_i                 (ex_mem_ctrl),
        .wb_wen_i                      (wb_rd_wen),
        .wb_rd_i                       (wb_rd_addr),
        .wb_wdata_i                    (wb_rd_wdata),
        .early_probe_safe_o            (early_dcache_probe_safe),
        .early_probe_candidate_o       (early_dcache_probe_candidate),
        .early_probe_blocked_dependency_o(early_dcache_probe_blocked_dependency),
        .early_probe_valid_o           (early_dcache_probe_valid),
        .early_probe_addr_o            (early_dcache_probe_addr),
        .early_store_valid_o           (early_store_valid_q),
        .early_store_addr_o            (early_store_addr_q),
        .early_store_wdata_o           (early_store_wdata_q),
        .early_store_be_o              (early_store_be_q)
    );

    mem_wb_reg u_mem_wb_reg(
        .clk                         (cpu_clk),
        .rst                         (cpu_rst),
        .ex2_allowin_i               (mem_wb_ready),
        .redirect_i                  (redirect_valid),
        .trap_flush_i                (trap_flush),
        .consume_i                   (commit_en),
        .valid_i                     (mem_result_valid),
        .valid_o                     (mem_wb_valid),
        .commit_pending_o            (mem_wb_commit_pending),
        .data_i                      (mem_data),
        .ctrl_i                      (mem_ctrl),
        .data_o                      (mem_wb_data),
        .ctrl_o                      (mem_wb_ctrl),
        .shadow_mem_wb_rd_o          (shadow_mem_wb_rd),
        .shadow_mem_wb_rd_valid_o    (shadow_mem_wb_rd_valid)
    );

    
    

    // ============================================================
    // 写回单元（WBU）
    // ============================================================
    wbu u_wbu(
        .wb_rd_i          (mem_wb_data.rd),
        .wb_rd_valid_i    (mem_wb_ctrl.rd_valid),
        .wb_alu_result_i  (mem_wb_data.alu_result),
        .wb_dram_rdata_i  (mem_wb_data.dram_rdata),
        .wb_mmio_rdata_prev_i (mem_wb_data.perip_rdata),
        .wb_mul_result_i  (mem_wb_data.mul_result),
        .wb_div_result_i  (mem_wb_data.div_result),
        .wb_pc_plus4_i    (mem_wb_data.pc_plus4),
        .wb_csr_result_i  (mem_wb_data.csr_rdata),
        .wb_sel_i         (mem_wb_ctrl.wb_sel),
        .mem_unsigned_i   (mem_wb_ctrl.mem_unsigned),
        .mem_size_i       (mem_wb_ctrl.mem_size),
        // 同步异常不允许写 rd；异步中断允许当前普通指令正常退休
        .mem_wb_valid_i   (commit_en && !mem_wb_ctrl.exc_valid),

        .reg_rd_addr_o    (wb_rd_addr),
        .reg_rd_wen_o     (wb_rd_wen),
        .reg_rd_wdata_o   (wb_rd_wdata)
    );

    // ============================================================
    // 寄存器堆
    // ============================================================
    regfile u_regfile(
        .clk            (cpu_clk),
        .reg_rd0_wen    (gpr_commit0_wen),
        .reg_rd0_addr   (gpr_commit0_rd),
        .reg_rd0_wdata  (gpr_commit0_wdata),
        .reg_rd1_wen    (gpr_commit1_wen),
        .reg_rd1_addr   (gpr_commit1_rd),
        .reg_rd1_wdata  (gpr_commit1_wdata),
        .reg_rd2_wen    (gpr_irq_bridge_wen),
        .reg_rd2_addr   (gpr_irq_bridge_rd),
        .reg_rd2_wdata  (gpr_irq_bridge_wdata),
        .reg_rs1_addr   (id_data.rs1),
        .reg_rs2_addr   (id_data.rs2),
        .reg_rs1_rdata  (reg_rdata1),
        .reg_rs2_rdata  (reg_rdata2)
    );

    // ============================================================
    // 分支预测器
    // ============================================================
    branch_predictor u_bp (
        .clk                (cpu_clk),
        .rst                (cpu_rst),

        .if_pc_i            (pc_curr),
        .pred_taken_o       (bp_pred_taken),
        .pred_target_o      (bp_pred_target),

        .l1_valid_o         (bp_l1_valid),
        .l1_pc_o            (bp_l1_pc),
        .l1_pred_taken_o    (bp_l1_pred_taken),
        .l1_pred_target_o   (bp_l1_pred_target),
        .l1_local_pht_state_o (bp_l1_local_pht_state),
        .l1_global_pht_state_o(bp_l1_global_pht_state),
        .l1_chooser_state_o   (bp_l1_chooser_state),
        .l1_local_pht_idx_o   (bp_l1_local_pht_idx),
        .l1_global_pht_idx_o  (bp_l1_global_pht_idx),
        .l1_chooser_idx_o     (bp_l1_chooser_idx),

        .mem_pc_i           (ex_mem_data.pc),
        .mem_is_branch_i    (mem_result_fire &&
                              (ex_mem_ctrl.branch || ex_mem_ctrl.jump) &&
                              !trap_flush),
        .mem_is_jump_i      (ex_mem_ctrl.jump),

        .mem_actual_taken_i (ex_mem_data.actual_taken),
        .mem_actual_target_i(ex_mem_data.actual_target),
        .if_local_pht_state_o (if_local_pht_state),
        .if_global_pht_state_o(if_global_pht_state),
        .if_chooser_state_o   (if_chooser_state),
        .if_local_pht_idx_o   (if_local_pht_idx),
        .if_global_pht_idx_o  (if_global_pht_idx),
        .if_chooser_idx_o     (if_chooser_idx),
        .mem_old_local_pht_state_i (ex_mem_data.local_pht_state),
        .mem_old_global_pht_state_i(ex_mem_data.global_pht_state),
        .mem_old_chooser_state_i   (ex_mem_data.chooser_state),
        .mem_old_local_pht_idx_i   (ex_mem_data.local_pht_idx),
        .mem_old_global_pht_idx_i  (ex_mem_data.global_pht_idx),
        .mem_old_chooser_idx_i     (ex_mem_data.chooser_idx)
    );

    // ============================================================
    // 相邻级握手连接（没有集中式 control）
    // ============================================================
    assign if_stall_w   = 1'b0;
    assign pc_hold      = !if_id_fetch_ready && !pc_redirect_valid;
    assign if_id_hold   = pc_hold;
    // IF/ID 仍在顶层与取指握手；其后的寄存器在各自模块内生成本地
    // update enable，并各自处理 redirect/trap 对 valid 标签的影响。
    assign if_id_flush   = redirect_valid || trap_flush;

    // Simulation-only protocol checks and performance statistics are isolated
    // from the functional top-level wiring.
    cpu_verification_monitor u_cpu_verification_monitor (
        .clk_i                       (cpu_clk),
        .rst_i                       (cpu_rst),
        .retire_i                    (retire_bundle),
        .commit_valid_i              (commit_en),
        .mem_result_fire_i           (mem_result_fire),
        .ex_mem_data_i               (ex_mem_data),
        .ex_mem_ctrl_i               (ex_mem_ctrl),
        .trap_flush_i                (trap_flush),
        .lsu_stall_i                 (lsu_stall_w),
        .mul_stall_i                 (mul_stall),
        .div_stall_i                 (div_stall),
        .mem_mispredict_i            (mem_mispredict),
        .if_id_valid_i               (if_id_valid),
        .ex1_allowin_i               (ex1_allowin),
        .raw_stall_id_ex_i           (raw_stall_id_ex),
        .raw_stall_id_ex_load_i      (raw_stall_id_ex_load),
        .raw_stall_id_ex_mul_i       (raw_stall_id_ex_mul),
        .raw_stall_id_ex_div_i       (raw_stall_id_ex_div),
        .raw_stall_id_ex_csr_i       (raw_stall_id_ex_csr),
        .raw_stall_id_ex_other_i     (raw_stall_id_ex_other),
        .raw_stall_ex1_ex2_load_i    (raw_stall_ex1_ex2_load),
        .dcache_load_hit_i           (dcache_load_hit),
        .dcache_load_miss_i          (dcache_load_miss),
        .dcache_store_hit_i          (dcache_store_hit),
        .dcache_store_miss_i         (dcache_store_miss),
        .dcache_refill_wait_i        (dcache_refill_wait),
        .early_probe_candidate_i     (early_dcache_probe_candidate),
        .early_probe_blocked_i       (early_dcache_probe_blocked_dependency),
        .early_probe_hit_i           (early_dcache_probe_hit),
        .trap_kill_younger_i         (trap_kill_younger),
        .dram_req_valid_i            (dram_req_valid),
        .dram_req_write_i            (dram_req_write),
        .perip_wen_i                 (perip_wen)
    );

endmodule
