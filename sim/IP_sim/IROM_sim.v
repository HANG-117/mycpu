// ============================================================
// IROM_sim.v - 仿真用IROM替代模型
// ============================================================
// Xilinx dist_mem_gen IP核仿真模型
// 配置：
//   - 深度: 4096
//   - 位宽: 32
//   - 类型: ROM (只读)
//   - 输入输出: 非注册模式
// ============================================================

`timescale 1ns / 1ps

module IROM #(
    parameter MEM_FILE = ""  // 可选的初始化文件路径
) (
    input  [11:0] a,     // 地址端口
    output [31:0] spo     // 只读数据输出
);

    // 内存数组
    reg [31:0] mem [0:4095];

    // 异步读取（组合逻辑）
    assign spo = mem[a];

    // 初始化
    initial begin
        // 初始化为0
        for (integer i = 0; i < 4096; i = i + 1) begin
            mem[i] = 32'h00000000;
        end
        // 如果指定了初始化文件，加载它
        if (MEM_FILE != "") begin
            $readmemh(MEM_FILE, mem);
        end
    end

endmodule
