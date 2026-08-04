module cpu_retire_ctrl (
    input  logic                            clk_i,
    input  logic                            rst_i,

    input  logic                            id_issue_valid_i,
    input  logic                            ex1_allowin_i,
    input  cpu_id_pkg::id_ex_data_t         id_data_i,
    input  cpu_id_pkg::id_ex_ctrl_t         id_ctrl_i,
    input  cpu_rob_pkg::phy_reg_t            dispatch_new_phy_i,
    input  cpu_rob_pkg::phy_reg_t            dispatch_old_phy_i,
    input  logic                            redirect_valid_i,
    input  logic                            trap_flush_i,

    input  logic                            wb_complete_valid_i,
    input  cpu_mem_pkg::mem_wb_data_t       wb_data_i,
    input  cpu_mem_pkg::mem_wb_ctrl_t       wb_ctrl_i,
    input  logic                            wb_rd_wen_i,
    input  logic [4:0]                      wb_rd_i,
    input  logic [31:0]                     wb_rd_wdata_i,

    input  logic                            store_meta_valid_i,
    input  cpu_rob_pkg::rob_tag_t           store_meta_tag_i,
    input  logic [31:0]                     store_meta_addr_i,
    input  logic [31:0]                     store_meta_wdata_i,
    input  logic [3:0]                      store_meta_be_i,
    input  logic                            store_meta_is_mmio_i,

    input  logic                            recover_valid_i,
    input  cpu_rob_pkg::rob_tag_t           recover_tag_i,
    input  logic                            irq_pending_i,
    input  logic                            store_commit_ready_i,
    input  cpu_rob_pkg::rob_tag_t           store_commit_done_tag_i,
    input  logic                            mem_load_candidate_i,
    input  cpu_rob_pkg::rob_tag_t           mem_load_tag_i,
    input  logic [31:0]                     mem_load_addr_i,
    input  logic [3:0]                      mem_load_be_i,
    input  logic                            mem_load_is_dram_i,
    input  logic                            early_load_candidate_i,
    input  cpu_rob_pkg::rob_tag_t           early_load_tag_i,
    input  logic [31:0]                     early_load_addr_i,
    input  logic [3:0]                      early_load_be_i,
    input  logic                            early_load_is_dram_i,

    output logic                            dispatch_ready_o,
    output cpu_rob_pkg::rob_tag_t           dispatch_tag_o,
    // Store metadata leaves the ROB only from ready lane0.  The ROB accepts
    // that head on the same edge only when store_commit_ready_i is asserted.
    output logic                            store_commit_valid_o,
    output cpu_rob_pkg::rob_tag_t           store_commit_tag_o,
    output logic [31:0]                     store_commit_addr_o,
    output logic [31:0]                     store_commit_wdata_o,
    output logic [3:0]                      store_commit_be_o,
    output logic                            store_commit_is_mmio_o,
    output logic                            load_blocked_by_store_o,
    output logic                            load_forward_valid_o,
    output logic [31:0]                     load_forward_data_o,
    output logic                            early_load_blocked_by_store_o,
    output logic                            id_rs1_bypass_valid_o,
    output logic [31:0]                     id_rs1_bypass_value_o,
    output logic                            id_rs1_pending_o,
    output logic                            id_rs1_producer_valid_o,
    output cpu_rob_pkg::rob_tag_t           id_rs1_producer_tag_o,
    output logic                            id_rs2_bypass_valid_o,
    output logic [31:0]                     id_rs2_bypass_value_o,
    output logic                            id_rs2_pending_o,
    output logic                            id_rs2_producer_valid_o,
    output cpu_rob_pkg::rob_tag_t           id_rs2_producer_tag_o,

    input  logic                            ex_rs1_tag_query_valid_i,
    input  cpu_rob_pkg::rob_tag_t           ex_rs1_tag_query_i,
    output logic                            ex_rs1_tag_ready_o,
    output logic [31:0]                     ex_rs1_tag_value_o,
    input  logic                            ex_rs2_tag_query_valid_i,
    input  cpu_rob_pkg::rob_tag_t           ex_rs2_tag_query_i,
    output logic                            ex_rs2_tag_ready_o,
    output logic [31:0]                     ex_rs2_tag_value_o,
    input  logic                            csr_query_valid_i,
    input  cpu_rob_pkg::rob_tag_t           csr_query_tag_i,
    input  logic [11:0]                     csr_query_addr_i,
    output logic                            csr_bypass_valid_o,
    output logic [31:0]                     csr_bypass_value_o,
    input  logic                            tag_live_query_valid_i,
    input  cpu_rob_pkg::rob_tag_t           tag_live_query_i,
    output logic                            tag_live_query_o,

    // Physical-register handoff.  These signals are exported before the
    // architectural read path is switched so the ROB/rename boundary can be
    // verified independently from the active datapath change.
    output logic                            phy_wb_valid_o,
    output cpu_rob_pkg::phy_reg_t           phy_wb_rd_o,
    output logic [31:0]                     phy_wb_value_o,
    output logic                            rename_commit0_valid_o,
    output logic [4:0]                      rename_commit0_arch_o,
    output cpu_rob_pkg::phy_reg_t           rename_commit0_new_phy_o,
    output cpu_rob_pkg::phy_reg_t           rename_commit0_old_phy_o,
    output logic                            rename_commit1_valid_o,
    output logic [4:0]                      rename_commit1_arch_o,
    output cpu_rob_pkg::phy_reg_t           rename_commit1_new_phy_o,
    output cpu_rob_pkg::phy_reg_t           rename_commit1_old_phy_o,
    output logic                            rename_recover_valid_o,
    output logic [31:0]                     rename_recover_map_valid_o,
    output logic [32*cpu_rob_pkg::PHY_REG_WIDTH-1:0] rename_recover_map_phy_o,
    output logic [cpu_rob_pkg::PHY_REG_NUM-1:0] rename_recover_live_phy_o,

    // Active-LSQ shadow handoff. Accepted memory retirement removes the
    // exact-generation token; the current ROB head index defines recovery age.
    output logic [cpu_rob_pkg::ROB_INDEX_WIDTH-1:0]
                                                lsq_rob_head_index_o,
    output logic                            lsq_retire0_valid_o,
    output cpu_rob_pkg::rob_tag_t           lsq_retire0_tag_o,
    output logic                            lsq_retire1_valid_o,
    output cpu_rob_pkg::rob_tag_t           lsq_retire1_tag_o,

    output logic                            gpr_commit0_wen_o,
    output logic [4:0]                      gpr_commit0_rd_o,
    output logic [31:0]                     gpr_commit0_wdata_o,
    output logic                            gpr_commit1_wen_o,
    output logic [4:0]                      gpr_commit1_rd_o,
    output logic [31:0]                     gpr_commit1_wdata_o,
    output logic                            gpr_irq_bridge_wen_o,
    output logic [4:0]                      gpr_irq_bridge_rd_o,
    output logic [31:0]                     gpr_irq_bridge_wdata_o,

    // Number of architecturally retired instructions on this edge.
    // Synchronous exceptions are architecturally observed but do not increment
    // minstret; MRET and an instruction preceding an IRQ do increment it.
    output logic [1:0]                      retire_count_o,

    // Youngest accepted lane on this edge.  Trap/interrupt control consumes
    // this boundary; when lane1 is accepted it is younger than lane0.
    output logic                            retire_boundary_valid_o,
    output logic [31:0]                     retire_boundary_pc_o,
    output logic [31:0]                     retire_boundary_next_pc_o,
    output logic                            retire_boundary_exc_valid_o,
    output logic [31:0]                     retire_boundary_exc_cause_o,
    output logic [31:0]                     retire_boundary_exc_tval_o,
    output logic                            retire_boundary_mret_o,

    output logic                            csr_commit_valid_o,
    output logic [11:0]                     csr_commit_addr_o,
    output logic [31:0]                     csr_commit_wdata_o,

    output cpu_retire_pkg::retire_bundle_t  external_retire_o
);

    import cpu_rob_pkg::*;
    import cpu_retire_pkg::*;

    rob_alloc_bundle_t    rob_alloc;
    logic [1:0]           rob_alloc_ready;
    rob_tag_t             rob_alloc_tag0;
    rob_tag_t             rob_alloc_tag1;
    rob_complete_bundle_t rob_complete;
    logic [1:0]           rob_complete_accept;
    logic                 rob_recover_accept;
    rob_retire_bundle_t   rob_retire;
    logic [1:0]           rob_retire_accept;
    logic [1:0]           rob_retire_capacity;
    retire_bundle_t       rob_retire_arch;
    logic                 rob_empty;
    logic                 rob_full;
    logic [ROB_COUNT_WIDTH-1:0] rob_count;
    rob_tag_t             rob_head_tag;
    logic [2:0]           retire_count_ext;

    always_comb begin
        rob_alloc = '0;
        rob_alloc.lane0.valid =
            id_issue_valid_i && ex1_allowin_i &&
            !redirect_valid_i && !trap_flush_i;
        rob_alloc.lane0.pc        = id_data_i.pc;
        rob_alloc.lane0.instr     = id_data_i.instr;
        rob_alloc.lane0.rd_wen    =
            id_ctrl_i.rd_valid && (id_data_i.rd != 5'd0);
        rob_alloc.lane0.rd        = id_data_i.rd;
        rob_alloc.lane0.new_phy_rd = rob_alloc.lane0.rd_wen
                                           ? dispatch_new_phy_i : '0;
        rob_alloc.lane0.old_phy_rd = rob_alloc.lane0.rd_wen
                                           ? dispatch_old_phy_i : '0;
        rob_alloc.lane0.is_branch = id_ctrl_i.branch || id_ctrl_i.jump;
        rob_alloc.lane0.is_store  = id_ctrl_i.store;
        rob_alloc.lane0.is_csr    = id_ctrl_i.csr;
        rob_alloc.lane0.is_mret   = id_ctrl_i.sys_mret;

        rob_complete = '0;
        // WB is an execution-completion source only.  Architectural effects
        // are emitted later from accepted ROB head entries.
        rob_complete.lane0.valid = wb_complete_valid_i;
        rob_complete.lane0.tag          = wb_data_i.rob_tag;
        rob_complete.lane0.rd_wdata     = wb_rd_wdata_i;
        rob_complete.lane0.exception_valid = wb_ctrl_i.exc_valid;
        rob_complete.lane0.exception_cause = wb_ctrl_i.exc_cause;
        rob_complete.lane0.exception_tval  = wb_ctrl_i.exc_tval;
        rob_complete.lane0.recovery_pc  = wb_data_i.next_pc;
        rob_complete.lane0.store_addr   = wb_data_i.store_addr;
        rob_complete.lane0.store_wdata  = wb_data_i.store_wdata;
        rob_complete.lane0.store_be     = wb_data_i.store_be;
        rob_complete.lane0.is_mmio      = wb_data_i.store_is_mmio;
        rob_complete.lane0.csr_write    =
            wb_ctrl_i.csr && wb_ctrl_i.csr_write;
        rob_complete.lane0.csr_addr     = wb_data_i.csr_addr;
        rob_complete.lane0.csr_wdata    = wb_data_i.csr_wdata;
    end

    assign dispatch_ready_o = rob_alloc_ready[0];
    assign dispatch_tag_o   = rob_alloc_tag0;

    assign store_commit_valid_o = rob_retire.lane0.valid &&
                                  rob_retire.lane0.is_store &&
                                  !rob_retire.lane0.exception_valid;
    assign store_commit_tag_o = rob_retire.lane0.tag;
    assign store_commit_addr_o = rob_retire.lane0.store_addr;
    assign store_commit_wdata_o = rob_retire.lane0.store_wdata;
    assign store_commit_be_o = rob_retire.lane0.store_be;
    assign store_commit_is_mmio_o = rob_retire.lane0.is_mmio;

`ifdef VERILATOR
    // Optional retirement-bottleneck classifier.  Keep it event-only and
    // disabled by default so normal regressions do not accumulate logs.
    always_ff @(posedge clk_i) begin
        if (!rst_i && $test$plusargs("retire_debug")) begin
            if (id_issue_valid_i && ex1_allowin_i &&
                !redirect_valid_i && !trap_flush_i)
                $display("[DISPATCH-FIRE]");
            else
                $display("[DISPATCH-IDLE]");

            if (rob_retire_accept == 2'b00) begin
                if (rob_empty)
                    $display("[RETIRE-IDLE-ROB-EMPTY]");
                else if (recover_valid_i)
                    $display("[RETIRE-IDLE-RECOVERY]");
                else if (!rob_retire.lane0.valid)
                    $display("[RETIRE-IDLE-HEAD-NOT-READY]");
                else if (rob_retire.lane0.is_store &&
                         !rob_retire.lane0.exception_valid)
                    $display("[RETIRE-IDLE-STORE-SINK]");
                else
                    $display("[RETIRE-IDLE-CAPACITY]");
            end
        end
    end
`endif

    rob u_rob (
        .clk                    (clk_i),
        .rst                    (rst_i),
        // Synchronous exception/MRET are terminal bits in the ROB itself;
        // IRQ retirement uses retire_flush_i.  Feeding the resulting trap
        // flush back into this ROB would create a combinational control loop.
        .flush_i                (1'b0),
        .retire_flush_i         (irq_pending_i),
        .alloc_i                (rob_alloc),
        .alloc_ready_o          (rob_alloc_ready),
        .alloc_tag0_o           (rob_alloc_tag0),
        .alloc_tag1_o           (rob_alloc_tag1),
        .complete_i             (rob_complete),
        .complete_accept_o      (rob_complete_accept),
        .store_meta_valid_i     (store_meta_valid_i),
        .store_meta_tag_i       (store_meta_tag_i),
        .store_meta_addr_i      (store_meta_addr_i),
        .store_meta_wdata_i     (store_meta_wdata_i),
        .store_meta_be_i        (store_meta_be_i),
        .store_meta_is_mmio_i   (store_meta_is_mmio_i),
        .store_meta_accept_o    (),
        .recover_valid_i        (recover_valid_i),
        .recover_tag_i          (recover_tag_i),
        .recover_accept_o       (rob_recover_accept),
        .retire_capacity_i      (rob_retire_capacity),
        .retire_store_ready_i   (store_commit_ready_i),
        .retire_store_done_tag_i(store_commit_done_tag_i),
        .load_query_valid_i     (mem_load_candidate_i),
        .load_query_tag_i       (mem_load_tag_i),
        .load_query_addr_i      (mem_load_addr_i),
        .load_query_be_i        (mem_load_be_i),
        .load_query_is_dram_i   (mem_load_is_dram_i),
        .load_blocked_by_store_o(load_blocked_by_store_o),
        .load_forward_valid_o   (load_forward_valid_o),
        .load_forward_data_o    (load_forward_data_o),
        .early_load_query_valid_i(early_load_candidate_i),
        .early_load_query_tag_i  (early_load_tag_i),
        .early_load_query_addr_i (early_load_addr_i),
        .early_load_query_be_i   (early_load_be_i),
        .early_load_query_is_dram_i(early_load_is_dram_i),
        .early_load_blocked_by_store_o(early_load_blocked_by_store_o),
        .src1_query_i           (id_data_i.rs1),
        .src2_query_i           (id_data_i.rs2),
        .src1_bypass_valid_o    (id_rs1_bypass_valid_o),
        .src1_bypass_value_o    (id_rs1_bypass_value_o),
        .src1_pending_o         (id_rs1_pending_o),
        .src1_producer_valid_o  (id_rs1_producer_valid_o),
        .src1_producer_tag_o    (id_rs1_producer_tag_o),
        .src2_bypass_valid_o    (id_rs2_bypass_valid_o),
        .src2_bypass_value_o    (id_rs2_bypass_value_o),
        .src2_pending_o         (id_rs2_pending_o),
        .src2_producer_valid_o  (id_rs2_producer_valid_o),
        .src2_producer_tag_o    (id_rs2_producer_tag_o),
        .src1_tag_query_valid_i (ex_rs1_tag_query_valid_i),
        .src1_tag_query_i       (ex_rs1_tag_query_i),
        .src1_tag_ready_o       (ex_rs1_tag_ready_o),
        .src1_tag_value_o       (ex_rs1_tag_value_o),
        .src2_tag_query_valid_i (ex_rs2_tag_query_valid_i),
        .src2_tag_query_i       (ex_rs2_tag_query_i),
        .src2_tag_ready_o       (ex_rs2_tag_ready_o),
        .src2_tag_value_o       (ex_rs2_tag_value_o),
        .csr_query_valid_i      (csr_query_valid_i),
        .csr_query_tag_i        (csr_query_tag_i),
        .csr_query_addr_i       (csr_query_addr_i),
        .csr_bypass_valid_o     (csr_bypass_valid_o),
        .csr_bypass_value_o     (csr_bypass_value_o),
        .tag_live_query_valid_i (tag_live_query_valid_i),
        .tag_live_query_i       (tag_live_query_i),
        .tag_live_query_o       (tag_live_query_o),
        .recover_map_valid_o    (rename_recover_map_valid_o),
        .recover_map_phy_o      (rename_recover_map_phy_o),
        .recover_live_phy_o     (rename_recover_live_phy_o),
        .complete0_phy_o        (phy_wb_rd_o),
        .retire_accept_o        (rob_retire_accept),
        .retire_o               (rob_retire),
        .retire_bundle_o        (rob_retire_arch),
        .empty_o                (rob_empty),
        .full_o                 (rob_full),
        .entry_count_o          (rob_count),
        .head_tag_o             (rob_head_tag)
    );

    assign gpr_commit0_wen_o   = rob_retire_accept[0] &&
                                 rob_retire.lane0.rd_wen;
    assign gpr_commit0_rd_o    = rob_retire.lane0.rd;
    assign gpr_commit0_wdata_o = rob_retire.lane0.rd_wdata;
    assign gpr_commit1_wen_o   = rob_retire_accept[1] &&
                                 rob_retire.lane1.rd_wen;
    assign gpr_commit1_rd_o    = rob_retire.lane1.rd;
    assign gpr_commit1_wdata_o = rob_retire.lane1.rd_wdata;

    assign phy_wb_valid_o = rob_complete_accept[0] && wb_rd_wen_i &&
                            !wb_ctrl_i.exc_valid && (phy_wb_rd_o != '0);
    assign phy_wb_value_o = wb_rd_wdata_i;
    assign rename_commit0_valid_o = rob_retire_accept[0] &&
                                    rob_retire.lane0.rd_wen;
    assign rename_commit0_arch_o = rob_retire.lane0.rd;
    assign rename_commit0_new_phy_o = rob_retire.lane0.new_phy_rd;
    assign rename_commit0_old_phy_o = rob_retire.lane0.old_phy_rd;
    assign rename_commit1_valid_o = rob_retire_accept[1] &&
                                    rob_retire.lane1.rd_wen;
    assign rename_commit1_arch_o = rob_retire.lane1.rd;
    assign rename_commit1_new_phy_o = rob_retire.lane1.new_phy_rd;
    assign rename_commit1_old_phy_o = rob_retire.lane1.old_phy_rd;
    assign rename_recover_valid_o = rob_recover_accept;
    assign lsq_rob_head_index_o =
        rob_head_tag[cpu_rob_pkg::ROB_INDEX_WIDTH-1:0];
    assign lsq_retire0_valid_o = rob_retire_accept[0] &&
        (rob_retire.lane0.is_store ||
         (rob_retire.lane0.instr[6:0] == 7'b0000011));
    assign lsq_retire0_tag_o = rob_retire.lane0.tag;
    assign lsq_retire1_valid_o = rob_retire_accept[1] &&
        (rob_retire.lane1.is_store ||
         (rob_retire.lane1.instr[6:0] == 7'b0000011));
    assign lsq_retire1_tag_o = rob_retire.lane1.tag;

    // An interrupt is taken after exactly one accepted instruction so the
    // boundary PC is unambiguous.  CSR lane0 serialization is enforced inside
    // the ROB from its stored metadata, keeping capacity independent of the
    // ROB offer and avoiding an offer/capacity combinational loop.
    always_comb begin
        rob_retire_capacity = irq_pending_i ? 2'd1 : 2'd2;
    end

    always_comb begin
        retire_count_ext = 3'd0;
        if (rob_retire_accept[0] && !rob_retire.lane0.exception_valid)
            retire_count_ext = retire_count_ext + 3'd1;
        if (rob_retire_accept[1] && !rob_retire.lane1.exception_valid)
            retire_count_ext = retire_count_ext + 3'd1;
        retire_count_o = retire_count_ext[1:0];
    end

    // The legacy third write port remains tied off until the register file is
    // replaced by the dual-dispatch PRF.  IRQ GPR state now comes from the
    // accepted ROB lane like every other normal retirement.
    assign gpr_irq_bridge_wen_o   = 1'b0;
    assign gpr_irq_bridge_rd_o    = 5'd0;
    assign gpr_irq_bridge_wdata_o = 32'd0;

    always_comb begin
        external_retire_o = rob_retire_arch;

        retire_boundary_valid_o = rob_retire_accept[0];
        retire_boundary_pc_o = rob_retire.lane0.pc;
        retire_boundary_next_pc_o = rob_retire.lane0.recovery_pc;
        retire_boundary_exc_valid_o = rob_retire.lane0.exception_valid;
        retire_boundary_exc_cause_o = rob_retire.lane0.exception_cause;
        retire_boundary_exc_tval_o = rob_retire.lane0.exception_tval;
        retire_boundary_mret_o = rob_retire.lane0.is_mret;

        if (rob_retire_accept[1]) begin
            retire_boundary_pc_o = rob_retire.lane1.pc;
            retire_boundary_next_pc_o = rob_retire.lane1.recovery_pc;
            retire_boundary_exc_valid_o = rob_retire.lane1.exception_valid;
            retire_boundary_exc_cause_o = rob_retire.lane1.exception_cause;
            retire_boundary_exc_tval_o = rob_retire.lane1.exception_tval;
            retire_boundary_mret_o = rob_retire.lane1.is_mret;
        end

        csr_commit_valid_o = 1'b0;
        csr_commit_addr_o = 12'd0;
        csr_commit_wdata_o = 32'd0;
        if (rob_retire_accept[0] && rob_retire.lane0.csr_write) begin
            csr_commit_valid_o = 1'b1;
            csr_commit_addr_o = rob_retire.lane0.csr_addr;
            csr_commit_wdata_o = rob_retire.lane0.csr_wdata;
        end else if (rob_retire_accept[1] && rob_retire.lane1.csr_write) begin
            csr_commit_valid_o = 1'b1;
            csr_commit_addr_o = rob_retire.lane1.csr_addr;
            csr_commit_wdata_o = rob_retire.lane1.csr_wdata;
        end
    end

`ifdef VERILATOR
    logic [ROB_ENTRY_NUM-1:0] rob_expect_valid_q;
    rob_tag_t                  rob_expect_tag_q [0:ROB_ENTRY_NUM-1];
    logic [31:0]               rob_expect_pc_q [0:ROB_ENTRY_NUM-1];
    logic [31:0]               rob_expect_instr_q [0:ROB_ENTRY_NUM-1];
    logic                      rob_expect_rd_wen_q [0:ROB_ENTRY_NUM-1];
    logic [4:0]                rob_expect_rd_q [0:ROB_ENTRY_NUM-1];
    logic [31:0]               rob_expect_rd_wdata_q [0:ROB_ENTRY_NUM-1];

    task automatic check_retire_lane(
        input rob_retire_lane_t lane,
        input logic             lane_number
    );
        logic [ROB_INDEX_WIDTH-1:0] lane_index;
        begin
            lane_index = lane.tag[ROB_INDEX_WIDTH-1:0];
            assert (rob_expect_valid_q[lane_index])
                else $fatal(1, "ROB lane%0d retired without WB completion tag=0x%0h",
                            lane_number, lane.tag);
            assert (
                rob_expect_tag_q[lane_index] == lane.tag &&
                rob_expect_pc_q[lane_index] == lane.pc &&
                rob_expect_instr_q[lane_index] == lane.instr &&
                rob_expect_rd_wen_q[lane_index] == lane.rd_wen &&
                rob_expect_rd_q[lane_index] == lane.rd &&
                rob_expect_rd_wdata_q[lane_index] == lane.rd_wdata
            ) else $fatal(1, "ROB lane%0d differs from WB tag=0x%0h", lane_number, lane.tag);
        end
    endtask

    always_ff @(posedge clk_i) begin
        if (rst_i) begin
            rob_expect_valid_q <= '0;
        end else begin
            if ($test$plusargs("retire_debug")) begin
                if (rob_retire_accept[0])
                    $display("[RETIRE-DBG] lane=0 pc=0x%08h inst=0x%08h rd_wen=%0b rd=%0d data=0x%08h exc=%0b cause=0x%08h mret=%0b",
                             rob_retire.lane0.pc, rob_retire.lane0.instr,
                             rob_retire.lane0.rd_wen, rob_retire.lane0.rd,
                             rob_retire.lane0.rd_wdata,
                             rob_retire.lane0.exception_valid,
                             rob_retire.lane0.exception_cause,
                             rob_retire.lane0.is_mret);
                if (rob_retire_accept[1])
                    $display("[RETIRE-DBG] lane=1 pc=0x%08h inst=0x%08h rd_wen=%0b rd=%0d data=0x%08h exc=%0b cause=0x%08h mret=%0b",
                             rob_retire.lane1.pc, rob_retire.lane1.instr,
                             rob_retire.lane1.rd_wen, rob_retire.lane1.rd,
                             rob_retire.lane1.rd_wdata,
                             rob_retire.lane1.exception_valid,
                             rob_retire.lane1.exception_cause,
                             rob_retire.lane1.is_mret);
            end
            if (rob_alloc.lane0.valid)
                assert (rob_alloc_ready[0])
                    else $fatal(1, "ROB rejected an issued ID token");
            if (recover_valid_i)
                assert (rob_recover_accept)
                    else $fatal(1, "ROB lost resolving branch tag");

            if (rob_complete.lane0.valid && !trap_flush_i) begin
                if (!rob_complete_accept[0]) begin
                    $display("[ROB-COMPLETE-REJECT] wb_tag=0x%0h head=0x%0h irq=%0b recover=%0b trap_flush=%0b retire0=%0b tag0=0x%0h exc0=%0b mret0=%0b retire1=%0b tag1=0x%0h exc1=%0b mret1=%0b",
                             wb_data_i.rob_tag, rob_head_tag, irq_pending_i,
                             recover_valid_i, trap_flush_i,
                             rob_retire_accept[0], rob_retire.lane0.tag,
                             rob_retire.lane0.exception_valid,
                             rob_retire.lane0.is_mret,
                             rob_retire_accept[1], rob_retire.lane1.tag,
                             rob_retire.lane1.exception_valid,
                             rob_retire.lane1.is_mret);
                    assert (irq_pending_i ||
                        (rob_retire_accept[0] &&
                         (rob_retire.lane0.exception_valid ||
                          rob_retire.lane0.is_mret)) ||
                        (rob_retire_accept[1] &&
                         (rob_retire.lane1.exception_valid ||
                          rob_retire.lane1.is_mret)) ||
                        (recover_valid_i &&
                         ((wb_data_i.rob_tag[ROB_INDEX_WIDTH-1:0] -
                           rob_head_tag[ROB_INDEX_WIDTH-1:0]) >
                          (recover_tag_i[ROB_INDEX_WIDTH-1:0] -
                           rob_head_tag[ROB_INDEX_WIDTH-1:0]))))
                        else $fatal(1, "ROB rejected live WB completion tag");
                end else begin
                    assert (
                        !rob_expect_valid_q[wb_data_i.rob_tag[ROB_INDEX_WIDTH-1:0]] ||
                        (rob_retire_accept[0] &&
                         rob_retire.lane0.tag == wb_data_i.rob_tag) ||
                        (rob_retire_accept[1] &&
                         rob_retire.lane1.tag == wb_data_i.rob_tag)
                    ) else $fatal(1, "ROB expected slot reused before retirement");

                    rob_expect_valid_q[wb_data_i.rob_tag[ROB_INDEX_WIDTH-1:0]] <= 1'b1;
                    rob_expect_tag_q[wb_data_i.rob_tag[ROB_INDEX_WIDTH-1:0]] <= wb_data_i.rob_tag;
                    rob_expect_pc_q[wb_data_i.rob_tag[ROB_INDEX_WIDTH-1:0]] <= wb_data_i.pc;
                    rob_expect_instr_q[wb_data_i.rob_tag[ROB_INDEX_WIDTH-1:0]] <= wb_data_i.instr;
                    rob_expect_rd_wen_q[wb_data_i.rob_tag[ROB_INDEX_WIDTH-1:0]] <=
                        wb_rd_wen_i && (wb_rd_i != 5'd0);
                    rob_expect_rd_q[wb_data_i.rob_tag[ROB_INDEX_WIDTH-1:0]] <= wb_rd_i;
                    rob_expect_rd_wdata_q[wb_data_i.rob_tag[ROB_INDEX_WIDTH-1:0]] <= wb_rd_wdata_i;
                end
            end

            // OOO issue allows younger instructions to complete before an
            // older branch resolves.  Recovery invalidates those ROB entries,
            // so the simulation-only completion scoreboard must discard the
            // same younger age range before their slots are reused.
            if (recover_valid_i && rob_recover_accept) begin
                for (int recover_i = 0; recover_i < ROB_ENTRY_NUM;
                     recover_i++) begin
                    if (rob_expect_valid_q[recover_i] &&
                        ((ROB_INDEX_WIDTH'(recover_i) -
                          rob_head_tag[ROB_INDEX_WIDTH-1:0]) >
                         (recover_tag_i[ROB_INDEX_WIDTH-1:0] -
                          rob_head_tag[ROB_INDEX_WIDTH-1:0])))
                        rob_expect_valid_q[recover_i] <= 1'b0;
                end
            end

            if (rob_retire_accept[0]) begin
                check_retire_lane(rob_retire.lane0, 1'b0);
                rob_expect_valid_q[rob_retire.lane0.tag[ROB_INDEX_WIDTH-1:0]] <= 1'b0;
            end
            if (rob_retire_accept[1]) begin
                check_retire_lane(rob_retire.lane1, 1'b1);
                rob_expect_valid_q[rob_retire.lane1.tag[ROB_INDEX_WIDTH-1:0]] <= 1'b0;
            end

            assert (retire_count_ext <= 3'd2)
                else $fatal(1, "architectural retirement width exceeded two");

            if (trap_flush_i)
                rob_expect_valid_q <= '0;
        end
    end
`endif

endmodule
