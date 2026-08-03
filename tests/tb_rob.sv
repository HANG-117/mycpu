`timescale 1ns/1ps

import cpu_rob_pkg::*;
import cpu_retire_pkg::*;

module tb_rob;

    logic clk = 1'b0;
    logic rst = 1'b1;
    logic flush;
    logic retire_flush;
    always #5 clk = ~clk;

    rob_alloc_bundle_t alloc;
    logic [1:0] alloc_ready;
    rob_tag_t alloc_tag0;
    rob_tag_t alloc_tag1;

    rob_complete_bundle_t complete;
    logic [1:0] complete_accept;
    logic store_meta_valid;
    rob_tag_t store_meta_tag;
    logic [31:0] store_meta_addr;
    logic [31:0] store_meta_wdata;
    logic [3:0] store_meta_be;
    logic store_meta_is_mmio;
    logic store_meta_accept;

    logic recover_valid;
    rob_tag_t recover_tag;
    logic recover_accept;

    logic [1:0] retire_capacity;
    logic retire_store_ready;
    rob_tag_t retire_store_done_tag;
    logic load_query_valid;
    rob_tag_t load_query_tag;
    logic [31:0] load_query_addr;
    logic [3:0] load_query_be;
    logic load_query_is_dram;
    logic load_blocked_by_store;
    logic load_forward_valid;
    logic [31:0] load_forward_data;
    logic early_load_query_valid;
    rob_tag_t early_load_query_tag;
    logic [31:0] early_load_query_addr;
    logic [3:0] early_load_query_be;
    logic early_load_query_is_dram;
    logic early_load_blocked_by_store;
    logic [4:0] src1_query;
    logic [4:0] src2_query;
    logic src1_bypass_valid;
    logic [31:0] src1_bypass_value;
    logic src1_pending;
    logic src1_producer_valid;
    rob_tag_t src1_producer_tag;
    logic src2_bypass_valid;
    logic [31:0] src2_bypass_value;
    logic src2_pending;
    logic src2_producer_valid;
    rob_tag_t src2_producer_tag;
    logic src1_tag_query_valid;
    rob_tag_t src1_tag_query;
    logic src1_tag_ready;
    logic [31:0] src1_tag_value;
    logic src2_tag_query_valid;
    rob_tag_t src2_tag_query;
    logic src2_tag_ready;
    logic [31:0] src2_tag_value;
    logic csr_query_valid;
    rob_tag_t csr_query_tag;
    logic [11:0] csr_query_addr;
    logic csr_bypass_valid;
    logic [31:0] csr_bypass_value;
    logic tag_live_query_valid;
    rob_tag_t tag_live_query;
    logic tag_live_query_live;
    logic [31:0] recover_map_valid;
    logic [32*PHY_REG_WIDTH-1:0] recover_map_phy;
    logic [PHY_REG_NUM-1:0] recover_live_phy;
    phy_reg_t complete0_phy;
    logic [1:0] retire_accept;
    rob_retire_bundle_t retire;
    retire_bundle_t retire_arch;

    logic empty;
    logic full;
    logic [ROB_COUNT_WIDTH-1:0] entry_count;
    rob_tag_t head_tag;

    rob dut (
        .clk(clk),
        .rst(rst),
        .flush_i(flush),
        .retire_flush_i(retire_flush),
        .alloc_i(alloc),
        .alloc_ready_o(alloc_ready),
        .alloc_tag0_o(alloc_tag0),
        .alloc_tag1_o(alloc_tag1),
        .complete_i(complete),
        .complete_accept_o(complete_accept),
        .store_meta_valid_i(store_meta_valid),
        .store_meta_tag_i(store_meta_tag),
        .store_meta_addr_i(store_meta_addr),
        .store_meta_wdata_i(store_meta_wdata),
        .store_meta_be_i(store_meta_be),
        .store_meta_is_mmio_i(store_meta_is_mmio),
        .store_meta_accept_o(store_meta_accept),
        .recover_valid_i(recover_valid),
        .recover_tag_i(recover_tag),
        .recover_accept_o(recover_accept),
        .retire_capacity_i(retire_capacity),
        .retire_store_ready_i(retire_store_ready),
        .retire_store_done_tag_i(retire_store_done_tag),
        .load_query_valid_i(load_query_valid),
        .load_query_tag_i(load_query_tag),
        .load_query_addr_i(load_query_addr),
        .load_query_be_i(load_query_be),
        .load_query_is_dram_i(load_query_is_dram),
        .load_blocked_by_store_o(load_blocked_by_store),
        .load_forward_valid_o(load_forward_valid),
        .load_forward_data_o(load_forward_data),
        .early_load_query_valid_i(early_load_query_valid),
        .early_load_query_tag_i(early_load_query_tag),
        .early_load_query_addr_i(early_load_query_addr),
        .early_load_query_be_i(early_load_query_be),
        .early_load_query_is_dram_i(early_load_query_is_dram),
        .early_load_blocked_by_store_o(early_load_blocked_by_store),
        .src1_query_i(src1_query),
        .src2_query_i(src2_query),
        .src1_bypass_valid_o(src1_bypass_valid),
        .src1_bypass_value_o(src1_bypass_value),
        .src1_pending_o(src1_pending),
        .src1_producer_valid_o(src1_producer_valid),
        .src1_producer_tag_o(src1_producer_tag),
        .src2_bypass_valid_o(src2_bypass_valid),
        .src2_bypass_value_o(src2_bypass_value),
        .src2_pending_o(src2_pending),
        .src2_producer_valid_o(src2_producer_valid),
        .src2_producer_tag_o(src2_producer_tag),
        .src1_tag_query_valid_i(src1_tag_query_valid),
        .src1_tag_query_i(src1_tag_query),
        .src1_tag_ready_o(src1_tag_ready),
        .src1_tag_value_o(src1_tag_value),
        .src2_tag_query_valid_i(src2_tag_query_valid),
        .src2_tag_query_i(src2_tag_query),
        .src2_tag_ready_o(src2_tag_ready),
        .src2_tag_value_o(src2_tag_value),
        .csr_query_valid_i(csr_query_valid),
        .csr_query_tag_i(csr_query_tag),
        .csr_query_addr_i(csr_query_addr),
        .csr_bypass_valid_o(csr_bypass_valid),
        .csr_bypass_value_o(csr_bypass_value),
        .tag_live_query_valid_i(tag_live_query_valid),
        .tag_live_query_i(tag_live_query),
        .tag_live_query_o(tag_live_query_live),
        .recover_map_valid_o(recover_map_valid),
        .recover_map_phy_o(recover_map_phy),
        .recover_live_phy_o(recover_live_phy),
        .complete0_phy_o(complete0_phy),
        .retire_accept_o(retire_accept),
        .retire_o(retire),
        .retire_bundle_o(retire_arch),
        .empty_o(empty),
        .full_o(full),
        .entry_count_o(entry_count),
        .head_tag_o(head_tag)
    );

    task automatic reset_dut;
        begin
            @(negedge clk);
            rst           = 1'b1;
            flush         = 1'b0;
            retire_flush  = 1'b0;
            alloc         = '0;
            complete      = '0;
            store_meta_valid = 1'b0;
            store_meta_tag = '0;
            store_meta_addr = 32'd0;
            store_meta_wdata = 32'd0;
            store_meta_be = 4'b0000;
            store_meta_is_mmio = 1'b0;
            recover_valid = 1'b0;
            recover_tag   = '0;
            retire_capacity = 2'd2;
            retire_store_ready = 1'b1;
            retire_store_done_tag = '0;
            load_query_valid = 1'b0;
            load_query_tag = '0;
            load_query_addr = 32'd0;
            load_query_be = 4'b1111;
            load_query_is_dram = 1'b1;
            early_load_query_valid = 1'b0;
            tag_live_query_valid = 1'b0;
            tag_live_query = '0;
            early_load_query_tag = '0;
            early_load_query_addr = 32'd0;
            early_load_query_be = 4'b1111;
            early_load_query_is_dram = 1'b1;
            src1_query = 5'd0;
            src2_query = 5'd0;
            src1_tag_query_valid = 1'b0;
            src1_tag_query = '0;
            src2_tag_query_valid = 1'b0;
            src2_tag_query = '0;
            csr_query_valid = 1'b0;
            csr_query_tag = '0;
            csr_query_addr = 12'd0;
            repeat (2) @(posedge clk);
            @(negedge clk);
            rst = 1'b0;
            #1;
            if (!empty || full || entry_count != 0)
                $fatal(1, "ROB reset state is not empty");
        end
    endtask

    task automatic allocate_lanes(
        input  integer   lane_count,
        input  logic [31:0] pc0,
        input  logic [31:0] pc1,
        output rob_tag_t tag0,
        output rob_tag_t tag1
    );
        begin
            @(negedge clk);
            alloc = '0;
            alloc.lane0.valid = (lane_count >= 1);
            alloc.lane0.pc    = pc0;
            alloc.lane0.instr = 32'h0000_0013;
            alloc.lane0.rd_wen = 1'b1;
            alloc.lane0.rd     = pc0[6:2];
            alloc.lane1.valid = (lane_count == 2);
            alloc.lane1.pc    = pc1;
            alloc.lane1.instr = 32'h0010_0093;
            alloc.lane1.rd_wen = 1'b1;
            alloc.lane1.rd     = pc1[6:2];
            #1;
            if ((lane_count >= 1) && !alloc_ready[0])
                $fatal(1, "ROB unexpectedly rejected lane0 allocation");
            if ((lane_count == 2) && !alloc_ready[1])
                $fatal(1, "ROB unexpectedly rejected lane1 allocation");
            tag0 = alloc_tag0;
            tag1 = alloc_tag1;
            @(posedge clk);
            #1;
            alloc = '0;
        end
    endtask

    task automatic complete_one(
        input rob_tag_t tag,
        input logic [31:0] value,
        input logic exception_valid,
        input logic expect_accept
    );
        begin
            @(negedge clk);
            complete = '0;
            complete.lane0.valid = 1'b1;
            complete.lane0.tag = tag;
            complete.lane0.rd_wdata = value;
            complete.lane0.exception_valid = exception_valid;
            complete.lane0.exception_cause = 32'd2;
            complete.lane0.exception_tval = 32'hdead_0000 |
                                             {16'b0, value[15:0]};
            #1;
            if (complete_accept[0] !== expect_accept)
                $fatal(1, "completion accept mismatch tag=%0h got=%0b expected=%0b",
                       tag, complete_accept[0], expect_accept);
            @(posedge clk);
            #1;
            complete = '0;
        end
    endtask

    task automatic complete_two(
        input rob_tag_t tag0,
        input rob_tag_t tag1,
        input logic [31:0] value0,
        input logic [31:0] value1,
        input logic exception0,
        input logic exception1
    );
        begin
            @(negedge clk);
            complete = '0;
            complete.lane0.valid = 1'b1;
            complete.lane0.tag = tag0;
            complete.lane0.rd_wdata = value0;
            complete.lane0.exception_valid = exception0;
            complete.lane0.exception_cause = 32'd2;
            complete.lane0.exception_tval = 32'ha000_0000 |
                                             {16'b0, value0[15:0]};
            complete.lane1.valid = 1'b1;
            complete.lane1.tag = tag1;
            complete.lane1.rd_wdata = value1;
            complete.lane1.exception_valid = exception1;
            complete.lane1.exception_cause = 32'd3;
            complete.lane1.exception_tval = 32'hb000_0000 |
                                             {16'b0, value1[15:0]};
            #1;
            if (complete_accept != 2'b11)
                $fatal(1, "ROB rejected live dual completion");
            @(posedge clk);
            #1;
            complete = '0;
        end
    endtask

    task automatic expect_retire_one(
        input logic [31:0] pc0,
        input logic [31:0] value0,
        input logic trap0
    );
        begin
            @(negedge clk);
            #1;
            if (!retire.lane0.valid || retire.lane1.valid)
                $fatal(1, "expected exactly one retirement");
            if (retire.lane0.pc !== pc0 ||
                retire.lane0.rd_wdata !== value0 ||
                retire_arch.lane0.trap !== trap0)
                $fatal(1, "lane0 retirement payload mismatch");
            @(posedge clk);
            #1;
        end
    endtask

    task automatic expect_retire_two(
        input logic [31:0] pc0,
        input logic [31:0] pc1,
        input logic [31:0] value0,
        input logic [31:0] value1,
        input logic trap0,
        input logic trap1
    );
        begin
            @(negedge clk);
            #1;
            if (!retire.lane0.valid || !retire.lane1.valid)
                $fatal(1,
                       "expected two retirements pc0=0x%08h pc1=0x%08h got_valid=%b count=%0d head_tag=0x%0h",
                       pc0, pc1, {retire.lane1.valid, retire.lane0.valid},
                       entry_count, head_tag);
            if (retire.lane0.pc !== pc0 || retire.lane1.pc !== pc1 ||
                retire.lane0.rd_wdata !== value0 ||
                retire.lane1.rd_wdata !== value1 ||
                retire_arch.lane0.trap !== trap0 ||
                retire_arch.lane1.trap !== trap1)
                $fatal(1, "dual retirement order/payload mismatch");
            @(posedge clk);
            #1;
        end
    endtask

    task automatic recover_to(input rob_tag_t tag);
        begin
            @(negedge clk);
            recover_tag = tag;
            recover_valid = 1'b1;
            #1;
            if (!recover_accept)
                $fatal(1, "ROB rejected live recovery tag");
            if (retire.lane0.valid || retire.lane1.valid)
                $fatal(1, "ROB retired while recovery had priority");
            @(posedge clk);
            #1;
            recover_valid = 1'b0;
            recover_tag = '0;
        end
    endtask

    task automatic recover_with_completion(
        input rob_tag_t recovery_tag,
        input rob_tag_t completion_tag,
        input logic [31:0] completion_value
    );
        begin
            @(negedge clk);
            recover_tag = recovery_tag;
            recover_valid = 1'b1;
            complete = '0;
            complete.lane0.valid = 1'b1;
            complete.lane0.tag = completion_tag;
            complete.lane0.rd_wdata = completion_value;
            #1;
            if (!recover_accept || !complete_accept[0])
                $fatal(1, "recovery did not accept retained older completion");
            @(posedge clk);
            #1;
            recover_valid = 1'b0;
            recover_tag = '0;
            complete = '0;
        end
    endtask

    rob_tag_t tag_a;
    rob_tag_t tag_b;
    rob_tag_t tag_c;
    rob_tag_t tag_d;
    rob_tag_t tag_e;
    rob_tag_t unused_tag;
    rob_tag_t fill_tags [0:15];

    initial begin
        flush         = 1'b0;
        retire_flush  = 1'b0;
        alloc         = '0;
        complete      = '0;
        store_meta_valid = 1'b0;
        store_meta_tag = '0;
        store_meta_addr = 32'd0;
        store_meta_wdata = 32'd0;
        store_meta_be = 4'b0000;
        store_meta_is_mmio = 1'b0;
        recover_valid = 1'b0;
        recover_tag   = '0;
        retire_capacity = 2'd2;

        // Out-of-order completion must not change in-order retirement.
        reset_dut();
        allocate_lanes(2, 32'h8000_0000, 32'h8000_0004, tag_a, tag_b);
        complete_one(tag_b, 32'hbbbb_0002, 1'b0, 1'b1);
        #1;
        if (retire.lane0.valid)
            $fatal(1, "younger completion bypassed unready ROB head");
        complete_one(tag_a, 32'haaaa_0001, 1'b0, 1'b1);
        expect_retire_two(
            32'h8000_0000, 32'h8000_0004,
            32'haaaa_0001, 32'hbbbb_0002, 1'b0, 1'b0
        );
        if (!empty)
            $fatal(1, "ROB did not become empty after dual retirement");

        // Offer and fire are distinct.  With capacity zero both ready lanes
        // remain visible but neither is consumed; capacity one consumes only
        // the older lane.  A ready entry must reject duplicate completion.
        reset_dut();
        retire_capacity = 2'd0;
        allocate_lanes(2, 32'h8000_0080, 32'h8000_0084, tag_a, tag_b);
        complete_two(
            tag_a, tag_b, 32'haaaa_0008, 32'hbbbb_0008, 1'b0, 1'b0
        );
        complete_one(tag_a, 32'haaaa_bad8, 1'b0, 1'b0);
        @(negedge clk);
        #1;
        if (!retire.lane0.valid || !retire.lane1.valid ||
            retire_accept != 2'b00 || retire_arch.lane0.valid ||
            retire_arch.lane1.valid)
            $fatal(1, "ROB offer advanced with zero retirement capacity");
        retire_capacity = 2'd1;
        #1;
        if (retire_accept != 2'b01 || !retire_arch.lane0.valid ||
            retire_arch.lane1.valid)
            $fatal(1, "single retirement capacity did not accept only lane0");
        @(posedge clk);
        #1;
        expect_retire_one(32'h8000_0084, 32'hbbbb_0008, 1'b0);
        if (!empty)
            $fatal(1, "capacity-limited retirement did not drain ROB");

        // rd=x0 is normalized inside the ROB even if a future dispatch source
        // forgets to suppress its write enable.
        reset_dut();
        @(negedge clk);
        alloc = '0;
        alloc.lane0.valid = 1'b1;
        alloc.lane0.pc = 32'h8000_00c0;
        alloc.lane0.instr = 32'h0010_0013;
        alloc.lane0.rd_wen = 1'b1;
        alloc.lane0.rd = 5'd0;
        #1;
        tag_a = alloc_tag0;
        @(posedge clk);
        #1;
        alloc = '0;
        complete_one(tag_a, 32'hffff_ffff, 1'b0, 1'b1);
        @(negedge clk);
        #1;
        if (!retire.lane0.valid || retire.lane0.rd_wen)
            $fatal(1, "ROB exposed an architectural write to x0");
        @(posedge clk);
        #1;

        // Selective recovery keeps the recovery instruction and older entries.
        // A reallocated slot must receive a new generation tag so a late
        // completion from the squashed instruction is rejected.
        reset_dut();
        allocate_lanes(2, 32'h8000_0100, 32'h8000_0104, tag_a, tag_b);
        allocate_lanes(2, 32'h8000_0108, 32'h8000_010c, tag_c, tag_d);
        retire_capacity = 2'd0;
        @(negedge clk);
        tag_live_query_valid = 1'b1;
        tag_live_query = tag_c;
        #1;
        if (!tag_live_query_live)
            $fatal(1, "live completion tag was not reported live");
        recover_valid = 1'b1;
        recover_tag = tag_b;
        #1;
        if (tag_live_query_live)
            $fatal(1, "same-cycle recovery did not kill younger completion tag");
        tag_live_query = tag_b;
        #1;
        if (!tag_live_query_live)
            $fatal(1, "recovery instruction tag was incorrectly killed");
        recover_valid = 1'b0;
        recover_tag = '0;
        tag_live_query_valid = 1'b0;
        recover_with_completion(tag_b, tag_a, 32'haaaa_0011);
        if (entry_count != 2)
            $fatal(1, "selective recovery kept the wrong entry count");
        complete_one(tag_c, 32'hcccc_0003, 1'b0, 1'b0);
        allocate_lanes(1, 32'h8000_0110, 32'b0, tag_e, unused_tag);
        if (tag_e[ROB_INDEX_WIDTH-1:0] !=
            tag_c[ROB_INDEX_WIDTH-1:0] || tag_e == tag_c)
            $fatal(1, "reused slot did not advance its generation tag");
        complete_one(tag_c, 32'hcccc_bad0, 1'b0, 1'b0);
        complete_one(tag_b, 32'hbbbb_0012, 1'b0, 1'b1);
        retire_capacity = 2'd2;
        expect_retire_two(
            32'h8000_0100, 32'h8000_0104,
            32'haaaa_0011, 32'hbbbb_0012, 1'b0, 1'b0
        );
        complete_one(tag_e, 32'heeee_0015, 1'b0, 1'b1);
        expect_retire_one(32'h8000_0110, 32'heeee_0015, 1'b0);

        // The rename recovery scan must preserve every surviving physical
        // destination, including p32 hidden by a younger surviving x5 WAW.
        // It must expose only the youngest surviving mapping per architectural
        // register and exclude the x5 writer younger than the recovery tag.
        reset_dut();
        retire_capacity = 2'd0;
        @(negedge clk);
        alloc = '0;
        alloc.lane0.valid = 1'b1;
        alloc.lane0.pc = 32'h8000_0180;
        alloc.lane0.rd_wen = 1'b1;
        alloc.lane0.rd = 5'd5;
        alloc.lane0.new_phy_rd = phy_reg_t'(32);
        alloc.lane0.old_phy_rd = phy_reg_t'(5);
        alloc.lane1.valid = 1'b1;
        alloc.lane1.pc = 32'h8000_0184;
        alloc.lane1.rd_wen = 1'b1;
        alloc.lane1.rd = 5'd5;
        alloc.lane1.new_phy_rd = phy_reg_t'(33);
        alloc.lane1.old_phy_rd = phy_reg_t'(32);
        #1;
        tag_a = alloc_tag0;
        tag_b = alloc_tag1;
        @(posedge clk);
        #1;
        @(negedge clk);
        alloc = '0;
        alloc.lane0.valid = 1'b1;
        alloc.lane0.pc = 32'h8000_0188;
        alloc.lane0.rd_wen = 1'b1;
        alloc.lane0.rd = 5'd6;
        alloc.lane0.new_phy_rd = phy_reg_t'(34);
        alloc.lane0.old_phy_rd = phy_reg_t'(6);
        alloc.lane1.valid = 1'b1;
        alloc.lane1.pc = 32'h8000_018c;
        alloc.lane1.rd_wen = 1'b1;
        alloc.lane1.rd = 5'd5;
        alloc.lane1.new_phy_rd = phy_reg_t'(35);
        alloc.lane1.old_phy_rd = phy_reg_t'(33);
        #1;
        tag_c = alloc_tag0;
        tag_d = alloc_tag1;
        @(posedge clk);
        #1;
        alloc = '0;
        @(negedge clk);
        recover_valid = 1'b1;
        recover_tag = tag_c;
        complete = '0;
        complete.lane0.valid = 1'b1;
        complete.lane0.tag = tag_a;
        complete.lane0.rd_wdata = 32'h1234_5678;
        #1;
        if (!recover_accept || !complete_accept[0] ||
            complete0_phy != phy_reg_t'(32))
            $fatal(1, "ROB did not expose the accepted completion physical destination");
        if (!recover_map_valid[5] || !recover_map_valid[6] ||
            recover_map_phy[5*PHY_REG_WIDTH +: PHY_REG_WIDTH] != phy_reg_t'(33) ||
            recover_map_phy[6*PHY_REG_WIDTH +: PHY_REG_WIDTH] != phy_reg_t'(34))
            $fatal(1, "ROB recovery scan returned the wrong youngest mappings");
        if (!recover_live_phy[32] || !recover_live_phy[33] ||
            !recover_live_phy[34] || recover_live_phy[35] ||
            recover_live_phy[0])
            $fatal(1, "ROB recovery scan returned the wrong live physical set");
        @(posedge clk);
        #1;
        recover_valid = 1'b0;
        recover_tag = '0;
        complete = '0;
        if (entry_count != 3)
            $fatal(1, "ROB recovery scan test kept the wrong entry count");

        // A younger exception may retire after one older normal instruction,
        // then all entries younger than the exception are discarded.
        reset_dut();
        allocate_lanes(2, 32'h8000_0200, 32'h8000_0204, tag_a, tag_b);
        allocate_lanes(1, 32'h8000_0208, 32'b0, tag_c, unused_tag);
        complete_two(
            tag_a, tag_b, 32'haaaa_0021, 32'hbbbb_0022, 1'b0, 1'b1
        );
        tag_live_query_valid = 1'b1;
        tag_live_query = tag_c;
        #1;
        if (tag_live_query_live)
            $fatal(1, "terminal retirement did not kill younger live-tag query");
        tag_live_query_valid = 1'b0;
        expect_retire_two(
            32'h8000_0200, 32'h8000_0204,
            32'haaaa_0021, 32'hbbbb_0022, 1'b0, 1'b1
        );
        if (!empty || entry_count != 0)
            $fatal(1, "younger entries survived exception retirement");
        complete_one(tag_c, 32'hcccc_bad1, 1'b0, 1'b0);

        // An exception at lane0 must retire alone.
        reset_dut();
        allocate_lanes(2, 32'h8000_0300, 32'h8000_0304, tag_a, tag_b);
        complete_two(
            tag_a, tag_b, 32'haaaa_0031, 32'hbbbb_0032, 1'b1, 1'b0
        );
        expect_retire_one(32'h8000_0300, 32'haaaa_0031, 1'b1);
        if (!empty)
            $fatal(1, "lane0 exception did not flush younger entry");

        // MRET shares the terminal retirement rule: it is architecturally
        // visible at lane0 and no younger instruction can retire with it.
        reset_dut();
        @(negedge clk);
        alloc = '0;
        alloc.lane0.valid = 1'b1;
        alloc.lane0.pc = 32'h8000_0380;
        alloc.lane0.instr = 32'h3020_0073;
        alloc.lane0.is_mret = 1'b1;
        alloc.lane1.valid = 1'b1;
        alloc.lane1.pc = 32'h8000_0384;
        alloc.lane1.instr = 32'h0000_0013;
        #1;
        if (alloc_ready != 2'b11)
            $fatal(1, "ROB rejected MRET allocation pair");
        tag_a = alloc_tag0;
        tag_b = alloc_tag1;
        @(posedge clk);
        #1;
        alloc = '0;
        complete_two(
            tag_a, tag_b, 32'h0000_0000, 32'hbbbb_0038, 1'b0, 1'b0
        );
        expect_retire_one(32'h8000_0380, 32'h0000_0000, 1'b1);
        if (!empty)
            $fatal(1, "MRET did not flush younger entry");

        // A legacy WB trap/interrupt flush must still expose already-completed
        // older head entries on that edge.  Architectural GPR state consumes
        // these lanes before the remaining window is discarded.
        reset_dut();
        retire_capacity = 2'd0;
        allocate_lanes(2, 32'h8000_03c0, 32'h8000_03c4, tag_a, tag_b);
        allocate_lanes(1, 32'h8000_03c8, 32'b0, tag_c, unused_tag);
        complete_two(
            tag_a, tag_b, 32'haaaa_003c, 32'hbbbb_003c, 1'b0, 1'b0
        );
        @(negedge clk);
        retire_capacity = 2'd2;
        flush = 1'b1;
        #1;
        if (!retire.lane0.valid || !retire.lane1.valid ||
            retire.lane0.tag != tag_a || retire.lane1.tag != tag_b ||
            retire_accept != 2'b11)
            $fatal(1, "flush hid ready older ROB retirement lanes");
        @(posedge clk);
        #1;
        flush = 1'b0;
        if (!empty || entry_count != 0)
            $fatal(1, "flush did not discard the remaining ROB window");
        complete_one(tag_c, 32'hcccc_bad2, 1'b0, 1'b0);

        // An accepted interrupt boundary retires exactly the allowed older
        // lane and discards every younger ROB entry without feeding a trap
        // redirect back into the ROB combinationally.
        reset_dut();
        allocate_lanes(2, 32'h8000_03e0, 32'h8000_03e4, tag_a, tag_b);
        allocate_lanes(1, 32'h8000_03e8, 32'b0, tag_c, unused_tag);
        complete_two(
            tag_a, tag_b, 32'haaaa_003e, 32'hbbbb_003e, 1'b0, 1'b0
        );
        @(negedge clk);
        retire_capacity = 2'd1;
        retire_flush = 1'b1;
        #1;
        if (retire_accept != 2'b01 || retire.lane0.tag != tag_a)
            $fatal(1, "interrupt boundary did not accept exactly the oldest lane");
        @(posedge clk);
        #1;
        retire_flush = 1'b0;
        if (!empty || entry_count != 0)
            $fatal(1, "interrupt boundary did not discard younger ROB entries");
        complete_one(tag_b, 32'hbbbb_bad3, 1'b0, 1'b0);
        complete_one(tag_c, 32'hcccc_bad3, 1'b0, 1'b0);

        // The architectural CSR state has one transition port.  An older CSR
        // therefore accepts alone even with retirement capacity two; the
        // younger lane remains stable and retires on the following edge.
        reset_dut();
        @(negedge clk);
        alloc = '0;
        alloc.lane0.valid = 1'b1;
        alloc.lane0.pc = 32'h8000_03f0;
        alloc.lane0.instr = 32'h3400_9173;
        alloc.lane0.is_csr = 1'b1;
        alloc.lane1.valid = 1'b1;
        alloc.lane1.pc = 32'h8000_03f4;
        alloc.lane1.instr = 32'h0000_0013;
        #1;
        tag_a = alloc_tag0;
        tag_b = alloc_tag1;
        @(posedge clk);
        #1;
        alloc = '0;
        complete_two(
            tag_a, tag_b, 32'haaaa_003f, 32'hbbbb_003f, 1'b0, 1'b0
        );
        @(negedge clk);
        retire_capacity = 2'd2;
        #1;
        if (!retire.lane0.valid || !retire.lane1.valid ||
            retire_accept != 2'b01)
            $fatal(1, "older CSR was not serialized at retirement");
        @(posedge clk);
        #1;
        expect_retire_one(32'h8000_03f4, 32'hbbbb_003f, 1'b0);

        // Full ROB accepts only one lane with one free entry.  A full queue can
        // also retire two and allocate two in the same cycle without a bubble.
        reset_dut();
        retire_capacity = 2'd0;
        for (integer pair_i = 0; pair_i < 7; pair_i = pair_i + 1) begin
            allocate_lanes(
                2,
                32'h8000_1000 + pair_i * 8,
                32'h8000_1004 + pair_i * 8,
                fill_tags[pair_i * 2],
                fill_tags[pair_i * 2 + 1]
            );
        end
        allocate_lanes(
            1, 32'h8000_1070, 32'b0, fill_tags[14], unused_tag
        );
        @(negedge clk);
        alloc = '0;
        alloc.lane0.valid = 1'b1;
        alloc.lane0.pc = 32'h8000_1074;
        alloc.lane1.valid = 1'b1;
        alloc.lane1.pc = 32'h8000_1078;
        #1;
        if (!alloc_ready[0] || alloc_ready[1])
            $fatal(1, "one-free-entry allocation policy is incorrect");
        fill_tags[15] = alloc_tag0;
        @(posedge clk);
        #1;
        alloc = '0;
        if (!full || entry_count != ROB_COUNT_WIDTH'(ROB_ENTRY_NUM))
            $fatal(1, "ROB did not reach full state");

        complete_two(
            fill_tags[0], fill_tags[1],
            32'hf000_0000, 32'hf000_0001, 1'b0, 1'b0
        );
        @(negedge clk);
        alloc = '0;
        alloc.lane0.valid = 1'b1;
        alloc.lane0.pc = 32'h8000_2000;
        alloc.lane1.valid = 1'b1;
        alloc.lane1.pc = 32'h8000_2004;
        retire_capacity = 2'd2;
        #1;
        if (alloc_ready != 2'b11 ||
            !retire.lane0.valid || !retire.lane1.valid)
            $fatal(1, "full ROB failed same-cycle retire/allocate");
        tag_a = alloc_tag0;
        tag_b = alloc_tag1;
        if (tag_a[ROB_INDEX_WIDTH-1:0] !=
            fill_tags[0][ROB_INDEX_WIDTH-1:0] ||
            tag_a == fill_tags[0] ||
            tag_b == fill_tags[1])
            $fatal(1, "full-queue slot reuse did not advance generation");
        @(posedge clk);
        #1;
        alloc = '0;
        retire_capacity = 2'd0;
        if (!full || entry_count != ROB_COUNT_WIDTH'(ROB_ENTRY_NUM))
            $fatal(1, "same-cycle retire/allocate changed full occupancy");
        complete_one(fill_tags[0], 32'hf000_bad0, 1'b0, 1'b0);

        // Exercise selective recovery while the live window crosses slot 15/0.
        reset_dut();
        for (integer advance_i = 0; advance_i < 7; advance_i = advance_i + 1) begin
            allocate_lanes(
                2,
                32'h8000_3000 + advance_i * 8,
                32'h8000_3004 + advance_i * 8,
                tag_a, tag_b
            );
            complete_two(
                tag_a, tag_b,
                32'h3000_0000 + advance_i * 2,
                32'h3000_0001 + advance_i * 2,
                1'b0, 1'b0
            );
            expect_retire_two(
                32'h8000_3000 + advance_i * 8,
                32'h8000_3004 + advance_i * 8,
                32'h3000_0000 + advance_i * 2,
                32'h3000_0001 + advance_i * 2,
                1'b0, 1'b0
            );
        end
        allocate_lanes(2, 32'h8000_4000, 32'h8000_4004, tag_a, tag_b);
        allocate_lanes(2, 32'h8000_4008, 32'h8000_400c, tag_c, tag_d);
        if (tag_a[ROB_INDEX_WIDTH-1:0] != 4'd14 ||
            tag_b[ROB_INDEX_WIDTH-1:0] != 4'd15 ||
            tag_c[ROB_INDEX_WIDTH-1:0] != 4'd0 ||
            tag_d[ROB_INDEX_WIDTH-1:0] != 4'd1)
            $fatal(1, "ROB did not cross the ring boundary as expected");
        recover_to(tag_b);
        if (entry_count != 2)
            $fatal(1, "wrapped recovery kept the wrong entries");
        complete_one(tag_c, 32'hc000_bad0, 1'b0, 1'b0);
        complete_two(
            tag_a, tag_b, 32'h4000_000e, 32'h4000_000f, 1'b0, 1'b0
        );
        expect_retire_two(
            32'h8000_4000, 32'h8000_4004,
            32'h4000_000e, 32'h4000_000f, 1'b0, 1'b0
        );

        // Exact modular-distance regression: with head at slot 15, recovering
        // through slot 1 must keep three entries, not extend -14 at count
        // width and incorrectly produce 19.
        reset_dut();
        for (integer advance2_i = 0; advance2_i < 7; advance2_i = advance2_i + 1) begin
            allocate_lanes(
                2,
                32'h8000_5000 + advance2_i * 8,
                32'h8000_5004 + advance2_i * 8,
                tag_a, tag_b
            );
            complete_two(
                tag_a, tag_b,
                32'h5000_0000 + advance2_i * 2,
                32'h5000_0001 + advance2_i * 2,
                1'b0, 1'b0
            );
            expect_retire_two(
                32'h8000_5000 + advance2_i * 8,
                32'h8000_5004 + advance2_i * 8,
                32'h5000_0000 + advance2_i * 2,
                32'h5000_0001 + advance2_i * 2,
                1'b0, 1'b0
            );
        end
        allocate_lanes(1, 32'h8000_5070, 32'b0, tag_a, unused_tag);
        complete_one(tag_a, 32'h5000_000e, 1'b0, 1'b1);
        expect_retire_one(32'h8000_5070, 32'h5000_000e, 1'b0);
        allocate_lanes(2, 32'h8000_5100, 32'h8000_5104, tag_a, tag_b);
        allocate_lanes(1, 32'h8000_5108, 32'b0, tag_c, unused_tag);
        if (tag_a[ROB_INDEX_WIDTH-1:0] != 4'd15 ||
            tag_b[ROB_INDEX_WIDTH-1:0] != 4'd0 ||
            tag_c[ROB_INDEX_WIDTH-1:0] != 4'd1)
            $fatal(1, "modular recovery setup did not reach 15/0/1");
        recover_to(tag_c);
        if (entry_count != 3)
            $fatal(1, "15-to-1 recovery distance was not three entries");
        complete_two(
            tag_a, tag_b, 32'h5100_000f, 32'h5100_0000, 1'b0, 1'b0
        );
        expect_retire_two(
            32'h8000_5100, 32'h8000_5104,
            32'h5100_000f, 32'h5100_0000, 1'b0, 1'b0
        );
        complete_one(tag_c, 32'h5100_0001, 1'b0, 1'b1);
        expect_retire_one(32'h8000_5108, 32'h5100_0001, 1'b0);

        // A store may be execution-complete at the head, but architectural
        // retirement must wait for the memory sink to accept its side effect.
        reset_dut();
        @(negedge clk);
        alloc = '0;
        alloc.lane0.valid = 1'b1;
        alloc.lane0.pc = 32'h8000_5200;
        alloc.lane0.instr = 32'h0020_a023;
        alloc.lane0.is_store = 1'b1;
        alloc.lane1.valid = 1'b1;
        alloc.lane1.pc = 32'h8000_5204;
        alloc.lane1.instr = 32'h0000_a103;
        tag_a = alloc_tag0;
        tag_b = alloc_tag1;
        @(posedge clk); #1 alloc = '0;
        load_query_valid = 1'b1;
        load_query_tag = tag_b;
        early_load_query_valid = 1'b1;
        early_load_query_tag = tag_b;
        #1;
        if (!load_blocked_by_store || !early_load_blocked_by_store)
            $fatal(1, "younger load did not observe older live store");
        @(negedge clk);
        complete = '0;
        complete.lane0.valid = 1'b1;
        complete.lane0.tag = tag_a;
        complete.lane0.store_addr = 32'h8020_0040;
        complete.lane0.store_wdata = 32'h55aa_00ff;
        complete.lane0.store_be = 4'b1111;
        complete.lane0.is_mmio = 1'b1;
        @(posedge clk); #1 complete = '0;
        @(negedge clk);
        retire_store_ready = 1'b0;
        #1;
        if (!retire.lane0.valid || !retire.lane0.is_store ||
            retire_accept != 2'b00)
            $fatal(1, "store head retired before side-effect acceptance");
        if (retire.lane0.store_addr !== 32'h8020_0040 ||
            retire.lane0.store_wdata !== 32'h55aa_00ff ||
            retire.lane0.store_be !== 4'b1111 || !retire.lane0.is_mmio)
            $fatal(1, "store retirement metadata mismatch");
        retire_store_ready = 1'b1;
        retire_store_done_tag = tag_a;
        #1;
        if (retire_accept != 2'b01)
            $fatal(1, "accepted store side effect did not retire head");
        @(posedge clk); #1;
        if (empty || entry_count != 1)
            $fatal(1, "store retirement did not preserve younger load");
        if (load_blocked_by_store || early_load_blocked_by_store)
            $fatal(1, "retired store continued blocking younger load query");
        load_query_valid = 1'b0;
        early_load_query_valid = 1'b0;
        complete_one(tag_b, 32'h1234_5678, 1'b0, 1'b1);
        expect_retire_one(32'h8000_5204, 32'h1234_5678, 1'b0);

        // Transitional load/store disambiguation: an unknown older store is
        // a barrier, but once its completion supplies a cacheable address a
        // non-overlapping DRAM load may pass.  A fully covered same-byte load
        // forwards from the completed store; partial overlap and MMIO remain
        // ordered.
        reset_dut();
        retire_capacity = 2'd0;
        @(negedge clk);
        alloc = '0;
        alloc.lane0.valid = 1'b1;
        alloc.lane0.pc = 32'h8000_5240;
        alloc.lane0.instr = 32'h0020_8023;
        alloc.lane0.is_store = 1'b1;
        alloc.lane1.valid = 1'b1;
        alloc.lane1.pc = 32'h8000_5244;
        alloc.lane1.instr = 32'h0001_2103;
        tag_a = alloc_tag0;
        tag_b = alloc_tag1;
        @(posedge clk); #1 alloc = '0;
        load_query_valid = 1'b1;
        load_query_tag = tag_b;
        load_query_addr = 32'h8010_1000;
        load_query_be = 4'b1111;
        load_query_is_dram = 1'b1;
        early_load_query_valid = 1'b1;
        early_load_query_tag = tag_b;
        early_load_query_addr = load_query_addr;
        early_load_query_be = load_query_be;
        early_load_query_is_dram = 1'b1;
        #1;
        if (!load_blocked_by_store || !early_load_blocked_by_store)
            $fatal(1, "load passed an older store with unknown address");

        // EX2 store metadata is available before WB completion.  It may
        // disambiguate/forward loads, but must not mark the store ready for
        // retirement.
        @(negedge clk);
        store_meta_valid = 1'b1;
        store_meta_tag = tag_a;
        store_meta_addr = 32'h8010_0000;
        store_meta_wdata = 32'h0000_00aa;
        store_meta_be = 4'b0001;
        store_meta_is_mmio = 1'b0;
        #1;
        if (!store_meta_accept)
            $fatal(1, "ROB rejected live early store metadata");
        @(posedge clk); #1 store_meta_valid = 1'b0;
        if (load_blocked_by_store || early_load_blocked_by_store)
            $fatal(1, "early store address did not release a non-alias load");
        if (retire.lane0.valid)
            $fatal(1, "early store metadata marked the store complete");

        @(negedge clk);
        complete = '0;
        complete.lane0.valid = 1'b1;
        complete.lane0.tag = tag_a;
        complete.lane0.store_addr = 32'h8010_0000;
        complete.lane0.store_wdata = 32'h0000_00aa;
        complete.lane0.store_be = 4'b0001;
        complete.lane0.is_mmio = 1'b0;
        @(posedge clk); #1 complete = '0;
        #1;
        if (load_blocked_by_store || early_load_blocked_by_store)
            $fatal(1, "non-alias DRAM load remained behind a known store");

        load_query_addr = 32'h8010_0000;
        load_query_be = 4'b0001;
        early_load_query_addr = load_query_addr;
        early_load_query_be = load_query_be;
        #1;
        if (load_blocked_by_store || !load_forward_valid ||
            load_forward_data[7:0] !== 8'haa ||
            !early_load_blocked_by_store)
            $fatal(1, "covered load did not forward the older store byte");
        load_query_be = 4'b0011;
        early_load_query_be = load_query_be;
        #1;
        if (!load_blocked_by_store || load_forward_valid ||
            !early_load_blocked_by_store)
            $fatal(1, "partially covered load did not wait for byte merge");
        load_query_be = 4'b0010;
        early_load_query_be = load_query_be;
        #1;
        if (load_blocked_by_store || load_forward_valid ||
            early_load_blocked_by_store)
            $fatal(1, "disjoint byte load was treated as an alias");
        load_query_is_dram = 1'b0;
        early_load_query_is_dram = 1'b0;
        #1;
        if (!load_blocked_by_store || !early_load_blocked_by_store)
            $fatal(1, "MMIO load passed an older store");
        load_query_valid = 1'b0;
        early_load_query_valid = 1'b0;

        // A faulting store has no memory side effect and therefore must not
        // wait for a sink acknowledgment before taking its precise trap.
        reset_dut();
        @(negedge clk);
        alloc = '0;
        alloc.lane0.valid = 1'b1;
        alloc.lane0.pc = 32'h8000_5280;
        alloc.lane0.instr = 32'h0020_a123;
        alloc.lane0.is_store = 1'b1;
        tag_a = alloc_tag0;
        @(posedge clk); #1 alloc = '0;
        complete_one(tag_a, 32'd0, 1'b1, 1'b1);
        retire_store_ready = 1'b0;
        retire_store_done_tag = '0;
        #1;
        if (!retire.lane0.valid || !retire.lane0.is_store ||
            !retire.lane0.exception_valid || retire_accept != 2'b01)
            $fatal(1, "faulting store waited for a memory acknowledgment");
        @(posedge clk); #1;
        if (!empty)
            $fatal(1, "faulting store did not terminate the ROB window");

        // Completed-but-not-retired GPR results must remain visible to ID.
        // When several live entries target the same register, only the
        // youngest producer may supply the operand.
        reset_dut();
        retire_capacity = 2'd0;
        @(negedge clk);
        alloc = '0;
        alloc.lane0.valid = 1'b1;
        alloc.lane0.pc = 32'h8000_5300;
        alloc.lane0.instr = 32'h0010_0413;
        alloc.lane0.rd_wen = 1'b1;
        alloc.lane0.rd = 5'd8;
        alloc.lane1.valid = 1'b1;
        alloc.lane1.pc = 32'h8000_5304;
        alloc.lane1.instr = 32'h0020_0413;
        alloc.lane1.rd_wen = 1'b1;
        alloc.lane1.rd = 5'd8;
        tag_a = alloc_tag0;
        tag_b = alloc_tag1;
        @(posedge clk); #1 alloc = '0;
        src1_query = 5'd8;
        src2_query = 5'd9;
        #1;
        if (!src1_producer_valid || src1_producer_tag != tag_b ||
            !src1_pending || src1_bypass_valid)
            $fatal(1, "youngest pending producer identity mismatch");
        src1_tag_query_valid = 1'b1;
        src1_tag_query = tag_b;
        #1;
        if (src1_tag_ready)
            $fatal(1, "unfinished exact producer reported ready");
        complete_one(tag_a, 32'h1111_1111, 1'b0, 1'b1);
        #1;
        if (src1_bypass_valid || !src1_pending ||
            src2_bypass_valid || src2_pending)
            $fatal(1, "older ROB value bypassed a younger unfinished writer");
        complete_one(tag_b, 32'h2222_2222, 1'b0, 1'b1);
        #1;
        if (!src1_bypass_valid || src1_pending ||
            src1_bypass_value !== 32'h2222_2222 ||
            src2_bypass_valid || src2_pending)
            $fatal(1, "ROB youngest completed-writer bypass mismatch");
        if (!src1_producer_valid || src1_producer_tag != tag_b ||
            !src1_tag_ready || src1_tag_value !== 32'h2222_2222)
            $fatal(1, "exact producer tag lookup mismatch");
        src2_tag_query_valid = 1'b1;
        src2_tag_query = tag_b ^ rob_tag_t'(1 << ROB_INDEX_WIDTH);
        #1;
        if (src2_tag_ready)
            $fatal(1, "stale-generation producer tag supplied a value");
        src1_tag_query_valid = 1'b0;
        src2_tag_query_valid = 1'b0;
        retire_capacity = 2'd2;
        expect_retire_two(
            32'h8000_5300, 32'h8000_5304,
            32'h1111_1111, 32'h2222_2222, 1'b0, 1'b0
        );

        // A completed CSR write can wait in the ROB behind an unrelated
        // unready head after it has left MEM/WB.  A younger CSR must observe
        // that value, while never seeing itself or an even younger writer.
        reset_dut();
        retire_capacity = 2'd0;
        @(negedge clk);
        alloc = '0;
        alloc.lane0.valid = 1'b1;
        alloc.lane0.pc = 32'h8000_5400;
        alloc.lane0.instr = 32'h0000_0013;
        alloc.lane1.valid = 1'b1;
        alloc.lane1.pc = 32'h8000_5404;
        alloc.lane1.instr = 32'h3402_d7f3;
        alloc.lane1.is_csr = 1'b1;
        tag_a = alloc_tag0;
        tag_b = alloc_tag1;
        @(posedge clk); #1 alloc = '0;
        allocate_lanes(1, 32'h8000_5408, 32'd0, tag_c, unused_tag);
        @(negedge clk);
        complete = '0;
        complete.lane0.valid = 1'b1;
        complete.lane0.tag = tag_b;
        complete.lane0.rd_wdata = 32'h1200_f677;
        complete.lane0.csr_write = 1'b1;
        complete.lane0.csr_addr = 12'h340;
        complete.lane0.csr_wdata = 32'h0000_0005;
        #1;
        if (!complete_accept[0])
            $fatal(1, "ROB rejected CSR completion");
        @(posedge clk); #1 complete = '0;
        csr_query_valid = 1'b1;
        csr_query_addr = 12'h340;
        csr_query_tag = tag_b;
        #1;
        if (csr_bypass_valid)
            $fatal(1, "CSR query bypassed from its own ROB entry");
        csr_query_tag = tag_c;
        #1;
        if (!csr_bypass_valid || csr_bypass_value !== 32'h0000_0005)
            $fatal(1, "younger CSR did not see completed older ROB write");

        @(negedge clk);
        alloc = '0;
        alloc.lane0.valid = 1'b1;
        alloc.lane0.pc = 32'h8000_540c;
        alloc.lane0.instr = 32'h3404_5073;
        alloc.lane0.is_csr = 1'b1;
        tag_d = alloc_tag0;
        @(posedge clk); #1 alloc = '0;
        @(negedge clk);
        complete = '0;
        complete.lane0.valid = 1'b1;
        complete.lane0.tag = tag_d;
        complete.lane0.csr_write = 1'b1;
        complete.lane0.csr_addr = 12'h340;
        complete.lane0.csr_wdata = 32'h0000_0009;
        @(posedge clk); #1 complete = '0;
        csr_query_tag = tag_c;
        #1;
        if (!csr_bypass_valid || csr_bypass_value !== 32'h0000_0005)
            $fatal(1, "CSR query consumed a younger ROB write");
        csr_query_valid = 1'b0;

        $display("[ROB TEST PASS] dual allocate/complete/retire, terminal/IRQ/store, GPR/CSR bypass, recovery, exception, full reuse, wrap");
        $finish;
    end

endmodule
