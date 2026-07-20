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
    import cpu_ctrl_pkg::*;
    import cpu_if_pkg::*;
    import cpu_id_pkg::*;
    import cpu_ex_pkg::*;
    import cpu_mem_pkg::*;

    // ============================================================
    // 取指（IF）阶段
    // ============================================================
    if_id_data_t if_data;
    if_id_data_t if_id_data;
    logic [31:0] pc_curr;
    assign pc = pc_curr;
    logic        if_id_valid;
    logic  [1:0] if_local_pht_state;
    logic  [1:0] if_global_pht_state;
    logic  [1:0] if_chooser_state;
    logic  [5:0] if_local_pht_idx;
    logic  [5:0] if_global_pht_idx;
    logic  [5:0] if_chooser_idx;
    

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
    logic          ex1_ex2_hold;
    logic          ex1_ex2_flush;

    // ============================================================
    // 执行二到访存的流水寄存信号
    // ============================================================
    ex_mem_data_t  ex_data;
    ex_mem_ctrl_t  ex_ctrl;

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
    // 控制信号
    // ============================================================
    logic pc_hold;
    logic if_id_hold, id_ex_hold, ex_mem_hold, mem_wb_hold;
    logic if_id_flush, id_ex_flush, ex_mem_flush, mem_wb_flush;

    // ============================================================
    // 分支预测
    // ============================================================
    logic        if_pred_taken, if_id_pred_taken;
    logic [31:0] if_pred_target;
    logic        bp_update_fired_q;
    logic        bp_update_can;
    logic        bp_update_fire;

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
    logic        mem_mispredict;
    logic [31:0] mem_recovery_pc;

    function automatic logic is_one(input logic value);
        begin
            unique case (value)
                1'b1:   is_one = 1'b1;
                default: is_one = 1'b0;
            endcase
        end
    endfunction

    // A valid EX/MEM branch/jump cannot itself be waiting on the LSU.  Keeping
    // lsu_stall_w out of this redirect qualifier avoids feeding the DCache
    // address/stall path into branch recovery control.
    assign mem_mispredict  = ex_mem_valid && is_one(ex_mem_data.mispredict);
    assign mem_recovery_pc = ex_mem_data.recovery_pc;

    // ============================================================
    // 转发
    // ============================================================
    fwd_ctrl_t fwd_ctrl;
    logic        mem_load_fwd_valid;
    logic [31:0] mem_load_fwd_data;
    logic        ex1_ex2_load_forwardable;
    logic        dcache_early_lookup_hit;
    logic [31:0] dcache_early_lookup_rdata;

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
        if (is_one(trap_redirect_valid)) begin
            redirect_valid  = 1'b1;
            redirect_target = trap_redirect_pc;
        end else if (mem_mispredict) begin
            redirect_valid  = 1'b1;
            redirect_target = mem_recovery_pc;
        end
    end

    // ============================================================
    // 提交 / 退休
    // ============================================================
    logic commit_en;
    logic commit_stall;
    logic wb_retired_q;
    logic wb_commit_fire;
    assign commit_stall = mem_stall_w || mul_stall || div_stall;
    assign commit_en    = mem_wb_valid && !commit_stall;
    assign lsu_stall_w  = mem_stall_w;

    // Architectural side effects belong to the MEM/WB payload, not to the
    // younger LSU/MUL/DIV stall that may be holding the pipeline.  Fire once
    // for the current MEM/WB instruction, then suppress repeats while the same
    // payload is held.
    assign wb_commit_fire = mem_wb_valid && !wb_retired_q;

    always_ff @(posedge cpu_clk) begin
        if (cpu_rst) begin
            wb_retired_q <= 1'b0;
        end else if (mem_wb_flush) begin
            wb_retired_q <= 1'b0;
        end else if (!mem_wb_hold) begin
            wb_retired_q <= 1'b0;
        end else if (wb_commit_fire) begin
            wb_retired_q <= 1'b1;
        end
    end
    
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
    logic [31:0] csr_rdata_bypass;
    logic        csr_illegal_raw;

    logic [31:0] mtvec;
    logic [31:0] mepc;
    logic        irq_pending;
    logic        irq_commit_ready;
    logic [31:0] irq_cause;
    logic        trap_kill_younger;

    // Independent of commit_en/commit_stall/trap_flush: an older WB trap
    // candidate must suppress a younger MEM request without feeding the LSU
    // stall back into its own commit decision.
    assign trap_kill_younger = mem_wb_valid &&
                               (mem_wb_ctrl.exc_valid ||
                                mem_wb_ctrl.sys_mret ||
                                irq_pending);
    assign irq_commit_ready = irq_pending && !commit_stall;

    // Keep branch predictor update off the LSU stall/address path.  EX/MEM is
    // held during global stalls, so remember when the currently held branch has
    // already updated the predictor and only fire once for that payload.
    assign bp_update_can = ex_mem_valid &&
                           (is_one(ex_mem_ctrl.branch) || is_one(ex_mem_ctrl.jump)) &&
                           !mul_stall &&
                           !div_stall &&
                           !trap_kill_younger;
    assign bp_update_fire = bp_update_can && !bp_update_fired_q;

    always_ff @(posedge cpu_clk) begin
        if (cpu_rst) begin
            bp_update_fired_q <= 1'b0;
        end else if (trap_kill_younger || ex_mem_flush) begin
            bp_update_fired_q <= 1'b0;
        end else if (!ex_mem_hold) begin
            bp_update_fired_q <= 1'b0;
        end else if (bp_update_fire) begin
            bp_update_fired_q <= 1'b1;
        end
    end

    logic        trap_enter;
    logic        trap_is_irq;
    logic [31:0] trap_pc;
    logic [31:0] trap_cause;
    logic [31:0] trap_tval;
    logic        trap_mret;

    logic [1:0] current_priv;

    // 中断源不再在 core 内部 tie 0，改由 SoC 输入。
    // 其中 irq_timer_i 后续由 clint_timer.sv 的 mtip_o 驱动。

    // 控制状态寄存器（CSR）旁路：解决 csrw 后紧跟 csrr、CSR 读后紧跟普通指令的数据相关。
    // 拆 EX 后，CSR 真正执行点在 EX2，
    // 所以 bypass 判断必须看 EX1/EX2，而不是 ID/EX。
    always_comb begin
        csr_rdata_bypass = csr_rdata_raw;

        if (ex1_ex2_valid &&
            ex1_ex2_ctrl.csr &&
            ex_mem_valid &&
            ex_mem_ctrl.csr_write &&
            (ex_mem_data.csr_addr == ex1_ex2_data.csr_addr) &&
            (ex1_ex2_data.csr_addr != CSR_SATP)) begin

            csr_rdata_bypass = ex_mem_data.csr_wdata;

        end else if (ex1_ex2_valid &&
                    ex1_ex2_ctrl.csr &&
                    mem_wb_valid &&
                    mem_wb_ctrl.csr_write &&
                    (mem_wb_data.csr_addr == ex1_ex2_data.csr_addr) &&
                    (ex1_ex2_data.csr_addr != CSR_SATP)) begin

            csr_rdata_bypass = mem_wb_data.csr_wdata;
        end
    end

    csr_file u_csr_file (
        .clk            (cpu_clk),
        .rst            (cpu_rst),

        .csr_raddr_i    (ex1_ex2_data.csr_addr),
        .csr_rdata_o    (csr_rdata_raw),
        .csr_illegal_o  (csr_illegal_raw),

        .csr_we_i       (wb_commit_fire && mem_wb_ctrl.csr && mem_wb_ctrl.csr_write && !mem_wb_ctrl.exc_valid),
        .csr_waddr_i    (mem_wb_data.csr_addr),
        .csr_wdata_i    (mem_wb_data.csr_wdata),

        .current_priv_o (current_priv),

        .trap_enter_i   (trap_enter),
        .trap_is_irq_i  (trap_is_irq),
        .trap_pc_i      (trap_pc),
        .trap_cause_i   (trap_cause),
        .trap_tval_i    (trap_tval),

        .mret_i         (trap_mret),

        .commit_i       (wb_commit_fire && !mem_wb_ctrl.exc_valid && !mem_wb_ctrl.sys_mret),

        .msip_i         (irq_soft_i),
        .mtip_i         (irq_timer_i),
        .meip_i         (irq_ext_i),

        .mtvec_o        (mtvec),
        .mepc_o         (mepc),
        .irq_pending_o  (irq_pending),
        .irq_cause_o    (irq_cause)
    );

    trap_ctrl u_trap_ctrl (
        .commit_valid_i   (wb_commit_fire),
        .commit_pc_i      (mem_wb_data.pc),
        .commit_next_pc_i (commit_next_pc),

        .exc_valid_i      (mem_wb_ctrl.exc_valid),
        .exc_cause_i      (mem_wb_ctrl.exc_cause),
        .exc_tval_i       (mem_wb_ctrl.exc_tval),

        .sys_mret_i       (mem_wb_ctrl.sys_mret),

        .irq_pending_i    (irq_commit_ready),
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

        .redirect_valid_i  (redirect_valid),
        .redirect_target_i (redirect_target),

        .if_pred_taken_i   (if_pred_taken),
        .if_pred_target_i  (if_pred_target),

        .pc_curr_o         (pc_curr)
    );

    // ============================================================
    // 取指（IF）
    // ============================================================
    if_stage u_if_stage(
        .pc_from_reg_i     (pc_curr),
        .if_pred_target_i  (if_pred_target),
        .if_irom_data_i    (inst), 
        .if_local_pht_state_i (if_local_pht_state),
        .if_global_pht_state_i(if_global_pht_state),
        .if_chooser_state_i   (if_chooser_state),
        .if_local_pht_idx_i   (if_local_pht_idx),
        .if_global_pht_idx_i  (if_global_pht_idx),
        .if_chooser_idx_i     (if_chooser_idx),
        .if_data_o         (if_data)
    );
    
    

    if_id_reg u_if_id_reg(
        .clk          (cpu_clk),
        .rst          (cpu_rst),
        .stall_i      (if_id_hold),
        .flush_i      (if_id_flush),
        .if_data_i         (if_data),
        .if_pred_taken_i   (if_pred_taken),
        .if_pred_taken_o   (if_id_pred_taken),
        .if_id_valid_o     (if_id_valid),
        .if_id_data_o      (if_id_data)
    );

    // ============================================================
    // 译码（ID）
    // ============================================================
    id_stage u_id(
        .data_i              (if_id_data),
        .reg_rdata1_i        (reg_rdata1),
        .reg_rdata2_i        (reg_rdata2),
        .if_id_pred_taken_i  (if_id_pred_taken),
        .if_id_pred_target_i (if_id_data.pred_target),
        .id_data_o           (id_data),
        .id_ctrl_o           (id_ctrl),
        .current_priv_i      (current_priv)
    );

    id_ex_reg u_id_ex_reg(
    .clk                  (cpu_clk),
    .rst                  (cpu_rst),
    .stall_i              (id_ex_hold),
    .flush_i              (id_ex_flush),
    .valid_i              (if_id_valid),

    .id_data_i            (id_data),
    .id_ctrl_i            (id_ctrl),

    // ID/EX hold 期间保存已经退休的 WB 值
    .wb_refresh_valid_i   (wb_rd_wen),
    .wb_refresh_rd_i      (wb_rd_addr),
    .wb_refresh_data_i    (wb_rd_wdata),

    .valid_o              (id_ex_valid),
    .id_ex_data_o         (id_ex_data),
    .id_ex_ctrl_o         (id_ex_ctrl)
);

    // ============================================================
    // 执行（EX）
    // ============================================================
    ex1_stage u_ex1_stage (
        .data_i            (id_ex_data),
        .ctrl_i            (id_ex_ctrl),

        .fwd_ctrl_i        (fwd_ctrl),
        .fwd_ex2_data_i    (ex_data),
        .fwd_ex2_ctrl_i    (ex_ctrl),
        .fwd_ex_mem_data_i (ex_mem_data),
        .fwd_ex_mem_ctrl_i (ex_mem_ctrl),
        .mem_load_fwd_data_i (mem_load_fwd_data),
        .wb_wdata_i        (wb_rd_wdata),

        .data_o            (ex1_data),
        .ctrl_o            (ex1_ctrl)
    );

    ex1_ex2_reg u_ex1_ex2_reg (
        .clk     (cpu_clk),
        .rst     (cpu_rst),
        .stall_i (ex1_ex2_hold),
        .flush_i (ex1_ex2_flush),
        .valid_i (id_ex_valid),

        .data_i  (ex1_data),
        .ctrl_i  (ex1_ctrl),

        .valid_o (ex1_ex2_valid),
        .data_o  (ex1_ex2_data),
        .ctrl_o  (ex1_ex2_ctrl)
    );

    ex2_stage u_ex2_stage (
        .clk           (cpu_clk),
        .rst           (cpu_rst),

        .data_i        (ex1_ex2_data),
        .ctrl_i        (ex1_ex2_ctrl),
        .valid_i       (ex1_ex2_valid),

        .csr_rdata_i   (csr_rdata_bypass),
        .csr_illegal_i (csr_illegal_raw),
        .dcache_lookup_hit_i  (dcache_early_lookup_hit),
        .dcache_lookup_rdata_i(dcache_early_lookup_rdata),

        .ready_i       (1'b1),
        .mul_stall_o   (mul_stall),
        .div_stall_o   (div_stall),

        .data_o        (ex_data),
        .ctrl_o        (ex_ctrl)
    );

    assign ex1_ex2_load_forwardable =
        ex1_ex2_valid &&
        ex1_ex2_ctrl.load &&
        ex1_ex2_ctrl.load_forwardable_hint &&
        !ex1_ex2_ctrl.exc_valid;

    ex_mem_reg u_ex_mem_reg (
        .clk       (cpu_clk),
        .rst       (cpu_rst),
        .stall_i   (ex_mem_hold),
        .flush_i   (ex_mem_flush),

        .valid_i   (ex1_ex2_valid),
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
        .store_enable_i   (!mul_stall && !div_stall && !trap_kill_younger),
        .data_i          (ex_mem_data),
        .ctrl_i          (ex_mem_ctrl),
        .early_lookup_valid_i(ex1_ex2_valid &&
                              (ex1_ex2_ctrl.load || ex1_ex2_ctrl.store) &&
                              !ex1_ex2_ctrl.exc_valid),
        .early_lookup_addr_i (ex1_ex2_data.mem_addr),
        .early_lookup_hit_o  (dcache_early_lookup_hit),
        .early_lookup_rdata_o(dcache_early_lookup_rdata),
        .data_o          (mem_data),
        .ctrl_o          (mem_ctrl),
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
        .load_fwd_valid_o (mem_load_fwd_valid),
        .load_fwd_data_o  (mem_load_fwd_data),
        .mem_stall_o     (mem_stall_w)
    );

    assign perip_wen = mem_perip_wen;

    mem_wb_reg u_mem_wb_reg(
        .clk                         (cpu_clk),
        .rst                         (cpu_rst),
        .stall_i                     (mem_wb_hold),
        .flush_i                     (mem_wb_flush),
        .valid_i                     (ex_mem_valid && !mem_stall_w),
        .valid_o                     (mem_wb_valid),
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
        .mem_wb_valid_i   (wb_commit_fire && !mem_wb_ctrl.exc_valid),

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

        .mem_pc_i           (ex_mem_data.pc),
        .mem_is_branch_i    (bp_update_fire),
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
        .mem_old_local_pht_idx_i   (ex_mem_data.local_pht_idx),
        .mem_old_global_pht_idx_i  (ex_mem_data.global_pht_idx),
        .mem_old_chooser_idx_i     (ex_mem_data.chooser_idx)
    );

    // ============================================================
    // 流水线控制
    // ============================================================
    assign if_stall_w = 1'b0;

    control u_control(
        .IF_ID_rs1       (id_data.rs1),
        .IF_ID_rs2       (id_data.rs2),
        .IF_ID_rs1_used  (id_ctrl.rs1_used),
        .IF_ID_rs2_used  (id_ctrl.rs2_used),
        .IF_ID_Csr       (id_ctrl.csr),
        .IF_ID_MemRead   (id_ctrl.load),
        .IF_ID_Store     (id_ctrl.store),
        .IF_ID_Branch    (id_ctrl.branch),
        .IF_ID_JumpBaseRs1(id_ctrl.jump && id_ctrl.jump_base_rs1),
        .IF_ID_Mul       (id_ctrl.mul),
        .IF_ID_Div       (id_ctrl.div),

        .ID_EX_rs1       (id_ex_data.rs1),
        .ID_EX_rs2       (id_ex_data.rs2),
        .ID_EX_rd        (id_ex_data.rd),
        .ID_EX_rs1_used  (id_ex_ctrl.rs1_used),
        .ID_EX_rs2_used  (id_ex_ctrl.rs2_used),

        .EX_MEM_rd       (shadow_ex_mem_rd),
        .MEM_WB_rd       (shadow_mem_wb_rd),

        .ID_EX_RegWrite      (id_ex_ctrl.rd_valid),
        .ID_EX_MemRead       (id_ex_ctrl.load),
        .ID_EX_Store         (id_ex_ctrl.store),
        .ID_EX_Branch        (id_ex_ctrl.branch),
        .ID_EX_JumpBaseRs1   (id_ex_ctrl.jump && id_ex_ctrl.jump_base_rs1),
        .ID_EX_Mul           (id_ex_ctrl.mul),
        .ID_EX_Div           (id_ex_ctrl.div),
        .ID_EX_Csr           (id_ex_ctrl.csr),

        .EX1_EX2_rd          (ex1_ex2_data.rd),
        .EX1_EX2_RegWrite    (ex1_ex2_ctrl.rd_valid),
        .EX1_EX2_MemRead     (ex1_ex2_ctrl.load),
        .EX1_EX2_Mul         (ex1_ex2_ctrl.mul),
        .EX1_EX2_Div         (ex1_ex2_ctrl.div),
        .EX1_EX2_Csr         (ex1_ex2_ctrl.csr),
        .EX1_EX2_Valid       (ex1_ex2_valid),
        .EX1_EX2_LoadForwardable (ex1_ex2_load_forwardable),

        .EX_MEM_RegWrite     (ex_mem_ctrl.rd_valid),
        .EX_MEM_MemRead      (ex_mem_ctrl.load),
        .EX_MEM_LoadForwardValid (ex_mem_ctrl.load_forwardable_hint),

        .MEM_WB_RegWrite     (mem_wb_ctrl.rd_valid),

        .redirect_mispredict_i (mem_mispredict),
        .lsu_stall       (lsu_stall_w),
        .mul_stall       (mul_stall),
        .div_stall       (div_stall),
        .if_stall        (1'b0),
        .trap_flush      (trap_flush),

        .IF_ID_Valid     (if_id_valid),
        .ID_EX_Valid     (id_ex_valid),
        .EX_MEM_Valid    (ex_mem_valid),
        .MEM_WB_Valid    (mem_wb_valid),

        .PC_hold         (pc_hold),
        .IF_ID_hold      (if_id_hold),
        .ID_EX_hold      (id_ex_hold),
        .EX1_EX2_hold    (ex1_ex2_hold),
        .EX_MEM_hold     (ex_mem_hold),
        .MEM_WB_hold     (mem_wb_hold),

        .IF_ID_flush     (if_id_flush),
        .ID_EX_flush     (id_ex_flush),
        .EX1_EX2_flush   (ex1_ex2_flush),
        .EX_MEM_flush    (ex_mem_flush),
        .MEM_WB_flush    (mem_wb_flush),

        .fwd_ctrl_o      (fwd_ctrl),

        .raw_stall_id_ex_o        (raw_stall_id_ex),
        .raw_stall_id_ex_load_o   (raw_stall_id_ex_load),
        .raw_stall_id_ex_mul_o    (raw_stall_id_ex_mul),
        .raw_stall_id_ex_div_o    (raw_stall_id_ex_div),
        .raw_stall_id_ex_csr_o    (raw_stall_id_ex_csr),
        .raw_stall_id_ex_other_o  (raw_stall_id_ex_other),
        .raw_stall_ex1_ex2_load_o (raw_stall_ex1_ex2_load)
    );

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
        input byte raw_ex1_ex2_load,
        input byte immediate_mem_base_dep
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
    wire stat_raw_stall        = !stat_trap_flush &&
                                 !lsu_stall_w &&
                                 !mul_stall &&
                                 !div_stall &&
                                 !mem_mispredict &&
                                 pc_hold &&
                                 if_id_hold &&
                                 id_ex_flush;

    logic        stat_prev_load_valid;
    logic [31:0] stat_prev_load_addr;
    logic        stat_prev_stride_valid;
    logic [31:0] stat_prev_stride;
    logic        stat_prev_mem_was_load;

    wire        stat_mem_event   = ex_mem_valid &&
                                   (ex_mem_ctrl.load || ex_mem_ctrl.store) &&
                                   !ex_mem_ctrl.exc_valid &&
                                   !commit_stall;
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
    wire        stat_immediate_mem_base_dep =
                                   stat_no_global_stall &&
                                   if_id_valid &&
                                   id_ex_valid &&
                                   (id_ctrl.load || id_ctrl.store) &&
                                   id_ctrl.rs1_used &&
                                   id_ex_ctrl.rd_valid &&
                                   !id_ex_ctrl.load &&
                                   !id_ex_ctrl.mul &&
                                   !id_ex_ctrl.div &&
                                   !id_ex_ctrl.csr &&
                                   (id_ex_data.rd != 5'd0) &&
                                   (id_ex_data.rd == id_data.rs1);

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
                {7'b0, wb_commit_fire},
                {7'b0, stat_raw_stall && raw_stall_id_ex},
                {7'b0, stat_raw_stall && raw_stall_id_ex_load},
                {7'b0, stat_raw_stall && raw_stall_id_ex_mul},
                {7'b0, stat_raw_stall && raw_stall_id_ex_div},
                {7'b0, stat_raw_stall && raw_stall_id_ex_csr},
                {7'b0, stat_no_global_stall && raw_stall_id_ex_other},
                {7'b0, stat_raw_stall && raw_stall_ex1_ex2_load},
                {7'b0, stat_immediate_mem_base_dep}
            );

            dcache_stat_step(
                {7'b0, dcache_load_hit && !mul_stall && !div_stall},
                {7'b0, dcache_load_miss},
                {7'b0, dcache_store_hit},
                {7'b0, dcache_store_miss},
                {7'b0, dcache_refill_wait},
                {7'b0, stat_mem_event && stat_load_mmio}
            );
        end
    end

    always_ff @(posedge cpu_clk) begin
        if (ex_mem_valid &&
            (ex_mem_ctrl.branch || ex_mem_ctrl.jump) &&
            !lsu_stall_w &&
            !mul_stall &&
            !div_stall &&
            !trap_flush) begin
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
        if (wb_commit_fire) begin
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
    if (wb_commit_fire && !$test$plusargs("quiet_commit")) begin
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
