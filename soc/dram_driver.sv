`timescale 1ns / 1ps

module dram_driver(
    input  logic         clk                ,

    input  logic [17:0]  perip_addr         ,
    input  logic [31:0]  perip_wdata        ,
    input  logic [3:0]   perip_be           , // 接收 CPU 算好的 4-bit 掩码
    input  logic         dram_wen           , 
    output logic [31:0]  perip_rdata        
);

    // ==============================================================
    // 因为开启了 4-bit 字节写使能 (Byte Write Enable)，
    // Vivado 的 BRAM IP 核会自动将 addra 端口转变为“字节寻址”！
    // 所以绝对不能再截断 [17:2] 了！直接把低 16 位原生地址给它！
    // ==============================================================
    wire [15:0] dram_addr = perip_addr[15:0];  // 截取低 16 位（保留了底部的 [1:0]）

    // 总写使能控制：如果不允许写，掩码全置 0 保护数据
    wire [3:0] actual_wea = dram_wen ? perip_be : 4'b0000;

    BRAM Mem_BRAM (
        .clka   (clk),
        .ena    (1'b1),            
        .wea    (actual_wea),      
        .addra  (dram_addr),       // 带着 [1:0] 完美对齐的字节地址
        .dina   (perip_wdata),     
        .douta  (perip_rdata)      
    );

endmodule