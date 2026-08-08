`timescale 1ns / 1ps
`ifndef CPU_UART_BAUD_RATE
`define CPU_UART_BAUD_RATE 115200
`endif
`ifndef CPU_CLK_FREQ_HZ
`define CPU_CLK_FREQ_HZ 150000000
`endif

module top_alientek_k7(
    input  wire       sys_clk_p,
    input  wire       sys_clk_n,
    input  wire       sys_rst_n,
    input  wire       uart_rxd,
    output wire       uart_txd,
    output wire [1:0] led
);

    localparam int CPU_CLK_FREQ_HZ = `CPU_CLK_FREQ_HZ;

    wire        clk_50mhz;
    wire        cpu_clk;
    wire        pll_locked;
    wire        pll_reset;
    wire        soc_reset;
    (* ASYNC_REG = "TRUE" *) reg [2:0] cpu_reset_sync = 3'b111;

    wire [7:0]  virtual_key;
    wire [63:0] virtual_sw;
    wire [31:0] virtual_led;
    wire [39:0] virtual_seg;

    wire        cpu_uart_rx_valid;
    wire [7:0]  cpu_uart_rx_data;
    wire        cpu_uart_rx_consume;
    wire        cpu_uart_tx_valid;
    wire [7:0]  cpu_uart_tx_data;
    wire        cpu_uart_tx_busy;

    assign pll_reset = ~sys_rst_n;
    assign soc_reset = cpu_reset_sync[2];

    assign virtual_sw  = 64'd0;
    assign virtual_key = 8'd0;

    pll pll_inst(
        .clk_in1_p(sys_clk_p),
        .clk_in1_n(sys_clk_n),
        .clk_out1(clk_50mhz),
        .clk_out2(cpu_clk),
        .reset(pll_reset),
        .locked(pll_locked)
    );

    always @(posedge cpu_clk or negedge pll_locked) begin
        if (!pll_locked) begin
            cpu_reset_sync <= 3'b111;
        end else begin
            cpu_reset_sync <= {cpu_reset_sync[1:0], 1'b0};
        end
    end

    uart #(
        .CLK_FREQ(CPU_CLK_FREQ_HZ),
        .BAUD_RATE(`CPU_UART_BAUD_RATE)
    ) cpu_uart_inst(
        .clk(cpu_clk),
        .rst_n(~soc_reset),
        .rx(uart_rxd),
        .rx_data(cpu_uart_rx_data),
        .rx_ready(cpu_uart_rx_valid),
        .tx(uart_txd),
        .tx_data(cpu_uart_tx_data),
        .tx_start(cpu_uart_tx_valid),
        .tx_busy(cpu_uart_tx_busy)
    );

    student_top student_top_inst(
        .w_cpu_clk(cpu_clk),
        .w_clk_50Mhz(clk_50mhz),
        .w_clk_rst(soc_reset),
        .virtual_key(virtual_key),
        .virtual_sw(virtual_sw),
        .virtual_led(virtual_led),
        .virtual_seg(virtual_seg),
        .cpu_uart_rx_valid(cpu_uart_rx_valid),
        .cpu_uart_rx_data(cpu_uart_rx_data),
        .cpu_uart_rx_consume(cpu_uart_rx_consume),
        .cpu_uart_tx_valid(cpu_uart_tx_valid),
        .cpu_uart_tx_data(cpu_uart_tx_data),
        .cpu_uart_tx_busy(cpu_uart_tx_busy)
    );

    assign led[0] = virtual_led[0] | virtual_led[31];
    assign led[1] = virtual_led[1] | virtual_led[26];

endmodule
