module myCPU(
    input  cpu_clk,
    input  cpu_rst, 
    output [31:0] pc,
    input [31:0]  inst,
    input         inst_valid,
    output        if_req_valid_o,
    output [31:0] if_req_addr_o,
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

    assign pc = pc_curr;
    assign if_req_valid_o = if_req_valid;
    assign if_req_addr_o  = pc_curr;
    // ============================================================
    // 取指（IF）阶段
    // ============================================================
    if_id_data_t if_data;
    if_id_data_t if_id_data;
    logic [31:0] pc_curr;
    logic        if_req_valid;
    logic        fetch_outstanding_q;
    logic [31:0] fetch_pc_q;
    logic        fetch_pred_taken_q;
    logic [31:0] fetch_pred_target_q;
    logic [1:0]  fetch_local_pht_state_q;
    logic [1:0]  fetch_global_pht_state_q;
    logic [1:0]  fetch_chooser_state_q;
    logic [7:0]  fetch_local_pht_idx_q;
    logic [7:0]  fetch_global_pht_idx_q;
    logic [7:0]  fetch_chooser_idx_q;
    logic        if_id_valid;
    logic  [1:0] if_local_pht_state;
    logic  [1:0] if_global_pht_state;
    logic  [1:0] if_chooser_state;
    logic  [7:0] if_local_pht_idx;
    logic  [7:0] if_global_pht_idx;
    logic  [7:0] if_chooser_idx;
    logic        if_full_pred_taken;
    logic [31:0] if_full_pred_target;
    logic [1:0]  if_full_local_pht_state;
    logic [1:0]  if_full_global_pht_state;
    logic [1:0]  if_full_chooser_state;
    logic [7:0]  if_full_local_pht_idx;
    logic [7:0]  if_full_global_pht_idx;
    logic [7:0]  if_full_chooser_idx;
    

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
    logic          ex2_store_overlay_valid;
    logic          ex2_csr_resident;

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
    logic [31:0] mem_load_rdata_forward;
    logic mem_result_fire;
    logic mem_wb_ready;
    logic id_allowin;
    logic id_issue_valid;

    // ============================================================
    // 分支预测
    // ============================================================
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
    logic [31:0] bp_l1_redirect_target;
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
    logic early_dcache_probe_dependency;
    logic early_dcache_probe_safe;
    (* keep = "true" *) logic        early_store_valid_q;
    (* keep = "true" *) logic [31:0] early_store_addr_q;
    (* keep = "true" *) logic [31:0] early_store_wdata_q;
    (* keep = "true" *) logic [3:0]  early_store_be_q;
    logic [31:0] ex2_early_store_wdata;
    logic [3:0]  ex2_early_store_be;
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
    logic        mem_branch_fire;
    logic        mem_mispredict;
    logic [31:0] mem_recovery_pc;

    assign mem_result_fire = mem_result_valid && mem_wb_ready;
    // Branch/jump tokens never wait for DCache and WB is always ready.  Keep
    // their completion path independent from the generic MEM result handshake;
    // otherwise ctrl.load and the DCache FSM become part of the late redirect
    // cone even though a token cannot be both a branch and a load.
    assign mem_branch_fire = ex_mem_valid &&
                             (ex_mem_ctrl.branch || ex_mem_ctrl.jump) &&
                             !ex_mem_ctrl.exc_valid && !trap_flush;
    assign mem_mispredict  = mem_branch_fire && ex_mem_data.mispredict;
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

    always_comb begin
        redirect_valid  = 1'b0;
        redirect_target = 32'b0;

        // 陷入和 mret 仍然最高优先级
        if (trap_redirect_valid) begin
            redirect_valid  = 1'b1;
            redirect_target = trap_redirect_pc;
        end else if (mem_mispredict) begin
            redirect_valid  = 1'b1;
            redirect_target = mem_recovery_pc;
        end
    end

    assign bp_l1_if_id_match =
        bp_l1_valid && if_id_valid && (if_id_data.pc == bp_l1_pc);
    assign bp_l1_redirect_valid =
        bp_l1_if_id_match &&
        ((bp_l1_pred_taken != if_id_pred_taken) ||
         (bp_l1_pred_taken && (bp_l1_pred_target != if_id_data.pred_target)));
    assign bp_l1_redirect_target =
        bp_l1_pred_taken ? bp_l1_pred_target : (bp_l1_pc + 32'd4);

    assign pc_redirect_valid =
        redirect_valid || (!trap_flush && !mem_mispredict && bp_l1_redirect_valid);
    assign pc_redirect_target =
        redirect_valid ? redirect_target : bp_l1_redirect_target;

    always_comb begin
        if_id_data_for_id = if_id_data;
        if_id_pred_taken_for_id = if_id_pred_taken;

        if (bp_l1_if_id_match) begin
            if_id_data_for_id.pred_target      = bp_l1_pred_target;
            if_id_data_for_id.local_pht_state  = bp_l1_local_pht_state;
            if_id_data_for_id.global_pht_state = bp_l1_global_pht_state;
            if_id_data_for_id.chooser_state    = bp_l1_chooser_state;
            if_id_data_for_id.local_pht_idx    = bp_l1_local_pht_idx;
            if_id_data_for_id.global_pht_idx   = bp_l1_global_pht_idx;
            if_id_data_for_id.chooser_idx      = bp_l1_chooser_idx;
            if_id_pred_taken_for_id            = bp_l1_pred_taken;
        end
    end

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

    // Store-to-load overlay belongs to the normal memory instruction class.
    // Qualify it from the registered pre-EX2 control packet so the late CSR
    // address legality result, which is folded into ex_ctrl.exc_valid, cannot
    // become part of the early-load forwarding data cone.  A token cannot be
    // both a store and a CSR instruction.
    assign ex2_store_overlay_valid = ex1_ex2_valid &&
                                     ex1_ex2_ctrl.store &&
                                     !ex1_ex2_ctrl.exc_valid;
    assign ex2_csr_resident = ex1_ex2_valid && ex1_ex2_ctrl.csr;
    
    // ============================================================
    // 中断返回 PC
    // ============================================================
    // 异步中断发生在“指令边界”，mepc 应该是当前提交指令之后
    // 真正要执行的下一条 PC：普通指令：pc + 4；跳转成立的分支 / 无条件跳转：actual_target
    logic [31:0] commit_next_pc;
    assign commit_next_pc = mem_wb_data.next_pc;

    // ============================================================
    // 控制状态寄存器（CSR）/ 陷入信号
    // ============================================================
    logic [31:0] csr_rdata_raw;
    logic [31:0] csr_rdata_ex1;
    logic        csr_illegal_raw;

    logic [31:0] mtvec;
    logic [31:0] mepc;
    logic        irq_pending;
    logic [31:0] irq_cause;
    logic        trap_kill_younger;

    // Independent of commit_en/commit_stall/trap_flush: an older WB trap
    // candidate must suppress a younger MEM request without feeding the LSU
    // stall back into its own commit decision.
    assign trap_kill_younger = commit_en &&
                               (mem_wb_ctrl.exc_valid ||
                                mem_wb_ctrl.sys_mret ||
                                irq_pending);

    logic        trap_enter;
    logic        trap_is_irq;
    logic [31:0] trap_pc;
    logic [31:0] trap_cause;
    logic [31:0] trap_tval;
    logic        trap_mret;

    logic [1:0] current_priv;

    // 中断源不再在 core 内部 tie 0，改由 SoC 输入。
    // 其中 irq_timer_i 后续由 clint_timer.sv 的 mtip_o 驱动。

    // CSR is read beside EX1 and captured in the EX1/EX2 shadow packet.  An
    // immediately older CSR is held out of EX1 for one cycle; once it reaches
    // EX/MEM, this registered bypass supplies its new value.  This splits the
    // CSR address/read mux from the EX2 RW/RS/RC operation.
    always_comb begin
        csr_rdata_ex1 = csr_rdata_raw;

        if (id_ex_valid &&
            id_ex_ctrl.csr &&
            ex_mem_valid &&
            ex_mem_ctrl.csr_write &&
            (ex_mem_data.csr_addr == id_ex_data.csr_addr) &&
            (id_ex_data.csr_addr != CSR_SATP)) begin

            csr_rdata_ex1 = ex_mem_data.csr_wdata;

        end else if (id_ex_valid &&
                    id_ex_ctrl.csr &&
                    mem_wb_valid &&
                    mem_wb_ctrl.csr_write &&
                    (mem_wb_data.csr_addr == id_ex_data.csr_addr) &&
                    (id_ex_data.csr_addr != CSR_SATP)) begin

            csr_rdata_ex1 = mem_wb_data.csr_wdata;
        end
    end

    csr_file u_csr_file (
        .clk            (cpu_clk),
        .rst            (cpu_rst),

        .csr_raddr_i    (id_ex_data.csr_addr),
        .csr_rdata_o    (csr_rdata_raw),
        .csr_illegal_o  (csr_illegal_raw),

        .csr_we_i       (commit_en && mem_wb_ctrl.csr && mem_wb_ctrl.csr_write && !mem_wb_ctrl.exc_valid),
        .csr_waddr_i    (mem_wb_data.csr_addr),
        .csr_wdata_i    (mem_wb_data.csr_wdata),

        .current_priv_o (current_priv),

        .trap_enter_i   (trap_enter),
        .trap_is_irq_i  (trap_is_irq),
        .trap_pc_i      (trap_pc),
        .trap_cause_i   (trap_cause),
        .trap_tval_i    (trap_tval),

        .mret_i         (trap_mret),

        .commit_i       (commit_en && !mem_wb_ctrl.exc_valid && !mem_wb_ctrl.sys_mret),

        .msip_i         (irq_soft_i),
        .mtip_i         (irq_timer_i),
        .meip_i         (irq_ext_i),

        .mtvec_o        (mtvec),
        .mepc_o         (mepc),
        .irq_pending_o  (irq_pending),
        .irq_cause_o    (irq_cause)
    );

    trap_ctrl u_trap_ctrl (
        .commit_valid_i   (commit_en),
        .commit_pc_i      (mem_wb_data.pc),
        .commit_next_pc_i (commit_next_pc),

        .exc_valid_i      (mem_wb_ctrl.exc_valid),
        .exc_cause_i      (mem_wb_ctrl.exc_cause),
        .exc_tval_i       (mem_wb_ctrl.exc_tval),

        .sys_mret_i       (mem_wb_ctrl.sys_mret),

        .irq_pending_i    (irq_pending),
        .irq_cause_i      (irq_cause),

        .mtvec_i          (mtvec),
        .mepc_i           (mepc),

        .trap_enter_o     (trap_enter),
        .trap_is_irq_o    (trap_is_irq),
        .trap_pc_o        (trap_pc),
        .trap_cause_o     (trap_cause),
        .trap_tval_o      (trap_tval),

        .mret_o           (trap_mret),

        .redirect_valid_o (trap_redirect_valid),
        .redirect_pc_o    (trap_redirect_pc),

        .flush_o          (trap_flush)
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

        // PC generation uses the predictor result for the current request.
        // The registered copy is metadata for the BRAM response one cycle
        // later and must not feed this decision.
        .if_pred_taken_i   (if_pred_taken),
        .if_pred_target_i  (if_pred_target),

        .pc_curr_o         (pc_curr)
    );

    // ============================================================
    // 取指（IF）
    // ============================================================
    if_stage u_if_stage(
        .pc_from_reg_i     (fetch_pc_q),
        .if_pred_target_i  (fetch_pred_target_q),
        .if_irom_data_i    (inst), 
        .if_local_pht_state_i (fetch_local_pht_state_q),
        .if_global_pht_state_i(fetch_global_pht_state_q),
        .if_chooser_state_i   (fetch_chooser_state_q),
        .if_local_pht_idx_i   (fetch_local_pht_idx_q),
        .if_global_pht_idx_i  (fetch_global_pht_idx_q),
        .if_chooser_idx_i     (fetch_chooser_idx_q),
        .if_data_o         (if_data)
    );
    
    

    if_id_reg #(.USE_FETCH_VALID(1'b1)) u_if_id_reg(
        .fetch_valid_i (inst_valid),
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
        .if_pred_taken_i   (fetch_pred_taken_q),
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
        .id_data_o           (id_data),
        .id_ctrl_o           (id_ctrl),
        .current_priv_i      (current_priv),

        .if_id_valid_i       (if_id_valid),
        .ex1_ready_i         (ex1_allowin),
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
        .fwd_ex2_store_overlay_valid_i(ex2_store_overlay_valid),
        .fwd_ex2_csr_resident_i(ex2_csr_resident),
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
        .fwd_ex_mem_load_rdata_i(mem_load_rdata_forward),
        .fwd_ex_mem_load_addr_offset_i(ex_mem_data.addr_offset),
        .fwd_mem_wb_rd_i   (mem_wb_data.rd),
        .fwd_mem_wb_rd_valid_i (mem_wb_ctrl.rd_valid),
        .fwd_mem_wb_valid_i(mem_wb_valid),
        .wb_wdata_i        (wb_rd_wdata),
        .csr_rdata_i       (csr_rdata_ex1),
        .csr_illegal_i     (csr_illegal_raw),
        .early_load_hit_i  (early_dcache_probe_hit),
        .early_load_rdata_i(early_dcache_probe_rdata),
        .early_load_addr_i (id_ex_early_load_addr),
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
        .load_rdata_forward_o(mem_load_rdata_forward),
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

    // A dedicated, physically local replica of the EX/MEM store payload feeds
    // the early load path.  Do not reuse ex_mem_data here: the old netlist did
    // so, and Vivado routed that broad bus through address forwarding, the L0
    // RAM and finally back to EX1/EX2 (7.9 ns, 19 levels).  This small register
    // bank is captured alongside EX/MEM and has only one local consumer.
    always_comb begin
        unique case (ex_ctrl.mem_size)
            2'b00: begin
                ex2_early_store_be = 4'b0001 << ex_data.alu_result[1:0];
                ex2_early_store_wdata = {4{ex_data.rs2_val[7:0]}};
            end
            2'b01: begin
                ex2_early_store_be = 4'b0011 <<
                                     {ex_data.alu_result[1], 1'b0};
                ex2_early_store_wdata = {2{ex_data.rs2_val[15:0]}};
            end
            default: begin
                ex2_early_store_be = 4'b1111;
                ex2_early_store_wdata = ex_data.rs2_val;
            end
        endcase
    end

    always_ff @(posedge cpu_clk) begin
        if (cpu_rst) begin
            early_store_valid_q <= 1'b0;
        end else if (redirect_valid || trap_flush) begin
            early_store_valid_q <= 1'b0;
        end else if (mem_allowin) begin
            early_store_valid_q <= ex2_result_valid && ex_ctrl.store &&
                                   !ex_ctrl.exc_valid;
            early_store_addr_q  <= ex_data.alu_result;
            early_store_wdata_q <= ex2_early_store_wdata;
            early_store_be_q    <= ex2_early_store_be;
        end
    end

    // Probe only from the address already resident beside ID/EX.  If rs1 still
    // needs a downstream forwarding stage, skip the optimization and let
    // MEM perform the authoritative cache access.  Stores in EX2/EX-MEM are
    // overlaid locally inside EX1, avoiding both stale L0 data and the former
    // forwarded-address-to-L0 critical path.
    assign early_dcache_probe_addr = id_ex_early_load_addr;
    assign early_dcache_probe_dependency =
                         (ex1_ex2_valid && ex1_ex2_ctrl.rd_valid &&
                          (ex1_ex2_data.rd != 5'd0) &&
                          (ex1_ex2_data.rd == id_ex_data.rs1)) ||
                         (ex_mem_valid && ex_mem_ctrl.rd_valid &&
                          (ex_mem_data.rd != 5'd0) &&
                          (ex_mem_data.rd == id_ex_data.rs1)) ||
                         (mem_wb_valid && mem_wb_ctrl.rd_valid &&
                          (mem_wb_data.rd != 5'd0) &&
                          (mem_wb_data.rd == id_ex_data.rs1));
    assign early_dcache_probe_safe = id_ex_valid && id_ex_ctrl.load &&
                                     id_ex_early_load_addr_valid &&
                                     !early_dcache_probe_dependency &&
                                     (early_dcache_probe_addr[31:18] == 14'h2004);
    assign early_dcache_probe_valid = early_dcache_probe_safe;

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
        .wb_value_i       (mem_wb_data.wb_value),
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
        .clk           (cpu_clk),
        .reg_rd_wen    (wb_rd_wen),
        .reg_rd_addr   (wb_rd_addr),
        .reg_rs1_addr  (id_data.rs1),
        .reg_rs2_addr  (id_data.rs2),
        .reg_rd_wdata  (wb_rd_wdata),
        .reg_rs1_rdata (reg_rdata1),
        .reg_rs2_rdata (reg_rdata2)
    );

    // ============================================================
    // 分支预测器
    // ============================================================
    branch_predictor u_bp (
        .clk                (cpu_clk),
        .rst                (cpu_rst),

        .if_pc_i            (pc_curr),
        .pred_taken_o       (if_pred_taken),
        .pred_target_o      (if_pred_target),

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
        .mem_is_branch_i    (mem_branch_fire),
        .mem_is_jump_i      (ex_mem_ctrl.jump),

        .mem_actual_taken_i (ex_mem_data.actual_taken),
        .mem_actual_target_i(ex_mem_data.actual_target),
        .if_local_pht_state_o (if_local_pht_state),
        .if_global_pht_state_o(if_global_pht_state),
        .if_chooser_state_o   (if_chooser_state),
        .if_local_pht_idx_o   (if_local_pht_idx),
        .if_global_pht_idx_o  (if_global_pht_idx),
        .if_chooser_idx_o     (if_chooser_idx),
        .if_full_pred_taken_o       (if_full_pred_taken),
        .if_full_pred_target_o      (if_full_pred_target),
        .if_full_local_pht_state_o  (if_full_local_pht_state),
        .if_full_global_pht_state_o (if_full_global_pht_state),
        .if_full_chooser_state_o    (if_full_chooser_state),
        .if_full_local_pht_idx_o    (if_full_local_pht_idx),
        .if_full_global_pht_idx_o   (if_full_global_pht_idx),
        .if_full_chooser_idx_o      (if_full_chooser_idx),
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
    // A BRAM request is launched only when the IF/ID queue has credit and no
    // higher-priority redirect is being applied.  The request metadata is
    // captured below and consumed when inst_valid returns one cycle later.
    assign if_req_valid = !cpu_rst && if_id_fetch_ready &&
                          !fetch_outstanding_q &&
                          !redirect_valid && !trap_flush;
    // The PC must remain the address of the outstanding BRAM request until
    // its one-cycle response has been accepted.  Otherwise pc_curr advances
    // while the frontend is waiting and the next request can skip an word.
    assign pc_hold      = (!if_id_fetch_ready || fetch_outstanding_q) &&
                          !pc_redirect_valid;
    // pc_hold may be asserted solely because an IROM response is pending;
    // that must not block IF/ID from accepting the response itself.
    assign if_id_hold   = !if_id_fetch_ready;
    // IF/ID 仍在顶层与取指握手；其后的寄存器在各自模块内生成本地
    // update enable，并各自处理 redirect/trap 对 valid 标签的影响。
    assign if_id_flush   = redirect_valid || trap_flush;

`ifdef VERILATOR
    logic        if_debug_en;
    logic [63:0] if_debug_cycle_q;
    initial if_debug_en = $test$plusargs("if_debug");
    always_ff @(posedge cpu_clk or posedge cpu_rst) begin
        if (cpu_rst) begin
            if_debug_cycle_q <= 64'd0;
        end else begin
            if_debug_cycle_q <= if_debug_cycle_q + 64'd1;
            if (if_debug_en && if_debug_cycle_q < 64'd32) begin
                $display("[IFDBG] cycle=%0d rst=%0b pc=0x%08x req=%0b req_addr=0x%08x outstanding=%0b inst_valid=%0b inst=0x%08x fetch_pc=0x%08x ifid_valid=%0b ifid_pc=0x%08x ready=%0b hold=%0b flush=%0b",
                         if_debug_cycle_q, cpu_rst, pc_curr, if_req_valid,
                         if_req_addr_o, fetch_outstanding_q, inst_valid, inst,
                         fetch_pc_q, if_id_valid, if_id_data.pc,
                         if_id_fetch_ready, if_id_hold, if_id_flush);
            end
        end
    end
`endif

    always_ff @(posedge cpu_clk or posedge cpu_rst) begin
        if (cpu_rst) begin
            fetch_outstanding_q    <= 1'b0;
            fetch_pc_q              <= 32'h8000_0000;
            fetch_pred_taken_q      <= 1'b0;
            fetch_pred_target_q     <= 32'd0;
            fetch_local_pht_state_q <= 2'b01;
            fetch_global_pht_state_q<= 2'b01;
            fetch_chooser_state_q   <= 2'b10;
            fetch_local_pht_idx_q   <= 8'd0;
            fetch_global_pht_idx_q  <= 8'd0;
            fetch_chooser_idx_q     <= 8'd0;
        end else begin
            // IROM_BRAM returns valid/data one clock after en/address.  Keep
            // exactly one request in flight so the captured request metadata
            // cannot be overwritten before that response enters IF/ID.
            if (inst_valid)
                fetch_outstanding_q <= 1'b0;
            if (if_req_valid)
                fetch_outstanding_q <= 1'b1;

            if (if_req_valid) begin
                fetch_pc_q               <= pc_curr;
                fetch_pred_taken_q       <= if_full_pred_taken;
                fetch_pred_target_q      <= if_full_pred_target;
                fetch_local_pht_state_q  <= if_full_local_pht_state;
                fetch_global_pht_state_q <= if_full_global_pht_state;
                fetch_chooser_state_q    <= if_full_chooser_state;
                fetch_local_pht_idx_q   <= if_full_local_pht_idx;
                fetch_global_pht_idx_q  <= if_full_global_pht_idx;
                fetch_chooser_idx_q     <= if_full_chooser_idx;
            end
        end
    end

    `ifdef ENABLE_DIFFTEST
    wire [31:0]if_pc = pc_curr;
    wire [31:0]id_pc = id_data.pc;
    wire id_valid = if_id_valid;
    wire [31:0]ex1_pc = id_ex_data.pc;
    wire ex1_valid = id_ex_valid;
    wire [31:0]ex2_pc = ex1_ex2_data.pc;
    wire ex2_valid = ex1_ex2_valid;
    wire [31:0]mem_pc = mem_data.pc;
    wire mem_valid = ex_mem_valid;
    wire [31:0]wb_pc = mem_wb_data.pc;
    wire wb_valid = mem_wb_valid;

    import "DPI-C" function void difftest_step(
        input int pc,
        input int inst,
        input byte wen,
        input byte waddr,
        input int wdata
    );

    import "DPI-C" function void branch_stat_step(
        input int pc,
        input int inst,
        input byte is_jump,
        input byte actual_taken,
        input byte mispredict
    );

    import "DPI-C" function void stall_stat_step(
        input byte raw_stall,
        input byte load_wait_stall,
        input byte mul_wait_stall,
        input byte div_wait_stall,
        input byte branch_flush,
        input byte trap_flush,
        input byte committed,
        input byte raw_id_ex,
        input byte raw_id_ex_load,
        input byte raw_id_ex_mul,
        input byte raw_id_ex_div,
        input byte raw_id_ex_csr,
        input byte raw_id_ex_forwardable,
        input byte raw_ex1_ex2_load
    );

    import "DPI-C" function void load_potential_stat_step(
        input byte load_event,
        input byte dram_load,
        input byte mmio_load,
        input byte consecutive_load,
        input byte repeat_addr,
        input byte stride4,
        input byte stride8,
        input byte stride16,
        input byte same_stride,
        input byte store_same_prev_load_word
    );

    import "DPI-C" function void dcache_stat_step(
        input byte load_hit,
        input byte load_miss,
        input byte store_hit,
        input byte store_miss,
        input byte refill_wait,
        input byte mmio_bypass
    );

    wire stat_trap_flush       = trap_flush;
    wire stat_load_wait_stall  = !stat_trap_flush && lsu_stall_w;
    wire stat_mul_wait_stall   = !stat_trap_flush && !lsu_stall_w && mul_stall;
    wire stat_div_wait_stall   = !stat_trap_flush && !lsu_stall_w && !mul_stall && div_stall;
    wire stat_branch_flush     = !stat_trap_flush && !lsu_stall_w && !mul_stall && !div_stall && mem_mispredict;
    wire stat_no_global_stall  = !stat_trap_flush &&
                                 !lsu_stall_w &&
                                 !mul_stall &&
                                 !div_stall &&
                                 !mem_mispredict;
    // RAW bubble 现由 id_stage.issue_valid_o=0 注入，不再依赖 ID/EX flush。
    wire stat_raw_stall        = stat_no_global_stall && if_id_valid &&
                                 ex1_allowin && raw_stall_id_ex;

    logic        stat_prev_load_valid;
    logic [31:0] stat_prev_load_addr;
    logic        stat_prev_stride_valid;
    logic [31:0] stat_prev_stride;
    logic        stat_prev_mem_was_load;

    wire        stat_mem_event   = mem_result_fire &&
                                   (ex_mem_ctrl.load || ex_mem_ctrl.store) &&
                                   !ex_mem_ctrl.exc_valid &&
                                   !trap_flush;
    wire        stat_load_event  = stat_mem_event && ex_mem_ctrl.load;
    wire        stat_store_event = stat_mem_event && ex_mem_ctrl.store;
    wire [31:0] stat_mem_addr    = ex_mem_data.alu_result & 32'hffff_fffc;
    wire [31:0] stat_load_stride = stat_mem_addr - stat_prev_load_addr;
    wire        stat_load_dram   = (stat_mem_addr >= 32'h8010_0000) &&
                                   (stat_mem_addr <  32'h8014_0000);
    wire        stat_load_mmio   = (stat_mem_addr[31:12] == 20'h80200);
    wire        stat_repeat_addr = stat_prev_load_valid &&
                                   (stat_mem_addr == stat_prev_load_addr);
    wire        stat_stride4     = stat_prev_load_valid &&
                                   (stat_load_stride == 32'd4);
    wire        stat_stride8     = stat_prev_load_valid &&
                                   (stat_load_stride == 32'd8);
    wire        stat_stride16    = stat_prev_load_valid &&
                                   (stat_load_stride == 32'd16);
    wire        stat_same_stride = stat_prev_load_valid &&
                                   stat_prev_stride_valid &&
                                   (stat_load_stride == stat_prev_stride);
    wire        stat_store_same_prev_load_word =
                                   stat_store_event &&
                                   stat_prev_load_valid &&
                                   (stat_mem_addr == stat_prev_load_addr);

    always_ff @(posedge cpu_clk) begin
        if (cpu_rst) begin
            stat_prev_load_valid  <= 1'b0;
            stat_prev_load_addr   <= 32'd0;
            stat_prev_stride_valid <= 1'b0;
            stat_prev_stride      <= 32'd0;
            stat_prev_mem_was_load <= 1'b0;
        end else begin
            if (stat_load_event) begin
                load_potential_stat_step(
                    8'd1,
                    {7'b0, stat_load_dram},
                    {7'b0, stat_load_mmio},
                    {7'b0, stat_prev_mem_was_load},
                    {7'b0, stat_repeat_addr},
                    {7'b0, stat_stride4},
                    {7'b0, stat_stride8},
                    {7'b0, stat_stride16},
                    {7'b0, stat_same_stride},
                    8'd0
                );

                stat_prev_stride_valid <= stat_prev_load_valid;
                stat_prev_stride       <= stat_load_stride;
                stat_prev_load_valid   <= 1'b1;
                stat_prev_load_addr    <= stat_mem_addr;
            end

            if (stat_store_same_prev_load_word) begin
                load_potential_stat_step(
                    8'd0,
                    8'd0,
                    8'd0,
                    8'd0,
                    8'd0,
                    8'd0,
                    8'd0,
                    8'd0,
                    8'd0,
                    8'd1
                );
            end

            if (stat_mem_event) begin
                stat_prev_mem_was_load <= stat_load_event;
            end
        end
    end

    always_ff @(posedge cpu_clk) begin
        if (!cpu_rst) begin
            // A refill that began before an asynchronous interrupt may finish,
            // but a younger architectural store must never escape the kill.
            assert (!(trap_kill_younger &&
                      ((dram_req_valid && dram_req_write) || perip_wen)))
                else $fatal(1, "Younger memory side effect escaped WB trap kill");

            stall_stat_step(
                {7'b0, stat_raw_stall},
                {7'b0, stat_load_wait_stall},
                {7'b0, stat_mul_wait_stall},
                {7'b0, stat_div_wait_stall},
                {7'b0, stat_branch_flush},
                {7'b0, stat_trap_flush},
                {7'b0, commit_en},
                {7'b0, stat_raw_stall && raw_stall_id_ex},
                {7'b0, stat_raw_stall && raw_stall_id_ex_load},
                {7'b0, stat_raw_stall && raw_stall_id_ex_mul},
                {7'b0, stat_raw_stall && raw_stall_id_ex_div},
                {7'b0, stat_raw_stall && raw_stall_id_ex_csr},
                {7'b0, stat_no_global_stall && raw_stall_id_ex_other},
                {7'b0, stat_raw_stall && raw_stall_ex1_ex2_load}
            );

            dcache_stat_step(
                {7'b0, dcache_load_hit},
                {7'b0, dcache_load_miss},
                {7'b0, dcache_store_hit},
                {7'b0, dcache_store_miss},
                {7'b0, dcache_refill_wait},
                {7'b0, stat_mem_event && stat_load_mmio}
            );
        end
    end

    always_ff @(posedge cpu_clk) begin
        if (mem_branch_fire) begin
            branch_stat_step(
                ex_mem_data.pc,
                ex_mem_data.instr,
                {7'b0, ex_mem_ctrl.jump},
                {7'b0, ex_mem_data.actual_taken},
                {7'b0, ex_mem_data.mispredict}
            );
        end
    end

    always_ff @(posedge cpu_clk) begin
        if (commit_en) begin
            // 官方数据集长程序会跑很多周期，不能每条提交记录都打印。
            // 运行数据集目标时传入 +quiet_commit，只保留 DPI-C 的稀疏进度/错误尾迹输出。
            if (!$test$plusargs("quiet_commit")) begin
                $display(
                    "[TRAPDBG] PC=0x%08x INST=0x%08x exc_valid=%0b exc_cause=0x%08x sys_ecall=%0b sys_mret=%0b trap_enter=%0b trap_redirect_valid=%0b trap_redirect_pc=0x%08x mtvec=0x%08x mepc=0x%08x",
                    mem_wb_data.pc,
                    mem_wb_data.instr,
                    mem_wb_ctrl.exc_valid,
                    mem_wb_ctrl.exc_cause,
                    mem_wb_ctrl.sys_ecall,
                    mem_wb_ctrl.sys_mret,
                    trap_enter,
                    trap_redirect_valid,
                    trap_redirect_pc,
                    mtvec,
                    mepc
                );

                $display("[Retirement] PC: 0x%08x", mem_wb_data.pc);
            end

            difftest_step(
                mem_wb_data.pc,
                mem_wb_data.instr,
                {7'b0, wb_rd_wen},
                {3'b0, wb_rd_addr},
                wb_rd_wdata
            );
        end
    end

`endif

`ifdef VIVADO_SIM_DEBUG

always_ff @(posedge cpu_clk) begin
    if (commit_en && !$test$plusargs("quiet_commit")) begin
        $display(
            "[Commit] PC=0x%08x INST=0x%08x rd_wen=%0b rd=%0d wdata=0x%08x",
            mem_wb_data.pc,
            mem_wb_data.instr,
            wb_rd_wen,
            wb_rd_addr,
            wb_rd_wdata
        );
    end
end

`endif

endmodule
