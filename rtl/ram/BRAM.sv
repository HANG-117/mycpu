module BRAM (
    input  logic        clka,
    input  logic        ena,
    input  logic [3:0]  wea,
    input  logic [15:0] addra,
    input  logic [31:0] dina,
    output logic [31:0] douta
); 

    // 声明 64K x 32bit 的内存数组 (共 256KB)
    logic [31:0] mem [0:65535];

    // BRAM 的读写必须全部在同步块中进行
    string dram_file;

    initial begin
        if ($value$plusargs("dram_file=%s", dram_file)) begin
            $readmemh(dram_file, mem);
            $display("[RTL] DRAM Loaded from: %s", dram_file);
        end else begin
            $display("[RTL] WARNING: No dram_file specified. DRAM uninitialized!");
        end
    end
    // One-clock synchronous read.  The FPGA blk_mem_gen instance must use
    // Read Latency = 1 as well so simulation and the board share this contract.
    always_ff @(posedge clka) begin
        if (ena) begin
            // 字节使能写逻辑
            if (wea[0]) mem[addra][7:0]   <= dina[7:0];
            if (wea[1]) mem[addra][15:8]  <= dina[15:8];
            if (wea[2]) mem[addra][23:16] <= dina[23:16];
            if (wea[3]) mem[addra][31:24] <= dina[31:24];
            douta <= mem[addra];
        end
    end

endmodule
