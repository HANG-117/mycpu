`timescale 1ns/1ps

module tb_dual_fetch_frontend;
    import cpu_if_pkg::*;

    logic clk = 1'b0;
    logic rst = 1'b1;
    always #5 clk = ~clk;

    logic [31:0] stage_pc;
    logic [31:0] stage_instr0;
    logic [31:0] stage_instr1;
    logic        stage_bp0_taken;
    logic [31:0] stage_bp0_target;
    logic        stage_bp1_taken;
    logic [31:0] stage_bp1_target;
    logic        stage_group_taken;
    logic [31:0] stage_group_target;
    logic        stage_lane0_taken;
    logic        stage_lane1_taken;
    logic        stage_lane1_valid;
    if_id_data_t stage_data0;
    if_id_data_t stage_data1;

    if_stage u_if_stage (
        .pc_from_reg_i(stage_pc),
        .if_irom_data_i(stage_instr0),
        .if_irom_data_lane1_i(stage_instr1),
        .bp_pred_taken_i(stage_bp0_taken),
        .bp_pred_target_i(stage_bp0_target),
        .bp_lane1_pred_taken_i(stage_bp1_taken),
        .bp_lane1_pred_target_i(stage_bp1_target),
        .if_local_pht_state_i('0),
        .if_global_pht_state_i('0),
        .if_chooser_state_i('0),
        .if_local_pht_idx_i('0),
        .if_global_pht_idx_i('0),
        .if_chooser_idx_i('0),
        .if_lane1_local_pht_state_i('0),
        .if_lane1_global_pht_state_i('0),
        .if_lane1_chooser_state_i('0),
        .if_lane1_local_pht_idx_i('0),
        .if_lane1_global_pht_idx_i('0),
        .if_lane1_chooser_idx_i('0),
        .if_group_pred_taken_o(stage_group_taken),
        .if_pred_target_o(stage_group_target),
        .if_lane0_pred_taken_o(stage_lane0_taken),
        .if_lane1_pred_taken_o(stage_lane1_taken),
        .if_lane1_valid_o(stage_lane1_valid),
        .if_data_o(stage_data0),
        .if_data_lane1_o(stage_data1)
    );

    logic        consume;
    logic        flush;
    if_id_data_t queue_data0;
    if_id_data_t queue_data1;
    logic        queue_pred0;
    logic        queue_lane1_valid;
    logic        queue_pred1;
    logic        fetch_ready;
    logic        head_valid;
    if_id_data_t head_data;
    logic        head_pred;
    logic        queued_lane1_valid;
    if_id_data_t queued_lane1_data;
    logic        queued_lane1_pred;
    logic        front_redirect;
    logic [31:0] front_target;
    logic        fetch_group_accept;
    logic        fetch_lane1_accept;
    logic        fetch_backpressure;

    logic        l1_lane0_valid;
    logic [31:0] l1_lane0_pc;
    logic        l1_lane0_taken;
    logic [31:0] l1_lane0_target;
    logic        l1_lane1_valid;
    logic [31:0] l1_lane1_pc;
    logic        l1_lane1_taken;
    logic [31:0] l1_lane1_target;

    if_id_reg u_if_queue (
        .clk(clk),
        .rst(rst),
        .consume_i(consume),
        .flush_i(flush),
        .if_data_i(queue_data0),
        .if_pred_taken_i(queue_pred0),
        .if_lane1_valid_i(queue_lane1_valid),
        .if_data_lane1_i(queue_data1),
        .if_lane1_pred_taken_i(queue_pred1),
        .l1_lane0_valid_i(l1_lane0_valid),
        .l1_lane0_pc_i(l1_lane0_pc),
        .l1_lane0_pred_taken_i(l1_lane0_taken),
        .l1_lane0_pred_target_i(l1_lane0_target),
        .l1_lane0_local_state_i(2'b11),
        .l1_lane0_global_state_i(2'b11),
        .l1_lane0_chooser_state_i(2'b10),
        .l1_lane0_local_idx_i(8'h11),
        .l1_lane0_global_idx_i(8'h22),
        .l1_lane0_chooser_idx_i(8'h33),
        .l1_lane1_valid_i(l1_lane1_valid),
        .l1_lane1_pc_i(l1_lane1_pc),
        .l1_lane1_pred_taken_i(l1_lane1_taken),
        .l1_lane1_pred_target_i(l1_lane1_target),
        .l1_lane1_local_state_i(2'b11),
        .l1_lane1_global_state_i(2'b10),
        .l1_lane1_chooser_state_i(2'b01),
        .l1_lane1_local_idx_i(8'h44),
        .l1_lane1_global_idx_i(8'h55),
        .l1_lane1_chooser_idx_i(8'h66),
        .fetch_ready_o(fetch_ready),
        .if_id_valid_o(head_valid),
        .if_id_data_o(head_data),
        .if_pred_taken_o(head_pred),
        .if_id_lane1_valid_o(queued_lane1_valid),
        .if_id_lane1_data_o(queued_lane1_data),
        .if_id_lane1_pred_taken_o(queued_lane1_pred),
        .front_redirect_valid_o(front_redirect),
        .front_redirect_target_o(front_target),
        .fetch_group_accept_o(fetch_group_accept),
        .fetch_lane1_accept_o(fetch_lane1_accept),
        .fetch_backpressure_o(fetch_backpressure)
    );

    task automatic check_condition(input logic condition, input string message);
        if (!condition)
            $fatal(1, "dual-fetch test failed: %s", message);
    endtask

    task automatic drive_queue_pair(
        input logic [31:0] pc0,
        input logic [31:0] pc1
    );
        begin
            queue_data0 = '{default: '0};
            queue_data1 = '{default: '0};
            queue_data0.pc = pc0;
            queue_data0.instr = 32'h0000_0013;
            queue_data1.pc = pc1;
            queue_data1.instr = 32'h0000_0013;
            queue_pred0 = 1'b0;
            queue_pred1 = 1'b0;
            queue_lane1_valid = 1'b1;
        end
    endtask

    initial begin
        stage_pc = 32'h8000_0000;
        stage_instr0 = 32'h0000_0013;
        stage_instr1 = 32'h0000_0013;
        stage_bp0_taken = 1'b0;
        stage_bp0_target = 32'b0;
        stage_bp1_taken = 1'b0;
        stage_bp1_target = 32'b0;

        consume = 1'b0;
        flush = 1'b0;
        drive_queue_pair(32'h8000_0000, 32'h8000_0004);
        l1_lane0_valid = 1'b0;
        l1_lane0_pc = 32'b0;
        l1_lane0_taken = 1'b0;
        l1_lane0_target = 32'b0;
        l1_lane1_valid = 1'b0;
        l1_lane1_pc = 32'b0;
        l1_lane1_taken = 1'b0;
        l1_lane1_target = 32'b0;

        // Slot0 direct JAL: slot1 is wrong-path and must not enter the queue.
        #1;
        stage_instr0 = 32'h0080_006f; // jal x0, +8
        #1;
        check_condition(stage_group_taken, "slot0 JAL did not redirect group");
        check_condition(stage_lane0_taken, "slot0 JAL not marked taken");
        check_condition(!stage_lane1_valid, "slot0 taken did not kill slot1");
        check_condition(stage_group_target == 32'h8000_0008,
               "slot0 JAL target incorrect");

        // Slot1 direct JAL remains ordered behind slot0 and controls next PC.
        stage_instr0 = 32'h0000_0013;
        stage_instr1 = 32'h0080_006f; // PC+4 -> PC+12
        #1;
        check_condition(stage_lane1_valid, "sequential slot1 unexpectedly invalid");
        check_condition(stage_lane1_taken, "slot1 JAL not marked taken");
        check_condition(stage_group_target == 32'h8000_000c,
               "slot1 JAL target incorrect");

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;
        #1;
        check_condition(fetch_ready, "empty queue did not accept a pair");
        check_condition(fetch_group_accept && fetch_lane1_accept,
                        "accepted pair was not counted as dual fetch");

        @(posedge clk);
        #1;
        check_condition(head_valid && (head_data.pc == 32'h8000_0000),
               "lane0 was not queue head");
        check_condition(queued_lane1_valid &&
                        (queued_lane1_data.pc == 32'h8000_0004),
                        "queue did not expose the younger slot");

        // A full two-entry queue consumes one first, but still has room for
        // only one instruction, so a two-instruction group is backpressured.
        @(negedge clk);
        consume = 1'b1;
        drive_queue_pair(32'h8000_0008, 32'h8000_000c);
        #1;
        check_condition(!fetch_ready,
                        "two-entry queue accepted an overflowing pair");
        check_condition(fetch_backpressure,
                        "overflowing pair did not raise backpressure event");
        @(posedge clk);
        #1;
        check_condition(head_data.pc == 32'h8000_0004,
               "lane1 did not advance in program order");

        // With one resident being consumed, a complete new pair can enter.
        @(negedge clk);
        consume = 1'b1;
        drive_queue_pair(32'h8000_0008, 32'h8000_000c);
        #1;
        check_condition(fetch_ready, "queue could not dequeue-one/enqueue-two");
        @(posedge clk);
        #1;
        check_condition(head_data.pc == 32'h8000_0008,
                        "new pair lane0 was not queue head");

        // A full queue without a dequeue must backpressure the next pair.
        @(negedge clk);
        consume = 1'b0;
        drive_queue_pair(32'h8000_0010, 32'h8000_0014);
        #1;
        check_condition(!fetch_ready, "full queue did not backpressure pair");

        // L1 correction for a non-head slot must retain it, discard younger
        // entries, and redirect to its predicted target.
        consume = 1'b1;
        l1_lane1_valid = 1'b1;
        l1_lane1_pc = 32'h8000_000c;
        l1_lane1_taken = 1'b1;
        l1_lane1_target = 32'h8000_0100;
        #1;
        check_condition(front_redirect, "slot1 L1 correction did not redirect");
        check_condition(front_target == 32'h8000_0100,
               "slot1 L1 correction target incorrect");
        check_condition(!fetch_ready, "old-path group accepted during correction");
        @(posedge clk);
        #1;
        check_condition(head_valid && (head_data.pc == 32'h8000_000c),
               "corrected slot was not retained after older consume");
        check_condition(head_pred && (head_data.pred_target == 32'h8000_0100),
               "corrected prediction metadata was not retained");
        check_condition(!queued_lane1_valid,
                        "correction retained an entry younger than corrected slot");

        @(negedge clk);
        l1_lane1_valid = 1'b0;
        consume = 1'b0;
        flush = 1'b1;
        @(posedge clk);
        #1;
        check_condition(!head_valid, "flush did not empty IF queue");

        $display("[DUAL-FETCH-TEST] PASS");
        $finish;
    end
endmodule
