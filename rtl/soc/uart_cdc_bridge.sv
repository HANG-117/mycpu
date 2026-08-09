`timescale 1ns / 1ps

// Bridge the CPU MMIO UART interface to a UART running in a different clock
// domain.  The CPU side emits a one-cycle TX pulse; a toggle handshake keeps
// that request and its byte stable until the UART clock domain accepts it.
// Received bytes are likewise held until software reads the RX register.
module uart_cdc_bridge (
    input  wire       cpu_clk,
    input  wire       uart_clk,
    input  wire       rst_n,

    input  wire       cpu_tx_valid_i,
    input  wire [7:0] cpu_tx_data_i,
    output wire       cpu_tx_busy_o,

    output reg        cpu_rx_valid_o,
    output reg  [7:0] cpu_rx_data_o,
    input  wire       cpu_rx_consume_i,

    output reg        uart_tx_start_o,
    output reg  [7:0] uart_tx_data_o,
    input  wire       uart_tx_busy_i,

    input  wire       uart_rx_valid_i,
    input  wire [7:0] uart_rx_data_i
);

    // CPU -> UART request toggle and stable bundled data.
    reg [7:0] cpu_tx_data_hold;
    reg       cpu_tx_req_toggle;

    (* ASYNC_REG = "TRUE" *) reg uart_tx_ack_cpu_d1;
    (* ASYNC_REG = "TRUE" *) reg uart_tx_ack_cpu_d2;
    (* ASYNC_REG = "TRUE" *) reg uart_busy_cpu_d1;
    (* ASYNC_REG = "TRUE" *) reg uart_busy_cpu_d2;

    reg uart_tx_ack_toggle;

    wire cpu_tx_pending = cpu_tx_req_toggle != uart_tx_ack_cpu_d2;
    assign cpu_tx_busy_o = cpu_tx_pending || uart_busy_cpu_d2;

    always @(posedge cpu_clk or negedge rst_n) begin
        if (!rst_n) begin
            cpu_tx_data_hold  <= 8'd0;
            cpu_tx_req_toggle <= 1'b0;
            uart_tx_ack_cpu_d1 <= 1'b0;
            uart_tx_ack_cpu_d2 <= 1'b0;
            uart_busy_cpu_d1   <= 1'b0;
            uart_busy_cpu_d2   <= 1'b0;
        end else begin
            uart_tx_ack_cpu_d1 <= uart_tx_ack_toggle;
            uart_tx_ack_cpu_d2 <= uart_tx_ack_cpu_d1;
            uart_busy_cpu_d1   <= uart_tx_busy_i;
            uart_busy_cpu_d2   <= uart_busy_cpu_d1;

            if (cpu_tx_valid_i && !cpu_tx_busy_o) begin
                cpu_tx_data_hold  <= cpu_tx_data_i;
                cpu_tx_req_toggle <= ~cpu_tx_req_toggle;
            end
        end
    end

    (* ASYNC_REG = "TRUE" *) reg cpu_tx_req_uart_d1;
    (* ASYNC_REG = "TRUE" *) reg cpu_tx_req_uart_d2;
    reg [7:0] cpu_tx_data_uart_d1;
    reg [7:0] cpu_tx_data_uart_d2;

    localparam [1:0] TX_WAIT_REQ  = 2'd0;
    localparam [1:0] TX_LAUNCH    = 2'd1;
    localparam [1:0] TX_WAIT_BUSY = 2'd2;
    reg [1:0] tx_cdc_state;

    always @(posedge uart_clk or negedge rst_n) begin
        if (!rst_n) begin
            cpu_tx_req_uart_d1 <= 1'b0;
            cpu_tx_req_uart_d2 <= 1'b0;
            cpu_tx_data_uart_d1 <= 8'd0;
            cpu_tx_data_uart_d2 <= 8'd0;
            uart_tx_ack_toggle <= 1'b0;
            uart_tx_start_o <= 1'b0;
            uart_tx_data_o <= 8'd0;
            tx_cdc_state <= TX_WAIT_REQ;
        end else begin
            cpu_tx_req_uart_d1 <= cpu_tx_req_toggle;
            cpu_tx_req_uart_d2 <= cpu_tx_req_uart_d1;
            cpu_tx_data_uart_d1 <= cpu_tx_data_hold;
            cpu_tx_data_uart_d2 <= cpu_tx_data_uart_d1;
            uart_tx_start_o <= 1'b0;

            case (tx_cdc_state)
                TX_WAIT_REQ: begin
                    if (cpu_tx_req_uart_d2 != uart_tx_ack_toggle)
                        tx_cdc_state <= TX_LAUNCH;
                end

                TX_LAUNCH: begin
                    if (!uart_tx_busy_i) begin
                        uart_tx_data_o  <= cpu_tx_data_uart_d2;
                        uart_tx_start_o <= 1'b1;
                        tx_cdc_state    <= TX_WAIT_BUSY;
                    end
                end

                TX_WAIT_BUSY: begin
                    if (uart_tx_busy_i) begin
                        uart_tx_ack_toggle <= cpu_tx_req_uart_d2;
                        tx_cdc_state <= TX_WAIT_REQ;
                    end
                end

                default: tx_cdc_state <= TX_WAIT_REQ;
            endcase
        end
    end

    // UART -> CPU receive toggle.  The UART side accepts a new byte only when
    // the previous byte has been consumed by software.
    reg       uart_rx_valid_d;
    reg [7:0] uart_rx_data_hold;
    reg       uart_rx_req_toggle;

    (* ASYNC_REG = "TRUE" *) reg cpu_rx_ack_uart_d1;
    (* ASYNC_REG = "TRUE" *) reg cpu_rx_ack_uart_d2;
    reg cpu_rx_ack_toggle;

    always @(posedge uart_clk or negedge rst_n) begin
        if (!rst_n) begin
            uart_rx_valid_d <= 1'b0;
            uart_rx_data_hold <= 8'd0;
            uart_rx_req_toggle <= 1'b0;
            cpu_rx_ack_uart_d1 <= 1'b0;
            cpu_rx_ack_uart_d2 <= 1'b0;
        end else begin
            uart_rx_valid_d <= uart_rx_valid_i;
            cpu_rx_ack_uart_d1 <= cpu_rx_ack_toggle;
            cpu_rx_ack_uart_d2 <= cpu_rx_ack_uart_d1;

            if (uart_rx_valid_i && !uart_rx_valid_d &&
                (uart_rx_req_toggle == cpu_rx_ack_uart_d2)) begin
                uart_rx_data_hold  <= uart_rx_data_i;
                uart_rx_req_toggle <= ~uart_rx_req_toggle;
            end
        end
    end

    (* ASYNC_REG = "TRUE" *) reg uart_rx_req_cpu_d1;
    (* ASYNC_REG = "TRUE" *) reg uart_rx_req_cpu_d2;
    reg [7:0] uart_rx_data_cpu_d1;
    reg [7:0] uart_rx_data_cpu_d2;
    reg       cpu_rx_capture_pending;

    always @(posedge cpu_clk or negedge rst_n) begin
        if (!rst_n) begin
            uart_rx_req_cpu_d1 <= 1'b0;
            uart_rx_req_cpu_d2 <= 1'b0;
            uart_rx_data_cpu_d1 <= 8'd0;
            uart_rx_data_cpu_d2 <= 8'd0;
            cpu_rx_ack_toggle <= 1'b0;
            cpu_rx_valid_o <= 1'b0;
            cpu_rx_data_o <= 8'd0;
            cpu_rx_capture_pending <= 1'b0;
        end else begin
            uart_rx_req_cpu_d1 <= uart_rx_req_toggle;
            uart_rx_req_cpu_d2 <= uart_rx_req_cpu_d1;
            uart_rx_data_cpu_d1 <= uart_rx_data_hold;
            uart_rx_data_cpu_d2 <= uart_rx_data_cpu_d1;

            if (!cpu_rx_valid_o && !cpu_rx_capture_pending &&
                (uart_rx_req_cpu_d2 != cpu_rx_ack_toggle)) begin
                cpu_rx_capture_pending <= 1'b1;
            end else if (cpu_rx_capture_pending) begin
                cpu_rx_data_o <= uart_rx_data_cpu_d2;
                cpu_rx_valid_o <= 1'b1;
                cpu_rx_capture_pending <= 1'b0;
            end else if (cpu_rx_valid_o && cpu_rx_consume_i) begin
                cpu_rx_valid_o <= 1'b0;
                cpu_rx_ack_toggle <= uart_rx_req_cpu_d2;
            end
        end
    end

endmodule
