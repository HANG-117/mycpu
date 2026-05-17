// ============================================================
// dram_driver_sim.sv - 仿真用dram_driver
// ============================================================
// 使用纯Verilog BRAM模型替代Xilinx IP
// 使用AXI接口兼容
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

    // 仿真用BRAM - AXI接口
    BRAM Mem_BRAM (
        .clka   (clk),
        .ena    (1'b1),
        .wea    (actual_wea),
        .addra  (dram_addr),
        .dina   (perip_wdata),
        .douta  (perip_rdata)
    );

endmodule
