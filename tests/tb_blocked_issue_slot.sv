`timescale 1ns/1ps

module tb_blocked_issue_slot;
    import cpu_rob_pkg::*;
    import cpu_id_pkg::*;

    localparam rob_tag_t TAG_A          = {8'h12, 4'h3};
    localparam rob_tag_t TAG_A_NEW_GEN  = {8'h13, 4'h3};
    localparam rob_tag_t TAG_B          = {8'h44, 4'h7};
    localparam rob_tag_t TAG_B_NEW_GEN  = {8'h45, 4'h7};

    logic        clk;
    logic        rst;
    logic        flush;
    logic        spill;
    id_ex_data_t spill_data;
    id_ex_ctrl_t spill_ctrl;
    logic        consume;
    logic        wb_valid;
    rob_tag_t    wb_tag;
    logic [31:0] wb_value;
    logic        valid;
    logic        ready;
    id_ex_data_t data;
    id_ex_ctrl_t ctrl;

    cpu_blocked_issue_slot u_slot (
        .clk_i(clk),
        .rst_i(rst),
        .flush_i(flush),
        .spill_i(spill),
        .spill_data_i(spill_data),
        .spill_ctrl_i(spill_ctrl),
        .consume_i(consume),
        .wb_valid_i(wb_valid),
        .wb_tag_i(wb_tag),
        .wb_value_i(wb_value),
        .valid_o(valid),
        .ready_o(ready),
        .data_o(data),
        .ctrl_o(ctrl)
    );

    always #5 clk = ~clk;

    task automatic tick;
        begin
            @(posedge clk);
            #1;
        end
    endtask

    task automatic check_condition(input logic condition, input string message);
        if (!condition)
            $fatal(1, "blocked-issue-slot test failed: %s", message);
    endtask

    task automatic clear_inputs;
        begin
            flush      = 1'b0;
            spill      = 1'b0;
            spill_data = '0;
            spill_ctrl = '0;
            consume    = 1'b0;
            wb_valid   = 1'b0;
            wb_tag     = '0;
            wb_value   = '0;
        end
    endtask

    task automatic prepare_blocked_rs1(input rob_tag_t producer_tag);
        begin
            spill_data = '0;
            spill_ctrl = '0;
            spill_data.pc = 32'h8000_0100;
            spill_data.instr = 32'h0010_8093;
            spill_data.rob_tag = {8'h70, 4'h1};
            spill_data.rs1 = 5'd1;
            spill_data.rs1_val = 32'hdead_beef;
            spill_data.rs1_producer_valid = 1'b1;
            spill_data.rs1_producer_tag = producer_tag;
            spill_data.rs1_ready = 1'b0;
            spill_ctrl.exec = 1'b1;
            spill_ctrl.uses_rs1 = 1'b1;
        end
    endtask

    initial begin
        clk = 1'b0;
        rst = 1'b1;
        clear_inputs();

        repeat (2) tick();
        rst = 1'b0;
        tick();
        check_condition(!valid && !ready, "reset did not empty the slot");

        // Spill an old token blocked on an exact ROB generation tag.
        prepare_blocked_rs1(TAG_A);
        spill = 1'b1;
        tick();
        spill = 1'b0;
        #1;
        check_condition(valid && !ready, "blocked rs1 token was not retained");
        check_condition(data.pc == 32'h8000_0100 && ctrl.uses_rs1,
                        "spilled token metadata changed");

        // The same ROB index with a different generation must not wake it.
        wb_valid = 1'b1;
        wb_tag = TAG_A_NEW_GEN;
        wb_value = 32'h1111_2222;
        #1;
        check_condition(!ready, "wrong generation made the token ready");
        tick();
        wb_valid = 1'b0;
        #1;
        check_condition(!data.rs1_ready && data.rs1_val == 32'hdead_beef,
                        "wrong generation modified the captured operand");

        // A matching completion is visible to select in the broadcast cycle
        // and is then retained in the slot.
        wb_valid = 1'b1;
        wb_tag = TAG_A;
        wb_value = 32'h1234_5678;
        #1;
        check_condition(ready, "matching wakeup was not visible combinationally");
        tick();
        wb_valid = 1'b0;
        #1;
        check_condition(valid && ready && data.rs1_ready &&
                        data.rs1_val == 32'h1234_5678,
                        "matching wakeup was not retained");

        consume = 1'b1;
        tick();
        consume = 1'b0;
        #1;
        check_condition(!valid && !ready, "ready token was not consumed");

        // A completion on the same edge as spill must not be lost. Both source
        // operands may legally depend on the same producer.
        spill_data = '0;
        spill_ctrl = '0;
        spill_data.rob_tag = {8'h70, 4'h2};
        spill_data.rs1_producer_valid = 1'b1;
        spill_data.rs1_producer_tag = TAG_B;
        spill_data.rs2_producer_valid = 1'b1;
        spill_data.rs2_producer_tag = TAG_B;
        spill_ctrl.exec = 1'b1;
        spill_ctrl.uses_rs1 = 1'b1;
        spill_ctrl.uses_rs2 = 1'b1;
        spill = 1'b1;
        wb_valid = 1'b1;
        wb_tag = TAG_B;
        wb_value = 32'ha5a5_5a5a;
        tick();
        spill = 1'b0;
        wb_valid = 1'b0;
        #1;
        check_condition(valid && ready && data.rs1_ready && data.rs2_ready,
                        "same-edge spill wakeup did not ready both sources");
        check_condition(data.rs1_val == 32'ha5a5_5a5a &&
                        data.rs2_val == 32'ha5a5_5a5a,
                        "same-edge spill wakeup captured the wrong value");

        consume = 1'b1;
        tick();
        consume = 1'b0;

        // A used architectural source with no in-flight producer is already
        // usable; rs*_ready only qualifies a valid producer dependency.
        spill_data = '0;
        spill_ctrl = '0;
        spill_data.rs1_val = 32'h0102_0304;
        spill_ctrl.exec = 1'b1;
        spill_ctrl.uses_rs1 = 1'b1;
        spill = 1'b1;
        tick();
        spill = 1'b0;
        #1;
        check_condition(valid && ready,
                        "architectural source without producer was blocked");
        consume = 1'b1;
        tick();
        consume = 1'b0;

        // Two distinct dependencies become ready independently. The second
        // matching broadcast may be consumed in the same cycle it wakes rs2.
        spill_data = '0;
        spill_ctrl = '0;
        spill_data.rs1_producer_valid = 1'b1;
        spill_data.rs1_producer_tag = TAG_A;
        spill_data.rs2_producer_valid = 1'b1;
        spill_data.rs2_producer_tag = TAG_B;
        spill_ctrl.exec = 1'b1;
        spill_ctrl.uses_rs1 = 1'b1;
        spill_ctrl.uses_rs2 = 1'b1;
        spill = 1'b1;
        tick();
        spill = 1'b0;

        wb_valid = 1'b1;
        wb_tag = TAG_A;
        wb_value = 32'haaaa_0001;
        tick();
        #1;
        check_condition(valid && !ready && data.rs1_ready && !data.rs2_ready,
                        "first independent source wakeup was incorrect");

        wb_tag = TAG_B_NEW_GEN;
        wb_value = 32'hbbbb_0000;
        tick();
        #1;
        check_condition(!ready && !data.rs2_ready,
                        "wrong rs2 generation woke the token");

        wb_tag = TAG_B;
        wb_value = 32'hbbbb_0002;
        consume = 1'b1;
        #1;
        check_condition(ready,
                        "matching rs2 wakeup was not selectable immediately");
        tick();
        wb_valid = 1'b0;
        consume = 1'b0;
        #1;
        check_condition(!valid, "same-cycle wakeup and consume did not empty slot");

        // Flush has priority over an existing token and clears all metadata.
        spill_data = '0;
        spill_ctrl = '0;
        spill_ctrl.exec = 1'b1;
        spill = 1'b1;
        tick();
        spill = 1'b0;
        check_condition(valid && ready, "ready token setup for flush failed");
        flush = 1'b1;
        tick();
        flush = 1'b0;
        #1;
        check_condition(!valid && !ready && data == '0 && ctrl == '0,
                        "flush did not clear the resident token");

        // A simultaneous empty-slot spill is also killed by flush.
        spill = 1'b1;
        flush = 1'b1;
        tick();
        spill = 1'b0;
        flush = 1'b0;
        #1;
        check_condition(!valid && data == '0,
                        "flush did not override a new spill");

        $display("[BLOCKED-ISSUE-SLOT-TEST] PASS");
        $finish;
    end
endmodule
