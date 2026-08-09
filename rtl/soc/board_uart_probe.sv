`timescale 1ns / 1ps

// Board-presence probe for the physical UART.
//
// After configuration it sends one banner without relying on the CPU/IROM.
// Sending ASCII ENQ (0x05, Ctrl-E) at any later time requests another banner
// containing the sticky board diagnostic status byte.  ENQ is consumed here
// and is not forwarded to software.
module board_uart_probe #(
    parameter integer BOOT_DELAY_CYCLES = 1_500_000
) (
    input  wire       clk,
    input  wire       rst_n,

    input  wire       uart_rx_valid_i,
    input  wire [7:0] uart_rx_data_i,
    output wire       cpu_rx_valid_o,
    output wire [7:0] cpu_rx_data_o,

    input  wire       cpu_tx_start_i,
    input  wire [7:0] cpu_tx_data_i,
    output wire       cpu_tx_busy_o,

    input  wire       phy_tx_busy_i,
    output wire       phy_tx_start_o,
    output wire [7:0] phy_tx_data_o,

    input  wire [7:0] status_i,
    output wire       probe_active_o
);

    localparam [2:0] ST_IDLE      = 3'd0;
    localparam [2:0] ST_SEND      = 3'd1;
    localparam [2:0] ST_WAIT_BUSY = 3'd2;
    localparam [2:0] ST_WAIT_DONE = 3'd3;

    localparam [5:0] BOOT_MSG_LAST   = 6'd22;
    localparam [5:0] STATUS_MSG_LAST = 6'd25;

    reg [2:0]  state;
    reg [31:0] boot_delay_count;
    reg        boot_sent;
    reg        status_message;
    reg [5:0]  message_index;
    reg [7:0]  status_snapshot;
    reg        rx_valid_d;
    reg        probe_pending;
    reg        diag_tx_start;
    reg [7:0]  diag_tx_data;

    wire probe_request = uart_rx_valid_i && !rx_valid_d &&
                         (uart_rx_data_i == 8'h05);
    wire boot_delay_done = (BOOT_DELAY_CYCLES == 0) ||
                           (boot_delay_count >= BOOT_DELAY_CYCLES - 1);
    wire diag_reserved = !boot_sent || probe_pending || (state != ST_IDLE);

    function automatic [7:0] hex_ascii(input [3:0] nibble);
        begin
            hex_ascii = (nibble < 10) ? (8'h30 + {4'd0, nibble}) :
                                        (8'h41 + {4'd0, nibble} - 8'd10);
        end
    endfunction

    function automatic [7:0] boot_message_byte(input [5:0] index);
        begin
            case (index)
                0:  boot_message_byte = 8'h0d;
                1:  boot_message_byte = 8'h0a;
                2:  boot_message_byte = "[";
                3:  boot_message_byte = "M";
                4:  boot_message_byte = "Y";
                5:  boot_message_byte = "C";
                6:  boot_message_byte = "P";
                7:  boot_message_byte = "U";
                8:  boot_message_byte = "-";
                9:  boot_message_byte = "F";
                10: boot_message_byte = "P";
                11: boot_message_byte = "G";
                12: boot_message_byte = "A";
                13: boot_message_byte = "-";
                14: boot_message_byte = "O";
                15: boot_message_byte = "N";
                16: boot_message_byte = "L";
                17: boot_message_byte = "I";
                18: boot_message_byte = "N";
                19: boot_message_byte = "E";
                20: boot_message_byte = "]";
                21: boot_message_byte = 8'h0d;
                default: boot_message_byte = 8'h0a;
            endcase
        end
    endfunction

    function automatic [7:0] status_message_byte(
        input [5:0] index,
        input [7:0] status
    );
        begin
            case (index)
                0:  status_message_byte = 8'h0d;
                1:  status_message_byte = 8'h0a;
                2:  status_message_byte = "[";
                3:  status_message_byte = "M";
                4:  status_message_byte = "Y";
                5:  status_message_byte = "C";
                6:  status_message_byte = "P";
                7:  status_message_byte = "U";
                8:  status_message_byte = "-";
                9:  status_message_byte = "F";
                10: status_message_byte = "P";
                11: status_message_byte = "G";
                12: status_message_byte = "A";
                13: status_message_byte = " ";
                14: status_message_byte = "S";
                15: status_message_byte = "T";
                16: status_message_byte = "A";
                17: status_message_byte = "T";
                18: status_message_byte = "U";
                19: status_message_byte = "S";
                20: status_message_byte = "=";
                21: status_message_byte = hex_ascii(status[7:4]);
                22: status_message_byte = hex_ascii(status[3:0]);
                23: status_message_byte = "]";
                24: status_message_byte = 8'h0d;
                default: status_message_byte = 8'h0a;
            endcase
        end
    endfunction

    assign cpu_rx_valid_o = uart_rx_valid_i && (uart_rx_data_i != 8'h05);
    assign cpu_rx_data_o  = uart_rx_data_i;

    // Reserve the transmitter until the power-up signature has completed.
    // Afterwards normal CPU traffic passes through whenever no probe reply is
    // active.  The CPU already obeys this busy signal in perip_bridge.
    assign cpu_tx_busy_o  = phy_tx_busy_i || diag_reserved;
    assign phy_tx_start_o = diag_tx_start ||
                            (cpu_tx_start_i && !diag_reserved);
    assign phy_tx_data_o  = diag_tx_start ? diag_tx_data : cpu_tx_data_i;
    assign probe_active_o = diag_reserved;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state            <= ST_IDLE;
            boot_delay_count <= 32'd0;
            boot_sent        <= 1'b0;
            status_message   <= 1'b0;
            message_index    <= 6'd0;
            status_snapshot  <= 8'd0;
            rx_valid_d       <= 1'b0;
            probe_pending    <= 1'b0;
            diag_tx_start    <= 1'b0;
            diag_tx_data     <= 8'hff;
        end else begin
            rx_valid_d    <= uart_rx_valid_i;
            diag_tx_start <= 1'b0;

            if (!boot_sent && !boot_delay_done) begin
                boot_delay_count <= boot_delay_count + 32'd1;
            end
            if (probe_request) begin
                probe_pending <= 1'b1;
            end

            case (state)
                ST_IDLE: begin
                    if (!boot_sent && boot_delay_done) begin
                        status_message <= 1'b0;
                        message_index  <= 6'd0;
                        state          <= ST_SEND;
                    end else if (boot_sent && (probe_pending || probe_request)) begin
                        probe_pending   <= 1'b0;
                        status_snapshot <= status_i;
                        status_message  <= 1'b1;
                        message_index   <= 6'd0;
                        state           <= ST_SEND;
                    end
                end

                ST_SEND: begin
                    if (!phy_tx_busy_i) begin
                        diag_tx_data <= status_message ?
                            status_message_byte(message_index, status_snapshot) :
                            boot_message_byte(message_index);
                        diag_tx_start <= 1'b1;
                        state <= ST_WAIT_BUSY;
                    end
                end

                ST_WAIT_BUSY: begin
                    if (phy_tx_busy_i) begin
                        state <= ST_WAIT_DONE;
                    end
                end

                ST_WAIT_DONE: begin
                    if (!phy_tx_busy_i) begin
                        if ((!status_message && message_index == BOOT_MSG_LAST) ||
                            ( status_message && message_index == STATUS_MSG_LAST)) begin
                            if (!status_message) begin
                                boot_sent <= 1'b1;
                            end
                            state <= ST_IDLE;
                        end else begin
                            message_index <= message_index + 6'd1;
                            state <= ST_SEND;
                        end
                    end
                end

                default: state <= ST_IDLE;
            endcase
        end
    end

endmodule
