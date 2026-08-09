`timescale 1ns / 1ps

module tb_twin_uart_link;
    localparam integer CLK_FREQ  = 50_000_000;
    localparam integer BAUD_RATE = 9_600;
    localparam integer BIT_CLKS  = CLK_FREQ / BAUD_RATE;

    reg clk = 1'b0;
    reg rst_n = 1'b0;
    always #10 clk = ~clk;

    reg  uart_rx = 1'b1;
    wire uart_tx;
    wire [7:0] rx_data;
    wire rx_ready;
    wire tx_start;
    wire [7:0] tx_data;
    wire tx_busy;
    wire [63:0] sw;
    wire [7:0] key;
    reg [39:0] seg = 40'h55_44_33_22_11;
    reg [31:0] led = 32'haa_bb_cc_dd;

    integer i;
    reg [7:0] received [0:17];

    uart #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) uart_inst (
        .clk(clk),
        .rst_n(rst_n),
        .rx(uart_rx),
        .rx_data(rx_data),
        .rx_ready(rx_ready),
        .tx(uart_tx),
        .tx_data(tx_data),
        .tx_start(tx_start),
        .tx_busy(tx_busy)
    );

    twin_controller twin_controller_inst (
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

    task automatic wait_bit_clks(input integer count);
        begin
            repeat (count) @(posedge clk);
        end
    endtask

    task automatic uart_send(input [7:0] value);
        integer bit_index;
        begin
            uart_rx = 1'b0;
            wait_bit_clks(BIT_CLKS);
            for (bit_index = 0; bit_index < 8; bit_index = bit_index + 1) begin
                uart_rx = value[bit_index];
                wait_bit_clks(BIT_CLKS);
            end
            uart_rx = 1'b1;
            wait_bit_clks(BIT_CLKS);
        end
    endtask

    task automatic uart_receive(output [7:0] value);
        integer bit_index;
        begin
            @(negedge uart_tx);
            wait_bit_clks(BIT_CLKS + BIT_CLKS / 2);
            for (bit_index = 0; bit_index < 8; bit_index = bit_index + 1) begin
                value[bit_index] = uart_tx;
                wait_bit_clks(BIT_CLKS);
            end
            if (uart_tx !== 1'b1)
                $fatal(1, "UART stop bit was not high");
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
                5:  expected_byte = 8'h00;
                6:  expected_byte = 8'h00;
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

    initial begin
        repeat (10) @(posedge clk);
        rst_n = 1'b1;
        wait_bit_clks(BIT_CLKS * 2);

        // Official platform polling command.
        fork
            uart_send(8'h80);
            begin
                for (i = 0; i < 18; i = i + 1)
                    uart_receive(received[i]);
            end
        join

        for (i = 0; i < 18; i = i + 1) begin
            if (received[i] !== expected_byte(i))
                $fatal(1, "UART frame byte %0d mismatch: got %02x expected %02x",
                       i, received[i], expected_byte(i));
        end

        $display("[PASS] 50MHz/9600 UART received 0x80 and returned 18-byte twin frame");
        $finish;
    end

    initial begin
        #50_000_000;
        $fatal(1, "timeout");
    end
endmodule
