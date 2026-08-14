`timescale 1ns / 1ps
`ifndef CPU_UART_BAUD_RATE
`define CPU_UART_BAUD_RATE 115200
`endif

module top_alientek_k7(
    input  wire       sys_clk_p,
    input  wire       sys_clk_n,
    input  wire       sys_rst_n,
    input  wire       uart_rxd,
    output wire       uart_txd,
    output wire [1:0] led,
    output wire       fan_pwm,
    inout  wire       i2c_sda,
    output wire       i2c_scl
);

    wire        clk_50mhz;
    wire        cpu_clk;
    wire        pll_locked;
    wire        board_reset_n;
    wire        soc_reset;
    wire        led2_active;
    reg  [25:0] led_heartbeat;
    reg         cpu_led_seen;
    reg         uart_tx_seen;

    wire [7:0]  virtual_key;
    wire [63:0] virtual_sw;
    wire [31:0] virtual_led;
    wire [39:0] virtual_seg;
    wire [7:0]  board_diag_status;

    wire        cpu_uart_rx_valid;
    wire [7:0]  cpu_uart_rx_data;
    wire        cpu_uart_rx_consume;
    wire        cpu_uart_tx_valid;
    wire [7:0]  cpu_uart_tx_data;
    wire        cpu_uart_tx_busy;

    assign board_reset_n = pll_locked && sys_rst_n;
    assign soc_reset = !board_reset_n;

    assign virtual_sw  = 64'd0;
    assign virtual_key = 8'd0;

    pll pll_inst(
        .clk_in1_p(sys_clk_p),
        .clk_in1_n(sys_clk_n),
        .clk_out1(clk_50mhz),
        .clk_out2(cpu_clk),
        .reset(1'b0),
        .locked(pll_locked)
    );

    always @(posedge cpu_clk) begin
        if (!board_reset_n) begin
            led_heartbeat <= 26'd0;
            cpu_led_seen  <= 1'b0;
            uart_tx_seen  <= 1'b0;
        end else begin
            led_heartbeat <= led_heartbeat + 26'd1;
            if (board_diag_status[6]) begin
                cpu_led_seen <= 1'b1;
            end
            if (cpu_uart_tx_valid) begin
                uart_tx_seen <= 1'b1;
            end
        end
    end

    uart_fifo_wrapper #(
        .UART_CLK_FREQ(50000000),
        .BAUD_RATE(`CPU_UART_BAUD_RATE),
        .TX_FIFO_ADDR_BITS(8),
        .RX_FIFO_ADDR_BITS(6),
        .STARTUP_HOLD_CYCLES(0)
    ) cpu_uart_wrapper_inst (
        .cpu_clk(cpu_clk),
        .uart_clk(clk_50mhz),
        .rst_n(board_reset_n),
        .serial_rx(uart_rxd),
        .serial_tx(uart_txd),
        .cpu_tx_valid_i(cpu_uart_tx_valid),
        .cpu_tx_data_i(cpu_uart_tx_data),
        .cpu_tx_busy_o(cpu_uart_tx_busy),
        .cpu_rx_valid_o(cpu_uart_rx_valid),
        .cpu_rx_data_o(cpu_uart_rx_data),
        .cpu_rx_consume_i(cpu_uart_rx_consume)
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
        .cpu_uart_tx_busy(cpu_uart_tx_busy),
        .board_diag_status(board_diag_status),
        .fan_pwm(fan_pwm),
        .i2c_sda(i2c_sda),
        .i2c_scl(i2c_scl)
    );

    assign led[0] = ~led_heartbeat[25];
    assign led2_active =
        (uart_tx_seen || cpu_led_seen) ? 1'b1 :
        board_diag_status[4]          ? led_heartbeat[25] :
        board_diag_status[3]          ? led_heartbeat[24] :
        board_diag_status[1]          ? led_heartbeat[23] :
                                        1'b0;
    assign led[1] = ~led2_active;

endmodule
