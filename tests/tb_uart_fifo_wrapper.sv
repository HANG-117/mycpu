`timescale 1ns / 1ps

module tb_uart_fifo_wrapper;
    localparam integer UART_CLK_FREQ = 50_000_000;
    localparam integer BAUD_RATE = 9_600;
    localparam integer BAUD_DIV = UART_CLK_FREQ / BAUD_RATE;
    localparam integer TEST_BYTES = 40;

    reg cpu_clk = 1'b0;
    reg uart_clk = 1'b0;
    reg rst_n = 1'b0;

    always #3.333 cpu_clk = ~cpu_clk;
    always #10 uart_clk = ~uart_clk;

    reg        cpu_tx_valid = 1'b0;
    reg  [7:0] cpu_tx_data = 8'd0;
    wire       cpu_tx_busy;
    wire       cpu_rx_valid;
    wire [7:0] cpu_rx_data;
    reg        cpu_rx_consume = 1'b0;
    reg        serial_rx = 1'b1;
    wire       serial_tx;

    uart_fifo_wrapper #(
        .UART_CLK_FREQ(UART_CLK_FREQ),
        .BAUD_RATE(BAUD_RATE),
        .TX_FIFO_ADDR_BITS(6),
        .RX_FIFO_ADDR_BITS(6),
        .STARTUP_HOLD_CYCLES(100)
    ) dut (
        .cpu_clk(cpu_clk),
        .uart_clk(uart_clk),
        .rst_n(rst_n),
        .serial_rx(serial_rx),
        .serial_tx(serial_tx),
        .cpu_tx_valid_i(cpu_tx_valid),
        .cpu_tx_data_i(cpu_tx_data),
        .cpu_tx_busy_o(cpu_tx_busy),
        .cpu_rx_valid_o(cpu_rx_valid),
        .cpu_rx_data_o(cpu_rx_data),
        .cpu_rx_consume_i(cpu_rx_consume)
    );

    function automatic [7:0] pattern_byte(input integer index);
        begin
            case (index % 8)
                0: pattern_byte = "c";
                1: pattern_byte = "o";
                2: pattern_byte = "r";
                3: pattern_byte = "e";
                4: pattern_byte = "m";
                5: pattern_byte = "a";
                6: pattern_byte = "r";
                default: pattern_byte = "k";
            endcase
        end
    endfunction

    task automatic cpu_send(input [7:0] value);
        begin
            while (cpu_tx_busy)
                @(posedge cpu_clk);
            @(posedge cpu_clk);
            cpu_tx_data = value;
            cpu_tx_valid = 1'b1;
            @(posedge cpu_clk);
            cpu_tx_valid = 1'b0;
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
    integer tx_send_index;
    integer tx_recv_index;
    integer rx_index;

    initial begin
        repeat (8) @(posedge uart_clk);
        rst_n = 1'b1;
        repeat (8) @(posedge cpu_clk);

        // Queue one boot byte and verify it stays silent during the configured
        // startup hold instead of being lost before the terminal connects.
        cpu_send(pattern_byte(0));
        repeat (60) @(posedge uart_clk);
        if (serial_tx !== 1'b1)
            $fatal(1, "startup TX escaped before hold interval completed");

        // Fill TX much faster than 9600 baud and check every serialized byte.
        fork
            begin
                for (tx_send_index = 1; tx_send_index < TEST_BYTES; tx_send_index = tx_send_index + 1)
                    cpu_send(pattern_byte(tx_send_index));
            end
            begin
                for (tx_recv_index = 0; tx_recv_index < TEST_BYTES; tx_recv_index = tx_recv_index + 1) begin
                    decode_serial_tx(decoded);
                    if (decoded !== pattern_byte(tx_recv_index))
                        $fatal(1, "TX FIFO mismatch at %0d: expected %02h got %02h",
                               tx_recv_index, pattern_byte(tx_recv_index), decoded);
                end
            end
        join

        // Fill RX with a back-to-back terminal burst, then drain it later.
        for (rx_index = 0; rx_index < TEST_BYTES; rx_index = rx_index + 1)
            drive_serial_rx(pattern_byte(rx_index));

        for (rx_index = 0; rx_index < TEST_BYTES; rx_index = rx_index + 1) begin
            wait (cpu_rx_valid);
            if (cpu_rx_data !== pattern_byte(rx_index))
                $fatal(1, "RX FIFO mismatch at %0d: expected %02h got %02h",
                       rx_index, pattern_byte(rx_index), cpu_rx_data);
            @(posedge cpu_clk);
            cpu_rx_consume = 1'b1;
            @(posedge cpu_clk);
            cpu_rx_consume = 1'b0;
        end
        wait (!cpu_rx_valid);

        $display("[PASS] FIFO UART preserved delayed boot TX and ordered 40-byte TX/RX bursts");
        $finish;
    end

    initial begin
        #120_000_000;
        $fatal(1, "timeout");
    end
endmodule
