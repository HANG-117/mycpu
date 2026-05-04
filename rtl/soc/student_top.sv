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
    logic [3:0]  perip_be;  // 【修改1】：将 2-bit perip_mask 改为 4-bit perip_be

    // ============================================================
    // 地址映射逻辑
    // ============================================================

    // 16KB = 2^12 * 32bit
    assign inst_addr = pc[13:2];

    // ============================================================
    // 新增：复位同步器 (消除复位撕裂)
    // ============================================================
    logic safe_cpu_rst;
    logic rst_sync_d1;
    always_ff @(posedge w_cpu_clk) begin
        rst_sync_d1  <= w_clk_rst;
        safe_cpu_rst <= rst_sync_d1;
    end

    // ============================================================
    // 模块例化
    // ============================================================

    // --- CPU 核心 (myCPU) 例化 ---
    myCPU Core_cpu (
        .cpu_rst            (safe_cpu_rst),
        .cpu_clk            (w_cpu_clk),

        // 指令存储器接口 (IROM Interface)
        .irom_addr          (pc),             
        .irom_data          (instruction),   

        // 访存与外设接口 (DRAM & Peripheral Interface)
        .perip_addr         (perip_addr),     
        .perip_wen          (perip_wen),     
        .perip_be           (perip_be),
        .perip_wdata        (perip_wdata),    
        .perip_rdata        (perip_rdata),

        // 仿真调试端口（综合时悬空，不影响功能）
        .dbg_pc             (),
        .dbg_wb_addr        (),
        .dbg_wb_wen         (),
        .dbg_wb_wdata       ()
    );

    /// --- 指令存储器 (IROM) 例化 ---
    // 既然 IROM 没动过，就必须用回它原本的异步接口 (.a 和 .spo)
    IROM IROM_inst (
        .a                  (inst_addr),
        .spo                (instruction)
    );
    
    
    // --- 外设桥接器 (perip_bridge) 例化 ---
    perip_bridge bridge_inst (
        .clk                (w_cpu_clk),
        .cnt_clk            (w_clk_50Mhz),
        .rst                (w_clk_rst),
        .perip_addr         (perip_addr),
        .perip_wdata        (perip_wdata),
        .perip_wen          (perip_wen),
        .perip_be           (perip_be),   // 解码为 4-bit WEA
        .perip_rdata        (perip_rdata),
        .virtual_sw_input   (virtual_sw),
        .virtual_key_input  (virtual_key),  
        .virtual_seg_output (virtual_seg),
        .virtual_led_output (virtual_led)
    );

endmodule