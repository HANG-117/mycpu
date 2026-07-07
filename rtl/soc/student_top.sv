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
    output [P_SEG_CNT - 1:0]                    virtual_seg   
);

    // ============================================================
    // 信号声明
    // ============================================================

    // 外设 (Peripheral) 相关信号
    logic [31:0] perip_addr, perip_wdata, perip_rdata;
    logic        perip_wen;
    logic [3:0]  perip_be;

    logic        irq_soft;
    logic        irq_timer;
    logic        irq_ext;
    logic [31:0] bridge_virtual_led;
    logic        cache_mem_req_q;
    wire [13:0]  cache_mem_addr;   // 块首地址
    wire         cache_mem_req;    // 读请求
    wire         cache_mem_ready;  // 存储器就绪
    wire [127:0] cache_mem_data;   // 128-bit 指令块
    wire [127:0] irom_data_raw;
    logic [127:0] irom_data_q;

    // ============================================================
    // 上板诊断信号
    // LED[31]：CPU 时钟心跳
    // LED[30]：CPU 复位已释放
    // LED[29]：CPU 已发起过 IROM 取指请求
    // LED[28]：CPU 已发起过 0x8020_xxxx MMIO 写
    // ============================================================
`ifdef BOARD_DIAG_LED
    logic [25:0] board_diag_cnt;
    logic        board_irom_req_seen;
    logic        board_mmio_write_seen;
    logic [31:0] board_diag_led;
`endif

    // ============================================================
    // 地址映射逻辑
    // ============================================================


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

    myCPU cpu_inst (
        .cpu_clk     (w_cpu_clk),
        .cpu_rst     (safe_cpu_rst),
        .inst_mem_read_addr  (cache_mem_addr),
        .inst_mem_read_req   (cache_mem_req),
        .inst_mem_read_ready (cache_mem_ready),
        .inst_mem_read_data  (cache_mem_data),
        .perip_addr  (perip_addr),
        .perip_wen   (perip_wen),
        .perip_be    (perip_be),
        .perip_wdata (perip_wdata),
        .perip_rdata (perip_rdata),
        .irq_soft_i  (irq_soft),
        .irq_timer_i (irq_timer),
        .irq_ext_i   (1'b0)
    );


    // --- 仿真用IROM ---
    // 异步ROM，深度4096，32位宽
    // 在仿真模式下，通过MEM_FILE参数加载指令文件
     IROM_128bit IROM_inst (
        .a                  (cache_mem_addr[13:4]), // 块地址
        .spo                (irom_data_raw)         // 输出 128 位数据
    );

    always_ff @(posedge w_cpu_clk) begin
        if (safe_cpu_rst) begin
            cache_mem_req_q <= 1'b0;
            irom_data_q     <= 128'd0;
        end else begin
            cache_mem_req_q <= cache_mem_req;
            irom_data_q     <= irom_data_raw;
        end
    end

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
        .virtual_led_output (bridge_virtual_led),
        .irq_soft_o         (irq_soft),
        .irq_timer_o        (irq_timer),
        .irq_ext_o          (irq_ext)
    );

`ifdef BOARD_DIAG_LED
    always_ff @(posedge w_cpu_clk) begin
        if (safe_cpu_rst) begin
            board_diag_cnt       <= 26'd0;
            board_irom_req_seen  <= 1'b0;
            board_mmio_write_seen <= 1'b0;
        end else begin
            board_diag_cnt <= board_diag_cnt + 26'd1;

            if (cache_mem_req) begin
                board_irom_req_seen <= 1'b1;
            end

            if (perip_wen && perip_addr[31:12] == 20'h80200) begin
                board_mmio_write_seen <= 1'b1;
            end
        end
    end

    assign board_diag_led = {
        board_diag_cnt[25],
        !safe_cpu_rst,
        board_irom_req_seen,
        board_mmio_write_seen,
        28'd0
    };

    assign virtual_led = bridge_virtual_led | board_diag_led;
`else
    assign virtual_led = bridge_virtual_led;
`endif

    assign cache_mem_data = irom_data_q;
    assign cache_mem_ready = cache_mem_req_q;


endmodule
