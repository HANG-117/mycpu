module rob (
    input  logic                             clk,
    input  logic                             rst,
    input  logic                             flush_i,

    input  cpu_rob_pkg::rob_alloc_bundle_t   alloc_i,
    output logic [1:0]                       alloc_ready_o,
    output cpu_rob_pkg::rob_tag_t            alloc_tag0_o,
    output cpu_rob_pkg::rob_tag_t            alloc_tag1_o,

    input  cpu_rob_pkg::rob_complete_bundle_t complete_i,
    output logic [1:0]                        complete_accept_o,

    // recover_tag_i 对应的指令及所有更老指令保留，更年轻项全部取消。
    input  logic                              recover_valid_i,
    input  cpu_rob_pkg::rob_tag_t             recover_tag_i,
    output logic                              recover_accept_o,

    // 本拍架构端最多可接受 0/1/2 条。retire_o 是稳定 offer，
    // retire_accept_o 才表示真正推进 head 的 retirement fire。
    input  logic [1:0]                        retire_capacity_i,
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

    rob_entry_t entries_q [0:ROB_ENTRY_NUM-1];
    logic [ROB_GENERATION_WIDTH-1:0] slot_generation_q [0:ROB_ENTRY_NUM-1];
    logic [ROB_INDEX_WIDTH-1:0] head_index_q;
    logic [ROB_INDEX_WIDTH-1:0] tail_index_q;
    logic [ROB_COUNT_WIDTH-1:0] entry_count_q;

    logic [1:0] retire_count_d;
    logic [1:0] alloc_count_d;
    logic       retire_terminal_d;
    logic       retire_fire_d;
    logic [ROB_COUNT_WIDTH-1:0] recover_keep_count_d;
    logic [ROB_INDEX_WIDTH-1:0] head_index_d;
    logic [ROB_INDEX_WIDTH-1:0] next_head_index_d;
    logic [ROB_INDEX_WIDTH-1:0] tail_index_d;
    logic [ROB_INDEX_WIDTH-1:0] next_tail_index_d;
    logic [ROB_INDEX_WIDTH-1:0] recover_distance_d;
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
        // flush_i means "retire every already-ready older head entry on this
        // edge, then discard the remaining window".  This is required while
        // the legacy WB trap boundary is being migrated: an exception or
        // interrupt in WB must not erase older completed GPR results.
        if (!recover_valid_i && (entry_count_q != 0) &&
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

        retire_accept_o = 2'b00;
        if ((retire_capacity_i >= 2'd1) && retire_o.lane0.valid) begin
            retire_accept_o[0] = 1'b1;
            if ((retire_capacity_i >= 2'd2) && retire_o.lane1.valid)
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
            (retire_bundle_o.lane0.trap || retire_bundle_o.lane1.trap);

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
        end else if (retire_terminal_d) begin
            head_index_q <= head_index_q + ROB_INDEX_WIDTH'(retire_count_d);
            tail_index_q <= head_index_q + ROB_INDEX_WIDTH'(retire_count_d);
            entry_count_q <= '0;
            for (int entry_i = 0; entry_i < ROB_ENTRY_NUM; entry_i = entry_i + 1)
                entries_q[entry_i] <= '0;
        end else begin
            if (complete_accept_o[0])
                write_completion(complete_i.lane0);
            if (complete_accept_o[1])
                write_completion(complete_i.lane1);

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
