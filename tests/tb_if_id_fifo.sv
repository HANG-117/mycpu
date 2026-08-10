`timescale 1ns/1ps

module tb_if_id_fifo;
    import cpu_if_pkg::*;

    logic        clk;
    logic        rst;
    logic        stall_i;
    logic        consume_i;
    logic        flush_i;
    logic        front_flush_i;
    logic        pred_override_i;
    logic        pred_override_taken_i;
    logic [31:0] pred_override_target_i;
    logic [1:0]  pred_override_local_state_i;
    logic [1:0]  pred_override_global_state_i;
    logic [1:0]  pred_override_chooser_state_i;
    logic [7:0]  pred_override_local_idx_i;
    logic [7:0]  pred_override_global_idx_i;
    logic [7:0]  pred_override_chooser_idx_i;
    if_id_data_t if_data_i;
    logic        if_pred_taken_i;
    logic        fetch_valid_i;
    logic        fetch_ready_o;
    logic        fetch_request_ready_o;
    logic        if_id_valid_o;
    if_id_data_t if_id_data_o;
    logic        if_pred_taken_o;

    if_id_reg dut (
        .clk,
        .rst,
        .stall_i,
        .consume_i,
        .flush_i,
        .front_flush_i,
        .pred_override_i,
        .pred_override_taken_i,
        .pred_override_target_i,
        .pred_override_local_state_i,
        .pred_override_global_state_i,
        .pred_override_chooser_state_i,
        .pred_override_local_idx_i,
        .pred_override_global_idx_i,
        .pred_override_chooser_idx_i,
        .if_data_i,
        .if_pred_taken_i,
        .fetch_valid_i,
        .fetch_ready_o,
        .fetch_request_ready_o,
        .if_id_valid_o,
        .if_id_data_o,
        .if_pred_taken_o
    );

    always #5 clk = ~clk;

    task automatic drive_fetch(
        input logic [31:0] pc,
        input logic [31:0] instr,
        input logic        pred_taken
    );
        begin
            if_data_i = '0;
            if_data_i.pc = pc;
            if_data_i.instr = instr;
            if_data_i.pred_target = pc + 32'h100;
            if_data_i.local_pht_state = pc[1:0];
            if_data_i.global_pht_state = pc[3:2];
            if_data_i.chooser_state = pc[5:4];
            if_data_i.local_pht_idx = pc[7:0];
            if_data_i.global_pht_idx = pc[15:8];
            if_data_i.chooser_idx = pc[23:16];
            if_pred_taken_i = pred_taken;
        end
    endtask

    task automatic tick;
        begin
            @(posedge clk);
            #1;
        end
    endtask

    task automatic expect_head(
        input logic [31:0] pc,
        input logic [31:0] instr,
        input logic        pred_taken
    );
        begin
            if (!if_id_valid_o || if_id_data_o.pc !== pc ||
                if_id_data_o.instr !== instr ||
                if_pred_taken_o !== pred_taken) begin
                $fatal(1,
                       "IF/ID head mismatch: valid=%0b pc=%08h instr=%08h pred=%0b expected pc=%08h instr=%08h pred=%0b",
                       if_id_valid_o, if_id_data_o.pc,
                       if_id_data_o.instr, if_pred_taken_o,
                       pc, instr, pred_taken);
            end
        end
    endtask

    initial begin
        clk = 1'b0;
        rst = 1'b1;
        stall_i = 1'b0;
        consume_i = 1'b0;
        flush_i = 1'b0;
        front_flush_i = 1'b0;
        pred_override_i = 1'b0;
        pred_override_taken_i = 1'b0;
        pred_override_target_i = '0;
        pred_override_local_state_i = '0;
        pred_override_global_state_i = '0;
        pred_override_chooser_state_i = '0;
        pred_override_local_idx_i = '0;
        pred_override_global_idx_i = '0;
        pred_override_chooser_idx_i = '0;
        fetch_valid_i = 1'b1;
        drive_fetch(32'h0, 32'h13, 1'b0);

        tick();
        stall_i = 1'b1;
        rst = 1'b0;
        tick();
        if (if_id_valid_o || !fetch_ready_o)
            $fatal(1, "IF/ID did not reset empty");

        // Fill both slots: A remains at the logical head while B occupies the
        // second physical bank.
        stall_i = 1'b0;
        drive_fetch(32'h1000, 32'haaaa_0001, 1'b0);
        tick();
        expect_head(32'h1000, 32'haaaa_0001, 1'b0);

        drive_fetch(32'h1004, 32'hbbbb_0002, 1'b1);
        tick();
        expect_head(32'h1000, 32'haaaa_0001, 1'b0);
        if (fetch_ready_o)
            $fatal(1, "IF/ID did not report full");

        // A full queue stalls fetch.  Popping A must expose B without copying
        // or accepting the ignored C input.
        stall_i = 1'b1;
        consume_i = 1'b1;
        drive_fetch(32'h1008, 32'hcccc_0003, 1'b0);
        tick();
        expect_head(32'h1004, 32'hbbbb_0002, 1'b1);
        if (!fetch_ready_o)
            $fatal(1, "IF/ID did not free a slot after pop");

        // Simultaneous pop/push keeps one resident entry and rotates both
        // pointers.  C must immediately become the new logical head.
        stall_i = 1'b0;
        drive_fetch(32'h1008, 32'hcccc_0003, 1'b0);
        tick();
        expect_head(32'h1008, 32'hcccc_0003, 1'b0);

        consume_i = 1'b0;
        drive_fetch(32'h100c, 32'hdddd_0004, 1'b0);
        tick();
        expect_head(32'h1008, 32'hcccc_0003, 1'b0);

        // A late L1 correction updates C in place and discards younger D.
        stall_i = 1'b1;
        front_flush_i = 1'b1;
        pred_override_i = 1'b1;
        pred_override_taken_i = 1'b1;
        pred_override_target_i = 32'h2222_0000;
        pred_override_local_state_i = 2'b11;
        pred_override_global_state_i = 2'b10;
        pred_override_chooser_state_i = 2'b01;
        pred_override_local_idx_i = 8'h12;
        pred_override_global_idx_i = 8'h34;
        pred_override_chooser_idx_i = 8'h56;
        tick();
        expect_head(32'h1008, 32'hcccc_0003, 1'b1);
        if (if_id_data_o.pred_target !== 32'h2222_0000 ||
            if_id_data_o.local_pht_state !== 2'b11 ||
            if_id_data_o.global_pht_state !== 2'b10 ||
            if_id_data_o.chooser_state !== 2'b01 ||
            if_id_data_o.local_pht_idx !== 8'h12 ||
            if_id_data_o.global_pht_idx !== 8'h34 ||
            if_id_data_o.chooser_idx !== 8'h56)
            $fatal(1, "L1 predictor override was not retained");
        if (!fetch_ready_o)
            $fatal(1, "front flush did not discard younger slot");

        // Consuming the corrected head during a second front flush empties the
        // queue.  A later architectural flush also discards both slots.
        consume_i = 1'b1;
        tick();
        if (if_id_valid_o || !fetch_ready_o)
            $fatal(1, "front flush + pop did not empty queue");

        consume_i = 1'b0;
        front_flush_i = 1'b0;
        pred_override_i = 1'b0;
        stall_i = 1'b0;
        drive_fetch(32'h2000, 32'heeee_0005, 1'b0);
        tick();
        drive_fetch(32'h2004, 32'hffff_0006, 1'b1);
        tick();
        if (fetch_ready_o)
            $fatal(1, "second fill did not reach full state");

        flush_i = 1'b1;
        tick();
        if (if_id_valid_o || !fetch_ready_o)
            $fatal(1, "architectural flush did not empty queue");

        $display("[IF-ID-FIFO-TB] PASS");
        $finish;
    end
endmodule
