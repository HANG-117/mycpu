`timescale 1ns / 1ps

module tb_uart_cdc_bridge;
    localparam integer UART_CLK_FREQ = 50_000_000;
    localparam integer BAUD_RATE = 9_600;
    localparam integer BAUD_DIV = UART_CLK_FREQ / BAUD_RATE;

    reg cpu_clk = 1'b0;
    reg uart_clk = 1'b0;
    reg rst_n = 1'b0;

    always #3.333 cpu_clk = ~cpu_clk;
    always #10 uart_clk = ~uart_clk;

    reg       cpu_tx_valid = 1'b0;
    reg [7:0] cpu_tx_data = 8'd0;
    wire      cpu_tx_busy;
    wire      cpu_rx_valid;
    wire [7:0] cpu_rx_data;
    reg       cpu_rx_consume = 1'b0;

    wire      uart_tx_start;
    wire [7:0] uart_tx_data;
    wire      uart_tx_busy;
    reg       serial_rx = 1'b1;
    wire [7:0] uart_rx_data;
    wire      uart_rx_ready;
    wire      serial_tx;

    uart_cdc_bridge dut (
        .cpu_clk(cpu_clk),
        .uart_clk(uart_clk),
        .rst_n(rst_n),
        .cpu_tx_valid_i(cpu_tx_valid),
        .cpu_tx_data_i(cpu_tx_data),
        .cpu_tx_busy_o(cpu_tx_busy),
        .cpu_rx_valid_o(cpu_rx_valid),
        .cpu_rx_data_o(cpu_rx_data),
        .cpu_rx_consume_i(cpu_rx_consume),
        .uart_tx_start_o(uart_tx_start),
        .uart_tx_data_o(uart_tx_data),
        .uart_tx_busy_i(uart_tx_busy),
        .uart_rx_valid_i(uart_rx_ready),
        .uart_rx_data_i(uart_rx_data)
    );

    uart #(
        .CLK_FREQ(UART_CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) uart_inst (
        .clk(uart_clk),
        .rst_n(rst_n),
        .rx(serial_rx),
        .rx_data(uart_rx_data),
        .rx_ready(uart_rx_ready),
        .tx(serial_tx),
        .tx_data(uart_tx_data),
        .tx_start(uart_tx_start),
        .tx_busy(uart_tx_busy)
    );

    task automatic cpu_send(input [7:0] value);
        begin
            while (cpu_tx_busy)
                @(posedge cpu_clk);
            @(posedge cpu_clk);
            cpu_tx_data <= value;
            cpu_tx_valid <= 1'b1;
            @(posedge cpu_clk);
            cpu_tx_valid <= 1'b0;
        end
    endtask

    task automatic decode_serial_tx(output [7:0] value);
        integer bit_index;
        begin
            @(negedge serial_tx);
            repeat (BAUD_DIV + BAUD_DIV/2) @(posedge uart_clk);
            for (bit_index = 0; bit_index < 8; bit_index = bit_index + 1) begin
                value[bit_index] = serial_tx;
                repeat (BAUD_DIV) @(posedge uart_clk);
            end
            if (serial_tx !== 1'b1)
                $fatal(1, "UART stop bit was not high");
        end
    endtask

    task automatic drive_serial_rx(input [7:0] value);
        integer bit_index;
        begin
            @(negedge uart_clk);
            serial_rx = 1'b0;
            repeat (BAUD_DIV) @(posedge uart_clk);
            for (bit_index = 0; bit_index < 8; bit_index = bit_index + 1) begin
                serial_rx = value[bit_index];
                repeat (BAUD_DIV) @(posedge uart_clk);
            end
            serial_rx = 1'b1;
            repeat (BAUD_DIV) @(posedge uart_clk);
        end
    endtask

    reg [7:0] decoded;

    initial begin
        repeat (8) @(posedge uart_clk);
        rst_n = 1'b1;
        repeat (8) @(posedge cpu_clk);

        fork
            cpu_send(8'hA5);
            decode_serial_tx(decoded);
        join

        if (decoded !== 8'hA5)
            $fatal(1, "CPU-to-UART CDC mismatch: got %02h", decoded);

        drive_serial_rx(8'h3C);
        wait (cpu_rx_valid);
        if (cpu_rx_data !== 8'h3C)
            $fatal(1, "UART-to-CPU CDC mismatch: got %02h", cpu_rx_data);

        @(posedge cpu_clk);
        cpu_rx_consume <= 1'b1;
        @(posedge cpu_clk);
        cpu_rx_consume <= 1'b0;
        wait (!cpu_rx_valid);

        $display("[PASS] 150MHz CPU pulses cross to 50MHz/9600 UART in both directions");
        $finish;
    end

    initial begin
        #10_000_000;
        $fatal(1, "timeout");
    end

endmodule
