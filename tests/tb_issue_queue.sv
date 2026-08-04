`timescale 1ns/1ps

module tb_issue_queue;
    import cpu_rob_pkg::*;
    import cpu_id_pkg::*;

    logic clk;
    logic rst;
    logic flush;
    logic enqueue_valid;
    logic enqueue_ready;
    id_ex_data_t enqueue_data;
    id_ex_ctrl_t enqueue_ctrl;
    logic fast_wb_valid;
    phy_reg_t fast_wb_phy;
    logic [31:0] fast_wb_value;
    logic mem_wb_valid;
    phy_reg_t mem_wb_phy;
    logic [31:0] mem_wb_value;
    logic wb_valid;
    phy_reg_t wb_phy;
    logic [31:0] wb_value;
    logic issue_valid;
    logic issue_ready;
    id_ex_data_t issue_data;
    id_ex_ctrl_t issue_ctrl;
    logic [2:0] count;
    logic [1:0] selected_index;
    logic issue_from_enqueue;

    cpu_issue_queue #(.DEPTH(4)) dut (
        .clk_i(clk),
        .rst_i(rst),
        .flush_i(flush),
        .enqueue_valid_i(enqueue_valid),
        .enqueue_ready_o(enqueue_ready),
        .enqueue_data_i(enqueue_data),
        .enqueue_ctrl_i(enqueue_ctrl),
        .fast_wb_valid_i(fast_wb_valid),
        .fast_wb_phy_i(fast_wb_phy),
        .fast_wb_value_i(fast_wb_value),
        .mem_wb_valid_i(mem_wb_valid),
        .mem_wb_phy_i(mem_wb_phy),
        .mem_wb_value_i(mem_wb_value),
        .wb_valid_i(wb_valid),
        .wb_phy_i(wb_phy),
        .wb_value_i(wb_value),
        .issue_valid_o(issue_valid),
        .issue_ready_i(issue_ready),
        .issue_data_o(issue_data),
        .issue_ctrl_o(issue_ctrl),
        .count_o(count),
        .selected_index_o(selected_index),
        .issue_from_enqueue_o(issue_from_enqueue)
    );

    always #5 clk = ~clk;

    function automatic id_ex_data_t make_data(
        input int tag,
        input int rs1_phy,
        input logic rs1_ready,
        input int rs2_phy,
        input logic rs2_ready
    );
        id_ex_data_t data;
        begin
            data = '0;
            data.pc = 32'h8000_0000 + (tag * 4);
            data.instr = 32'h0000_0013;
            data.rob_tag = rob_tag_t'(tag);
            data.rs1_phy = phy_reg_t'(rs1_phy);
            data.rs2_phy = phy_reg_t'(rs2_phy);
            data.dst_phy = phy_reg_t'(32 + (tag % 16));
            data.rs1_ready = rs1_ready;
            data.rs2_ready = rs2_ready;
            data.rs1_val = 32'h1000_0000 + tag;
            data.rs2_val = 32'h2000_0000 + tag;
            make_data = data;
        end
    endfunction

    function automatic id_ex_ctrl_t simple_ctrl(
        input logic uses_rs1,
        input logic uses_rs2
    );
        id_ex_ctrl_t ctrl;
        begin
            ctrl = '0;
            ctrl.exec = 1'b1;
            ctrl.rd_valid = 1'b1;
            ctrl.uses_rs1 = uses_rs1;
            ctrl.uses_rs2 = uses_rs2;
            simple_ctrl = ctrl;
        end
    endfunction

    function automatic id_ex_ctrl_t load_ctrl(input logic uses_rs1);
        id_ex_ctrl_t ctrl;
        begin
            ctrl = '0;
            ctrl.load = 1'b1;
            ctrl.rd_valid = 1'b1;
            ctrl.uses_rs1 = uses_rs1;
            load_ctrl = ctrl;
        end
    endfunction

    task automatic enqueue_token(
        input id_ex_data_t data,
        input id_ex_ctrl_t ctrl
    );
        begin
            @(negedge clk);
            enqueue_data = data;
            enqueue_ctrl = ctrl;
            enqueue_valid = 1'b1;
            #1;
            if (!enqueue_ready)
                $fatal(1, "enqueue unexpectedly blocked tag=%0d", data.rob_tag);
            @(posedge clk);
            #1;
            enqueue_valid = 1'b0;
        end
    endtask

    task automatic consume_expect(input int expected_tag);
        begin
            @(negedge clk);
            issue_ready = 1'b1;
            #1;
            if (!issue_valid || (issue_data.rob_tag != rob_tag_t'(expected_tag)))
                $fatal(1, "expected issue tag=%0d got valid=%0b tag=%0d index=%0d",
                       expected_tag, issue_valid, issue_data.rob_tag,
                       selected_index);
            @(posedge clk);
            #1;
            issue_ready = 1'b0;
        end
    endtask

    task automatic pulse_flush;
        begin
            @(negedge clk);
            flush = 1'b1;
            @(posedge clk);
            #1;
            flush = 1'b0;
            if (count != 0 || issue_valid)
                $fatal(1, "flush did not empty issue queue");
        end
    endtask

    initial begin
        clk = 1'b0;
        rst = 1'b1;
        flush = 1'b0;
        enqueue_valid = 1'b0;
        enqueue_data = '0;
        enqueue_ctrl = '0;
        fast_wb_valid = 1'b0;
        fast_wb_phy = '0;
        fast_wb_value = '0;
        mem_wb_valid = 1'b0;
        mem_wb_phy = '0;
        mem_wb_value = '0;
        wb_valid = 1'b0;
        wb_phy = '0;
        wb_value = '0;
        issue_ready = 1'b0;

        repeat (3) @(posedge clk);
        #1 rst = 1'b0;
        if (count != 0 || issue_valid)
            $fatal(1, "issue queue not empty after reset");

        // Preserve the legacy direct path: an empty queue may send a ready
        // incoming token straight to EX1 without storing it for one cycle.
        @(negedge clk);
        issue_ready = 1'b1;
        enqueue_data = make_data(0, 0, 1'b1, 0, 1'b1);
        enqueue_ctrl = simple_ctrl(1'b0, 1'b0);
        enqueue_valid = 1'b1;
        #1;
        if (!enqueue_ready || !issue_valid || !issue_from_enqueue ||
            issue_data.rob_tag != rob_tag_t'(0))
            $fatal(1, "empty-queue direct issue failed");
        @(posedge clk);
        #1;
        enqueue_valid = 1'b0;
        issue_ready = 1'b0;
        if (count != 0)
            $fatal(1, "directly issued incoming token was incorrectly stored");

        // A ready load may not bypass a blocked head before an LSQ exists;
        // the oldest ready side-effect-free integer token may do so.
        enqueue_token(make_data(1, 32, 1'b0, 0, 1'b1),
                      simple_ctrl(1'b1, 1'b0));
        enqueue_token(make_data(2, 0, 1'b1, 0, 1'b1),
                      load_ctrl(1'b0));
        enqueue_token(make_data(3, 0, 1'b1, 0, 1'b1),
                      simple_ctrl(1'b0, 1'b0));
        #1;
        if (!issue_valid || selected_index != 2 || issue_data.rob_tag != rob_tag_t'(3))
            $fatal(1, "restricted oldest-ready selection failed");
        consume_expect(3);

        // Accepted physical WB wakes the exact source and makes the head win.
        @(negedge clk);
        wb_phy = phy_reg_t'(32);
        wb_value = 32'hdead_beef;
        wb_valid = 1'b1;
        @(posedge clk);
        #1 wb_valid = 1'b0;
        if (!issue_valid || issue_data.rob_tag != rob_tag_t'(1) ||
            issue_data.rs1_val != 32'hdead_beef || !issue_data.rs1_ready)
            $fatal(1, "physical wakeup did not update blocked head");
        consume_expect(1);
        consume_expect(2);

        // Wrong physical identity must not wake; both sources are independent.
        enqueue_token(make_data(4, 34, 1'b0, 35, 1'b0),
                      simple_ctrl(1'b1, 1'b1));
        @(negedge clk);
        wb_phy = phy_reg_t'(36);
        wb_value = 32'hbad0_bad0;
        wb_valid = 1'b1;
        @(posedge clk);
        #1 wb_valid = 1'b0;
        if (issue_valid)
            $fatal(1, "wrong physical tag woke queue entry");
        @(negedge clk);
        wb_phy = phy_reg_t'(34);
        wb_value = 32'h1111_1111;
        wb_valid = 1'b1;
        @(posedge clk);
        #1 wb_valid = 1'b0;
        if (issue_valid)
            $fatal(1, "entry issued before both sources were ready");
        @(negedge clk);
        wb_phy = phy_reg_t'(35);
        wb_value = 32'h2222_2222;
        wb_valid = 1'b1;
        #1;
        if (!issue_valid || issue_data.rs1_val != 32'h1111_1111 ||
            issue_data.rs2_val != 32'h2222_2222)
            $fatal(1, "dual-source physical wakeup failed");
        @(posedge clk);
        #1 wb_valid = 1'b0;
        consume_expect(4);

        // Independent EX2 and MEM broadcasts may satisfy both sources in the
        // same cycle.  A single-issue core still needs this when two older
        // producers occupy adjacent execution stages.
        enqueue_token(make_data(13, 42, 1'b0, 43, 1'b0),
                      simple_ctrl(1'b1, 1'b1));
        @(negedge clk);
        fast_wb_valid = 1'b1;
        fast_wb_phy = phy_reg_t'(42);
        fast_wb_value = 32'h4242_4242;
        mem_wb_valid = 1'b1;
        mem_wb_phy = phy_reg_t'(43);
        mem_wb_value = 32'h4343_4343;
        #1;
        if (!issue_valid || issue_data.rob_tag != rob_tag_t'(13) ||
            issue_data.rs1_val != 32'h4242_4242 ||
            issue_data.rs2_val != 32'h4343_4343)
            $fatal(1, "simultaneous EX2/MEM wakeup failed");
        @(posedge clk);
        #1;
        fast_wb_valid = 1'b0;
        mem_wb_valid = 1'b0;
        consume_expect(13);

        // WB on the enqueue edge must be folded into the captured token.
        @(negedge clk);
        enqueue_data = make_data(5, 40, 1'b0, 0, 1'b1);
        enqueue_ctrl = simple_ctrl(1'b1, 1'b0);
        enqueue_valid = 1'b1;
        wb_phy = phy_reg_t'(40);
        wb_value = 32'h4040_4040;
        wb_valid = 1'b1;
        @(posedge clk);
        #1;
        enqueue_valid = 1'b0;
        wb_valid = 1'b0;
        if (!issue_valid || issue_data.rob_tag != rob_tag_t'(5) ||
            issue_data.rs1_val != 32'h4040_4040)
            $fatal(1, "enqueue/WB same-cycle wakeup was lost");
        consume_expect(5);

        // Full queue accepts a replacement on the same edge as an issue and
        // preserves age order after selected-entry compaction.
        enqueue_token(make_data(6, 0, 1'b1, 0, 1'b1), simple_ctrl(0, 0));
        enqueue_token(make_data(7, 0, 1'b1, 0, 1'b1), simple_ctrl(0, 0));
        enqueue_token(make_data(8, 0, 1'b1, 0, 1'b1), simple_ctrl(0, 0));
        enqueue_token(make_data(9, 0, 1'b1, 0, 1'b1), simple_ctrl(0, 0));
        if (count != 4 || enqueue_ready)
            $fatal(1, "queue full accounting failed");
        @(negedge clk);
        issue_ready = 1'b1;
        enqueue_valid = 1'b1;
        enqueue_data = make_data(10, 0, 1'b1, 0, 1'b1);
        enqueue_ctrl = simple_ctrl(0, 0);
        #1;
        if (!issue_valid || issue_data.rob_tag != rob_tag_t'(6) ||
            !enqueue_ready)
            $fatal(1, "full dequeue/enqueue handoff failed");
        @(posedge clk);
        #1;
        issue_ready = 1'b0;
        enqueue_valid = 1'b0;
        if (count != 4 || issue_data.rob_tag != rob_tag_t'(7))
            $fatal(1, "queue compaction/replacement order failed");
        consume_expect(7);
        consume_expect(8);
        consume_expect(9);
        consume_expect(10);

        enqueue_token(make_data(11, 41, 1'b0, 0, 1'b1),
                      simple_ctrl(1'b1, 1'b0));
        enqueue_token(make_data(12, 0, 1'b1, 0, 1'b1), load_ctrl(0));
        if (issue_valid)
            $fatal(1, "unsafe younger load bypassed blocked head");
        pulse_flush();

        $display("[ISSUE-QUEUE-TEST] PASS");
        $finish;
    end

endmodule
