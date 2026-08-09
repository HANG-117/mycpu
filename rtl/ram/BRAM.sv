module BRAM (
    input  logic        clka,
    input  logic        ena,
    input  logic [3:0]  wea,
    input  logic [31:0] addra,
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
    logic [31:0] douta_reg;
    wire [15:0] word_addr = addra[17:2];
    always_ff @(posedge clka) begin
        if (ena) begin
            // 1. 字节使能写逻辑：不需要拼接，直接对目标字节段进行赋值
            if (wea[0]) mem[word_addr][7:0]   <= dina[7:0];
            if (wea[1]) mem[word_addr][15:8]  <= dina[15:8];
            if (wea[2]) mem[word_addr][23:16] <= dina[23:16];
            if (wea[3]) mem[word_addr][31:24] <= dina[31:24];
            douta_reg <= mem[word_addr]; // 2. 读逻辑：在写操作后立即读取数据
            douta <= douta_reg;
        end
    end

endmodule
