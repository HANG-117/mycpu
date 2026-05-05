// =================================================================
// 文件名: sim_stubs.sv
// 功  能: Verilator 专用 Xilinx IP 行为级替身 (Mocks)
// =================================================================

// 1. 指令存储器 (IROM) 替身
module IROM(
    input  wire [11:0] a,
    output wire [31:0] spo
);
    logic [31:0] rom_array [0:4095];
    initial begin
        for(int i=0; i<4096; i++) rom_array[i] = 32'h0;
        $readmemh("inst.hex", rom_array); // 读取机器码
    end
    assign spo = rom_array[a];
endmodule

// 1. 数据存储器 (BRAM) 替身 - 完美支持 1 拍延迟与 4-bit 掩码
module BRAM(
    input  wire        clka,
    input  wire        ena,
    input  wire [3:0]  wea,       // 4-bit 写掩码 (Byte Enable)
    input  wire [15:0] addra,     // 注意：这里已经是字地址了！绝不能再移位！
    input  wire [31:0] dina,      
    output reg  [31:0] douta      // 同步读出 (产生 1 拍的 Load Stall 延迟)
);
    // 官方标准深度：65536 * 32-bit = 256KB
    logic [31:0] ram [0:65535]; 
    
    initial begin
        for(int i=0; i<65536; i++) ram[i] = 32'h0;
        $readmemh("data.hex", ram);
    end

    // 🚀 BRAM 的 1 拍延迟魔法：在时钟上升沿进行读写
    always_ff @(posedge clka) begin
        if (ena) begin
            // 🚀 核心修复：直接用 addra 做索引！
            
            // 处理 4-bit 写掩码 (Byte Enable)
            if (wea[0]) ram[addra][7:0]   <= dina[7:0];
            if (wea[1]) ram[addra][15:8]  <= dina[15:8];
            if (wea[2]) ram[addra][23:16] <= dina[23:16];
            if (wea[3]) ram[addra][31:24] <= dina[31:24];

            // 同步读出数据到 douta (注意：BRAM 默认是 Read-First 或 Write-First 行为，这里模拟典型的 Read-First)
            douta <= ram[addra];
        end
    end
endmodule

// 3. 时钟向导 (PLL) 替身
module pll(
    input  wire clk_in1_p,
    input  wire clk_in1_n,
    input  wire reset,
    output wire clk_out1,
    output wire clk_out2,
    output wire locked
);
    assign clk_out1 = clk_in1_p; 
    assign clk_out2 = clk_in1_p;
    assign locked   = 1'b1;      
endmodule

// 4. 分布式 RAM (RAM32M) 替身
// <--- 补上缺失的 INIT_A 到 INIT_D 参数
module RAM32M #(
    parameter logic [63:0] INIT_A = 64'h0,
    parameter logic [63:0] INIT_B = 64'h0,
    parameter logic [63:0] INIT_C = 64'h0,
    parameter logic [63:0] INIT_D = 64'h0
)(
    output wire [1:0] DOA, DOB, DOC, DOD,
    input  wire [4:0] ADDRA, ADDRB, ADDRC, ADDRD,
    input  wire [1:0] DIA, DIB, DIC, DID,
    input  wire WE, WCLK
);
    logic [1:0] mem [0:31];
    
    // 初始化逻辑
    initial begin
        for(int i=0; i<32; i++) begin
            mem[i] = 2'b0;
        end
    end

    assign DOA = mem[ADDRA];
    assign DOB = mem[ADDRB];
    assign DOC = mem[ADDRC];
    assign DOD = mem[ADDRD];
    
    always_ff @(posedge WCLK) begin
        if (WE) mem[ADDRD] <= DID; 
    end
endmodule