`timescale 1ns / 1ps
// =============================================================================
// riscv_xilinx_2r1w_sim.v — 仿真用寄存器堆（替代 RAM32M 原语）
//
// 功能：
//   行为与 Xilinx RAM32M 原语完全一致，可在 iverilog / VCS / ModelSim 中仿真。
//
// RAM32M 特性：
//   - 2 读 1 写 32-bit 寄存器堆
//   - 写时钟上升沿触发
//   - 写优先（write-first）：写读同地址时，返回新写入的值
//   - x0 恒为 0
//
// 参数：
//   无（32 × 32-bit，固定规格）
//
// 替换方法：
//   在你的测试 testbench 中：
//     1. 直接使用此文件替换 riscv_xilinx_2r1w.sv 参与编译
//     2. 或者在编译时通过 -y 指定搜索路径，让此文件优先被找到
//
// 编译顺序（示例）：
//   iverilog -g2012 -I ../../rtl/core \
//     riscv_xilinx_2r1w_sim.v   \  <-- 用这个替换
//     ../rtl/core/*.sv \
//     tb_myCPU.sv
// =============================================================================
module riscv_xilinx_2r1w (
    input             clk_i,
    input             reg_rd_wen_i,
    input  [4:0]      reg_rs1_addr_i,
    input  [4:0]      reg_rs2_addr_i,
    input  [4:0]      reg_rd_addr_i,
    input  [31:0]     reg_rd_wdata_i,
    output [31:0]     reg_rs1_rdata_o,
    output [31:0]     reg_rs2_rdata_o
);

    // ── 寄存器阵列 ──────────────────────────────────────────────────
    (* mark_debug = "false" *)
    reg [31:0] rf [0:31];

    integer k;
    initial begin
        for (k = 0; k < 32; k = k + 1)
            rf[k] = 32'h0;
    end

    // ── 写使能（x0 不可写）─────────────────────────────────────────
    wire we;
    assign we = reg_rd_wen_i && (reg_rd_addr_i != 5'b0);

    // ── 写操作 ─────────────────────────────────────────────────────
    always @(posedge clk_i) begin
        if (we) begin
            rf[reg_rd_addr_i] <= reg_rd_wdata_i;
        end
    end

    // ── 读操作（写优先 write-first）────────────────────────────────
    // RAM32M 行为：当同一个时钟周期内写和读同一地址，返回新写入的值
    // 这解决了同一周期内的 WAR/RAW 冒险（前递的核心）

    // 读端口 1
    assign reg_rs1_rdata_o = (reg_rs1_addr_i == 5'b0) ? 32'b0 :
                             // 同周期写读同地址 → 返回新值
                             (we && (reg_rs1_addr_i == reg_rd_addr_i)) ? reg_rd_wdata_i :
                             rf[reg_rs1_addr_i];

    // 读端口 2
    assign reg_rs2_rdata_o = (reg_rs2_addr_i == 5'b0) ? 32'b0 :
                             // 同周期写读同地址 → 返回新值
                             (we && (reg_rs2_addr_i == reg_rd_addr_i)) ? reg_rd_wdata_i :
                             rf[reg_rs2_addr_i];

endmodule
