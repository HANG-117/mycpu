// ============================================================
// IROM_bram_sim.sv
// IROM 的 BRAM 行为仿真模型
//
// 接口与 Xilinx Block Memory Generator（True Dual Port 简化版）一致：
//   clka  - 时钟
//   ena   - 使能（常接 1）
//   addra - 12位字地址 (4096 words × 32bit = 16KB)
//   douta - 32位读数据（同步输出，有 1 个时钟周期延迟）
//
// 用法：
//   通过 `SIM_MEM_FILE 宏或 parameter 指定 COE 文件路径后，
//   使用 $readmemh 初始化内存内容。
// ============================================================
`timescale 1ns / 1ps

module IROM_bram_sim #(
    // 内存初始化文件（十六进制，每行一个32bit字）
    parameter MEM_FILE = ""
) (
    input  wire        clka ,
    input  wire        ena  ,
    input  wire [11:0] addra,
    output reg  [31:0] douta
);

    // 4096 × 32bit = 16KB
    reg [31:0] mem [0:4095];

    // 初始化
    initial begin
        // 清零
        integer i;
        for (i = 0; i < 4096; i = i + 1)
            mem[i] = 32'h0000_0013; // NOP (addi x0, x0, 0)
        
        // 从文件加载（若指定了文件）
        if (MEM_FILE != "") begin
            $readmemh(MEM_FILE, mem);
            $display("[IROM_bram_sim] Loaded instruction memory from: %s", MEM_FILE);
        end else begin
            $display("[IROM_bram_sim] WARNING: No MEM_FILE specified, memory is all NOPs.");
        end
    end

    // 同步读取（模拟 BRAM 1周期延迟）
    always_ff @(posedge clka) begin
        if (ena)
            douta <= mem[addra];
    end

endmodule
