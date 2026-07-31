`timescale 1ns/1ps

import cpu_rob_pkg::*;
import cpu_retire_pkg::*;

module tb_rob;

    logic clk = 1'b0;
    logic rst = 1'b1;
    logic flush;
    always #5 clk = ~clk;

    rob_alloc_bundle_t alloc;
    logic [1:0] alloc_ready;
    rob_tag_t alloc_tag0;
    rob_tag_t alloc_tag1;

    rob_complete_bundle_t complete;
    logic [1:0] complete_accept;

    logic recover_valid;
    rob_tag_t recover_tag;
    logic recover_accept;

    logic [1:0] retire_capacity;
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
        .alloc_i(alloc),
        .alloc_ready_o(alloc_ready),
        .alloc_tag0_o(alloc_tag0),
        .alloc_tag1_o(alloc_tag1),
        .complete_i(complete),
        .complete_accept_o(complete_accept),
        .recover_valid_i(recover_valid),
        .recover_tag_i(recover_tag),
        .recover_accept_o(recover_accept),
        .retire_capacity_i(retire_capacity),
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
            alloc         = '0;
            complete      = '0;
            recover_valid = 1'b0;
            recover_tag   = '0;
            retire_capacity = 2'd2;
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
        alloc         = '0;
        complete      = '0;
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

        // A younger exception may retire after one older normal instruction,
        // then all entries younger than the exception are discarded.
        reset_dut();
        allocate_lanes(2, 32'h8000_0200, 32'h8000_0204, tag_a, tag_b);
        allocate_lanes(1, 32'h8000_0208, 32'b0, tag_c, unused_tag);
        complete_two(
            tag_a, tag_b, 32'haaaa_0021, 32'hbbbb_0022, 1'b0, 1'b1
        );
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

        $display("[ROB TEST PASS] dual allocate/complete/retire, recovery, exception, full reuse, wrap");
        $finish;
    end

endmodule
