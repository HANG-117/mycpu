`timescale 1ns / 1ps

module dram_driver(
    input  logic         clk                ,

    input  logic [17:0]  perip_addr         ,
    input  logic [31:0]  perip_wdata        ,
    input  logic [1:0]   perip_mask         , // 接收 2-bit 掩码
    input  logic         dram_wen           , 
    output logic [31:0]  perip_rdata        
);

    wire [1:0] offset = perip_addr[1:0];       
    

    wire [15:0] dram_addr = perip_addr[17:2];  


    // 解码为 Xilinx BRAM 所需的 4-bit 字节使能 (WEA)
    logic [3:0] wea_decode;
    always_comb begin
        wea_decode = 4'b0000;
        case (perip_mask)
            2'b00: wea_decode = 4'b0001 << offset;                 
            2'b01: wea_decode = 4'b0011 << {offset[1], 1'b0};      
            2'b10: wea_decode = 4'b1111;                           
            default: wea_decode = 4'b0000;
        endcase
    end

    wire [3:0] actual_wea = dram_wen ? wea_decode : 4'b0000;

    // =========================================================
    // 实例化新建的 BRAM
    // =========================================================
    BRAM Mem_BRAM (
        .clka   (clk),
        .ena    (1'b1),            
        .wea    (actual_wea),      
        .addra  (dram_addr),       // 传入正确的 16 位地址
        .dina   (perip_wdata),     
        .douta  (perip_rdata)      
    );

endmodule