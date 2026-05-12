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

    wire [13:0]  cache_mem_addr;   // 块首地址
    wire         cache_mem_req;    // 读请求
    wire         cache_mem_ready;  // 存储器就绪
    wire [127:0] cache_mem_data;   // 128-bit 指令块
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
        .cpu_rst             (safe_cpu_rst),
        .cpu_clk             (w_cpu_clk),

        // --- 修改：接入全新的 Cache 块读取接口 ---
        .inst_mem_read_addr  (cache_mem_addr),
        .inst_mem_read_req   (cache_mem_req),
        .inst_mem_read_ready (cache_mem_ready),
        .inst_mem_read_data  (cache_mem_data),

        // 访存与外设接口保持不变
        .perip_addr          (perip_addr),     
        .perip_wen           (perip_wen),     
        .perip_be            (perip_be),
        .perip_wdata         (perip_wdata),    
        .perip_rdata         (perip_rdata),

        // 调试端口连接
        .dbg_pc              (pc), // 将 PC 引出来用于地址映射或调试
        .dbg_wb_pc           (),
        .dbg_wb_addr         (),
        .dbg_wb_wen          (),
        .dbg_wb_wdata        (),
        .dbg_wb_valid        ()
    );

    assign cache_mem_ready = 1'b1; // 仿真暂设为 1，代表存储器无延迟

    // 假设你重新生成了一个 128-bit 宽度的 IROM
    IROM_128bit IROM_inst (
        .a                  (cache_mem_addr[13:4]), // 块地址
        .spo                (cache_mem_data)        // 输出 128 位数据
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