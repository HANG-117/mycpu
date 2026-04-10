`timescale 1ns / 1ps
// =============================================================================
// soc_top.v — 适配用户自定义 IROM/DRAM 的 SOC 顶层
//
// 地址映射：
//   IROM : 0x8000_0000 ~ 0x8001_FFFF  (PC>>2 映射, 当前实现 16KB)
//   外设 : 0x8002_0000 ~ 0x8003_FFFF  (perip_addr[17:2] 映射, 64KB)
// =============================================================================
module soc_top (
    input  cpu_clk,
    input  cpu_rst
);

    // ================================================================
    // 地址常量
    // ================================================================
    // 地址划分：
    //   0x8000_0000 ~ 0x8001_FFFF : IROM (128KB, PC>>2 映射)
    //   0x8002_0000 ~             : 外设/DRAM
    localparam IROM_START = 32'h8000_0000;
    localparam IROM_END   = 32'h8002_0000;  // 128KB = 0x20000
    localparam PERIP_START = 32'h8002_0000;
    localparam PERIP_END   = 32'h8004_0000; // 假设外设空间 128KB

    // ================================================================
    // CPU 实例
    // ================================================================
    logic [31:0] pc_curr;

    logic [31:0] perip_addr;
    logic        perip_wen;
    logic [1:0]  perip_mask;
    logic [31:0] perip_wdata;
    logic [31:0] perip_rdata;

    myCPU u_cpu (
        .cpu_clk     (cpu_clk),
        .cpu_rst     (cpu_rst),

        // IROM
        .irom_addr   (pc_curr),
        .irom_data   (irom_data),

        // DRAM / 外设
        .perip_addr  (perip_addr),
        .perip_wen   (perip_wen),
        .perip_mask  (perip_mask),
        .perip_wdata (perip_wdata),
        .perip_rdata (perip_rdata)
    );

    // ================================================================
    // IROM
    // ================================================================
    logic [31:0] irom_data;
    logic [11:0] irom_a;
    assign irom_a = pc_curr[13:2];  // PC>>2 得到指令索引

    // ================================================================
    // 外设地址判断 & 计算
    // ================================================================
    logic        perip_sel;
    logic [17:0] perip_a;
    logic        perip_we;
    logic [31:0] perip_din, perip_dout;

    assign perip_sel = (perip_addr >= PERIP_START) &&
                       (perip_addr <  PERIP_END);

    // 外设地址使用 perip_addr 的低 18 位（外设偏移）
    // 例如：0x8002_0004 -> perip_a = 0x04 (字地址)
    assign perip_a  = perip_addr[17:2];  // [17:2] = 字地址（18位）
    assign perip_we = perip_wen && perip_sel;

    // ================================================================
    // perip_rdata 多路选择
    // ================================================================
    assign perip_rdata = perip_dout;

    // ================================================================
    // IROM 实例
    // ================================================================
    IROM #(.ADDR_BITS(12)) u_irom (
        .a  (irom_a),
        .spo(irom_data)
    );

    // ================================================================
    // 外设/DRAM 实例
    // ================================================================
    DRAM #(.ADDR_BITS(18)) u_dram (
        .clk(cpu_clk),
        .a   (perip_a),         // 18位字地址
        .we  (perip_we),
        .d   (perip_wdata),     // 直接用原始写数据
        .spo (perip_dout)
    );

endmodule
