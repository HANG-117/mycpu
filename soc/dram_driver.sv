`timescale 1ns / 1ps

module dram_driver(
    input  logic         clk                ,

    input  logic [17:0]  perip_addr         ,
    input  logic [31:0]  perip_wdata        ,
    input  logic [3:0]   perip_be           , // 接收 CPU 算好的 4-bit 掩码
    input  logic         dram_wen           , 
    output logic [31:0]  perip_rdata        
);

    // 原生 BRAM 永远是“字寻址”！
    // 即使开了 4-bit 掩码，也必须砍掉最后两位 [1:0]！
    wire [15:0] dram_addr = perip_addr[17:2];  

    // 总写使能控制：如果不允许写，掩码全置 0 保护数据
    wire [3:0] actual_wea = dram_wen ? perip_be : 4'b0000;

    BRAM Mem_BRAM (
        .clka   (clk),
        .ena    (1'b1),            
        .wea    (actual_wea),      
        .addra  (dram_addr),       // 送入纯净的字地址
        .dina   (perip_wdata),     
        .douta  (perip_rdata)      
    );

endmodule