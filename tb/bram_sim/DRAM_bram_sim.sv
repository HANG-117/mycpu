// ============================================================
// DRAM_bram_sim.sv
// DRAM 的 BRAM 行为仿真模型（Simple Dual / Single Port RAM）
//
// 接口与 Xilinx Block Memory Generator 一致：
//   clka  - 时钟
//   ena   - 使能（常接 1）
//   wea   - 4-bit 字节写使能
//   addra - 16位字地址（65536 words × 32bit = 256KB）
//   dina  - 32位写数据
//   douta - 32位读数据（同步输出，有 1 个时钟周期延迟）
//
// 注意：
//   BRAM 在同一地址同周期写后读，读出的是旧数据（Read-First 模式）
//   与 Vivado BRAM 默认行为一致。
// ============================================================
`timescale 1ns / 1ps

module DRAM_bram_sim #(
    parameter MEM_FILE = ""
) (
    input  wire        clka ,
    input  wire        ena  ,
    input  wire [3:0]  wea  ,
    input  wire [15:0] addra,
    input  wire [31:0] dina ,
    output reg  [31:0] douta
);

    // 65536 × 32bit = 256KB（覆盖 0x8010_0000 ~ 0x8013_FFFF 整个数据区）
    reg [31:0] mem [0:65535];

    // 初始化
    initial begin
        integer i;
        for (i = 0; i < 65536; i = i + 1)
            mem[i] = 32'h0;
        
        if (MEM_FILE != "") begin
            $readmemh(MEM_FILE, mem);
            $display("[DRAM_bram_sim] Loaded data memory from: %s", MEM_FILE);
        end else begin
            $display("[DRAM_bram_sim] WARNING: No MEM_FILE specified, memory is all zeros.");
        end
    end

    // 同步读写（Read-First 模式，模拟 BRAM 1周期延迟）
    always_ff @(posedge clka) begin
        if (ena) begin
            // 字节使能写入
            if (wea[0]) mem[addra][ 7: 0] <= dina[ 7: 0];
            if (wea[1]) mem[addra][15: 8] <= dina[15: 8];
            if (wea[2]) mem[addra][23:16] <= dina[23:16];
            if (wea[3]) mem[addra][31:24] <= dina[31:24];
            
            // 同步输出（Read-First：先读再写，输出旧值）
            douta <= mem[addra];
        end
    end

endmodule
