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

    // The board BRAM has a two-clock read latency after its address/enable
    // pins are presented.  Keep a matching response-valid pipe here instead
    // of making the cache depend on the BRAM implementation detail.
    logic        read_valid_q;
    logic        read_data_valid_q;
`ifdef VERILATOR
    logic [31:0] read_addr_q;
    logic [31:0] read_data_addr_q;
`endif

    // rtl/ram/BRAM.sv has an output register.  A final read therefore needs
    // one additional enable-only cycle to move its last douta_reg value to
    // douta.  On the FPGA this is harmless (read-only) and keeps both models
    // on the same two-cycle external response contract.
    logic        bram_read_tail_q;
    logic        bram_enable;
    logic [31:0] bram_rdata;

    // This backend is fully pipelined: it accepts one request per cycle.  A
    // request is first captured locally so the BRAM control pins are not driven
    // through the CPU/cache combinational path.  Consecutive refill reads still
    // produce consecutive responses.
    assign req_ready_o = 1'b1;

    // In Verilator/Icarus this resolves to rtl/ram/BRAM.sv.  In the FPGA
    // project it resolves to the existing blk_mem_gen BRAM IP, which carries
    // the official dram.coe initialization and byte write enables.
    BRAM u_bram (
        .clka  (clk),
        .ena   (bram_enable),
        // The tail cycle must never repeat a write.
        .wea   ((bram_valid_q && bram_write_q) ? bram_be_q : 4'b0000),
        .addra (bram_addr_q[17:2]),
        .dina  (bram_wdata_q),
        .douta (bram_rdata)
    );

    assign bram_enable = bram_valid_q || bram_read_tail_q;

    always_ff @(posedge clk) begin
        if (rst) begin
            bram_valid_q <= 1'b0;
            bram_write_q <= 1'b0;
            read_valid_q <= 1'b0;
            read_data_valid_q <= 1'b0;
            bram_read_tail_q <= 1'b0;
            rsp_valid_o  <= 1'b0;
            rsp_rdata_o  <= 32'd0;
`ifdef VERILATOR
            read_addr_q <= 32'd0;
            read_data_addr_q <= 32'd0;
`endif
        end else begin
            bram_valid_q <= req_valid_i && req_ready_o;
            bram_write_q <= req_write_i;
            bram_addr_q  <= req_addr_i;
            bram_wdata_q <= req_wdata_i;
            bram_be_q    <= req_be_i;

            // Stage 0 is the BRAM enable cycle; stage 1 is when douta is
            // stable.  rsp_valid_o is driven from the second stage so it
            // accompanies the sampled BRAM output on the following edge.
            read_valid_q <= bram_valid_q && !bram_write_q;
            read_data_valid_q <= read_valid_q;
            rsp_valid_o  <= read_data_valid_q;
            rsp_rdata_o  <= bram_rdata;
`ifdef VERILATOR
            if (bram_valid_q && !bram_write_q)
                read_addr_q <= bram_addr_q;
            if (read_valid_q)
                read_data_addr_q <= read_addr_q;
            if ($test$plusargs("store_debug")) begin
                if (bram_valid_q && bram_write_q)
                    $display("[DRAM-WR-VISIBLE] addr=0x%08h wdata=0x%08h be=%b",
                             bram_addr_q, bram_wdata_q, bram_be_q);
                if (read_data_valid_q)
                    $display("[DRAM-RD-RETURN] addr=0x%08h rdata=0x%08h",
                             read_data_addr_q, bram_rdata);
            end
`endif

            // Keep EN high for one read-only drain cycle.  This is essential
            // for the behavioural BRAM and does not alter any board memory.
            bram_read_tail_q <= bram_valid_q && !bram_write_q;
        end
    end

endmodule
