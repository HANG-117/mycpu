`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/16/2025 06:21:44 PM
// Design Name: 
// Module Name: top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module top(
    input  wire i_sys_clk_p         ,
    input  wire i_sys_clk_n         ,
    input  wire i_uart_rx           ,
    output wire o_uart_tx           ,

    output wire [31:0] virtual_led  ,
    output wire [39:0] virtual_seg
);

    wire w_clk_50Mhz, cpu_clk;
    wire w_clk_rst;

    wire [7:0] virtual_key;
    wire [63:0] virtual_sw;

    wire [7:0] uart_rx_data;
    wire       uart_rx_ready;
    wire       uart_tx_start;
    wire [7:0] uart_tx_data;
    wire       uart_tx_busy;

    wire       cpu_uart_rx_valid;
    wire [7:0] cpu_uart_rx_data;
    wire       cpu_uart_rx_consume;
    wire       cpu_uart_tx_valid;
    wire [7:0] cpu_uart_tx_data;
    wire       cpu_uart_tx_busy;

    assign virtual_key = 8'd0;
    assign virtual_sw  = 64'd0;

    pll pll_inst(
        .clk_in1_p(i_sys_clk_p),
        .clk_in1_n(i_sys_clk_n),
        .clk_out1(w_clk_50Mhz),
        .clk_out2(cpu_clk),
        .locked(w_clk_rst)
    );

    // The physical UART is the operating-system console.  It must run from
    // the dedicated 50 MHz peripheral clock at the competition's 9600 baud.
    uart #(
        .CLK_FREQ(50000000),
        .BAUD_RATE(9600)
    ) uart_inst(
        .clk(w_clk_50Mhz),
        .rst_n(w_clk_rst),
        .rx(i_uart_rx),
        .rx_data(uart_rx_data),
        .rx_ready(uart_rx_ready),
        .tx(o_uart_tx),
        .tx_data(uart_tx_data),
        .tx_start(uart_tx_start),
        .tx_busy(uart_tx_busy)
    );

    // CPU and UART use different clocks (for example 150 MHz and 50 MHz).
    // Preserve every one-cycle CPU TX request with a toggle handshake.
    uart_cdc_bridge uart_cdc_bridge_inst(
        .cpu_clk(cpu_clk),
        .uart_clk(w_clk_50Mhz),
        .rst_n(w_clk_rst),
        .cpu_tx_valid_i(cpu_uart_tx_valid),
        .cpu_tx_data_i(cpu_uart_tx_data),
        .cpu_tx_busy_o(cpu_uart_tx_busy),
        .cpu_rx_valid_o(cpu_uart_rx_valid),
        .cpu_rx_data_o(cpu_uart_rx_data),
        .cpu_rx_consume_i(cpu_uart_rx_consume),
        .uart_tx_start_o(uart_tx_start),
        .uart_tx_data_o(uart_tx_data),
        .uart_tx_busy_i(uart_tx_busy),
        .uart_rx_valid_i(uart_rx_ready),
        .uart_rx_data_i(uart_rx_data)
    );

    student_top student_top_inst(
        .w_cpu_clk(cpu_clk),
        .w_clk_50Mhz(w_clk_50Mhz),
        .w_clk_rst(~w_clk_rst),
        .virtual_key(virtual_key),
        .virtual_sw(virtual_sw),
        .virtual_led(virtual_led),
        .virtual_seg(virtual_seg),
        .cpu_uart_rx_valid(cpu_uart_rx_valid),
        .cpu_uart_rx_data(cpu_uart_rx_data),
        .cpu_uart_rx_consume(cpu_uart_rx_consume),
        .cpu_uart_tx_valid(cpu_uart_tx_valid),
        .cpu_uart_tx_data(cpu_uart_tx_data),
        .cpu_uart_tx_busy(cpu_uart_tx_busy),
        .board_diag_status()
    );

endmodule
