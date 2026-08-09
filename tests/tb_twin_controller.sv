`timescale 1ns / 1ps

module tb_twin_controller;
    reg clk = 1'b0;
    reg rst_n = 1'b0;
    always #5 clk = ~clk;

    reg        rx_ready;
    reg [7:0]  rx_data;
    wire       tx_start;
    wire [7:0] tx_data;
    reg        tx_busy;
    wire [63:0] sw;
    wire [7:0]  key;
    reg  [39:0] seg;
    reg  [31:0] led;

    reg [7:0] captured [0:17];
    integer captured_count;
    integer busy_count;
    integer i;

    twin_controller dut (
        .clk(clk),
        .rst_n(rst_n),
        .rx_ready(rx_ready),
        .rx_data(rx_data),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx_busy(tx_busy),
        .sw(sw),
        .key(key),
        .seg(seg),
        .led(led)
    );

    task automatic send_rx(input [7:0] value);
        begin
            @(negedge clk);
            rx_data  = value;
            rx_ready = 1'b1;
            @(negedge clk);
            rx_ready = 1'b0;
        end
    endtask

    function automatic [7:0] expected_byte(input integer index);
        begin
            case (index)
                0:  expected_byte = 8'h11;
                1:  expected_byte = 8'h22;
                2:  expected_byte = 8'h33;
                3:  expected_byte = 8'h44;
                4:  expected_byte = 8'h55;
                5:  expected_byte = 8'h01;
                6:  expected_byte = 8'h01;
                7:  expected_byte = 8'h00;
                8:  expected_byte = 8'h00;
                9:  expected_byte = 8'h00;
                10: expected_byte = 8'h00;
                11: expected_byte = 8'h00;
                12: expected_byte = 8'h00;
                13: expected_byte = 8'h00;
                14: expected_byte = 8'hdd;
                15: expected_byte = 8'hcc;
                16: expected_byte = 8'hbb;
                default: expected_byte = 8'haa;
            endcase
        end
    endfunction

    // UART transmitter handshake model.
    always @(posedge clk) begin
        if (!rst_n) begin
            tx_busy        <= 1'b0;
            busy_count     <= 0;
            captured_count <= 0;
        end else if (tx_start && !tx_busy) begin
            captured[captured_count] <= tx_data;
            captured_count <= captured_count + 1;
            tx_busy <= 1'b1;
            busy_count <= 2;
        end else if (tx_busy) begin
            if (busy_count == 0) begin
                tx_busy <= 1'b0;
            end else begin
                busy_count <= busy_count - 1;
            end
        end
    end

    initial begin
        rx_ready = 1'b0;
        rx_data  = 8'd0;
        tx_busy  = 1'b0;
        seg      = 40'h55_44_33_22_11;
        led      = 32'haa_bb_cc_dd;

        repeat (3) @(posedge clk);
        rst_n = 1'b1;

        // Protocol commands: switch 1 on and key 1 on.
        send_rx(8'h81);
        send_rx(8'hc1);
        if (sw[0] !== 1'b1 || key[0] !== 1'b1)
            $fatal(1, "digital-twin SW/KEY update failed");

        // 0x80 requests the official 18-byte status frame.
        send_rx(8'h80);
        wait (captured_count == 18);
        wait (!tx_busy);

        for (i = 0; i < 18; i = i + 1) begin
            if (captured[i] !== expected_byte(i))
                $fatal(1, "status byte %0d mismatch: got %02x expected %02x",
                       i, captured[i], expected_byte(i));
        end

        $display("[PASS] digital-twin SW/KEY commands and 18-byte status frame");
        $finish;
    end

    initial begin
        repeat (2000) @(posedge clk);
        $fatal(1, "timeout");
    end
endmodule
