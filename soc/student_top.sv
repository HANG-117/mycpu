`timescale 1ns / 1ps


module student_top#(
    parameter                           P_SW_CNT            = 64,
    parameter                           P_LED_CNT           = 32,
    parameter                           P_SEG_CNT           = 40,
    parameter                           P_KEY_CNT           = 8
) (
    input                                       w_cpu_clk     , // CPU 时钟
    input                                       w_clk_50Mhz   , // 50MHz 外设时钟
    input                                       w_clk_rst     , // CPU 复位信号（高电平有效）
    input  [P_KEY_CNT - 1:0]                    virtual_key   , // 虚拟按键
    input  [P_SW_CNT  - 1:0]                    virtual_sw    , // 虚拟开关

    output [P_LED_CNT - 1:0]                    virtual_led   , // 虚拟 LED
    output [P_SEG_CNT - 1:0]                    virtual_seg     // 虚拟数码管
);

    // ============================================================
    // 信号声明
    // ============================================================

    // 指令存储器 (IROM) 相关信号
    logic [31:0] pc;            // CPU 发出的当前 PC 地址
    logic [11:0] inst_addr;     // 转换后的 BRAM 字地址 (12位对应16KB容量)
    logic [31:0] instruction;   // BRAM 输出的指令数据

    // 外设 (Peripheral) 相关信号
    logic [31:0] perip_addr, perip_wdata, perip_rdata;
    logic        perip_wen;
    logic [1:0]  perip_mask;    // 保持 2-bit 宽度掩码，解码由 dram_driver 完成

    // ============================================================
    // 地址映射逻辑
    // ============================================================

    // 16KB IROM = 4096 条指令 = 2^12 * 32bit
    // 抛弃 PC 的最低 2 位字节偏移，获取对应的字地址索引
    // 注意：由于 PC 从 0x8000_0000 开始，截取 [13:2] 会将 0x8000_0000 映射到 BRAM 的地址 0
    assign inst_addr = pc[13:2];

    // ============================================================
    // 模块例化
    // ============================================================

    // --- CPU 核心 (myCPU) 例化 ---
    myCPU Core_cpu (
        .cpu_rst            (w_clk_rst),
        .cpu_clk            (w_cpu_clk),

        // 指令存储器接口 (IROM Interface)
        .irom_addr          (pc),             
        .irom_data          (instruction),   

        // 访存与外设接口 (DRAM & Peripheral Interface)
        .perip_addr         (perip_addr),     
        .perip_wen          (perip_wen),     
        .perip_mask         (perip_mask),   
        .perip_wdata        (perip_wdata),    
        .perip_rdata        (perip_rdata)     
    );

    // --- 指令存储器 (IROM) 例化 ---
    // 修改点：必须将原本异步的 Distributed ROM 替换为同步的 Block RAM (BRAM)
    // 请在 Vivado 中生成该 IP 时将其命名为 BRAM_IROM
    BRAM_IROM Mem_IROM (
        .clka   (w_cpu_clk),    // BRAM 的读取受时钟驱动
        .ena    (1'b1),         // 常开使能
        .addra  (inst_addr),    // 12 位字地址
        .douta  (instruction)   // 数据在地址给出后的下一拍上升沿吐出
    );
    
    // --- 外设桥接器 (perip_bridge) 例化 ---
    perip_bridge bridge_inst (
        .clk                (w_cpu_clk),
        .cnt_clk            (w_clk_50Mhz),
        .rst                (w_clk_rst),
        .perip_addr         (perip_addr),
        .perip_wdata        (perip_wdata),
        .perip_wen          (perip_wen),
        .perip_mask         (perip_mask),   // 维持 2-bit，内部解码为 4-bit WEA
        .perip_rdata        (perip_rdata),
        .virtual_sw_input   (virtual_sw),
        .virtual_key_input  (virtual_key),  
        .virtual_seg_output (virtual_seg),
        .virtual_led_output (virtual_led)
    );

endmodule