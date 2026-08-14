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
    output wire [39:0] virtual_seg  ,

    output wire fan_pwm             ,
    inout  wire i2c_sda             ,
    output wire i2c_scl
);

    wire w_clk_50Mhz, cpu_clk;
    wire w_clk_rst;

    wire [7:0] virtual_key;
    wire [63:0] virtual_sw;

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

    // FIFO-buffered operating-system console.  The UART remains on the
    // competition's fixed 50 MHz/9600 configuration while the CPU may run at
    // a different clock.  RT-Thread periodically announces console readiness
    // until the first RX byte, so transmit immediately instead of relying on a
    // fragile fixed connection-delay window.
    uart_fifo_wrapper #(
        .UART_CLK_FREQ(50000000),
        .BAUD_RATE(9600),
        .TX_FIFO_ADDR_BITS(8),
        .RX_FIFO_ADDR_BITS(6),
        .STARTUP_HOLD_CYCLES(0)
    ) cpu_uart_wrapper_inst (
        .cpu_clk(cpu_clk),
        .uart_clk(w_clk_50Mhz),
        .rst_n(w_clk_rst),
        .serial_rx(i_uart_rx),
        .serial_tx(o_uart_tx),
        .cpu_tx_valid_i(cpu_uart_tx_valid),
        .cpu_tx_data_i(cpu_uart_tx_data),
        .cpu_tx_busy_o(cpu_uart_tx_busy),
        .cpu_rx_valid_o(cpu_uart_rx_valid),
        .cpu_rx_data_o(cpu_uart_rx_data),
        .cpu_rx_consume_i(cpu_uart_rx_consume)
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
        .board_diag_status(),
        .fan_pwm(fan_pwm),
        .i2c_sda(i2c_sda),
        .i2c_scl(i2c_scl)
    );

endmodule
