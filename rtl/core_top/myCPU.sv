module myCPU(
    input  cpu_clk,
    input  cpu_rst, 
    output [31:0] pc,
    input [31:0]  inst,
    output [31:0] pc_next,
    input [31:0]  inst_next,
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

    function automatic logic [3:0] lsu_access_be(
        input logic [1:0] size,
        input logic [1:0] offset
    );
        begin
            unique case (size)
                2'b00: lsu_access_be = 4'b0001 << offset;
                2'b01: lsu_access_be = 4'b0011 << {offset[1], 1'b0};
                default: lsu_access_be = 4'b1111;
            endcase
        end
    endfunction

    assign pc      = pc_curr;
    assign pc_next = pc_curr + 32'd4;
    // ============================================================
    // 取指（IF）阶段
    // ============================================================
    if_id_data_t if_data;
    if_id_data_t if_data_lane1;
    if_id_data_t if_id_data;
    if_id_data_t if_id_lane1_data;
    logic [31:0] pc_curr;
    logic        if_id_valid;
    logic        if_id_lane1_valid;
    logic        if_id_lane1_pred_taken;
    logic  [1:0] if_local_pht_state;
    logic  [1:0] if_global_pht_state;
    logic  [1:0] if_chooser_state;
    logic  [7:0] if_local_pht_idx;
    logic  [7:0] if_global_pht_idx;
    logic  [7:0] if_chooser_idx;
    logic  [1:0] if_lane1_local_pht_state;
    logic  [1:0] if_lane1_global_pht_state;
    logic  [1:0] if_lane1_chooser_state;
    logic  [7:0] if_lane1_local_pht_idx;
    logic  [7:0] if_lane1_global_pht_idx;
    logic  [7:0] if_lane1_chooser_idx;
    

    // ============================================================
    // 译码（ID）阶段
    // ============================================================
    id_ex_data_t id_ex_data;
    id_ex_ctrl_t id_ex_ctrl;
    id_ex_data_t issue_data;
    id_ex_ctrl_t issue_ctrl;
    id_ex_data_t id_data;
    id_ex_ctrl_t id_ctrl;
    id_pair_meta_t id_lane1_meta;
    logic        id_ex_valid;
    logic        issue_valid;
    logic        id_backend_allowin;
    logic        iq_enqueue_ready;
    logic        iq_enqueue_fire;
    logic        iq_issue_fire;
    logic        iq_issue_from_enqueue;
    logic        iq_fast_wb_valid;
    phy_reg_t    iq_fast_wb_phy;
    logic [31:0] iq_fast_wb_value;
    logic        iq_mem_wb_valid;
    phy_reg_t    iq_mem_wb_phy;
    logic [31:0] iq_mem_wb_value;
    logic [2:0]  iq_count;
    logic [1:0]  iq_selected_index;
    logic        id_pair_valid;
    logic        id_pair_raw;
    logic        id_pair_waw;
    logic        id_pair_control;
    logic        id_pair_serialized;
    logic        id_pair_dual_candidate;
    logic        id_pair_observe;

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
    logic if_id_flush;
    logic mem_allowin;
    logic ex2_allowin;
    logic ex1_allowin;
    logic if_id_fetch_ready;
    logic ex2_result_valid;
    logic ex1_result_valid;
    logic mem_result_valid;
    logic mem_result_forward_valid;
    logic mem_current_result_fire;
    logic mem_current_token_fire;
    logic mem_result_fire;
    logic mem_wb_ready;
    logic id_allowin;
    logic id_issue_valid;

    // ============================================================
    // 分支预测
    // ============================================================
    logic        bp_pred_taken;
    logic [31:0] bp_pred_target;
    logic        bp_lane1_pred_taken;
    logic [31:0] bp_lane1_pred_target;
    logic        if_pred_taken;
    logic        if_lane0_pred_taken;
    logic        if_lane1_pred_taken;
    logic        if_lane1_valid;
    logic        if_id_pred_taken;
    logic        fetch_group_accept;
    logic        fetch_lane1_accept;
    logic        fetch_backpressure;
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
    logic        bp_l1_lane1_valid;
    logic [31:0] bp_l1_lane1_pc;
    logic        bp_l1_lane1_pred_taken;
    logic [31:0] bp_l1_lane1_pred_target;
    logic [1:0]  bp_l1_lane1_local_pht_state;
    logic [1:0]  bp_l1_lane1_global_pht_state;
    logic [1:0]  bp_l1_lane1_chooser_state;
    logic [7:0]  bp_l1_lane1_local_pht_idx;
    logic [7:0]  bp_l1_lane1_global_pht_idx;
    logic [7:0]  bp_l1_lane1_chooser_idx;
    logic        bp_l1_redirect_valid;
    logic [31:0] bp_l1_redirect_target;
    logic        pc_redirect_valid;
    logic [31:0] pc_redirect_target;

    // ============================================================
    // 访存（MEM）停顿
    // ============================================================
    logic mem_stall_w;
    logic lsu_stall_w;
    logic mem_perip_wen;
    logic store_commit_valid;
    logic store_commit_ready;
    rob_tag_t store_commit_tag;
    rob_tag_t store_commit_done_tag;
    logic [7:0] store_commit_epoch;
    logic [31:0] store_commit_addr;
    logic [31:0] store_commit_wdata;
    logic [3:0] store_commit_be;
    logic store_commit_is_mmio;
    logic load_blocked_by_older_store;
    logic load_forward_valid;
    logic [31:0] load_forward_data;
    logic pending_load_tag_query_valid;
    rob_tag_t pending_load_tag_query;
    logic pending_load_tag_live;
    logic ex2_load_blocked_by_older_store;
    logic lsq_alloc_ready;
    logic lsq_alloc_valid;
    logic lsq_dispatch_ready;
    logic lsq_memory_candidate;
    logic [ROB_INDEX_WIDTH-1:0] lsq_rob_head_index;
    logic lsq_retire0_valid;
    rob_tag_t lsq_retire0_tag;
    logic lsq_retire1_valid;
    rob_tag_t lsq_retire1_tag;
    logic lsq_load_blocked;
    logic lsq_load_forward_valid;
    logic [31:0] lsq_load_forward_data;
    logic lsq_early_load_blocked;
    logic lsq_store_query_ready;
    logic [31:0] lsq_store_query_addr;
    logic [31:0] lsq_store_query_wdata;
    logic [3:0] lsq_store_query_be;
    logic lsq_store_query_is_mmio;
    logic [4:0] lsq_count;
    logic [3:0] mem_load_query_be;
    logic [3:0] ex2_load_query_be;
    logic dcache_load_hit;
    logic dcache_load_miss;
    logic dcache_store_hit;
    logic dcache_store_miss;
    logic dcache_refill_wait;
    logic early_dcache_probe_hit;
    logic [31:0] early_dcache_probe_rdata;
    logic [31:0] early_dcache_probe_addr;
    logic [31:0] issue_early_load_addr;
    logic        issue_early_load_addr_valid;
    logic early_dcache_probe_valid;
    logic early_dcache_probe_safe;
    logic early_dcache_probe_candidate;
    logic early_dcache_probe_blocked_dependency;
    (* keep = "true" *) logic        early_store_valid_q;
    rob_tag_t                              early_store_tag_q;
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

    assign mem_load_query_be = lsu_access_be(
        ex_mem_ctrl.mem_size, ex_mem_data.lsu_addr[1:0]);
    assign ex2_load_query_be = lsu_access_be(
        ex1_ex2_ctrl.mem_size, ex_data.lsu_addr[1:0]);

    // ============================================================
    // 写回单元（WBU）输出
    // ============================================================
    logic [4:0]  wb_rd_addr;
    logic        wb_rd_wen;
    logic [31:0] wb_rd_wdata;
    logic [4:0]  mem_result_rd_addr;
    logic        mem_result_rd_wen;
    logic [31:0] mem_result_rd_wdata;

    // 阶段 C 提交迁移由 cpu_retire_ctrl 封装：顶层只保留 dispatch tag、
    // ROB 两槽架构写口和暂未删除的兼容第三写口（当前恒为无效）。
    logic              rob_dispatch_ready;
    rob_tag_t          rob_alloc_tag0;
    logic              rob_rs1_bypass_valid;
    logic [31:0]       rob_rs1_bypass_value;
    logic              rob_rs1_pending;
    logic              rob_rs1_producer_valid;
    rob_tag_t          rob_rs1_producer_tag;
    logic              rob_rs2_bypass_valid;
    logic [31:0]       rob_rs2_bypass_value;
    logic              rob_rs2_pending;
    logic              rob_rs2_producer_valid;
    rob_tag_t          rob_rs2_producer_tag;
    logic              rob_ex_rs1_ready;
    logic [31:0]       rob_ex_rs1_value;
    logic              rob_ex_rs2_ready;
    logic [31:0]       rob_ex_rs2_value;
    logic              ex2_fast_bypass_safe;
    logic              ex_mem_early_bypass_safe;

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
    logic        phy_wb_valid;
    phy_reg_t    phy_wb_rd;
    logic [31:0] phy_wb_value;
    logic        phy_wb_valid_q;
    phy_reg_t    phy_wb_rd_q;
    logic [31:0] phy_wb_value_q;
    logic        rename_commit0_valid;
    logic [4:0]  rename_commit0_arch;
    phy_reg_t    rename_commit0_new_phy;
    phy_reg_t    rename_commit0_old_phy;
    logic        rename_commit1_valid;
    logic [4:0]  rename_commit1_arch;
    phy_reg_t    rename_commit1_new_phy;
    phy_reg_t    rename_commit1_old_phy;
    logic        rename_recover_valid;
    logic [31:0] rename_recover_map_valid;
    logic [32*PHY_REG_WIDTH-1:0] rename_recover_map_phy;
    logic [PHY_REG_NUM-1:0] rename_recover_live_phy;
    phy_reg_t    rename_src1_phy;
    phy_reg_t    rename_src2_phy;
    phy_reg_t    rename_old_dst_phy;
    phy_reg_t    rename_new_dst_phy;
    logic        rename_ready;
    logic        rename_fire;
    logic        rename_alloc_valid;
    logic        rename_dispatch_fire;
    logic [PHY_REG_NUM-1:0] rename_free_bitmap;
    logic [$clog2(PHY_REG_NUM+1)-1:0] rename_free_count;
    phy_reg_t    rename_debug_rat_phy;
    phy_reg_t    rename_debug_rrat_phy;
    logic [31:0] prf_rs1_value;
    logic [31:0] prf_rs2_value;
    logic        prf_rs1_ready;
    logic        prf_rs2_ready;
    logic [PHY_REG_NUM-1:0] prf_ready_bitmap;

    retire_bundle_t retire_bundle;

    assign ex2_fast_bypass_safe = !ex1_ex2_ctrl.load ||
        (!lsq_early_load_blocked &&
         (ex1_ex2_data.load_store_epoch == store_commit_epoch));
    assign ex_mem_early_bypass_safe = !ex_mem_ctrl.load ||
        (!lsq_load_blocked &&
         (ex_mem_data.load_store_epoch == store_commit_epoch));
    // EX2 broadcasts every completed register result. The exact-tag, load-age,
    // and retirement paths feeding this value are now structurally isolated,
    // so full wakeup coverage does not close a scheduler loop.
    assign iq_fast_wb_valid = ex2_result_valid && ex_ctrl.rd_valid &&
                              !ex_ctrl.exc_valid && ex_data.bypass_valid &&
                              ex2_fast_bypass_safe &&
                              (ex_data.dst_phy != '0);
    assign iq_fast_wb_phy = ex_data.dst_phy;
    assign iq_fast_wb_value = ex_data.bypass_value;
    assign iq_mem_wb_valid = mem_result_rd_wen &&
                             (mem_data.dst_phy != '0);
    assign iq_mem_wb_phy = mem_data.dst_phy;
    assign iq_mem_wb_value = mem_result_rd_wdata;

    // Keep a registered accepted-writeback copy for the early D-cache probe.
    // The IQ and PRF consume the current accepted physical writeback directly;
    // their valid/data cones are isolated from ready after the 04B loop audit.
    always_ff @(posedge cpu_clk) begin
        if (cpu_rst) begin
            phy_wb_valid_q <= 1'b0;
            phy_wb_rd_q <= '0;
            phy_wb_value_q <= '0;
        end else begin
            phy_wb_valid_q <= phy_wb_valid;
            if (phy_wb_valid) begin
                phy_wb_rd_q <= phy_wb_rd;
                phy_wb_value_q <= phy_wb_value;
            end
        end
    end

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
    logic        mem_branch_result_fire;
    logic [31:0] mem_recovery_pc;

    assign mem_result_fire = mem_current_token_fire;
    // Branches/jumps never wait for the memory subsystem. MEM exports a
    // structurally separate fire event so an older trap can retain explicit
    // priority without returning through the memory-token kill cone.
    assign mem_mispredict  = mem_branch_result_fire &&
                             ex_mem_data.mispredict;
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
        .front_redirect_valid_i   (bp_l1_redirect_valid),
        .front_redirect_target_i  (bp_l1_redirect_target),
        .redirect_valid_o         (redirect_valid),
        .redirect_target_o        (redirect_target),
        .pc_redirect_valid_o      (pc_redirect_valid),
        .pc_redirect_target_o     (pc_redirect_target)
    );

    // ============================================================
    // 提交 / 退休
    // ============================================================
    logic commit_en;
    logic mem_wb_commit_pending;
    // WB has no execution-completion downstream stall.  It completes its
    // resident ROB entry every cycle and may accept a MEM result in parallel;
    // architectural retirement happens later at an accepted ROB head.
    assign commit_en    = mem_wb_commit_pending;
    assign mem_wb_ready = 1'b1;
    assign lsu_stall_w  = mem_stall_w;
    
    // ============================================================
    // 特权控制与退休子系统
    // ============================================================
    logic [31:0] csr_rdata_bypass;
    logic        rob_csr_bypass_valid;
    logic [31:0] rob_csr_bypass_value;
    logic        csr_illegal_raw;
    logic        trap_kill_younger;
    logic        trap_is_irq;
    logic        irq_pending_to_retire;
    logic [1:0] current_priv;
    logic        retire_boundary_valid;
    logic [31:0] retire_boundary_pc;
    logic [31:0] retire_boundary_next_pc;
    logic        retire_boundary_exc_valid;
    logic [31:0] retire_boundary_exc_cause;
    logic [31:0] retire_boundary_exc_tval;
    logic        retire_boundary_mret;
    logic        retire_csr_commit_valid;
    logic [11:0] retire_csr_commit_addr;
    logic [31:0] retire_csr_commit_wdata;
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
        .retire_boundary_valid_i(retire_boundary_valid),
        .retire_boundary_pc_i   (retire_boundary_pc),
        .retire_boundary_next_pc_i(retire_boundary_next_pc),
        .retire_boundary_exc_valid_i(retire_boundary_exc_valid),
        .retire_boundary_exc_cause_i(retire_boundary_exc_cause),
        .retire_boundary_exc_tval_i(retire_boundary_exc_tval),
        .retire_boundary_mret_i (retire_boundary_mret),
        .csr_commit_valid_i     (retire_csr_commit_valid),
        .csr_commit_addr_i      (retire_csr_commit_addr),
        .csr_commit_wdata_i     (retire_csr_commit_wdata),
        .rob_csr_bypass_valid_i (rob_csr_bypass_valid),
        .rob_csr_bypass_value_i (rob_csr_bypass_value),
        .irq_soft_i             (irq_soft_i),
        .irq_timer_i            (irq_timer_i),
        .irq_ext_i              (irq_ext_i),
        .csr_rdata_o            (csr_rdata_bypass),
        .csr_illegal_o          (csr_illegal_raw),
        .current_priv_o         (current_priv),
        .irq_pending_o          (irq_pending_to_retire),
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
        .ex1_allowin_i          (id_backend_allowin),
        .id_data_i              (id_data),
        .id_ctrl_i              (id_ctrl),
        .dispatch_new_phy_i     (rename_new_dst_phy),
        .dispatch_old_phy_i     (rename_old_dst_phy),
        .redirect_valid_i       (redirect_valid),
        .trap_flush_i           (trap_flush),
        .wb_complete_valid_i    (commit_en),
        .wb_data_i              (mem_wb_data),
        .wb_ctrl_i              (mem_wb_ctrl),
        .wb_rd_wen_i            (wb_rd_wen),
        .wb_rd_i                (wb_rd_addr),
        .wb_rd_wdata_i          (wb_rd_wdata),
        .store_meta_valid_i     (early_store_valid_q),
        .store_meta_tag_i       (early_store_tag_q),
        .store_meta_addr_i      (early_store_addr_q & 32'hffff_fffc),
        .store_meta_wdata_i     (early_store_wdata_q),
        .store_meta_be_i        (early_store_be_q),
        .store_meta_is_mmio_i   (early_store_addr_q[31:18] != 14'h2004),
        .recover_valid_i        (mem_mispredict),
        .recover_tag_i          (ex_mem_data.rob_tag),
        .irq_pending_i          (irq_pending_to_retire),
        .store_commit_ready_i   (store_commit_ready),
        .store_commit_done_tag_i(store_commit_done_tag),
        .mem_load_candidate_i   (ex_mem_valid && ex_mem_ctrl.load &&
                                 !ex_mem_ctrl.exc_valid),
        .mem_load_tag_i         (ex_mem_data.rob_tag),
        .mem_load_addr_i        (ex_mem_data.lsu_addr),
        .mem_load_be_i          (mem_load_query_be),
        .mem_load_is_dram_i     (ex_mem_data.is_dram),
        .early_load_candidate_i (ex1_ex2_valid && ex1_ex2_ctrl.load &&
                                 !ex1_ex2_ctrl.exc_valid),
        .early_load_tag_i       (ex1_ex2_data.rob_tag),
        .early_load_addr_i      (ex_data.lsu_addr),
        .early_load_be_i        (ex2_load_query_be),
        .early_load_is_dram_i   (ex_data.is_dram),
        .dispatch_ready_o       (rob_dispatch_ready),
        .dispatch_tag_o         (rob_alloc_tag0),
        .csr_query_valid_i      (ex1_ex2_valid && ex1_ex2_ctrl.csr),
        .csr_query_tag_i        (ex1_ex2_data.rob_tag),
        .csr_query_addr_i       (ex1_ex2_data.csr_addr),
        .csr_bypass_valid_o     (rob_csr_bypass_valid),
        .csr_bypass_value_o     (rob_csr_bypass_value),
        .tag_live_query_valid_i (pending_load_tag_query_valid),
        .tag_live_query_i       (pending_load_tag_query),
        .tag_live_query_o       (pending_load_tag_live),
        .phy_wb_valid_o          (phy_wb_valid),
        .phy_wb_rd_o             (phy_wb_rd),
        .phy_wb_value_o          (phy_wb_value),
        .rename_commit0_valid_o  (rename_commit0_valid),
        .rename_commit0_arch_o   (rename_commit0_arch),
        .rename_commit0_new_phy_o(rename_commit0_new_phy),
        .rename_commit0_old_phy_o(rename_commit0_old_phy),
        .rename_commit1_valid_o  (rename_commit1_valid),
        .rename_commit1_arch_o   (rename_commit1_arch),
        .rename_commit1_new_phy_o(rename_commit1_new_phy),
        .rename_commit1_old_phy_o(rename_commit1_old_phy),
        .rename_recover_valid_o  (rename_recover_valid),
        .rename_recover_map_valid_o(rename_recover_map_valid),
        .rename_recover_map_phy_o(rename_recover_map_phy),
        .rename_recover_live_phy_o(rename_recover_live_phy),
        .lsq_rob_head_index_o     (lsq_rob_head_index),
        .lsq_retire0_valid_o      (lsq_retire0_valid),
        .lsq_retire0_tag_o        (lsq_retire0_tag),
        .lsq_retire1_valid_o      (lsq_retire1_valid),
        .lsq_retire1_tag_o        (lsq_retire1_tag),
        .store_commit_valid_o   (store_commit_valid),
        .store_commit_tag_o     (store_commit_tag),
        .store_commit_addr_o    (store_commit_addr),
        .store_commit_wdata_o   (store_commit_wdata),
        .store_commit_be_o      (store_commit_be),
        .store_commit_is_mmio_o (store_commit_is_mmio),
        .load_blocked_by_store_o(load_blocked_by_older_store),
        .load_forward_valid_o   (load_forward_valid),
        .load_forward_data_o    (load_forward_data),
        .early_load_blocked_by_store_o(ex2_load_blocked_by_older_store),
        .id_rs1_bypass_valid_o (rob_rs1_bypass_valid),
        .id_rs1_bypass_value_o (rob_rs1_bypass_value),
        .id_rs1_pending_o      (rob_rs1_pending),
        .id_rs1_producer_valid_o(rob_rs1_producer_valid),
        .id_rs1_producer_tag_o (rob_rs1_producer_tag),
        .id_rs2_bypass_valid_o (rob_rs2_bypass_valid),
        .id_rs2_bypass_value_o (rob_rs2_bypass_value),
        .id_rs2_pending_o      (rob_rs2_pending),
        .id_rs2_producer_valid_o(rob_rs2_producer_valid),
        .id_rs2_producer_tag_o (rob_rs2_producer_tag),
        // IQ normally issues ready physical operands. The isolated exact-tag
        // ROB replay remains a last-cycle fallback for a completion coincident
        // with selection; it no longer shares the retirement control cone.
        .ex_rs1_tag_query_valid_i(id_ex_valid &&
                                  id_ex_data.rs1_producer_valid &&
                                  !id_ex_data.rs1_ready),
        .ex_rs1_tag_query_i    (id_ex_data.rs1_producer_tag),
        .ex_rs1_tag_ready_o    (rob_ex_rs1_ready),
        .ex_rs1_tag_value_o    (rob_ex_rs1_value),
        .ex_rs2_tag_query_valid_i(id_ex_valid &&
                                  id_ex_data.rs2_producer_valid &&
                                  !id_ex_data.rs2_ready),
        .ex_rs2_tag_query_i    (id_ex_data.rs2_producer_tag),
        .ex_rs2_tag_ready_o    (rob_ex_rs2_ready),
        .ex_rs2_tag_value_o    (rob_ex_rs2_value),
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
        .retire_boundary_valid_o(retire_boundary_valid),
        .retire_boundary_pc_o   (retire_boundary_pc),
        .retire_boundary_next_pc_o(retire_boundary_next_pc),
        .retire_boundary_exc_valid_o(retire_boundary_exc_valid),
        .retire_boundary_exc_cause_o(retire_boundary_exc_cause),
        .retire_boundary_exc_tval_o(retire_boundary_exc_tval),
        .retire_boundary_mret_o (retire_boundary_mret),
        .csr_commit_valid_o     (retire_csr_commit_valid),
        .csr_commit_addr_o      (retire_csr_commit_addr),
        .csr_commit_wdata_o     (retire_csr_commit_wdata),
        .external_retire_o      (retire_bundle)
    );

    // 05C authority switch: every memory token is maintained and queried by
    // the LSQ.  The ROB copy remains live only as a reverse shadow comparator
    // until the independent memory-order path completes its full gate.
    assign lsq_memory_candidate = id_ctrl.load || id_ctrl.store;
    assign lsq_dispatch_ready = !lsq_memory_candidate || lsq_alloc_ready;
    assign lsq_alloc_valid = rename_dispatch_fire && lsq_memory_candidate;

    cpu_lsq #(.DEPTH(ROB_ENTRY_NUM)) u_cpu_lsq (
        .clk_i                  (cpu_clk),
        .rst_i                  (cpu_rst),
        .flush_i                (trap_flush),
        .alloc_valid_i          (lsq_alloc_valid),
        .alloc_ready_o          (lsq_alloc_ready),
        .alloc_tag_i            (id_data.rob_tag),
        .alloc_is_load_i        (id_ctrl.load),
        .alloc_is_store_i       (id_ctrl.store),
        .update_valid_i         (early_store_valid_q),
        .update_tag_i           (early_store_tag_q),
        .update_addr_i          (early_store_addr_q & 32'hffff_fffc),
        .update_wdata_i         (early_store_wdata_q),
        .update_be_i            (early_store_be_q),
        .update_is_mmio_i       (early_store_addr_q[31:18] != 14'h2004),
        .update_exception_i     (1'b0),
        .retire0_valid_i        (lsq_retire0_valid),
        .retire0_tag_i          (lsq_retire0_tag),
        .retire1_valid_i        (lsq_retire1_valid),
        .retire1_tag_i          (lsq_retire1_tag),
        .recover_valid_i        (rename_recover_valid),
        .recover_head_index_i   (lsq_rob_head_index),
        .recover_index_i        (ex_mem_data.rob_tag[ROB_INDEX_WIDTH-1:0]),
        .load_query_valid_i     (ex_mem_valid && ex_mem_ctrl.load &&
                                 !ex_mem_ctrl.exc_valid),
        .load_query_tag_i       (ex_mem_data.rob_tag),
        .load_query_word_i      (ex_mem_data.lsu_addr[31:2]),
        .load_query_be_i        (mem_load_query_be),
        .load_query_is_dram_i   (ex_mem_data.is_dram),
        .load_blocked_o         (lsq_load_blocked),
        .load_forward_valid_o   (lsq_load_forward_valid),
        .load_forward_data_o    (lsq_load_forward_data),
        .early_load_query_valid_i(ex1_ex2_valid && ex1_ex2_ctrl.load &&
                                  !ex1_ex2_ctrl.exc_valid),
        .early_load_query_tag_i (ex1_ex2_data.rob_tag),
        .early_load_query_word_i(ex_data.lsu_addr[31:2]),
        .early_load_query_be_i  (ex2_load_query_be),
        .early_load_query_is_dram_i(ex_data.is_dram),
        .early_load_blocked_o   (lsq_early_load_blocked),
        .store_query_valid_i    (store_commit_valid),
        .store_query_tag_i      (store_commit_tag),
        .store_query_ready_o    (lsq_store_query_ready),
        .store_query_addr_o     (lsq_store_query_addr),
        .store_query_wdata_o    (lsq_store_query_wdata),
        .store_query_be_o       (lsq_store_query_be),
        .store_query_is_mmio_o  (lsq_store_query_is_mmio),
        .count_o                (lsq_count)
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
        .if_sequential_step_i(32'd8),

        .pc_curr_o         (pc_curr)
    );

    // ============================================================
    // 取指（IF）
    // ============================================================
    if_stage u_if_stage(
        .pc_from_reg_i     (pc_curr),
        .if_irom_data_i    (inst),
        .if_irom_data_lane1_i(inst_next),
        .bp_pred_taken_i   (bp_pred_taken),
        .bp_pred_target_i  (bp_pred_target),
        .bp_lane1_pred_taken_i (bp_lane1_pred_taken),
        .bp_lane1_pred_target_i(bp_lane1_pred_target),
        .if_local_pht_state_i (if_local_pht_state),
        .if_global_pht_state_i(if_global_pht_state),
        .if_chooser_state_i   (if_chooser_state),
        .if_local_pht_idx_i   (if_local_pht_idx),
        .if_global_pht_idx_i  (if_global_pht_idx),
        .if_chooser_idx_i     (if_chooser_idx),
        .if_lane1_local_pht_state_i (if_lane1_local_pht_state),
        .if_lane1_global_pht_state_i(if_lane1_global_pht_state),
        .if_lane1_chooser_state_i   (if_lane1_chooser_state),
        .if_lane1_local_pht_idx_i   (if_lane1_local_pht_idx),
        .if_lane1_global_pht_idx_i  (if_lane1_global_pht_idx),
        .if_lane1_chooser_idx_i     (if_lane1_chooser_idx),
        .if_group_pred_taken_o(if_pred_taken),
        .if_pred_target_o  (if_pred_target),
        .if_lane0_pred_taken_o(if_lane0_pred_taken),
        .if_lane1_pred_taken_o(if_lane1_pred_taken),
        .if_lane1_valid_o  (if_lane1_valid),
        .if_data_o         (if_data),
        .if_data_lane1_o   (if_data_lane1)
    );
    
    

    if_id_reg u_if_id_reg(
        .clk          (cpu_clk),
        .rst          (cpu_rst),
        .consume_i    (id_allowin),
        .flush_i      (if_id_flush),
        .if_data_i         (if_data),
        .if_pred_taken_i   (if_lane0_pred_taken),
        .if_lane1_valid_i  (if_lane1_valid),
        .if_data_lane1_i   (if_data_lane1),
        .if_lane1_pred_taken_i(if_lane1_pred_taken),
        .l1_lane0_valid_i  (bp_l1_valid),
        .l1_lane0_pc_i     (bp_l1_pc),
        .l1_lane0_pred_taken_i(bp_l1_pred_taken),
        .l1_lane0_pred_target_i(bp_l1_pred_target),
        .l1_lane0_local_state_i(bp_l1_local_pht_state),
        .l1_lane0_global_state_i(bp_l1_global_pht_state),
        .l1_lane0_chooser_state_i(bp_l1_chooser_state),
        .l1_lane0_local_idx_i(bp_l1_local_pht_idx),
        .l1_lane0_global_idx_i(bp_l1_global_pht_idx),
        .l1_lane0_chooser_idx_i(bp_l1_chooser_idx),
        .l1_lane1_valid_i  (bp_l1_lane1_valid),
        .l1_lane1_pc_i     (bp_l1_lane1_pc),
        .l1_lane1_pred_taken_i(bp_l1_lane1_pred_taken),
        .l1_lane1_pred_target_i(bp_l1_lane1_pred_target),
        .l1_lane1_local_state_i(bp_l1_lane1_local_pht_state),
        .l1_lane1_global_state_i(bp_l1_lane1_global_pht_state),
        .l1_lane1_chooser_state_i(bp_l1_lane1_chooser_state),
        .l1_lane1_local_idx_i(bp_l1_lane1_local_pht_idx),
        .l1_lane1_global_idx_i(bp_l1_lane1_global_pht_idx),
        .l1_lane1_chooser_idx_i(bp_l1_lane1_chooser_idx),
        .fetch_ready_o     (if_id_fetch_ready),
        .if_pred_taken_o   (if_id_pred_taken),
        .if_id_valid_o     (if_id_valid),
        .if_id_data_o      (if_id_data),
        .if_id_lane1_valid_o(if_id_lane1_valid),
        .if_id_lane1_data_o(if_id_lane1_data),
        .if_id_lane1_pred_taken_o(if_id_lane1_pred_taken),
        .front_redirect_valid_o(bp_l1_redirect_valid),
        .front_redirect_target_o(bp_l1_redirect_target),
        .fetch_group_accept_o(fetch_group_accept),
        .fetch_lane1_accept_o(fetch_lane1_accept),
        .fetch_backpressure_o(fetch_backpressure)
    );

    // ============================================================
    // 译码（ID）
    // ============================================================
    assign rename_dispatch_fire = id_issue_valid && id_backend_allowin &&
                                  !redirect_valid && !trap_flush;

    cpu_rename_state u_cpu_rename_state (
        .clk_i                  (cpu_clk),
        .rst_i                  (cpu_rst),
        .src1_arch_i            (if_id_data.instr[19:15]),
        .src2_arch_i            (if_id_data.instr[24:20]),
        .dst_arch_i             (if_id_data.instr[11:7]),
        .src1_phy_o             (rename_src1_phy),
        .src2_phy_o             (rename_src2_phy),
        .old_dst_phy_o          (rename_old_dst_phy),
        .rename_valid_i         (rename_dispatch_fire),
        .rename_rd_wen_i        (id_ctrl.rd_valid),
        .rename_ready_o         (rename_ready),
        .rename_fire_o          (rename_fire),
        .alloc_valid_o          (rename_alloc_valid),
        .new_dst_phy_o          (rename_new_dst_phy),
        .commit0_valid_i        (rename_commit0_valid),
        .commit0_rd_wen_i       (rename_commit0_valid),
        .commit0_arch_i         (rename_commit0_arch),
        .commit0_new_phy_i      (rename_commit0_new_phy),
        .commit0_old_phy_i      (rename_commit0_old_phy),
        .commit1_valid_i        (rename_commit1_valid),
        .commit1_rd_wen_i       (rename_commit1_valid),
        .commit1_arch_i         (rename_commit1_arch),
        .commit1_new_phy_i      (rename_commit1_new_phy),
        .commit1_old_phy_i      (rename_commit1_old_phy),
        .recover_valid_i        (rename_recover_valid),
        .recover_map_valid_i    (rename_recover_map_valid),
        .recover_map_phy_i      (rename_recover_map_phy),
        .recover_live_phy_i     (rename_recover_live_phy),
        .flush_to_commit_i      (trap_flush),
        .debug_arch_i           (5'd0),
        .debug_rat_phy_o        (rename_debug_rat_phy),
        .debug_rrat_phy_o       (rename_debug_rrat_phy),
        .free_bitmap_o          (rename_free_bitmap),
        .free_count_o           (rename_free_count)
    );

    cpu_physical_regfile u_cpu_physical_regfile (
        .clk_i              (cpu_clk),
        .rst_i              (cpu_rst),
        .flush_to_commit_i  (trap_flush),
        .read1_phy_i        (rename_src1_phy),
        .read2_phy_i        (rename_src2_phy),
        .read1_value_o      (prf_rs1_value),
        .read2_value_o      (prf_rs2_value),
        .read1_ready_o      (prf_rs1_ready),
        .read2_ready_o      (prf_rs2_ready),
        .alloc_valid_i      (rename_alloc_valid),
        .alloc_phy_i        (rename_new_dst_phy),
        .wb_valid_i         (phy_wb_valid),
        .wb_phy_i           (phy_wb_rd),
        .wb_value_i         (phy_wb_value),
        .ready_bitmap_o     (prf_ready_bitmap)
    );

    id_stage u_id(
        .data_i              (if_id_data),
        .reg_rdata1_i        (prf_rs1_value),
        .reg_rdata2_i        (prf_rs2_value),
        .rs1_phy_i           (rename_src1_phy),
        .rs2_phy_i           (rename_src2_phy),
        .dst_phy_i           (rename_new_dst_phy),
        .rs1_producer_valid_i(rob_rs1_producer_valid),
        .rs1_producer_tag_i  (rob_rs1_producer_tag),
        .rs1_value_ready_i   (prf_rs1_ready),
        .rs2_producer_valid_i(rob_rs2_producer_valid),
        .rs2_producer_tag_i  (rob_rs2_producer_tag),
        .rs2_value_ready_i   (prf_rs2_ready),
        .if_id_pred_taken_i  (if_id_pred_taken),
        .if_id_pred_target_i (if_id_data.pred_target),
        .rob_tag_i           (rob_alloc_tag0),
        .id_data_o           (id_data),
        .id_ctrl_o           (id_ctrl),
        .current_priv_i      (current_priv),

        .if_id_valid_i       (if_id_valid),
        .issue_queue_mode_i  (1'b1),
        .ex1_ready_i         (id_backend_allowin),
        .dispatch_ready_i    (rob_dispatch_ready && rename_ready &&
                              lsq_dispatch_ready),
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

    // Stage-B dual-decode observation path.  Lane0 remains the only lane that
    // allocates a ROB entry and enters ID/EX; lane1 is decoded in parallel so
    // pair ordering and dependency policy can be verified before widening the
    // architectural dispatch boundary.
    cpu_pair_decode u_cpu_pair_decode (
        .lane0_valid_i          (if_id_valid),
        .lane0_data_i           (id_data),
        .lane0_ctrl_i           (id_ctrl),
        .lane1_valid_i          (if_id_lane1_valid),
        .lane1_data_i           (if_id_lane1_data),
        .lane1_meta_o           (id_lane1_meta),
        .pair_valid_o           (id_pair_valid),
        .pair_raw_o             (id_pair_raw),
        .pair_waw_o             (id_pair_waw),
        .pair_control_o         (id_pair_control),
        .pair_serialized_o      (id_pair_serialized),
        .pair_dual_candidate_o  (id_pair_dual_candidate)
    );

    // Count each resident pair once, at the same dequeue boundary used by the
    // single-dispatch backend.  A stalled pair must not inflate statistics.
    assign id_pair_observe = id_allowin && if_id_valid && if_id_lane1_valid;

    // The active backend is now a compact four-entry issue queue.  Existing
    // ready traffic keeps a zero-extra-cycle direct path; queued operands use
    // exact physical EX2/MEM broadcasts plus ROB-accepted fallback. Until the LSQ phase, only a
    // side-effect-free younger integer token may bypass a blocked head.
    assign id_backend_allowin = iq_enqueue_ready;
    assign iq_enqueue_fire = id_issue_valid && iq_enqueue_ready &&
                             !redirect_valid && !trap_flush;
    assign iq_issue_fire = issue_valid && ex1_allowin;

    cpu_issue_queue #(.DEPTH(4)) u_cpu_issue_queue (
        .clk_i                  (cpu_clk),
        .rst_i                  (cpu_rst),
        .flush_i                (redirect_valid || trap_flush),
        .enqueue_valid_i        (id_issue_valid &&
                                 !redirect_valid && !trap_flush),
        .enqueue_ready_o        (iq_enqueue_ready),
        .enqueue_data_i         (id_data),
        .enqueue_ctrl_i         (id_ctrl),
        .fast_wb_valid_i        (iq_fast_wb_valid),
        .fast_wb_phy_i          (iq_fast_wb_phy),
        .fast_wb_value_i        (iq_fast_wb_value),
        .mem_wb_valid_i         (iq_mem_wb_valid),
        .mem_wb_phy_i           (iq_mem_wb_phy),
        .mem_wb_value_i         (iq_mem_wb_value),
        .wb_valid_i             (phy_wb_valid),
        .wb_phy_i               (phy_wb_rd),
        .wb_value_i             (phy_wb_value),
        .issue_valid_o          (issue_valid),
        .issue_ready_i          (ex1_allowin),
        .issue_data_o           (issue_data),
        .issue_ctrl_o           (issue_ctrl),
        .count_o                (iq_count),
        .selected_index_o       (iq_selected_index),
        .issue_from_enqueue_o   (iq_issue_from_enqueue)
    );

    // Keep the legacy observability/query names as aliases while the EX1
    // forwarding cone is migrated in a later cleanup step.
    assign id_ex_valid = issue_valid;
    assign id_ex_data = issue_data;
    assign id_ex_ctrl = issue_ctrl;
    assign issue_early_load_addr = issue_data.rs1_val + issue_data.imm;
    assign issue_early_load_addr_valid = issue_valid &&
        (!issue_ctrl.uses_rs1 || issue_data.rs1_ready);

    // ============================================================
    // 执行（EX）
    // ============================================================
    ex1_stage u_ex1_stage (
        .valid_i           (issue_valid),
        .data_i            (issue_data),
        .ctrl_i            (issue_ctrl),

        .fwd_ex2_data_i    (ex_data),
        .fwd_ex2_ctrl_i    (ex_ctrl),
        .fwd_ex2_valid_i   (ex1_ex2_valid),
        .fwd_ex2_bypass_valid_i(ex2_fast_bypass_valid &&
                                ex2_fast_bypass_safe),
        .fwd_ex2_bypass_value_i(ex2_fast_bypass_value),
        .fwd_ex_mem_data_i (ex_mem_data),
        .fwd_ex_mem_ctrl_i (ex_mem_ctrl),
        .fwd_ex_mem_valid_i(ex_mem_valid),
        .fwd_ex_mem_result_valid_i(mem_result_forward_valid),
        .fwd_ex_mem_early_bypass_safe_i(ex_mem_early_bypass_safe),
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
        .rob_src1_ready_i  (rob_ex_rs1_ready),
        .rob_src1_value_i  (rob_ex_rs1_value),
        .rob_src2_ready_i  (rob_ex_rs2_ready),
        .rob_src2_value_i  (rob_ex_rs2_value),
        .early_load_hit_i  (early_dcache_probe_hit),
        .early_load_rdata_i(early_dcache_probe_rdata),
        .store_epoch_i     (store_commit_epoch),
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
        .load_blocked_by_store_i(lsq_load_blocked),
        .load_forward_valid_i(lsq_load_forward_valid),
        .load_forward_data_i(lsq_load_forward_data),
        .downstream_ready_i(mem_wb_ready),
        // ex1_ex2_valid is registered and therefore does not extend the
        // DCache-ready/MEM-allowin combinational loop.  A younger Load cannot
        // usefully pass the one-entry pending slot, so only non-Loads qualify.
        .miss_detach_enable_i(ex1_ex2_valid && !ex1_ex2_ctrl.load),
        .commit_store_valid_i(store_commit_valid),
        .commit_store_tag_i(store_commit_tag),
        .commit_store_addr_i(lsq_store_query_addr),
        .commit_store_wdata_i(lsq_store_query_wdata),
        .commit_store_be_i(lsq_store_query_be),
        .commit_store_is_mmio_i(lsq_store_query_is_mmio),
        .commit_store_ready_o(store_commit_ready),
        .commit_store_done_tag_o(store_commit_done_tag),
        .commit_store_epoch_o(store_commit_epoch),
        .pending_load_tag_live_i(pending_load_tag_live),
        .pending_load_tag_query_valid_o(pending_load_tag_query_valid),
        .pending_load_tag_query_o(pending_load_tag_query),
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
        .current_result_fire_o(mem_current_result_fire),
        .branch_result_fire_o(mem_branch_result_fire),
        .current_token_fire_o(mem_current_token_fire),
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

    // Format the current MEM result for the scheduler in the same way as the
    // registered WB result.  This is a wakeup-only path: PRF state is still
    // written exclusively by the ROB-accepted completion below.
    wbu u_mem_result_wbu(
        .wb_rd_i          (mem_data.rd),
        .wb_rd_valid_i    (mem_ctrl.rd_valid),
        .wb_alu_result_i  (mem_data.alu_result),
        .wb_dram_rdata_i  (mem_data.dram_rdata),
        .wb_mmio_rdata_prev_i(mem_data.perip_rdata),
        .wb_mul_result_i  (mem_data.mul_result),
        .wb_div_result_i  (mem_data.div_result),
        .wb_pc_plus4_i    (mem_data.pc_plus4),
        .wb_csr_result_i  (mem_data.csr_rdata),
        .wb_sel_i         (mem_ctrl.wb_sel),
        .mem_unsigned_i   (mem_ctrl.mem_unsigned),
        .mem_size_i       (mem_ctrl.mem_size),
        .mem_wb_valid_i   (mem_result_valid && !mem_ctrl.exc_valid),
        .reg_rd_addr_o    (mem_result_rd_addr),
        .reg_rd_wen_o     (mem_result_rd_wen),
        .reg_rd_wdata_o   (mem_result_rd_wdata)
    );

    cpu_early_dcache_ctrl u_cpu_early_dcache_ctrl (
        .clk_i                         (cpu_clk),
        .rst_i                         (cpu_rst),
        .redirect_valid_i              (redirect_valid),
        .trap_flush_i                  (trap_flush),
        .mem_allowin_i                 (mem_allowin),
        .ex2_result_valid_i            (ex2_result_valid),
        .ex_data_i                     (ex_data),
        .ex_ctrl_i                     (ex_ctrl),
        .id_ex_valid_i                 (issue_valid),
        .id_ex_data_i                  (issue_data),
        .id_ex_ctrl_i                  (issue_ctrl),
        .id_ex_early_load_addr_i       (issue_early_load_addr),
        .id_ex_early_load_addr_valid_i (issue_early_load_addr_valid),
        .ex1_ex2_valid_i               (ex1_ex2_valid),
        .ex1_ex2_data_i                (ex1_ex2_data),
        .ex1_ex2_ctrl_i                (ex1_ex2_ctrl),
        .ex2_bypass_valid_i            (ex2_fast_bypass_valid),
        .ex2_bypass_safe_i             (ex2_fast_bypass_safe),
        .ex2_bypass_value_i            (ex2_fast_bypass_value),
        .ex_mem_valid_i                (ex_mem_valid),
        .ex_mem_data_i                 (ex_mem_data),
        .ex_mem_ctrl_i                 (ex_mem_ctrl),
        .ex_mem_bypass_safe_i          (ex_mem_early_bypass_safe),
        .wb_phy_valid_i                (phy_wb_valid_q),
        .wb_phy_i                      (phy_wb_rd_q),
        .wb_value_i                    (phy_wb_value_q),
        .early_probe_safe_o            (early_dcache_probe_safe),
        .early_probe_candidate_o       (early_dcache_probe_candidate),
        .early_probe_blocked_dependency_o(early_dcache_probe_blocked_dependency),
        .early_probe_valid_o           (early_dcache_probe_valid),
        .early_probe_addr_o            (early_dcache_probe_addr),
        .early_store_valid_o           (early_store_valid_q),
        .early_store_tag_o             (early_store_tag_q),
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
        .if_lane1_pc_i      (pc_curr + 32'd4),
        .lane1_pred_taken_o (bp_lane1_pred_taken),
        .lane1_pred_target_o(bp_lane1_pred_target),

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
        .l1_lane1_valid_o     (bp_l1_lane1_valid),
        .l1_lane1_pc_o        (bp_l1_lane1_pc),
        .l1_lane1_pred_taken_o(bp_l1_lane1_pred_taken),
        .l1_lane1_pred_target_o(bp_l1_lane1_pred_target),
        .l1_lane1_local_pht_state_o(bp_l1_lane1_local_pht_state),
        .l1_lane1_global_pht_state_o(bp_l1_lane1_global_pht_state),
        .l1_lane1_chooser_state_o(bp_l1_lane1_chooser_state),
        .l1_lane1_local_pht_idx_o(bp_l1_lane1_local_pht_idx),
        .l1_lane1_global_pht_idx_o(bp_l1_lane1_global_pht_idx),
        .l1_lane1_chooser_idx_o(bp_l1_lane1_chooser_idx),

        .mem_pc_i           (ex_mem_data.pc),
        .mem_is_branch_i    (mem_current_result_fire &&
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
        .if_lane1_local_pht_state_o(if_lane1_local_pht_state),
        .if_lane1_global_pht_state_o(if_lane1_global_pht_state),
        .if_lane1_chooser_state_o(if_lane1_chooser_state),
        .if_lane1_local_pht_idx_o(if_lane1_local_pht_idx),
        .if_lane1_global_pht_idx_o(if_lane1_global_pht_idx),
        .if_lane1_chooser_idx_o(if_lane1_chooser_idx),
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
        .fetch_group_accept_i        (fetch_group_accept),
        .fetch_lane1_accept_i        (fetch_lane1_accept),
        .fetch_backpressure_i        (fetch_backpressure),
        .fetch_correction_i          (bp_l1_redirect_valid),
        .pair_observe_i              (id_pair_observe),
        .pair_raw_i                  (id_pair_raw),
        .pair_waw_i                  (id_pair_waw),
        .pair_control_i              (id_pair_control),
        .pair_serialized_i           (id_pair_serialized),
        .pair_dual_candidate_i       (id_pair_dual_candidate),
        .issue_window_spill_i        (iq_enqueue_fire &&
                                      !(iq_issue_from_enqueue && iq_issue_fire)),
        .issue_window_bypass_i       (iq_issue_fire &&
                                      ((iq_issue_from_enqueue && iq_count != 0) ||
                                       (!iq_issue_from_enqueue &&
                                        iq_selected_index != 0))),
        .issue_window_blocked_issue_i(iq_issue_fire &&
                                      !iq_issue_from_enqueue &&
                                      iq_selected_index == 0 && iq_count != 0),
        .issue_window_wait_i         (iq_count != 0 && !issue_valid),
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
        .perip_wen_i                 (perip_wen),
        .store_commit_valid_i        (store_commit_valid)
    );

`ifdef VERILATOR
    logic rename_check_armed_q = 1'b0;

    // Active-rename boundary invariants.  These assertions deliberately sit
    // at the integration boundary: a rename token, its ROB allocation, and
    // its PRF allocation must describe the same issued instruction.
    always_ff @(posedge cpu_clk) begin
        if (cpu_rst) begin
            rename_check_armed_q <= 1'b1;
        end else if (rename_check_armed_q) begin
            assert (rename_fire == rename_dispatch_fire)
                else $fatal(1, "rename and ROB dispatch fires diverged");
            assert (iq_enqueue_fire == rename_dispatch_fire)
                else $fatal(1, "rename and IQ enqueue fires diverged");
            assert (lsq_count <= 5'(ROB_ENTRY_NUM))
                else $fatal(1, "integrated LSQ occupancy exceeded ROB capacity");
            if (lsq_memory_candidate && rename_dispatch_fire)
                assert (lsq_alloc_ready && lsq_alloc_valid)
                    else $fatal(1, "memory dispatch missed LSQ allocation");

            if (ex_mem_valid && ex_mem_ctrl.load &&
                !ex_mem_ctrl.exc_valid) begin
                assert (load_blocked_by_older_store == lsq_load_blocked)
                    else $fatal(1, "ROB/LSQ load blocking shadow mismatch");
                assert (load_forward_valid == lsq_load_forward_valid)
                    else $fatal(1, "ROB/LSQ load forwarding-valid mismatch");
                if (lsq_load_forward_valid)
                    assert (lsq_load_forward_data == load_forward_data)
                        else $fatal(1, "ROB/LSQ load forwarding-data mismatch");
            end

            if (ex1_ex2_valid && ex1_ex2_ctrl.load &&
                !ex1_ex2_ctrl.exc_valid) begin
                assert (ex2_load_blocked_by_older_store ==
                        lsq_early_load_blocked)
                    else $fatal(1, "ROB/LSQ early-load blocking shadow mismatch");
            end

            if (store_commit_valid) begin
                assert (lsq_store_query_ready)
                    else $fatal(1, "ROB head store missing ready LSQ metadata");
                assert ((store_commit_addr == lsq_store_query_addr) &&
                        (store_commit_wdata == lsq_store_query_wdata) &&
                        (store_commit_be == lsq_store_query_be) &&
                        (store_commit_is_mmio == lsq_store_query_is_mmio))
                    else $fatal(1, "ROB/LSQ store metadata shadow mismatch");
            end

            if (rename_dispatch_fire && id_ctrl.rd_valid &&
                (id_data.rd != 5'd0)) begin
                assert (rename_alloc_valid)
                    else $fatal(1, "destination dispatch missed PRF allocation");
                assert (rename_new_dst_phy != '0)
                    else $fatal(1, "destination dispatch allocated physical zero");
                assert (rename_new_dst_phy != rename_old_dst_phy)
                    else $fatal(1, "destination dispatch reused its live mapping");
            end else begin
                assert (!rename_alloc_valid)
                    else $fatal(1, "non-destination dispatch allocated a PRF entry");
            end

            if (phy_wb_valid)
                assert (phy_wb_rd != '0)
                    else $fatal(1, "accepted completion wrote physical zero");
        end
    end

    // Optional front/back-end dispatch classifier paired with retire_debug.
    // It is deliberately event-only so ordinary test runs remain quiet.
    always_ff @(posedge cpu_clk) begin
        if (!cpu_rst && $test$plusargs("retire_debug") &&
            !(id_issue_valid && ex1_allowin &&
              !redirect_valid && !trap_flush)) begin
            if (redirect_valid || trap_flush)
                $display("[DISPATCH-IDLE-REDIRECT]");
            else if (!if_id_valid)
                $display("[DISPATCH-IDLE-FRONT-EMPTY]");
            else if (!rob_dispatch_ready)
                $display("[DISPATCH-IDLE-ROB-FULL]");
            else if (raw_stall_id_ex)
                $display("[DISPATCH-IDLE-RAW]");
            else if (!ex1_allowin)
                $display("[DISPATCH-IDLE-BACKEND]");
            else
                $display("[DISPATCH-IDLE-OTHER]");
        end
    end
`endif

endmodule
