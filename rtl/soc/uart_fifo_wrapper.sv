`timescale 1ns / 1ps

// Small dual-clock FIFO with Gray-coded pointer synchronization.  The memory
// uses an asynchronous read port so the head byte is stable before the reader
// advances it; the synchronized write pointer guarantees that byte was
// committed before rd_empty is released.
module uart_async_fifo #(
    parameter integer DATA_WIDTH = 8,
    parameter integer ADDR_WIDTH = 6
) (
    input  wire                  wr_clk,
    input  wire                  wr_rst_n,
    input  wire                  wr_en,
    input  wire [DATA_WIDTH-1:0] wr_data,
    output wire                  wr_full,

    input  wire                  rd_clk,
    input  wire                  rd_rst_n,
    input  wire                  rd_en,
    output wire [DATA_WIDTH-1:0] rd_data,
    output wire                  rd_empty
);
    localparam integer PTR_WIDTH = ADDR_WIDTH + 1;

    (* ram_style = "distributed" *)
    reg [DATA_WIDTH-1:0] mem [0:(1 << ADDR_WIDTH)-1];

    reg [PTR_WIDTH-1:0] wr_bin;
    reg [PTR_WIDTH-1:0] wr_gray;
    reg [PTR_WIDTH-1:0] rd_bin;
    reg [PTR_WIDTH-1:0] rd_gray;

    (* ASYNC_REG = "TRUE" *) reg [PTR_WIDTH-1:0] rd_gray_wr_d1;
    (* ASYNC_REG = "TRUE" *) reg [PTR_WIDTH-1:0] rd_gray_wr_d2;
    (* ASYNC_REG = "TRUE" *) reg [PTR_WIDTH-1:0] wr_gray_rd_d1;
    (* ASYNC_REG = "TRUE" *) reg [PTR_WIDTH-1:0] wr_gray_rd_d2;

    wire [PTR_WIDTH-1:0] wr_bin_inc =
        wr_bin + {{(PTR_WIDTH-1){1'b0}}, 1'b1};
    wire [PTR_WIDTH-1:0] wr_gray_inc = (wr_bin_inc >> 1) ^ wr_bin_inc;
    wire [PTR_WIDTH-1:0] rd_bin_inc =
        rd_bin + {{(PTR_WIDTH-1){1'b0}}, 1'b1};
    wire [PTR_WIDTH-1:0] rd_gray_inc = (rd_bin_inc >> 1) ^ rd_bin_inc;

    assign wr_full =
        wr_gray == {~rd_gray_wr_d2[PTR_WIDTH-1:PTR_WIDTH-2],
                     rd_gray_wr_d2[PTR_WIDTH-3:0]};
    assign rd_empty = rd_gray == wr_gray_rd_d2;
    assign rd_data = mem[rd_bin[ADDR_WIDTH-1:0]];

    always @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n) begin
            wr_bin <= {PTR_WIDTH{1'b0}};
            wr_gray <= {PTR_WIDTH{1'b0}};
            rd_gray_wr_d1 <= {PTR_WIDTH{1'b0}};
            rd_gray_wr_d2 <= {PTR_WIDTH{1'b0}};
        end else begin
            rd_gray_wr_d1 <= rd_gray;
            rd_gray_wr_d2 <= rd_gray_wr_d1;

            if (wr_en && !wr_full) begin
                mem[wr_bin[ADDR_WIDTH-1:0]] <= wr_data;
                wr_bin <= wr_bin_inc;
                wr_gray <= wr_gray_inc;
            end
        end
    end

    always @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            rd_bin <= {PTR_WIDTH{1'b0}};
            rd_gray <= {PTR_WIDTH{1'b0}};
            wr_gray_rd_d1 <= {PTR_WIDTH{1'b0}};
            wr_gray_rd_d2 <= {PTR_WIDTH{1'b0}};
        end else begin
            wr_gray_rd_d1 <= wr_gray;
            wr_gray_rd_d2 <= wr_gray_rd_d1;

            if (rd_en && !rd_empty) begin
                rd_bin <= rd_bin_inc;
                rd_gray <= rd_gray_inc;
            end
        end
    end
endmodule


// FIFO-buffered operating-system UART console.
//
// - CPU side can run at an independently selected frequency.
// - The physical UART remains on uart_clk (50 MHz for the competition board).
// - TX data is buffered while the host COM/TCP path is starting.
// - Transmission begins automatically after STARTUP_HOLD_CYCLES, or
//   immediately after any byte is seen from the host.
module uart_fifo_wrapper #(
    parameter integer UART_CLK_FREQ = 50_000_000,
    parameter integer BAUD_RATE = 9_600,
    parameter integer TX_FIFO_ADDR_BITS = 8,
    parameter integer RX_FIFO_ADDR_BITS = 6,
    parameter integer STARTUP_HOLD_CYCLES = 100_000_000
) (
    input  wire       cpu_clk,
    input  wire       uart_clk,
    input  wire       rst_n,

    input  wire       serial_rx,
    output wire       serial_tx,

    input  wire       cpu_tx_valid_i,
    input  wire [7:0] cpu_tx_data_i,
    output wire       cpu_tx_busy_o,

    output wire       cpu_rx_valid_o,
    output wire [7:0] cpu_rx_data_o,
    input  wire       cpu_rx_consume_i
);
    wire [7:0] uart_rx_data;
    wire       uart_rx_ready;
    reg        uart_rx_ready_d;
    wire       uart_rx_byte = uart_rx_ready && !uart_rx_ready_d;

    reg        uart_tx_start;
    reg  [7:0] uart_tx_data;
    wire       uart_tx_busy;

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

    // CPU -> UART TX FIFO.  BUSY means FIFO full, so software may enqueue
    // multiple characters without waiting one millisecond per UART byte.
    wire       tx_fifo_full;
    wire       tx_fifo_empty;
    wire [7:0] tx_fifo_head;
    reg        tx_fifo_pop;

    assign cpu_tx_busy_o = tx_fifo_full;

    uart_async_fifo #(
        .DATA_WIDTH(8),
        .ADDR_WIDTH(TX_FIFO_ADDR_BITS)
    ) tx_fifo (
        .wr_clk(cpu_clk),
        .wr_rst_n(rst_n),
        .wr_en(cpu_tx_valid_i),
        .wr_data(cpu_tx_data_i),
        .wr_full(tx_fifo_full),
        .rd_clk(uart_clk),
        .rd_rst_n(rst_n),
        .rd_en(tx_fifo_pop),
        .rd_data(tx_fifo_head),
        .rd_empty(tx_fifo_empty)
    );

    // UART -> CPU RX FIFO.  A 64-byte default depth absorbs a complete
    // terminal command even when RT-Thread polls the console later.
    wire rx_fifo_full;
    wire rx_fifo_empty;

    assign cpu_rx_valid_o = !rx_fifo_empty;

    uart_async_fifo #(
        .DATA_WIDTH(8),
        .ADDR_WIDTH(RX_FIFO_ADDR_BITS)
    ) rx_fifo (
        .wr_clk(uart_clk),
        .wr_rst_n(rst_n),
        .wr_en(uart_rx_byte),
        .wr_data(uart_rx_data),
        .wr_full(rx_fifo_full),
        .rd_clk(cpu_clk),
        .rd_rst_n(rst_n),
        .rd_en(cpu_rx_consume_i),
        .rd_data(cpu_rx_data_o),
        .rd_empty(rx_fifo_empty)
    );

    // The board has no physical "terminal connected" input.  Hold the boot
    // log for two seconds by default, but release immediately if the host
    // sends any byte.  Open COM51 before programming/resetting for a complete
    // boot log; output sent after release cannot be replayed to a late client.
    reg [31:0] startup_hold_count;
    reg        host_activity_seen;

    wire startup_hold_done =
        (STARTUP_HOLD_CYCLES == 0) ? 1'b1 :
        (startup_hold_count >= STARTUP_HOLD_CYCLES - 1);
    wire tx_release = startup_hold_done || host_activity_seen;

    always @(posedge uart_clk or negedge rst_n) begin
        if (!rst_n) begin
            uart_rx_ready_d <= 1'b0;
            startup_hold_count <= 32'd0;
            host_activity_seen <= 1'b0;
        end else begin
            uart_rx_ready_d <= uart_rx_ready;

            if (!startup_hold_done)
                startup_hold_count <= startup_hold_count + 32'd1;
            if (uart_rx_byte)
                host_activity_seen <= 1'b1;
        end
    end

    localparam [1:0] TX_IDLE      = 2'd0;
    localparam [1:0] TX_START     = 2'd1;
    localparam [1:0] TX_WAIT_BUSY = 2'd2;
    reg [1:0] tx_state;

    always @(posedge uart_clk or negedge rst_n) begin
        if (!rst_n) begin
            uart_tx_start <= 1'b0;
            uart_tx_data <= 8'd0;
            tx_fifo_pop <= 1'b0;
            tx_state <= TX_IDLE;
        end else begin
            uart_tx_start <= 1'b0;
            tx_fifo_pop <= 1'b0;

            case (tx_state)
                TX_IDLE: begin
                    if (tx_release && !tx_fifo_empty && !uart_tx_busy) begin
                        uart_tx_data <= tx_fifo_head;
                        tx_fifo_pop <= 1'b1;
                        tx_state <= TX_START;
                    end
                end

                TX_START: begin
                    uart_tx_start <= 1'b1;
                    tx_state <= TX_WAIT_BUSY;
                end

                TX_WAIT_BUSY: begin
                    if (uart_tx_busy)
                        tx_state <= TX_IDLE;
                end

                default: tx_state <= TX_IDLE;
            endcase
        end
    end

endmodule
