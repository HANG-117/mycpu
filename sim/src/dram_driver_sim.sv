// ============================================================
// dram_driver_sim.sv - 仿真用dram_driver
// ============================================================
// 使用纯Verilog BRAM模型替代Xilinx IP
// ============================================================

`timescale 1ns / 1ps

module dram_driver(
    input  logic         clk                ,

    input  logic [17:0]  perip_addr         ,
    input  logic [31:0]  perip_wdata        ,
    input  logic [3:0]   perip_be           ,
    input  logic         dram_wen           ,
    output logic [31:0]  perip_rdata
);

    wire [15:0] dram_addr = perip_addr[17:2];

    // 总写使能控制
    wire [3:0] actual_wea = dram_wen ? perip_be : 4'b0000;

    // 仿真用BRAM
    BRAM Mem_BRAM (
        .clk    (clk),
        .we     (|actual_wea),   // 任一字节使能时写入
        .a      (dram_addr),
        .d      (perip_wdata),
        .spo    (perip_rdata)
    );

endmodule
