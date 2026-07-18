module BRAM (
    input  logic        clka,
    input  logic        ena,
    input  logic [3:0]  wea,
    input  logic [15:0] addra,
    input  logic [31:0] dina,
    output logic [31:0] douta
);

    // 64K x 32-bit, 256 KiB.
    //
    // Match the generated blk_mem_gen configuration: the primitive output
    // register is enabled, REGCEA is not exposed, and ENA therefore clocks
    // both the memory read stage and the output register stage.  A read must
    // keep ena asserted for two clock edges before its data reaches douta.
    //
    // Writes are byte-enabled and READ_FIRST: if a word is read and written in
    // the same enabled cycle, the read pipeline captures the old word.
    logic [31:0] mem [0:65535];
    logic [31:0] read_data_s0;

    string dram_file;

    initial begin
        if ($value$plusargs("dram_file=%s", dram_file)) begin
            $readmemh(dram_file, mem);
            $display("[RTL] DRAM Loaded from: %s", dram_file);
        end else begin
            $display("[RTL] WARNING: No dram_file specified. DRAM uninitialized!");
        end
    end

    always_ff @(posedge clka) begin
        if (ena) begin
            read_data_s0 <= mem[addra];
            douta <= read_data_s0;

            if (wea[0]) mem[addra][7:0]   <= dina[7:0];
            if (wea[1]) mem[addra][15:8]  <= dina[15:8];
            if (wea[2]) mem[addra][23:16] <= dina[23:16];
            if (wea[3]) mem[addra][31:24] <= dina[31:24];
        end
    end

endmodule
