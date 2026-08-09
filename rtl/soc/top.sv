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


module top #(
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
    wire phy_uart_rx_valid;
    wire [7:0] phy_uart_rx_data;
    wire phy_uart_tx_start;
    wire [7:0] phy_uart_tx_data;
    wire phy_uart_tx_busy;
    wire [7:0] board_diag_status;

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
        .rx_data(phy_uart_rx_data),
        .rx_ready(phy_uart_rx_valid),
        .tx(o_uart_tx),
        .tx_data(phy_uart_tx_data),
        .tx_start(phy_uart_tx_start),
        .tx_busy(phy_uart_tx_busy)
    );

    board_uart_probe #(
        .BOOT_DELAY_CYCLES(CPU_CLK_FREQ_HZ / 100)
    ) board_uart_probe_inst (
        .clk(cpu_clk),
        .rst_n(w_clk_rst),
        .uart_rx_valid_i(phy_uart_rx_valid),
        .uart_rx_data_i(phy_uart_rx_data),
        .cpu_rx_valid_o(cpu_uart_rx_valid),
        .cpu_rx_data_o(cpu_uart_rx_data),
        .cpu_tx_start_i(cpu_uart_tx_valid),
        .cpu_tx_data_i(cpu_uart_tx_data),
        .cpu_tx_busy_o(cpu_uart_tx_busy),
        .phy_tx_busy_i(phy_uart_tx_busy),
        .phy_tx_start_o(phy_uart_tx_start),
        .phy_tx_data_o(phy_uart_tx_data),
        .status_i(board_diag_status),
        .probe_active_o()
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
        .cpu_uart_tx_busy(cpu_uart_tx_busy),
        .board_diag_status(board_diag_status)
    );

endmodule
