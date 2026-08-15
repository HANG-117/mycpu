`timescale 1ns/1ps

module tb_if_id_fifo;
    import cpu_if_pkg::*;

    logic        clk;
    logic        rst;
    logic        stall_i;
    logic        consume_i;
    logic        flush_i;
    if_id_data_t if_data_i;
    logic        if_pred_taken_i;
    logic        fetch_valid_i;
    logic        fetch_pending_i;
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
        .if_data_i,
        .if_pred_taken_i,
        .fetch_valid_i,
        .fetch_pending_i,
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
                    if_id_valid_o, if_id_data_o.pc, if_id_data_o.instr,
                    if_pred_taken_o, pc, instr, pred_taken);
            end
        end
    endtask

    initial begin
        clk = 1'b0;
        rst = 1'b1;
        stall_i = 1'b0;
        consume_i = 1'b0;
        flush_i = 1'b0;
        fetch_valid_i = 1'b0;
        fetch_pending_i = 1'b0;
        drive_fetch(32'd0, 32'h13, 1'b0);

        tick();
        rst = 1'b0;
        tick();
        if (if_id_valid_o || !fetch_request_ready_o)
            $fatal(1, "IF/ID did not reset empty");

        // Fill all four physical entries.  The head must remain A while the
        // tail advances through B, C and D.
        fetch_valid_i = 1'b1;
        drive_fetch(32'h1000, 32'haaaa_0001, 1'b0);
        tick();
        expect_head(32'h1000, 32'haaaa_0001, 1'b0);

        drive_fetch(32'h1004, 32'hbbbb_0002, 1'b1);
        tick();
        drive_fetch(32'h1008, 32'hcccc_0003, 1'b0);
        tick();
        drive_fetch(32'h100c, 32'hdddd_0004, 1'b1);
        tick();
        expect_head(32'h1000, 32'haaaa_0001, 1'b0);
        if (fetch_request_ready_o)
            $fatal(1, "four-entry IF/ID did not report exhausted credit");

        // A fifth response cannot overwrite a full queue.
        drive_fetch(32'h1010, 32'heeee_0005, 1'b0);
        tick();
        expect_head(32'h1000, 32'haaaa_0001, 1'b0);

        // Pop without accepting a response, then rotate with a simultaneous
        // pop/push.  This also exercises pointer wrap at four entries.
        stall_i = 1'b1;
        consume_i = 1'b1;
        tick();
        expect_head(32'h1004, 32'hbbbb_0002, 1'b1);
        if (!fetch_request_ready_o)
            $fatal(1, "pop did not restore one fetch credit");

        stall_i = 1'b0;
        drive_fetch(32'h1010, 32'heeee_0005, 1'b0);
        tick();
        expect_head(32'h1008, 32'hcccc_0003, 1'b0);

        // Three resident entries plus one in-flight response consume all four
        // credits even when no response is arriving in the current cycle.
        consume_i = 1'b0;
        fetch_valid_i = 1'b0;
        fetch_pending_i = 1'b1;
        #1;
        if (fetch_request_ready_o)
            $fatal(1, "in-flight response was not reserved in FIFO credit");

        fetch_pending_i = 1'b0;
        flush_i = 1'b1;
        tick();
        if (if_id_valid_o || !fetch_request_ready_o)
            $fatal(1, "architectural flush did not empty four-entry FIFO");

        $display("[IF-ID-FIFO-TB] PASS");
        $finish;
    end
endmodule
