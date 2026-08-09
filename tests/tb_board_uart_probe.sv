`timescale 1ns / 1ps

module tb_board_uart_probe;
    reg clk = 1'b0;
    reg rst_n = 1'b0;
    always #5 clk = ~clk;

    reg        uart_rx_valid;
    reg [7:0]  uart_rx_data;
    wire       cpu_rx_valid;
    wire [7:0] cpu_rx_data;
    reg        cpu_tx_start;
    reg [7:0]  cpu_tx_data;
    wire       cpu_tx_busy;
    reg        phy_tx_busy;
    wire       phy_tx_start;
    wire [7:0] phy_tx_data;
    wire       probe_active;
    reg [7:0]  status;

    reg [7:0] captured [0:63];
    integer captured_count;
    integer busy_count;
    integer i;

    board_uart_probe #(
        .BOOT_DELAY_CYCLES(3)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .uart_rx_valid_i(uart_rx_valid),
        .uart_rx_data_i(uart_rx_data),
        .cpu_rx_valid_o(cpu_rx_valid),
        .cpu_rx_data_o(cpu_rx_data),
        .cpu_tx_start_i(cpu_tx_start),
        .cpu_tx_data_i(cpu_tx_data),
        .cpu_tx_busy_o(cpu_tx_busy),
        .phy_tx_busy_i(phy_tx_busy),
        .phy_tx_start_o(phy_tx_start),
        .phy_tx_data_o(phy_tx_data),
        .status_i(status),
        .probe_active_o(probe_active)
    );

    function automatic [7:0] expected_boot(input integer index);
        reg [8*23-1:0] message;
        begin
            message = {8'h0d, 8'h0a, "[MYCPU-FPGA-ONLINE]", 8'h0d, 8'h0a};
            expected_boot = message[(23-index)*8-1 -: 8];
        end
    endfunction

    function automatic [7:0] expected_status(input integer index);
        reg [8*26-1:0] message;
        begin
            message = {8'h0d, 8'h0a, "[MYCPU-FPGA STATUS=A5]", 8'h0d, 8'h0a};
            expected_status = message[(26-index)*8-1 -: 8];
        end
    endfunction

    // Small stand-in for uart.sv: accept a start pulse, assert busy, then
    // release it so the probe advances to the next byte.
    always @(posedge clk) begin
        if (!rst_n) begin
            phy_tx_busy   <= 1'b0;
            busy_count    <= 0;
            captured_count <= 0;
        end else if (phy_tx_start && !phy_tx_busy) begin
            captured[captured_count] <= phy_tx_data;
            captured_count <= captured_count + 1;
            phy_tx_busy <= 1'b1;
            busy_count <= 2;
        end else if (phy_tx_busy) begin
            if (busy_count == 0) begin
                phy_tx_busy <= 1'b0;
            end else begin
                busy_count <= busy_count - 1;
            end
        end
    end

    initial begin
        uart_rx_valid = 1'b0;
        uart_rx_data  = 8'd0;
        cpu_tx_start  = 1'b0;
        cpu_tx_data   = 8'd0;
        phy_tx_busy   = 1'b0;
        status        = 8'ha5;

        repeat (3) @(posedge clk);
        rst_n = 1'b1;
        if (!cpu_tx_busy || !probe_active) $fatal(1, "boot probe did not reserve UART");

        wait (captured_count == 23);
        wait (!cpu_tx_busy);
        for (i = 0; i < 23; i = i + 1) begin
            if (captured[i] !== expected_boot(i))
                $fatal(1, "boot byte %0d mismatch: got %02x", i, captured[i]);
        end

        // Normal CPU TX passes through after the boot signature.
        @(negedge clk);
        cpu_tx_data  = "Z";
        cpu_tx_start = 1'b1;
        @(negedge clk);
        cpu_tx_start = 1'b0;
        wait (captured_count == 24);
        wait (!phy_tx_busy);
        if (captured[23] !== "Z") $fatal(1, "CPU TX did not pass through");

        // Ordinary RX reaches the CPU.
        @(negedge clk);
        uart_rx_data  = "x";
        uart_rx_valid = 1'b1;
        #1;
        if (!cpu_rx_valid || cpu_rx_data != "x") $fatal(1, "normal RX was blocked");
        @(negedge clk);
        uart_rx_valid = 1'b0;

        // ENQ is consumed and requests a fresh status signature.
        repeat (2) @(negedge clk);
        uart_rx_data  = 8'h05;
        uart_rx_valid = 1'b1;
        #1;
        if (cpu_rx_valid) $fatal(1, "ENQ leaked into CPU console");
        @(negedge clk);
        uart_rx_valid = 1'b0;

        wait (captured_count == 50);
        wait (!cpu_tx_busy);
        for (i = 0; i < 26; i = i + 1) begin
            if (captured[i + 24] !== expected_status(i))
                $fatal(1, "status byte %0d mismatch: got %02x", i, captured[i + 24]);
        end

        $display("[PASS] board UART boot banner, CPU pass-through, and ENQ probe");
        $finish;
    end

    initial begin
        repeat (4000) @(posedge clk);
        $fatal(1, "timeout");
    end
endmodule
