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
    logic [31:0] bram_rdata;

    // The direct scratchpad accepts one access per cycle.  Loads present their
    // address from EX2 and the synchronous BRAM result is visible while that
    // packet is in MEM on the following cycle.  Stores are issued from MEM so
    // an older exception/interrupt can still kill them before the write edge.
    assign req_ready_o = 1'b1;

    // In Verilator/Icarus this resolves to rtl/ram/BRAM.sv.  In the FPGA
    // project it resolves to the existing blk_mem_gen BRAM IP, which carries
    // the official dram.coe initialization and byte write enables.
    BRAM u_bram (
        .clka  (clk),
        .ena   (req_valid_i && req_ready_o),
        .wea   ((req_valid_i && req_ready_o && req_write_i)
                ? req_be_i : 4'b0000),
        .addra (req_addr_i[17:2]),
        .dina  (req_wdata_i),
        .douta (bram_rdata)
    );

    assign rsp_rdata_o = bram_rdata;

    always_ff @(posedge clk) begin
        if (rst) begin
            rsp_valid_o <= 1'b0;
        end else begin
            rsp_valid_o <= req_valid_i && req_ready_o && !req_write_i;
        end
    end

endmodule
