module cpu_retire_ctrl (
    input  logic                            clk_i,
    input  logic                            rst_i,

    input  logic                            id_issue_valid_i,
    input  logic                            ex1_allowin_i,
    input  cpu_id_pkg::id_ex_data_t         id_data_i,
    input  cpu_id_pkg::id_ex_ctrl_t         id_ctrl_i,
    input  logic                            redirect_valid_i,
    input  logic                            trap_flush_i,

    input  logic                            wb_complete_valid_i,
    input  cpu_mem_pkg::mem_wb_data_t       wb_data_i,
    input  cpu_mem_pkg::mem_wb_ctrl_t       wb_ctrl_i,
    input  logic                            wb_rd_wen_i,
    input  logic [4:0]                      wb_rd_i,
    input  logic [31:0]                     wb_rd_wdata_i,

    input  logic                            recover_valid_i,
    input  cpu_rob_pkg::rob_tag_t           recover_tag_i,
    input  logic                            trap_is_irq_i,

    output logic                            dispatch_ready_o,
    output cpu_rob_pkg::rob_tag_t           dispatch_tag_o,

    output logic                            gpr_commit0_wen_o,
    output logic [4:0]                      gpr_commit0_rd_o,
    output logic [31:0]                     gpr_commit0_wdata_o,
    output logic                            gpr_commit1_wen_o,
    output logic [4:0]                      gpr_commit1_rd_o,
    output logic [31:0]                     gpr_commit1_wdata_o,
    output logic                            gpr_irq_bridge_wen_o,
    output logic [4:0]                      gpr_irq_bridge_rd_o,
    output logic [31:0]                     gpr_irq_bridge_wdata_o,

    // Number of architecturally retired instructions on this edge. Normal
    // instructions come from ROB accept. MRET and the current instruction at
    // the legacy IRQ boundary use a temporary terminal bridge until trap
    // control itself moves to the ROB head. Synchronous exceptions do not
    // retire and are never counted.
    output logic [1:0]                      retire_count_o,

    // Legacy external retirement remains WB-based until CSR/trap/store/MMIO
    // are all migrated to the ROB head.  Keeping this adapter here makes the
    // temporary split explicit instead of scattering it through myCPU.sv.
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
    retire_bundle_t       rob_retire_arch;
    logic                 rob_empty;
    logic                 rob_full;
    logic [ROB_COUNT_WIDTH-1:0] rob_count;
    rob_tag_t             rob_head_tag;
    logic                 legacy_terminal_retire;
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
        rob_alloc.lane0.is_branch = id_ctrl_i.branch || id_ctrl_i.jump;
        rob_alloc.lane0.is_store  = id_ctrl_i.store;
        rob_alloc.lane0.is_csr    = id_ctrl_i.csr;
        rob_alloc.lane0.is_mret   = id_ctrl_i.sys_mret;

        rob_complete = '0;
        // The old WB boundary remains the completion source during the
        // terminal-retirement migration.
        rob_complete.lane0.valid =
            wb_complete_valid_i && !trap_flush_i;
        rob_complete.lane0.tag          = wb_data_i.rob_tag;
        rob_complete.lane0.rd_wdata     = wb_rd_wdata_i;
        rob_complete.lane0.recovery_pc  = wb_data_i.next_pc;
        rob_complete.lane0.store_addr   = wb_data_i.alu_result;
        rob_complete.lane0.csr_write    =
            wb_ctrl_i.csr && wb_ctrl_i.csr_write;
        rob_complete.lane0.csr_addr     = wb_data_i.csr_addr;
        rob_complete.lane0.csr_wdata    = wb_data_i.csr_wdata;
    end

    assign dispatch_ready_o = rob_alloc_ready[0];
    assign dispatch_tag_o   = rob_alloc_tag0;

    rob u_rob (
        .clk                    (clk_i),
        .rst                    (rst_i),
        .flush_i                (trap_flush_i),
        .alloc_i                (rob_alloc),
        .alloc_ready_o          (rob_alloc_ready),
        .alloc_tag0_o           (rob_alloc_tag0),
        .alloc_tag1_o           (rob_alloc_tag1),
        .complete_i             (rob_complete),
        .complete_accept_o      (rob_complete_accept),
        .recover_valid_i        (recover_valid_i),
        .recover_tag_i          (recover_tag_i),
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

    assign gpr_commit0_wen_o   = rob_retire_accept[0] &&
                                 rob_retire.lane0.rd_wen;
    assign gpr_commit0_rd_o    = rob_retire.lane0.rd;
    assign gpr_commit0_wdata_o = rob_retire.lane0.rd_wdata;
    assign gpr_commit1_wen_o   = rob_retire_accept[1] &&
                                 rob_retire.lane1.rd_wen;
    assign gpr_commit1_rd_o    = rob_retire.lane1.rd;
    assign gpr_commit1_wdata_o = rob_retire.lane1.rd_wdata;

    always_comb begin
        legacy_terminal_retire = wb_complete_valid_i && trap_flush_i &&
                                 (wb_ctrl_i.sys_mret ||
                                  (trap_is_irq_i && !wb_ctrl_i.exc_valid));
        retire_count_ext = 3'd0;
        if (rob_retire_accept[0] && !rob_retire.lane0.exception_valid)
            retire_count_ext = retire_count_ext + 3'd1;
        if (rob_retire_accept[1] && !rob_retire.lane1.exception_valid)
            retire_count_ext = retire_count_ext + 3'd1;
        if (legacy_terminal_retire)
            retire_count_ext = retire_count_ext + 3'd1;
        retire_count_o = retire_count_ext[1:0];
    end

    // Temporary bridge: the legacy WB interrupt boundary accepts the current
    // instruction before flushing the ROB window.
    assign gpr_irq_bridge_wen_o = trap_flush_i && trap_is_irq_i &&
                                  wb_rd_wen_i && (wb_rd_i != 5'd0);
    assign gpr_irq_bridge_rd_o    = wb_rd_i;
    assign gpr_irq_bridge_wdata_o = wb_rd_wdata_i;

    always_comb begin
        external_retire_o = '0;
        external_retire_o.lane0.valid    = wb_complete_valid_i;
        external_retire_o.lane0.pc       = wb_data_i.pc;
        external_retire_o.lane0.instr    = wb_data_i.instr;
        external_retire_o.lane0.rd_wen   = wb_rd_wen_i;
        external_retire_o.lane0.rd       = wb_rd_i;
        external_retire_o.lane0.rd_wdata = wb_rd_wdata_i;
        external_retire_o.lane0.trap     =
            wb_complete_valid_i &&
            (wb_ctrl_i.exc_valid || wb_ctrl_i.sys_mret);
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
            if (rob_alloc.lane0.valid)
                assert (rob_alloc_ready[0])
                    else $fatal(1, "ROB rejected an issued ID token");
            if (recover_valid_i)
                assert (rob_recover_accept)
                    else $fatal(1, "ROB lost resolving branch tag");

            if (rob_complete.lane0.valid) begin
                assert (rob_complete_accept[0])
                    else $fatal(1, "ROB rejected live WB completion tag");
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

            if (rob_retire_accept[0]) begin
                check_retire_lane(rob_retire.lane0, 1'b0);
                rob_expect_valid_q[rob_retire.lane0.tag[ROB_INDEX_WIDTH-1:0]] <= 1'b0;
            end
            if (rob_retire_accept[1]) begin
                check_retire_lane(rob_retire.lane1, 1'b1);
                rob_expect_valid_q[rob_retire.lane1.tag[ROB_INDEX_WIDTH-1:0]] <= 1'b0;
            end

            if (gpr_irq_bridge_wen_o)
                assert (wb_complete_valid_i && trap_flush_i && trap_is_irq_i &&
                        !wb_ctrl_i.exc_valid && !wb_ctrl_i.sys_mret)
                    else $fatal(1, "GPR interrupt bridge escaped IRQ commit boundary");

            assert (retire_count_ext <= 3'd2)
                else $fatal(1, "architectural retirement width exceeded two");

            if (trap_flush_i)
                rob_expect_valid_q <= '0;
        end
    end
`endif

endmodule
