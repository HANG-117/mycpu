// ============================================================
// BRAM_sim.v - 仿真用BRAM替代模型
// ============================================================
// Xilinx Block Memory Generator IP核仿真模型
// 使用AXI接口兼容原始dram_driver
// 配置：
//   - 深度: 65536
//   - 位宽: 32
//   - 类型: Single Port RAM
//   - 同步读写
// ============================================================

`timescale 1ns / 1ps

module BRAM #(
    parameter MEM_FILE = ""  // 可选的初始化文件路径
) (
    input  wire        clka,   // AXI时钟
    input  wire        ena,    // AXI使能
    input  wire [3:0] wea,    // 字节写使能
    input  wire [15:0] addra,  // 地址端口
    input  wire [31:0] dina,   // 写入数据
    output reg  [31:0] douta   // 数据输出
);

    // 内存数组
    reg [31:0] mem [0:65535];

    // 同步读写
    always @(posedge clka) begin
        if (ena) begin
            // 写操作
            if (wea[0]) mem[addra][7:0]   <= dina[7:0];
            if (wea[1]) mem[addra][15:8]  <= dina[15:8];
            if (wea[2]) mem[addra][23:16] <= dina[23:16];
            if (wea[3]) mem[addra][31:24] <= dina[31:24];
            // 读操作（组合读）
            douta <= mem[addra];
        end
    end

    // 初始化
    initial begin
        // 初始化为0
        for (integer i = 0; i < 65536; i = i + 1) begin
            mem[i] = 32'h00000000;
        end
        // 如果指定了初始化文件，加载它
        if (MEM_FILE != "") begin
            $readmemh(MEM_FILE, mem);
        end
    end

endmodule
