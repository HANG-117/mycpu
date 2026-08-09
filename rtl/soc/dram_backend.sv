module dram_backend (
    input  logic        clk,
    input  logic        rst,

    input  logic        req_valid_i,
    input  logic [31:0] req_addr_i,
    input  logic        req_write_i,
    input  logic [31:0] req_wdata_i,
    input  logic [3:0]  req_be_i,
    output logic        req_ready_o,

    output logic        rsp_valid_o,
    output logic [31:0] rsp_rdata_o,

    output logic [7:0]  diag_valid_o,
    output logic [31:0] diag_w0_o,
    output logic [31:0] diag_w1_o,
    output logic [31:0] diag_w2_o,
    output logic [31:0] diag_w3_o,
    output logic [31:0] diag_b0_o,
    output logic [31:0] diag_b1_o,
    output logic [31:0] diag_b2_o,
    output logic [31:0] diag_b3_o
);
    localparam logic [27:0] DIAG_LINE = 28'h8010_000;

    logic        bram_busy_q;
    logic        bram_write_q;
    logic [31:0] bram_addr_q;
    logic [31:0] bram_wdata_q;
    logic [3:0]  bram_be_q;

    logic [1:0]  read_wait_q;
    logic [31:0] bram_rdata;

    // Keep one address resident for the complete two-clock BRAM read. The
    // DCache may request four refill words, but accepts the next request only
    // after the current response, so response_count and data cannot slip.
    assign req_ready_o = !bram_busy_q;

    // In Verilator/Icarus this resolves to rtl/ram/BRAM.sv.  In the FPGA
    // project it resolves to the existing blk_mem_gen BRAM IP, which carries
    // the official dram.coe initialization and byte write enables.
    BRAM u_bram (
        .clka  (clk),
        .ena   (bram_busy_q),
        .wea   ((bram_busy_q && bram_write_q) ? bram_be_q : 4'b0000),
        // The 32-bit-address Vivado IP discards ADDRA[1:0] internally.
        .addra ({14'd0, bram_addr_q[17:0]}),
        .dina  (bram_wdata_q),
        .douta (bram_rdata)
    );

    always_ff @(posedge clk) begin
        if (rst) begin
            bram_busy_q  <= 1'b0;
            bram_write_q <= 1'b0;
            read_wait_q  <= 2'd0;
            rsp_valid_o  <= 1'b0;
            rsp_rdata_o  <= 32'd0;
            diag_valid_o <= 8'd0;
            diag_w0_o    <= 32'd0;
            diag_w1_o    <= 32'd0;
            diag_w2_o    <= 32'd0;
            diag_w3_o    <= 32'd0;
            diag_b0_o    <= 32'd0;
            diag_b1_o    <= 32'd0;
            diag_b2_o    <= 32'd0;
            diag_b3_o    <= 32'd0;
        end else begin
            rsp_valid_o <= 1'b0;

            if (!bram_busy_q) begin
                if (req_valid_i) begin
                    bram_busy_q  <= 1'b1;
                    bram_write_q <= req_write_i;
                    bram_addr_q  <= req_addr_i;
                    bram_wdata_q <= req_wdata_i;
                    bram_be_q    <= req_be_i;
                    read_wait_q  <= 2'd0;
                end
            end else if (bram_write_q) begin
                // BRAM consumes the registered write on this edge.
                if (bram_addr_q[31:4] == DIAG_LINE) begin
                    case (bram_addr_q[3:2])
                        2'd0: if (!diag_valid_o[0]) begin
                            diag_w0_o <= bram_wdata_q;
                            diag_valid_o[0] <= 1'b1;
                        end
                        2'd1: if (!diag_valid_o[1]) begin
                            diag_w1_o <= bram_wdata_q;
                            diag_valid_o[1] <= 1'b1;
                        end
                        2'd2: if (!diag_valid_o[2]) begin
                            diag_w2_o <= bram_wdata_q;
                            diag_valid_o[2] <= 1'b1;
                        end
                        2'd3: if (!diag_valid_o[3]) begin
                            diag_w3_o <= bram_wdata_q;
                            diag_valid_o[3] <= 1'b1;
                        end
                    endcase
                end
                bram_busy_q <= 1'b0;
            end else if (read_wait_q == 2'd2) begin
                // The primitive output register has now held this word for a
                // full cycle; publish data and valid together.
                rsp_rdata_o <= bram_rdata;
                rsp_valid_o <= 1'b1;
                if (bram_addr_q[31:4] == DIAG_LINE) begin
                    case (bram_addr_q[3:2])
                        2'd0: if (!diag_valid_o[4]) begin
                            diag_b0_o <= bram_rdata;
                            diag_valid_o[4] <= 1'b1;
                        end
                        2'd1: if (!diag_valid_o[5]) begin
                            diag_b1_o <= bram_rdata;
                            diag_valid_o[5] <= 1'b1;
                        end
                        2'd2: if (!diag_valid_o[6]) begin
                            diag_b2_o <= bram_rdata;
                            diag_valid_o[6] <= 1'b1;
                        end
                        2'd3: if (!diag_valid_o[7]) begin
                            diag_b3_o <= bram_rdata;
                            diag_valid_o[7] <= 1'b1;
                        end
                    endcase
                end
                bram_busy_q <= 1'b0;
            end else begin
                read_wait_q <= read_wait_q + 2'd1;
            end
        end
    end

endmodule
