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

    // 阶段 C 提交迁移：ROB 已进入所有构建，当前顺序 token 在 ID 分配、
    // WB 完成，普通 GPR 只在 ROB 年龄退休时更新。CSR/trap 的控制边界仍在
    // 旧 WB；异步中断当前指令使用一个明确的临时写回桥接。
    logic              rob_dispatch_ready;
    rob_tag_t          rob_alloc_tag0;
    rob_alloc_bundle_t    rob_alloc;
    logic [1:0]           rob_alloc_ready;
    rob_tag_t             rob_alloc_tag1;
    rob_complete_bundle_t rob_complete;
    logic [1:0]           rob_complete_accept;
    logic                 rob_recover_accept;
    rob_retire_bundle_t   rob_retire;
    logic [1:0]           rob_retire_accept;
    retire_bundle_t       rob_retire_arch;
    logic                 rob_empty;
    logic                 rob_full;
    logic [ROB_COUNT_WIDTH-1:0] rob_count;
    rob_tag_t             rob_head_tag;

    logic        gpr_commit0_wen;
    logic [4:0]  gpr_commit0_rd;
    logic [31:0] gpr_commit0_wdata;
    logic        gpr_commit1_wen;
    logic [4:0]  gpr_commit1_rd;
    logic [31:0] gpr_commit1_wdata;
    logic        gpr_irq_bridge_wen;
    logic [4:0]  gpr_irq_bridge_rd;
    logic [31:0] gpr_irq_bridge_wdata;

`ifdef VERILATOR
    logic [ROB_ENTRY_NUM-1:0] rob_expect_valid_q;
    rob_tag_t                  rob_expect_tag_q [0:ROB_ENTRY_NUM-1];
    logic [31:0]               rob_expect_pc_q [0:ROB_ENTRY_NUM-1];
    logic [31:0]               rob_expect_instr_q [0:ROB_ENTRY_NUM-1];
    logic                      rob_expect_rd_wen_q [0:ROB_ENTRY_NUM-1];
    logic [4:0]                rob_expect_rd_q [0:ROB_ENTRY_NUM-1];
    logic [31:0]               rob_expect_rd_wdata_q [0:ROB_ENTRY_NUM-1];

    task automatic check_rob_retire_lane(
        input rob_retire_lane_t lane,
        input logic             lane_number
    );
        logic [ROB_INDEX_WIDTH-1:0] lane_index;
        begin
            lane_index = lane.tag[ROB_INDEX_WIDTH-1:0];
            assert (rob_expect_valid_q[lane_index])
                else $fatal(
                    1,
                    "ROB lane%0d retired without matching WB completion tag=0x%0h",
                    lane_number, lane.tag
                );
            assert (
                rob_expect_tag_q[lane_index] == lane.tag &&
                rob_expect_pc_q[lane_index] == lane.pc &&
                rob_expect_instr_q[lane_index] == lane.instr &&
                rob_expect_rd_wen_q[lane_index] == lane.rd_wen &&
                rob_expect_rd_q[lane_index] == lane.rd &&
                rob_expect_rd_wdata_q[lane_index] == lane.rd_wdata
            ) else $fatal(
                1,
                "ROB lane%0d differs from WB tag=%0h/%0h pc=%08h/%08h instr=%08h/%08h wen=%0b/%0b rd=%0d/%0d data=%08h/%08h",
                lane_number,
                rob_expect_tag_q[lane_index], lane.tag,
                rob_expect_pc_q[lane_index], lane.pc,
                rob_expect_instr_q[lane_index], lane.instr,
                rob_expect_rd_wen_q[lane_index], lane.rd_wen,
                rob_expect_rd_q[lane_index], lane.rd,
                rob_expect_rd_wdata_q[lane_index], lane.rd_wdata
            );
        end
    endtask
`endif

    // 对外 Spike/CSR/trap 退休事件仍由旧 WB 单槽产生；本轮只迁移了实际
    // GPR 写口。等 terminal retirement 一并迁移后，这里才切换到 ROB bundle。
    retire_bundle_t retire_bundle;
    always_comb begin
        retire_bundle = '0;
        retire_bundle.lane0.valid    = commit_en;
        retire_bundle.lane0.pc       = mem_wb_data.pc;
        retire_bundle.lane0.instr    = mem_wb_data.instr;
        retire_bundle.lane0.rd_wen   = wb_rd_wen;
        retire_bundle.lane0.rd       = wb_rd_addr;
        retire_bundle.lane0.rd_wdata = wb_rd_wdata;
        retire_bundle.lane0.trap     =
            commit_en && (mem_wb_ctrl.exc_valid || mem_wb_ctrl.sys_mret);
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
    logic [31:0] irq_cause;
    logic        trap_kill_younger;

    // Independent of commit_en/commit_stall/trap_flush: an older WB trap
    // candidate must suppress a younger MEM request without feeding the LSU
    // stall back into its own commit decision.
    assign trap_kill_younger = commit_en &&
                               (mem_wb_ctrl.exc_valid ||
                                mem_wb_ctrl.sys_mret ||
                                irq_pending);

    always_comb begin
        rob_alloc = '0;
        rob_alloc.lane0.valid =
            id_issue_valid && ex1_allowin &&
            !redirect_valid && !trap_flush;
        rob_alloc.lane0.pc        = id_data.pc;
        rob_alloc.lane0.instr     = id_data.instr;
        rob_alloc.lane0.rd_wen    =
            id_ctrl.rd_valid && (id_data.rd != 5'd0);
        rob_alloc.lane0.rd        = id_data.rd;
        rob_alloc.lane0.is_branch = id_ctrl.branch || id_ctrl.jump;
        rob_alloc.lane0.is_store  = id_ctrl.store;
        rob_alloc.lane0.is_csr    = id_ctrl.csr;
        rob_alloc.lane0.is_mret   = id_ctrl.sys_mret;

        rob_complete = '0;
        // trap/interrupt/mret currently end the ROB window because the
        // architectural trap controller still lives on the old WB boundary.
        rob_complete.lane0.valid =
            commit_en && !trap_flush;
        rob_complete.lane0.tag = mem_wb_data.rob_tag;
        rob_complete.lane0.rd_wdata = wb_rd_wdata;
        rob_complete.lane0.branch_mispredict = 1'b0;
        rob_complete.lane0.recovery_pc = mem_wb_data.next_pc;
        rob_complete.lane0.store_addr = mem_wb_data.alu_result;
        rob_complete.lane0.csr_write =
            mem_wb_ctrl.csr && mem_wb_ctrl.csr_write;
        rob_complete.lane0.csr_addr = mem_wb_data.csr_addr;
        rob_complete.lane0.csr_wdata = mem_wb_data.csr_wdata;
    end

    assign rob_dispatch_ready = rob_alloc_ready[0];
    rob u_rob (
        .clk                    (cpu_clk),
        .rst                    (cpu_rst),
        .flush_i                (trap_flush),
        .alloc_i                (rob_alloc),
        .alloc_ready_o          (rob_alloc_ready),
        .alloc_tag0_o           (rob_alloc_tag0),
        .alloc_tag1_o           (rob_alloc_tag1),
        .complete_i             (rob_complete),
        .complete_accept_o      (rob_complete_accept),
        .recover_valid_i        (mem_mispredict),
        .recover_tag_i          (ex_mem_data.rob_tag),
        .recover_accept_o       (rob_recover_accept),
        .retire_capacity_i      (2'd2),
        .retire_accept_o        (rob_retire_accept),
        .retire_o               (rob_retire),
        .retire_bundle_o        (rob_retire_arch),
        .empty_o                (rob_empty),
        .full_o                 (rob_full),
        .entry_count_o          (rob_count),
        .head_tag_o             (rob_head_tag)
    );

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

    // 普通 GPR 的架构写入只来自 ROB retirement fire。lane1 比 lane0 年轻，
    // regfile 在同址时让 lane1 覆盖 lane0。旧 trap_ctrl 尚在 WB 取中断，
    // 因而被中断的当前普通指令还没有进入 ROB ready 状态；port2 临时补上
    // 这一次写回，并以“当前指令最年轻”的优先级覆盖两个 older lane。
    assign gpr_commit0_wen   = rob_retire_accept[0] &&
                               rob_retire.lane0.rd_wen;
    assign gpr_commit0_rd    = rob_retire.lane0.rd;
    assign gpr_commit0_wdata = rob_retire.lane0.rd_wdata;
    assign gpr_commit1_wen   = rob_retire_accept[1] &&
                               rob_retire.lane1.rd_wen;
    assign gpr_commit1_rd    = rob_retire.lane1.rd;
    assign gpr_commit1_wdata = rob_retire.lane1.rd_wdata;
    assign gpr_irq_bridge_wen = trap_flush && trap_is_irq &&
                                wb_rd_wen && (wb_rd_addr != 5'd0);
    assign gpr_irq_bridge_rd = wb_rd_addr;
    assign gpr_irq_bridge_wdata = wb_rd_wdata;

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

`ifdef VERILATOR
    // 旧 WB 仍是本阶段的完成 oracle。用 tag 保存它产生的结果，并在
    // retire fire 时逐字段检查；trap flush 当拍暴露的 older lanes 也必须
    // 先通过检查，随后才清除被取消窗口。
    always_ff @(posedge cpu_clk) begin
        if (cpu_rst) begin
            rob_expect_valid_q <= '0;
        end else begin
            if (rob_alloc.lane0.valid) begin
                assert (rob_alloc_ready[0])
                    else $fatal(1, "ROB rejected an issued ID token");
            end

            if (mem_mispredict) begin
                assert (rob_recover_accept)
                    else $fatal(1, "ROB lost resolving branch tag");
            end

            if (rob_complete.lane0.valid) begin
                assert (rob_complete_accept[0])
                    else $fatal(1, "ROB rejected live WB completion tag");

                assert (
                    !rob_expect_valid_q[
                        mem_wb_data.rob_tag[ROB_INDEX_WIDTH-1:0]
                    ] ||
                    (rob_retire_accept[0] &&
                     rob_retire.lane0.tag == mem_wb_data.rob_tag) ||
                    (rob_retire_accept[1] &&
                     rob_retire.lane1.tag == mem_wb_data.rob_tag)
                ) else $fatal(1, "ROB expected slot reused before retirement");

                rob_expect_valid_q[
                    mem_wb_data.rob_tag[ROB_INDEX_WIDTH-1:0]
                ] <= 1'b1;
                rob_expect_tag_q[
                    mem_wb_data.rob_tag[ROB_INDEX_WIDTH-1:0]
                ] <= mem_wb_data.rob_tag;
                rob_expect_pc_q[
                    mem_wb_data.rob_tag[ROB_INDEX_WIDTH-1:0]
                ] <= mem_wb_data.pc;
                rob_expect_instr_q[
                    mem_wb_data.rob_tag[ROB_INDEX_WIDTH-1:0]
                ] <= mem_wb_data.instr;
                rob_expect_rd_wen_q[
                    mem_wb_data.rob_tag[ROB_INDEX_WIDTH-1:0]
                ] <= wb_rd_wen && (wb_rd_addr != 5'd0);
                rob_expect_rd_q[
                    mem_wb_data.rob_tag[ROB_INDEX_WIDTH-1:0]
                ] <= wb_rd_addr;
                rob_expect_rd_wdata_q[
                    mem_wb_data.rob_tag[ROB_INDEX_WIDTH-1:0]
                ] <= wb_rd_wdata;
            end

            if (rob_retire_accept[0]) begin
                check_rob_retire_lane(rob_retire.lane0, 1'b0);
                rob_expect_valid_q[
                    rob_retire.lane0.tag[ROB_INDEX_WIDTH-1:0]
                ] <= 1'b0;
            end

            if (rob_retire_accept[1]) begin
                check_rob_retire_lane(rob_retire.lane1, 1'b1);
                rob_expect_valid_q[
                    rob_retire.lane1.tag[ROB_INDEX_WIDTH-1:0]
                ] <= 1'b0;
            end

            if (gpr_irq_bridge_wen) begin
                assert (commit_en && trap_flush && trap_is_irq &&
                        !mem_wb_ctrl.exc_valid && !mem_wb_ctrl.sys_mret)
                    else $fatal(1, "GPR interrupt bridge escaped IRQ commit boundary");
            end

            if (trap_flush)
                rob_expect_valid_q <= '0;
        end
    end
`endif

    `ifdef ENABLE_DIFFTEST
    import "DPI-C" function void difftest_commit_cycle(
        input byte lane0_valid,
        input int  lane0_pc,
        input int  lane0_inst,
        input byte lane0_wen,
        input byte lane0_waddr,
        input int  lane0_wdata,
        input byte lane0_trap,
        input byte lane1_valid,
        input int  lane1_pc,
        input int  lane1_inst,
        input byte lane1_wen,
        input byte lane1_waddr,
        input int  lane1_wdata,
        input byte lane1_trap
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
        if (mem_result_fire &&
            (ex_mem_ctrl.branch || ex_mem_ctrl.jump) &&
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
        if (!cpu_rst) begin
            // 双发射验证协议：退休槽必须按架构年龄排序。当前顺序核只驱动
            // lane 0；未来 ROB 可直接把第二个退休项接到 lane 1。
            difftest_commit_cycle(
                {7'b0, retire_bundle.lane0.valid},
                retire_bundle.lane0.pc,
                retire_bundle.lane0.instr,
                {7'b0, retire_bundle.lane0.rd_wen},
                {3'b0, retire_bundle.lane0.rd},
                retire_bundle.lane0.rd_wdata,
                {7'b0, retire_bundle.lane0.trap},
                {7'b0, retire_bundle.lane1.valid},
                retire_bundle.lane1.pc,
                retire_bundle.lane1.instr,
                {7'b0, retire_bundle.lane1.rd_wen},
                {3'b0, retire_bundle.lane1.rd},
                retire_bundle.lane1.rd_wdata,
                {7'b0, retire_bundle.lane1.trap}
            );
        end
    end

`endif

endmodule
