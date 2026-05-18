// ============================================================
// student_top_sim.sv - 仿真用student_top
// ============================================================
// 与student_top.sv相同，但使用仿真IP核模型
// 注意: SIMULATION已在Makefile中通过编译参数定义
// ============================================================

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
    output [P_SEG_CNT - 1:0]                    virtual_seg   , // 虚拟数码管
    output [31:0]                               virtual_pc    , // IF 阶段 PC（仿真用）
    output [31:0]                               virtual_instr , // IF 阶段指令（仿真用）
    output [31:0]                               virtual_wb_pc , // WB 阶段 PC
    output [31:0]                               virtual_wb_instr, // WB 阶段指令
    output                                      virtual_wb_valid  // WB 阶段有效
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
    logic [3:0]  perip_be;

    logic        irq_soft;
    logic        irq_timer;
    logic        irq_ext;

    // ============================================================
    // 地址映射逻辑
    // ============================================================

    // 16KB = 2^12 * 32bit
    assign inst_addr = pc[13:2];

    // ============================================================
    // 复位同步器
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

    // --- CPU 核心 (myCPU) ---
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
        .irq_soft_i         (irq_soft),
        .irq_timer_i        (irq_timer),
        .irq_ext_i          (irq_ext)
    );

    // --- 仿真用IROM ---
    // 异步ROM，深度4096，32位宽
    // 在仿真模式下，通过MEM_FILE参数加载指令文件
    IROM IROM_inst (
        .a      (inst_addr),
        .spo    (instruction)
    );

    // --- 外设桥接器 (perip_bridge) ---
    perip_bridge bridge_inst (
        .clk                (w_cpu_clk),
        .cnt_clk            (w_clk_50Mhz),
        .rst                (w_clk_rst),
        .perip_addr         (perip_addr),
        .perip_wdata        (perip_wdata),
        .perip_wen          (perip_wen),
        .perip_be           (perip_be),
        .perip_rdata        (perip_rdata),
        .virtual_sw_input   (virtual_sw),
        .virtual_key_input  (virtual_key),
        .virtual_seg_output (virtual_seg),
        .virtual_led_output (virtual_led),
        .irq_soft_o         (irq_soft),
        .irq_timer_o        (irq_timer),
        .irq_ext_o          (irq_ext)
    );

    // 仿真用：输出当前 PC 和指令
    assign virtual_pc     = pc;
    assign virtual_instr = instruction;

endmodule
