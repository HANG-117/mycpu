`timescale 1ns / 1ps
`ifndef CPU_UART_BAUD_RATE
`define CPU_UART_BAUD_RATE 9600
`endif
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


module top #(
    // pll_inst drives cpu_clk at 200 MHz (see fpga_build/ip/pll/pll.xci).
    // Keep the clock frequency configurable, but make the default match the
    // generated clock so the UART divisor is correct on the board.
    parameter integer CPU_CLK_FREQ_HZ = 200_000_000,
    parameter integer UART_BAUD_RATE  = 9_600
)(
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

    wire [31:0] cpu_virtual_led;
    wire [39:0] cpu_virtual_seg;
    wire cpu_uart_rx_valid;
    wire [7:0] cpu_uart_rx_data;
    wire cpu_uart_rx_consume;
    wire cpu_uart_tx_valid;
    wire [7:0] cpu_uart_tx_data;
    wire cpu_uart_tx_busy;

    pll pll_inst(
        .clk_in1_p(i_sys_clk_p),
        .clk_in1_n(i_sys_clk_n),
        .clk_out1(w_clk_50Mhz),
        .clk_out2(cpu_clk),
        .locked(w_clk_rst)
    );

    // RT-Thread board mode: the physical UART belongs to the CPU directly.
    // The former digital-twin controller has intentionally been removed from
    // this top level so no Verilog define is required to expose the MSH shell.
    assign virtual_sw = 64'd0;
    assign virtual_key = 8'd0;
    assign virtual_led = cpu_virtual_led;
    assign virtual_seg = cpu_virtual_seg;

    uart #(
        .CLK_FREQ(CPU_CLK_FREQ_HZ),
        .BAUD_RATE(UART_BAUD_RATE)
    ) uart_inst(
        .clk(cpu_clk),
        .rst_n(w_clk_rst),
        .rx(i_uart_rx),
        .rx_data(cpu_uart_rx_data),
        .rx_ready(cpu_uart_rx_valid),
        .tx(o_uart_tx),
        .tx_data(cpu_uart_tx_data),
        .tx_start(cpu_uart_tx_valid),
        .tx_busy(cpu_uart_tx_busy)
    );

    student_top student_top_inst(
        .w_cpu_clk(cpu_clk),
        .w_clk_50Mhz(w_clk_50Mhz),
        .w_clk_rst(~w_clk_rst),
        .virtual_key(virtual_key),
        .virtual_sw(virtual_sw),
        .virtual_led(cpu_virtual_led),
        .virtual_seg(cpu_virtual_seg),
        .cpu_uart_rx_valid(cpu_uart_rx_valid),
        .cpu_uart_rx_data(cpu_uart_rx_data),
        .cpu_uart_rx_consume(cpu_uart_rx_consume),
        .cpu_uart_tx_valid(cpu_uart_tx_valid),
        .cpu_uart_tx_data(cpu_uart_tx_data),
        .cpu_uart_tx_busy(cpu_uart_tx_busy)
    );

endmodule
