`timescale 1ns / 1ps

module dram_driver(
    input  logic         clk                ,

    input  logic [17:0]  perip_addr         ,
    input  logic [31:0]  perip_wdata        ,
    input  logic [1:0]   perip_mask         , // 接收 CPU 传来的 2-bit 宽度掩码
    input  logic         dram_wen           , 
    output logic [31:0]  perip_rdata        
);

    wire [1:0] offset = perip_addr[1:0];       // 提取字节偏移
    wire [13:0] dram_addr = perip_addr[15:2];  // 提取字对齐地址给 BRAM

    // 核心改造：在这里把 2-bit 宽度解码为 Xilinx BRAM 所需的 4-bit 字节使能 (WEA)
    logic [3:0] wea_decode;
    always_comb begin
        wea_decode = 4'b0000;
        case (perip_mask)
            2'b00: wea_decode = 4'b0001 << offset;                 // SB: 定位特定字节
            2'b01: wea_decode = 4'b0011 << {offset[1], 1'b0};      // SH: 定位高/低半字
            2'b10: wea_decode = 4'b1111;                           // SW: 4 字节全开
            default: wea_decode = 4'b0000;
        endcase
    end

    // 只有写使能有效时，才发出 4-bit 掩码
    wire [3:0] actual_wea = dram_wen ? wea_decode : 4'b0000;

    // 实例化你刚才生成的 BRAM 模块 (名称对应你的截图 "BRAM")
    BRAM Mem_BRAM (
        .clka   (clk),
        .ena    (1'b1),            // 保持 BRAM 常开，随时响应读请求
        .wea    (actual_wea),      // 接入生成的 4-bit 掩码
        .addra  (dram_addr),       // 接入截断后的字地址
        .dina   (perip_wdata),     // 写入铺满的数据（BRAM会根据wea自己抓取有效字节）
        .douta  (perip_rdata)      // 读出原始 32 位数据，交回 mem_stage 去截取
    );

endmodule