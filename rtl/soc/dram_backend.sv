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
    output logic [31:0] rsp_rdata_o
);
    logic        bram_valid_q;
    logic        bram_write_q;
    logic [31:0] bram_addr_q;
    logic [31:0] bram_wdata_q;
    logic [3:0]  bram_be_q;

    logic        read_valid_s0_q;
    logic        read_valid_s1_q;
    logic        bram_enable;
    logic [31:0] bram_rdata;

    // This backend is fully pipelined: it accepts one request per cycle.  A
    // request is first captured locally so the BRAM control pins are not driven
    // through the CPU/cache combinational path.  Consecutive refill reads still
    // produce consecutive responses.
    assign req_ready_o = 1'b1;

    // In Verilator/Icarus this resolves to rtl/ram/BRAM.sv.  In the FPGA
    // project it resolves to the existing blk_mem_gen BRAM IP, which carries
    // the official dram.coe initialization and byte write enables.  Its
    // primitive output register has no separate REGCEA pin, so ENA must remain
    // high for the second read edge that advances data to douta.
    assign bram_enable = bram_valid_q || read_valid_s0_q;

    BRAM u_bram (
        .clka  (clk),
        .ena   (bram_enable),
        .wea   ((bram_valid_q && bram_write_q) ? bram_be_q : 4'b0000),
        .addra (bram_addr_q[17:2]),
        .dina  (bram_wdata_q),
        .douta (bram_rdata)
    );

    always_ff @(posedge clk) begin
        if (rst) begin
            bram_valid_q <= 1'b0;
            bram_write_q <= 1'b0;
            read_valid_s0_q <= 1'b0;
            read_valid_s1_q <= 1'b0;
            rsp_valid_o  <= 1'b0;
            rsp_rdata_o  <= 32'd0;
        end else begin
            bram_valid_q <= req_valid_i && req_ready_o;
            bram_write_q <= req_write_i;
            bram_addr_q  <= req_addr_i;
            bram_wdata_q <= req_wdata_i;
            bram_be_q    <= req_be_i;

            read_valid_s0_q <= bram_valid_q && !bram_write_q;
            read_valid_s1_q <= read_valid_s0_q;
            rsp_valid_o     <= read_valid_s1_q;
            rsp_rdata_o  <= bram_rdata;
        end
    end

endmodule
