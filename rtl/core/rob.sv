module rob (
    input  logic                             clk,
    input  logic                             rst,
    input  logic                             flush_i,
    // Clear all younger entries after an otherwise normal accepted boundary
    // (currently an interrupt).  Unlike flush_i this participates in the
    // ROB's own retirement decision and does not feed back from trap redirect.
    input  logic                             retire_flush_i,

    input  cpu_rob_pkg::rob_alloc_bundle_t   alloc_i,
    output logic [1:0]                       alloc_ready_o,
    output cpu_rob_pkg::rob_tag_t            alloc_tag0_o,
    output cpu_rob_pkg::rob_tag_t            alloc_tag1_o,

    input  cpu_rob_pkg::rob_complete_bundle_t complete_i,
    output logic [1:0]                        complete_accept_o,

    input  logic                              store_meta_valid_i,
    input  cpu_rob_pkg::rob_tag_t             store_meta_tag_i,
    input  logic [31:0]                       store_meta_addr_i,
    input  logic [31:0]                       store_meta_wdata_i,
    input  logic [3:0]                        store_meta_be_i,
    input  logic                              store_meta_is_mmio_i,
    output logic                              store_meta_accept_o,

    // recover_tag_i 对应的指令及所有更老指令保留，更年轻项全部取消。
    input  logic                              recover_valid_i,
    input  cpu_rob_pkg::rob_tag_t             recover_tag_i,
    output logic                              recover_accept_o,

    // 本拍架构端最多可接受 0/1/2 条。retire_o 是稳定 offer，
    // retire_accept_o 才表示真正推进 head 的 retirement fire。
    input  logic [1:0]                        retire_capacity_i,
    // A ready store head is accepted only when the memory/uncached sink has
    // accepted its irreversible side effect on this edge.
    input  logic                              retire_store_ready_i,
    input  cpu_rob_pkg::rob_tag_t             retire_store_done_tag_i,
    // Conservative LSU query used before the LSQ exists: report whether the
    // live load tag has any older store in the current ROB age order.
    input  logic                              load_query_valid_i,
    input  cpu_rob_pkg::rob_tag_t             load_query_tag_i,
    input  logic [31:0]                       load_query_addr_i,
    input  logic [3:0]                        load_query_be_i,
    input  logic                              load_query_is_dram_i,
    output logic                              load_blocked_by_store_o,
    output logic                              load_forward_valid_o,
    output logic [31:0]                       load_forward_data_o,
    // The adjacent EX2 load uses the same age rule before advertising an L0
    // snapshot as a producer value.  MEM keeps its independent query above.
    input  logic                              early_load_query_valid_i,
    input  cpu_rob_pkg::rob_tag_t             early_load_query_tag_i,
    input  logic [31:0]                       early_load_query_addr_i,
    input  logic [3:0]                        early_load_query_be_i,
    input  logic                              early_load_query_is_dram_i,
    output logic                              early_load_blocked_by_store_o,
    // Transitional operand lookup for the in-order backend: return the
    // youngest completed live writer.  Architectural GPR state is still
    // updated only by accepted retirement.
    input  logic [4:0]                        src1_query_i,
    input  logic [4:0]                        src2_query_i,
    output logic                              src1_bypass_valid_o,
    output logic [31:0]                       src1_bypass_value_o,
    output logic                              src1_pending_o,
    output logic                              src1_producer_valid_o,
    output cpu_rob_pkg::rob_tag_t             src1_producer_tag_o,
    output logic                              src2_bypass_valid_o,
    output logic [31:0]                       src2_bypass_value_o,
    output logic                              src2_pending_o,
    output logic                              src2_producer_valid_o,
    output cpu_rob_pkg::rob_tag_t             src2_producer_tag_o,
    // Exact-tag result ports used by the resident ID/EX token.  They also
    // see accepted completion lanes combinationally, so a consumer can wake
    // on the producer's completion edge without waiting an extra cycle.
    input  logic                              src1_tag_query_valid_i,
    input  cpu_rob_pkg::rob_tag_t             src1_tag_query_i,
    output logic                              src1_tag_ready_o,
    output logic [31:0]                       src1_tag_value_o,
    input  logic                              src2_tag_query_valid_i,
    input  cpu_rob_pkg::rob_tag_t             src2_tag_query_i,
    output logic                              src2_tag_ready_o,
    output logic [31:0]                       src2_tag_value_o,
    // CSR state is architectural until a full CSR rename structure exists.
    // Forward the youngest completed write older than the querying CSR so a
    // ready entry waiting behind the ROB head remains visible to execution.
    input  logic                              csr_query_valid_i,
    input  cpu_rob_pkg::rob_tag_t             csr_query_tag_i,
    input  logic [11:0]                       csr_query_addr_i,
    output logic                              csr_bypass_valid_o,
    output logic [31:0]                       csr_bypass_value_o,
    // Generic generation-aware liveness query for detached completion tokens.
    // A same-cycle accepted recovery already reports younger tags as dead.
    input  logic                              tag_live_query_valid_i,
    input  cpu_rob_pkg::rob_tag_t             tag_live_query_i,
    output logic                              tag_live_query_o,
    // Rename recovery scan.  On an accepted branch recovery, map_valid/map_phy
    // describe the youngest surviving writer of each architectural register;
    // live_phy marks every surviving physical destination, including mappings
    // hidden by a younger WAW but still referenced by older consumers.
    output logic [31:0]                       recover_map_valid_o,
    output logic [32*cpu_rob_pkg::PHY_REG_WIDTH-1:0] recover_map_phy_o,
    output logic [cpu_rob_pkg::PHY_REG_NUM-1:0] recover_live_phy_o,
    output cpu_rob_pkg::phy_reg_t             complete0_phy_o,
    output logic [1:0]                        retire_accept_o,
    output cpu_rob_pkg::rob_retire_bundle_t   retire_o,
    output cpu_retire_pkg::retire_bundle_t    retire_bundle_o,

    output logic                              empty_o,
    output logic                              full_o,
    output logic [cpu_rob_pkg::ROB_COUNT_WIDTH-1:0] entry_count_o,
    output cpu_rob_pkg::rob_tag_t             head_tag_o
);

    import cpu_rob_pkg::*;
    import cpu_retire_pkg::*;

    typedef struct packed {
        logic                       valid;
        logic                       ready;
        rob_tag_t                   tag;
        logic [31:0]                pc;
        logic [31:0]                instr;
        logic                       rd_wen;
        logic [4:0]                 rd;
        logic [31:0]                rd_wdata;
        logic [PHY_REG_WIDTH-1:0]   new_phy_rd;
        logic [PHY_REG_WIDTH-1:0]   old_phy_rd;
        logic                       is_branch;
        logic                       is_store;
        logic                       store_addr_valid;
        logic                       is_csr;
        logic                       is_mmio;
        logic                       is_mret;
        logic                       exception_valid;
        logic [31:0]                exception_cause;
        logic [31:0]                exception_tval;
        logic                       branch_mispredict;
        logic [31:0]                recovery_pc;
        logic [31:0]                store_addr;
        logic [31:0]                store_wdata;
        logic [3:0]                 store_be;
        logic                       csr_write;
        logic [11:0]                csr_addr;
        logic [31:0]                csr_wdata;
    } rob_entry_t;

    function automatic logic [31:0] merge_store_bytes(
        input logic [31:0] base,
        input logic [31:0] overlay,
        input logic [3:0]  be
    );
        logic [31:0] merged;
        begin
            merged = base;
            if (be[0]) merged[7:0]   = overlay[7:0];
            if (be[1]) merged[15:8]  = overlay[15:8];
            if (be[2]) merged[23:16] = overlay[23:16];
            if (be[3]) merged[31:24] = overlay[31:24];
            return merged;
        end
    endfunction

    rob_entry_t entries_q [0:ROB_ENTRY_NUM-1];
    logic [ROB_GENERATION_WIDTH-1:0] slot_generation_q [0:ROB_ENTRY_NUM-1];
    logic [ROB_INDEX_WIDTH-1:0] head_index_q;
    logic [ROB_INDEX_WIDTH-1:0] tail_index_q;
    logic [ROB_COUNT_WIDTH-1:0] entry_count_q;

    logic [1:0] retire_count_d;
    logic [1:0] alloc_count_d;
    logic       retire_terminal_d;
    logic       retire_fire_d;
    logic       retire_priority_over_recover_d;
    logic       tag_query_complete0_accept;
    logic       tag_query_complete1_accept;
    logic [ROB_COUNT_WIDTH-1:0] recover_keep_count_d;
    logic [ROB_INDEX_WIDTH-1:0] head_index_d;
    logic [ROB_INDEX_WIDTH-1:0] next_head_index_d;
    logic [ROB_INDEX_WIDTH-1:0] tail_index_d;
    logic [ROB_INDEX_WIDTH-1:0] next_tail_index_d;
    logic [ROB_INDEX_WIDTH-1:0] recover_distance_d;
    logic [ROB_INDEX_WIDTH-1:0] load_query_distance_d;
    logic [3:0]                 load_forward_mask_d;
    logic                       load_forward_hard_block_d;
    logic [ROB_INDEX_WIDTH-1:0] early_load_query_distance_d;
    logic [ROB_INDEX_WIDTH-1:0] csr_query_distance_d;
    logic [ROB_INDEX_WIDTH-1:0] tag_live_query_distance_d;
    integer     available_count_d;
    integer     valid_entry_count_d;

    function automatic rob_entry_t make_entry(
        input rob_alloc_lane_t lane,
        input rob_tag_t        tag
    );
        rob_entry_t entry;
        begin
            entry = '0;
            entry.valid      = lane.valid;
            entry.ready      = 1'b0;
            entry.tag        = tag;
            entry.pc         = lane.pc;
            entry.instr      = lane.instr;
            entry.rd_wen     = lane.rd_wen && (lane.rd != 5'd0);
            entry.rd         = lane.rd;
            entry.new_phy_rd = lane.new_phy_rd;
            entry.old_phy_rd = lane.old_phy_rd;
            entry.is_branch  = lane.is_branch;
            entry.is_store   = lane.is_store;
            entry.is_csr     = lane.is_csr;
            entry.is_mmio    = lane.is_mmio;
            entry.is_mret    = lane.is_mret;
            make_entry       = entry;
        end
    endfunction

    function automatic rob_retire_lane_t make_retire_lane(
        input rob_entry_t entry
    );
        rob_retire_lane_t lane;
        begin
            lane = '0;
            lane.valid             = entry.valid && entry.ready;
            lane.tag               = entry.tag;
            lane.pc                = entry.pc;
            lane.instr             = entry.instr;
            lane.rd_wen            = entry.rd_wen &&
                                     !entry.exception_valid &&
                                     !entry.is_mret;
            lane.rd                = entry.rd;
            lane.rd_wdata          = entry.rd_wdata;
            lane.new_phy_rd        = entry.new_phy_rd;
            lane.old_phy_rd        = entry.old_phy_rd;
            lane.is_branch         = entry.is_branch;
            lane.is_store          = entry.is_store;
            lane.is_csr            = entry.is_csr;
            lane.is_mmio           = entry.is_mmio;
            lane.is_mret           = entry.is_mret;
            lane.exception_valid   = entry.exception_valid;
            lane.exception_cause   = entry.exception_cause;
            lane.exception_tval    = entry.exception_tval;
            lane.branch_mispredict = entry.branch_mispredict;
            lane.recovery_pc       = entry.recovery_pc;
            lane.store_addr        = entry.store_addr;
            lane.store_wdata       = entry.store_wdata;
            lane.store_be          = entry.store_be;
            lane.csr_write         = entry.csr_write;
            lane.csr_addr          = entry.csr_addr;
            lane.csr_wdata         = entry.csr_wdata;
            make_retire_lane       = lane;
        end
    endfunction

    task automatic write_completion(input rob_complete_lane_t lane);
        begin
            if (lane.valid) begin
                entries_q[lane.tag[ROB_INDEX_WIDTH-1:0]].ready
                    <= 1'b1;
                entries_q[lane.tag[ROB_INDEX_WIDTH-1:0]].rd_wdata
                    <= lane.rd_wdata;
                entries_q[lane.tag[ROB_INDEX_WIDTH-1:0]].exception_valid
                    <= lane.exception_valid;
                entries_q[lane.tag[ROB_INDEX_WIDTH-1:0]].exception_cause
                    <= lane.exception_cause;
                entries_q[lane.tag[ROB_INDEX_WIDTH-1:0]].exception_tval
                    <= lane.exception_tval;
                entries_q[lane.tag[ROB_INDEX_WIDTH-1:0]].branch_mispredict
                    <= lane.branch_mispredict;
                entries_q[lane.tag[ROB_INDEX_WIDTH-1:0]].recovery_pc
                    <= lane.recovery_pc;
                entries_q[lane.tag[ROB_INDEX_WIDTH-1:0]].store_addr
                    <= lane.store_addr;
                entries_q[lane.tag[ROB_INDEX_WIDTH-1:0]].store_wdata
                    <= lane.store_wdata;
                entries_q[lane.tag[ROB_INDEX_WIDTH-1:0]].store_be
                    <= lane.store_be;
                entries_q[lane.tag[ROB_INDEX_WIDTH-1:0]].is_mmio
                    <= lane.is_mmio;
                if (entries_q[lane.tag[ROB_INDEX_WIDTH-1:0]].is_store &&
                    !lane.exception_valid)
                    entries_q[lane.tag[ROB_INDEX_WIDTH-1:0]].store_addr_valid
                        <= 1'b1;
                entries_q[lane.tag[ROB_INDEX_WIDTH-1:0]].csr_write
                    <= lane.csr_write;
                entries_q[lane.tag[ROB_INDEX_WIDTH-1:0]].csr_addr
                    <= lane.csr_addr;
                entries_q[lane.tag[ROB_INDEX_WIDTH-1:0]].csr_wdata
                    <= lane.csr_wdata;
            end
        end
    endtask

    always_comb begin
        empty_o       = (entry_count_q == 0);
        full_o        = (entry_count_q == ROB_COUNT_WIDTH'(ROB_ENTRY_NUM));
        entry_count_o = entry_count_q;
        head_tag_o    = empty_o ? '0 : entries_q[head_index_q].tag;
        head_index_d      = head_index_q;
        next_head_index_d = head_index_q +
                            {{(ROB_INDEX_WIDTH-1){1'b0}}, 1'b1};
        tail_index_d      = tail_index_q;
        next_tail_index_d = tail_index_q +
                            {{(ROB_INDEX_WIDTH-1){1'b0}}, 1'b1};

        alloc_tag0_o = {
            slot_generation_q[tail_index_d] +
                {{(ROB_GENERATION_WIDTH-1){1'b0}}, 1'b1},
            tail_index_d
        };
        alloc_tag1_o = {
            slot_generation_q[next_tail_index_d] +
                {{(ROB_GENERATION_WIDTH-1){1'b0}}, 1'b1},
            next_tail_index_d
        };

        complete_accept_o = 2'b00;
        if (complete_i.lane0.valid) begin
            complete_accept_o[0] =
                entries_q[complete_i.lane0.tag[ROB_INDEX_WIDTH-1:0]].valid &&
                !entries_q[complete_i.lane0.tag[ROB_INDEX_WIDTH-1:0]].ready &&
                (entries_q[complete_i.lane0.tag[ROB_INDEX_WIDTH-1:0]].tag ==
                 complete_i.lane0.tag);
        end
        if (complete_i.lane1.valid) begin
            complete_accept_o[1] =
                entries_q[complete_i.lane1.tag[ROB_INDEX_WIDTH-1:0]].valid &&
                !entries_q[complete_i.lane1.tag[ROB_INDEX_WIDTH-1:0]].ready &&
                (entries_q[complete_i.lane1.tag[ROB_INDEX_WIDTH-1:0]].tag ==
                 complete_i.lane1.tag);
        end

        recover_accept_o = 1'b0;
        if (recover_valid_i && !flush_i) begin
            recover_accept_o =
                entries_q[recover_tag_i[ROB_INDEX_WIDTH-1:0]].valid &&
                (entries_q[recover_tag_i[ROB_INDEX_WIDTH-1:0]].tag ==
                 recover_tag_i);
        end
        // Keep the ring subtraction at index width before extending it to the
        // occupancy width.  Extending operands first would turn a 15->1 wrap
        // into -14 mod 32 (=18) instead of the correct distance 2.
        recover_distance_d =
            recover_tag_i[ROB_INDEX_WIDTH-1:0] - head_index_q;
        recover_keep_count_d =
            {1'b0, recover_distance_d} + ROB_COUNT_WIDTH'(1);

        store_meta_accept_o = store_meta_valid_i &&
            entries_q[store_meta_tag_i[ROB_INDEX_WIDTH-1:0]].valid &&
            entries_q[store_meta_tag_i[ROB_INDEX_WIDTH-1:0]].is_store &&
            (entries_q[store_meta_tag_i[ROB_INDEX_WIDTH-1:0]].tag ==
             store_meta_tag_i);

        load_query_distance_d =
            load_query_tag_i[ROB_INDEX_WIDTH-1:0] - head_index_q;
        load_blocked_by_store_o = 1'b0;
        load_forward_valid_o = 1'b0;
        load_forward_data_o = 32'd0;
        load_forward_mask_d = 4'b0000;
        load_forward_hard_block_d = 1'b0;
        if (load_query_valid_i &&
            entries_q[load_query_tag_i[ROB_INDEX_WIDTH-1:0]].valid &&
            (entries_q[load_query_tag_i[ROB_INDEX_WIDTH-1:0]].tag ==
             load_query_tag_i)) begin
            // Walk in architectural age order.  Every matching younger store
            // overwrites bytes from an older store, so the final overlay is
            // exactly the value visible to this load.  An unknown address or
            // uncached/MMIO predecessor remains a hard ordering barrier.
            for (int store_age = 0;
                 store_age < ROB_ENTRY_NUM;
                 store_age = store_age + 1) begin
                if ((store_age < int'(load_query_distance_d)) &&
                    entries_q[head_index_q + ROB_INDEX_WIDTH'(store_age)].valid &&
                    entries_q[head_index_q + ROB_INDEX_WIDTH'(store_age)].is_store) begin
                    if (!entries_q[head_index_q + ROB_INDEX_WIDTH'(store_age)].store_addr_valid) begin
                        load_forward_hard_block_d = 1'b1;
                    end else if (!entries_q[head_index_q + ROB_INDEX_WIDTH'(store_age)].exception_valid) begin
                        if (!load_query_is_dram_i ||
                            entries_q[head_index_q + ROB_INDEX_WIDTH'(store_age)].is_mmio) begin
                            load_forward_hard_block_d = 1'b1;
                        end else if
                           (entries_q[head_index_q + ROB_INDEX_WIDTH'(store_age)].store_addr[31:2] ==
                            load_query_addr_i[31:2]) begin
                            load_forward_data_o = merge_store_bytes(
                                load_forward_data_o,
                                entries_q[head_index_q + ROB_INDEX_WIDTH'(store_age)].store_wdata,
                                entries_q[head_index_q + ROB_INDEX_WIDTH'(store_age)].store_be
                            );
                            load_forward_mask_d = load_forward_mask_d |
                                entries_q[head_index_q + ROB_INDEX_WIDTH'(store_age)].store_be;
                        end
                    end
                end
            end
            if (load_forward_hard_block_d) begin
                load_blocked_by_store_o = 1'b1;
            end else if ((load_forward_mask_d & load_query_be_i) ==
                         load_query_be_i && (|load_query_be_i)) begin
                load_forward_valid_o = 1'b1;
            end else if (|(load_forward_mask_d & load_query_be_i)) begin
                // A partial overlap needs a memory response plus byte merge;
                // keep it ordered until that replay path is implemented.
                load_blocked_by_store_o = 1'b1;
            end
        end

        // Walk from oldest to youngest and overwrite on every match.  The
        // final match is therefore the architecturally newest live producer
        // for that source register.  A not-yet-complete younger writer
        // suppresses an older ready value.
        src1_bypass_valid_o = 1'b0;
        src1_bypass_value_o = 32'd0;
        src1_pending_o = 1'b0;
        src1_producer_valid_o = 1'b0;
        src1_producer_tag_o = '0;
        src2_bypass_valid_o = 1'b0;
        src2_bypass_value_o = 32'd0;
        src2_pending_o = 1'b0;
        src2_producer_valid_o = 1'b0;
        src2_producer_tag_o = '0;
        for (int src_i = 0; src_i < ROB_ENTRY_NUM; src_i = src_i + 1) begin
            if (src_i < int'(entry_count_q)) begin
                if (entries_q[head_index_q + ROB_INDEX_WIDTH'(src_i)].valid &&
                    entries_q[head_index_q + ROB_INDEX_WIDTH'(src_i)].rd_wen &&
                    (entries_q[head_index_q + ROB_INDEX_WIDTH'(src_i)].rd ==
                     src1_query_i)) begin
                    src1_producer_valid_o = 1'b1;
                    src1_producer_tag_o =
                        entries_q[head_index_q + ROB_INDEX_WIDTH'(src_i)].tag;
                    src1_bypass_valid_o =
                        entries_q[head_index_q + ROB_INDEX_WIDTH'(src_i)].ready &&
                        !entries_q[head_index_q + ROB_INDEX_WIDTH'(src_i)].exception_valid;
                    src1_pending_o =
                        !entries_q[head_index_q + ROB_INDEX_WIDTH'(src_i)].ready ||
                        entries_q[head_index_q + ROB_INDEX_WIDTH'(src_i)].exception_valid;
                    src1_bypass_value_o =
                        entries_q[head_index_q + ROB_INDEX_WIDTH'(src_i)].rd_wdata;
                end
                if (entries_q[head_index_q + ROB_INDEX_WIDTH'(src_i)].valid &&
                    entries_q[head_index_q + ROB_INDEX_WIDTH'(src_i)].rd_wen &&
                    (entries_q[head_index_q + ROB_INDEX_WIDTH'(src_i)].rd ==
                     src2_query_i)) begin
                    src2_producer_valid_o = 1'b1;
                    src2_producer_tag_o =
                        entries_q[head_index_q + ROB_INDEX_WIDTH'(src_i)].tag;
                    src2_bypass_valid_o =
                        entries_q[head_index_q + ROB_INDEX_WIDTH'(src_i)].ready &&
                        !entries_q[head_index_q + ROB_INDEX_WIDTH'(src_i)].exception_valid;
                    src2_pending_o =
                        !entries_q[head_index_q + ROB_INDEX_WIDTH'(src_i)].ready ||
                        entries_q[head_index_q + ROB_INDEX_WIDTH'(src_i)].exception_valid;
                    src2_bypass_value_o =
                        entries_q[head_index_q + ROB_INDEX_WIDTH'(src_i)].rd_wdata;
                end
            end
        end

        // The current CSR may execute after an older CSR has left MEM/WB but
        // before that older entry reaches the ROB head.  Walk only entries
        // older than csr_query_tag_i and overwrite in age order, yielding the
        // youngest completed write to the same address.  Read-only CSR
        // operations are skipped because they do not change architectural
        // CSR state.
        csr_query_distance_d =
            csr_query_tag_i[ROB_INDEX_WIDTH-1:0] - head_index_q;
        csr_bypass_valid_o = 1'b0;
        csr_bypass_value_o = 32'd0;
        if (csr_query_valid_i &&
            entries_q[csr_query_tag_i[ROB_INDEX_WIDTH-1:0]].valid &&
            (entries_q[csr_query_tag_i[ROB_INDEX_WIDTH-1:0]].tag ==
             csr_query_tag_i)) begin
            for (int csr_i = 0; csr_i < ROB_ENTRY_NUM; csr_i = csr_i + 1) begin
                if ((csr_i < int'(csr_query_distance_d)) &&
                    entries_q[head_index_q + ROB_INDEX_WIDTH'(csr_i)].valid &&
                    entries_q[head_index_q + ROB_INDEX_WIDTH'(csr_i)].ready &&
                    !entries_q[head_index_q + ROB_INDEX_WIDTH'(csr_i)].exception_valid &&
                    entries_q[head_index_q + ROB_INDEX_WIDTH'(csr_i)].csr_write &&
                    (entries_q[head_index_q + ROB_INDEX_WIDTH'(csr_i)].csr_addr ==
                     csr_query_addr_i)) begin
                    csr_bypass_valid_o = 1'b1;
                    csr_bypass_value_o =
                        entries_q[head_index_q + ROB_INDEX_WIDTH'(csr_i)].csr_wdata;
                end
            end
        end

        if (recover_valid_i && recover_accept_o) begin
            if ((complete_i.lane0.tag[ROB_INDEX_WIDTH-1:0] -
                head_index_q) >
                recover_distance_d)
                complete_accept_o[0] = 1'b0;
            if ((complete_i.lane1.tag[ROB_INDEX_WIDTH-1:0] -
                head_index_q) >
                recover_distance_d)
                complete_accept_o[1] = 1'b0;
        end

        retire_o        = '0;
        retire_bundle_o = '0;
        // A legacy explicit flush still offers every already-ready older head
        // entry on this edge before discarding the remaining window.  Active
        // terminal/IRQ transitions use the retirement-driven path below.
        if ((entry_count_q != 0) &&
            entries_q[head_index_d].valid &&
            entries_q[head_index_d].ready) begin
            retire_o.lane0 =
                make_retire_lane(entries_q[head_index_d]);

            if (!retire_o.lane0.exception_valid &&
                !retire_o.lane0.is_mret &&
                (entry_count_q > 1) &&
                entries_q[next_head_index_d].valid &&
                entries_q[next_head_index_d].ready) begin
                retire_o.lane1 =
                    make_retire_lane(entries_q[next_head_index_d]);
            end
        end

        // A terminal head boundary is older than any resolving branch still
        // in the pipeline.  It must win over that younger recovery.  Normal
        // retirement remains suppressed during recovery as before.
        retire_priority_over_recover_d = retire_o.lane0.valid &&
            (retire_o.lane0.exception_valid || retire_o.lane0.is_mret ||
             retire_o.lane1.exception_valid || retire_o.lane1.is_mret ||
             retire_flush_i);
        if (recover_valid_i && !retire_priority_over_recover_d)
            retire_o = '0;

        retire_accept_o = 2'b00;
        if ((retire_capacity_i >= 2'd1) && retire_o.lane0.valid &&
            (!retire_o.lane0.is_store || retire_o.lane0.exception_valid ||
             (retire_store_ready_i &&
              (retire_store_done_tag_i == retire_o.lane0.tag)))) begin
            retire_accept_o[0] = 1'b1;
            // The current CSR file has one architectural write/transition
            // port.  When an older CSR is lane0, keep lane1 stable for the
            // next edge so CSR->CSR and CSR->terminal ordering is explicit.
            if ((retire_capacity_i >= 2'd2) && retire_o.lane1.valid &&
                !retire_o.lane0.is_csr &&
                !retire_o.lane0.is_store &&
                (!retire_o.lane1.is_store ||
                 retire_o.lane1.exception_valid))
                retire_accept_o[1] = 1'b1;
        end

        retire_bundle_o.lane0.valid    = retire_accept_o[0];
        retire_bundle_o.lane0.pc       = retire_o.lane0.pc;
        retire_bundle_o.lane0.instr    = retire_o.lane0.instr;
        retire_bundle_o.lane0.rd_wen   = retire_o.lane0.rd_wen;
        retire_bundle_o.lane0.rd       = retire_o.lane0.rd;
        retire_bundle_o.lane0.rd_wdata = retire_o.lane0.rd_wdata;
        retire_bundle_o.lane0.trap     =
            retire_o.lane0.exception_valid || retire_o.lane0.is_mret;

        retire_bundle_o.lane1.valid    = retire_accept_o[1];
        retire_bundle_o.lane1.pc       = retire_o.lane1.pc;
        retire_bundle_o.lane1.instr    = retire_o.lane1.instr;
        retire_bundle_o.lane1.rd_wen   = retire_o.lane1.rd_wen;
        retire_bundle_o.lane1.rd       = retire_o.lane1.rd;
        retire_bundle_o.lane1.rd_wdata = retire_o.lane1.rd_wdata;
        retire_bundle_o.lane1.trap     =
            retire_o.lane1.exception_valid || retire_o.lane1.is_mret;

        retire_count_d = 2'd0;
        if (retire_accept_o[0])
            retire_count_d = retire_accept_o[1] ? 2'd2 : 2'd1;
        retire_fire_d = (retire_count_d != 0);
        retire_terminal_d =
            retire_fire_d &&
            (retire_bundle_o.lane0.trap || retire_bundle_o.lane1.trap ||
             retire_flush_i);

        // A pending execution result is live only while its exact-generation
        // ROB entry survives every recovery action accepted this cycle.  A
        // terminal retirement flushes the whole speculative window; a branch
        // recovery preserves the recovery entry and all older entries.
        tag_live_query_distance_d =
            tag_live_query_i[ROB_INDEX_WIDTH-1:0] - head_index_q;
        tag_live_query_o = tag_live_query_valid_i &&
            !flush_i && !retire_terminal_d &&
            entries_q[tag_live_query_i[ROB_INDEX_WIDTH-1:0]].valid &&
            (entries_q[tag_live_query_i[ROB_INDEX_WIDTH-1:0]].tag ==
             tag_live_query_i);
        if (tag_live_query_o && recover_accept_o &&
            (tag_live_query_distance_d > recover_distance_d))
            tag_live_query_o = 1'b0;

        recover_map_valid_o = '0;
        recover_map_phy_o = '0;
        recover_live_phy_o = '0;
        if (recover_accept_o) begin
            for (int recover_age = 0;
                 recover_age < ROB_ENTRY_NUM;
                 recover_age = recover_age + 1) begin
                if ((recover_age <= int'(recover_distance_d)) &&
                    entries_q[head_index_q + ROB_INDEX_WIDTH'(recover_age)].valid &&
                    entries_q[head_index_q + ROB_INDEX_WIDTH'(recover_age)].rd_wen) begin
                    recover_map_valid_o[
                        entries_q[head_index_q + ROB_INDEX_WIDTH'(recover_age)].rd
                    ] = 1'b1;
                    recover_map_phy_o[
                        entries_q[head_index_q + ROB_INDEX_WIDTH'(recover_age)].rd *
                            PHY_REG_WIDTH +: PHY_REG_WIDTH
                    ] = entries_q[
                        head_index_q + ROB_INDEX_WIDTH'(recover_age)
                    ].new_phy_rd;
                    recover_live_phy_o[
                        entries_q[head_index_q + ROB_INDEX_WIDTH'(recover_age)].new_phy_rd
                    ] = 1'b1;
                end
            end
        end

        complete0_phy_o = '0;
        if (complete_accept_o[0])
            complete0_phy_o = entries_q[
                complete_i.lane0.tag[ROB_INDEX_WIDTH-1:0]
            ].new_phy_rd;

        // Flush/terminal retirement discards the live window.  Recovery may
        // still accept completions for the recovery instruction or older
        // entries in the same cycle.
        if (flush_i || retire_terminal_d)
            complete_accept_o = 2'b00;

        available_count_d = ROB_ENTRY_NUM -
                            int'(entry_count_q) +
                            int'(retire_count_d);

        alloc_count_d = 2'd0;
        if (alloc_i.lane0.valid && alloc_ready_o[0])
            alloc_count_d = 2'd1;
        if (alloc_i.lane1.valid && alloc_ready_o[1])
            alloc_count_d = 2'd2;

        valid_entry_count_d = 0;
        for (int entry_i = 0; entry_i < ROB_ENTRY_NUM; entry_i = entry_i + 1) begin
            if (entries_q[entry_i].valid)
                valid_entry_count_d = valid_entry_count_d + 1;
        end
    end

    // Keep capacity/ready independent of alloc_i.  Besides being the natural
    // ready/valid contract, this avoids a false combinational path from
    // dispatch valid back into dispatch ready.
    always_comb begin
        alloc_ready_o = 2'b00;
        if (!flush_i && !recover_valid_i && !retire_terminal_d) begin
            alloc_ready_o[0] = (available_count_d >= 1);
            alloc_ready_o[1] = (available_count_d >= 2);
        end
    end

    // Keep the adjacent EX2 load-order query independent of retirement and
    // all current IQ operand queries. It reads only registered ROB entries.
    always_comb begin
        early_load_query_distance_d =
            early_load_query_tag_i[ROB_INDEX_WIDTH-1:0] - head_index_q;
        early_load_blocked_by_store_o = 1'b0;
        if (early_load_query_valid_i &&
            entries_q[early_load_query_tag_i[ROB_INDEX_WIDTH-1:0]].valid &&
            (entries_q[early_load_query_tag_i[ROB_INDEX_WIDTH-1:0]].tag ==
             early_load_query_tag_i)) begin
            for (int early_store_i = 0;
                 early_store_i < ROB_ENTRY_NUM;
                 early_store_i = early_store_i + 1) begin
                if (entries_q[early_store_i].valid &&
                    entries_q[early_store_i].is_store &&
                    ((ROB_INDEX_WIDTH'(early_store_i) - head_index_q) <
                     early_load_query_distance_d)) begin
                    if (!entries_q[early_store_i].store_addr_valid ||
                        (!entries_q[early_store_i].exception_valid &&
                         (!early_load_query_is_dram_i ||
                          entries_q[early_store_i].is_mmio ||
                         (entries_q[early_store_i].store_addr[31:2] ==
                          early_load_query_addr_i[31:2]) &&
                         (|(entries_q[early_store_i].store_be &
                            early_load_query_be_i)))))
                        early_load_blocked_by_store_o = 1'b1;
                end
            end
        end
    end

    // Exact-tag replay is intentionally isolated from the main ROB control
    // block. It depends only on registered entry state and the completion
    // lanes, so an EX1 operand query cannot inherit retirement/recovery logic.
    always_comb begin
        tag_query_complete0_accept = complete_i.lane0.valid &&
            entries_q[complete_i.lane0.tag[ROB_INDEX_WIDTH-1:0]].valid &&
            !entries_q[complete_i.lane0.tag[ROB_INDEX_WIDTH-1:0]].ready &&
            (entries_q[complete_i.lane0.tag[ROB_INDEX_WIDTH-1:0]].tag ==
             complete_i.lane0.tag);
        tag_query_complete1_accept = complete_i.lane1.valid &&
            entries_q[complete_i.lane1.tag[ROB_INDEX_WIDTH-1:0]].valid &&
            !entries_q[complete_i.lane1.tag[ROB_INDEX_WIDTH-1:0]].ready &&
            (entries_q[complete_i.lane1.tag[ROB_INDEX_WIDTH-1:0]].tag ==
             complete_i.lane1.tag);

        src1_tag_ready_o = 1'b0;
        src1_tag_value_o = 32'd0;
        if (src1_tag_query_valid_i &&
            entries_q[src1_tag_query_i[ROB_INDEX_WIDTH-1:0]].valid &&
            (entries_q[src1_tag_query_i[ROB_INDEX_WIDTH-1:0]].tag ==
             src1_tag_query_i) &&
            entries_q[src1_tag_query_i[ROB_INDEX_WIDTH-1:0]].ready &&
            !entries_q[src1_tag_query_i[ROB_INDEX_WIDTH-1:0]].exception_valid) begin
            src1_tag_ready_o = 1'b1;
            src1_tag_value_o =
                entries_q[src1_tag_query_i[ROB_INDEX_WIDTH-1:0]].rd_wdata;
        end
        if (src1_tag_query_valid_i && tag_query_complete0_accept &&
            (complete_i.lane0.tag == src1_tag_query_i) &&
            !complete_i.lane0.exception_valid) begin
            src1_tag_ready_o = 1'b1;
            src1_tag_value_o = complete_i.lane0.rd_wdata;
        end
        if (src1_tag_query_valid_i && tag_query_complete1_accept &&
            (complete_i.lane1.tag == src1_tag_query_i) &&
            !complete_i.lane1.exception_valid) begin
            src1_tag_ready_o = 1'b1;
            src1_tag_value_o = complete_i.lane1.rd_wdata;
        end

        src2_tag_ready_o = 1'b0;
        src2_tag_value_o = 32'd0;
        if (src2_tag_query_valid_i &&
            entries_q[src2_tag_query_i[ROB_INDEX_WIDTH-1:0]].valid &&
            (entries_q[src2_tag_query_i[ROB_INDEX_WIDTH-1:0]].tag ==
             src2_tag_query_i) &&
            entries_q[src2_tag_query_i[ROB_INDEX_WIDTH-1:0]].ready &&
            !entries_q[src2_tag_query_i[ROB_INDEX_WIDTH-1:0]].exception_valid) begin
            src2_tag_ready_o = 1'b1;
            src2_tag_value_o =
                entries_q[src2_tag_query_i[ROB_INDEX_WIDTH-1:0]].rd_wdata;
        end
        if (src2_tag_query_valid_i && tag_query_complete0_accept &&
            (complete_i.lane0.tag == src2_tag_query_i) &&
            !complete_i.lane0.exception_valid) begin
            src2_tag_ready_o = 1'b1;
            src2_tag_value_o = complete_i.lane0.rd_wdata;
        end
        if (src2_tag_query_valid_i && tag_query_complete1_accept &&
            (complete_i.lane1.tag == src2_tag_query_i) &&
            !complete_i.lane1.exception_valid) begin
            src2_tag_ready_o = 1'b1;
            src2_tag_value_o = complete_i.lane1.rd_wdata;
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            head_index_q  <= '0;
            tail_index_q  <= '0;
            entry_count_q <= '0;
            for (int entry_i = 0; entry_i < ROB_ENTRY_NUM; entry_i = entry_i + 1) begin
                entries_q[entry_i] <= '0;
                slot_generation_q[entry_i] <= '0;
            end
        end else if (flush_i) begin
            // retire_o remains visible during the flush cycle.  External
            // architectural state consumes those ready older lanes at this
            // edge; the ROB then starts empty at the following slot.
            head_index_q  <= head_index_q +
                             ROB_INDEX_WIDTH'(retire_count_d);
            tail_index_q  <= head_index_q +
                             ROB_INDEX_WIDTH'(retire_count_d);
            entry_count_q <= '0;
            for (int entry_i = 0; entry_i < ROB_ENTRY_NUM; entry_i = entry_i + 1)
                entries_q[entry_i] <= '0;
        end else if (retire_terminal_d) begin
            head_index_q <= head_index_q + ROB_INDEX_WIDTH'(retire_count_d);
            tail_index_q <= head_index_q + ROB_INDEX_WIDTH'(retire_count_d);
            entry_count_q <= '0;
            for (int entry_i = 0; entry_i < ROB_ENTRY_NUM; entry_i = entry_i + 1)
                entries_q[entry_i] <= '0;
        end else if (recover_valid_i) begin
            if (recover_accept_o) begin
                if (complete_accept_o[0])
                    write_completion(complete_i.lane0);
                if (complete_accept_o[1])
                    write_completion(complete_i.lane1);
                for (int entry_i = 0; entry_i < ROB_ENTRY_NUM; entry_i = entry_i + 1) begin
                    if (entries_q[entry_i].valid &&
                        ((ROB_INDEX_WIDTH'(entry_i) - head_index_q) >
                         recover_distance_d))
                        entries_q[entry_i] <= '0;
                end
                tail_index_q  <= recover_tag_i[ROB_INDEX_WIDTH-1:0] +
                                 ROB_INDEX_WIDTH'(1);
                entry_count_q <= recover_keep_count_d;
            end
        end else begin
            if (complete_accept_o[0])
                write_completion(complete_i.lane0);
            if (complete_accept_o[1])
                write_completion(complete_i.lane1);

            if (store_meta_accept_o) begin
                entries_q[store_meta_tag_i[ROB_INDEX_WIDTH-1:0]].store_addr_valid
                    <= 1'b1;
                entries_q[store_meta_tag_i[ROB_INDEX_WIDTH-1:0]].store_addr
                    <= store_meta_addr_i;
                entries_q[store_meta_tag_i[ROB_INDEX_WIDTH-1:0]].store_wdata
                    <= store_meta_wdata_i;
                entries_q[store_meta_tag_i[ROB_INDEX_WIDTH-1:0]].store_be
                    <= store_meta_be_i;
                entries_q[store_meta_tag_i[ROB_INDEX_WIDTH-1:0]].is_mmio
                    <= store_meta_is_mmio_i;
            end

            if (retire_count_d >= 1)
                entries_q[head_index_d] <= '0;
            if (retire_count_d == 2)
                entries_q[next_head_index_d] <= '0;

            if (alloc_count_d >= 1)
                entries_q[tail_index_d]
                    <= make_entry(alloc_i.lane0, alloc_tag0_o);
            if (alloc_count_d == 2)
                entries_q[next_tail_index_d]
                    <= make_entry(alloc_i.lane1, alloc_tag1_o);

            if (alloc_count_d >= 1)
                slot_generation_q[tail_index_d]
                    <= alloc_tag0_o[ROB_TAG_WIDTH-1:ROB_INDEX_WIDTH];
            if (alloc_count_d == 2)
                slot_generation_q[next_tail_index_d]
                    <= alloc_tag1_o[ROB_TAG_WIDTH-1:ROB_INDEX_WIDTH];

            head_index_q  <= head_index_q + ROB_INDEX_WIDTH'(retire_count_d);
            tail_index_q  <= tail_index_q + ROB_INDEX_WIDTH'(alloc_count_d);
            entry_count_q <= entry_count_q -
                             ROB_COUNT_WIDTH'(retire_count_d) +
                             ROB_COUNT_WIDTH'(alloc_count_d);
        end
    end

`ifndef SYNTHESIS
    initial begin
        if ((ROB_ENTRY_NUM < 2) ||
            ((ROB_ENTRY_NUM & (ROB_ENTRY_NUM - 1)) != 0))
            $fatal(1, "ROB_ENTRY_NUM must be a power of two and at least two");
    end

    always_ff @(posedge clk) begin
        if (!rst) begin
            if (alloc_i.lane1.valid && !alloc_i.lane0.valid)
                $fatal(1, "ROB allocation lane hole");
            if (complete_i.lane0.valid && complete_i.lane1.valid &&
                (complete_i.lane0.tag == complete_i.lane1.tag))
                $fatal(1, "ROB duplicate completion tag");
            if (recover_valid_i && !flush_i && !recover_accept_o)
                $fatal(1, "ROB recovery tag is not live");
            if (retire_capacity_i > 2'd2)
                $fatal(1, "ROB retirement capacity exceeds two lanes");
            if (entry_count_q > ROB_COUNT_WIDTH'(ROB_ENTRY_NUM))
                $fatal(1,
                       "ROB entry count overflow count=%0d head=%0d tail=%0d alloc=%0d retire=%0d recover=%0b flush=%0b",
                       entry_count_q, head_index_q, tail_index_q,
                       alloc_count_d, retire_count_d,
                       recover_valid_i, flush_i);
            if ((tail_index_q - head_index_q) !=
                entry_count_q[ROB_INDEX_WIDTH-1:0])
                $fatal(1, "ROB pointer/count invariant failed");
            if (valid_entry_count_d != int'(entry_count_q))
                $fatal(1, "ROB valid/count invariant failed");
            if (retire_o.lane1.valid && !retire_o.lane0.valid)
                $fatal(1, "ROB retirement lane hole");
            if (retire_bundle_o.lane0.trap && retire_o.lane1.valid)
                $fatal(1, "ROB retired younger instruction after older trap/mret");
            if (flush_i &&
                (ROB_COUNT_WIDTH'(retire_count_d) < entry_count_q) &&
                entries_q[
                    head_index_q + ROB_INDEX_WIDTH'(retire_count_d)
                ].valid &&
                entries_q[
                    head_index_q + ROB_INDEX_WIDTH'(retire_count_d)
                ].ready)
                $fatal(1, "ROB flush discarded a ready head entry");
        end
    end
`endif

endmodule
