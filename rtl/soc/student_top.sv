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
    parameter                           P_KEY_CNT           = 8,
    parameter string                    P_IROM_INIT_FILE   = ""
) (
    input                                       w_cpu_clk     , // CPU 时钟
    input                                       w_clk_50Mhz   , // 50MHz 外设时钟
    input                                       w_clk_rst     , // CPU 复位信号（高电平有效）
    input  [P_KEY_CNT - 1:0]                    virtual_key   , // 虚拟按键
    input  [P_SW_CNT  - 1:0]                    virtual_sw    , // 虚拟开关

    output [P_LED_CNT - 1:0]                    virtual_led   , // 虚拟 LED
    output [P_SEG_CNT - 1:0]                    virtual_seg   ,

    input                                       cpu_uart_rx_valid,
    input  [7:0]                                cpu_uart_rx_data,
    output                                      cpu_uart_rx_consume,
    output                                      cpu_uart_tx_valid,
    output [7:0]                                cpu_uart_tx_data,
    input                                       cpu_uart_tx_busy
);

    // ============================================================
    // 信号声明
    // ============================================================

    // 外设 (Peripheral) 相关信号
    logic [31:0] perip_addr, perip_wdata, perip_rdata;
    logic        perip_wen;
    logic [3:0]  perip_be;
    logic        dram_req_valid;
    logic [31:0] dram_req_addr;
    logic        dram_req_write;
    logic [31:0] dram_req_wdata;
    logic [3:0]  dram_req_be;
    logic        dram_req_ready;
    logic        dram_rsp_valid;
    logic [31:0] dram_rsp_rdata;

    logic        irq_soft;
    logic        irq_timer;
    logic        irq_ext;
    logic [31:0] bridge_virtual_led;
    (* ASYNC_REG = "TRUE" *) logic [63:0] virtual_sw_cpu_d1;
    (* ASYNC_REG = "TRUE" *) logic [63:0] virtual_sw_cpu_d2;
    (* ASYNC_REG = "TRUE" *) logic [7:0]  virtual_key_cpu_d1;
    (* ASYNC_REG = "TRUE" *) logic [7:0]  virtual_key_cpu_d2;
    logic [31:0] pc_curr;
    logic [31:0] inst;
    logic        inst_valid;
    logic        if_req_valid;
    logic [31:0] if_req_addr;

    // ============================================================
    // 上板诊断信号
    // LED[31]：CPU 时钟心跳
    // LED[30]：CPU 复位已释放
    // LED[29]：PC 已离开复位入口，说明 CPU 前端在推进
    // LED[28]：IROM 输出过非零指令，说明程序镜像进入可观察路径
    // LED[27]：CPU 已发起过 0x8020_xxxx MMIO 写
    // LED[26]：CPU UART TX 发起过发送
    // LED[25]：板级 UART RX 收到过字符
    // ============================================================
`ifdef BOARD_DIAG_LED
    logic [25:0] board_diag_cnt;
    logic [31:0] board_pc_last;
    logic        board_pc_active_seen;
    logic        board_inst_seen;
    logic        board_mmio_write_seen;
    logic        board_uart_tx_seen;
    logic        board_uart_rx_seen;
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

    always_ff @(posedge w_cpu_clk) begin
        if (safe_cpu_rst) begin
            virtual_sw_cpu_d1  <= '0;
            virtual_sw_cpu_d2  <= '0;
            virtual_key_cpu_d1 <= '0;
            virtual_key_cpu_d2 <= '0;
        end else begin
            virtual_sw_cpu_d1  <= virtual_sw;
            virtual_sw_cpu_d2  <= virtual_sw_cpu_d1;
            virtual_key_cpu_d1 <= virtual_key;
            virtual_key_cpu_d2 <= virtual_key_cpu_d1;
        end
    end

    // ============================================================
    // 模块例化
    // ============================================================

    myCPU cpu_inst (
        .cpu_clk     (w_cpu_clk),
        .cpu_rst     (safe_cpu_rst),
        .pc          (pc_curr),
        .inst        (inst),
        .inst_valid  (inst_valid),
        .if_req_valid_o (if_req_valid),
        .if_req_addr_o  (if_req_addr),
        .perip_addr  (perip_addr),
        .perip_wen   (perip_wen),
        .perip_be    (perip_be),
        .perip_wdata (perip_wdata),
        .perip_rdata (perip_rdata),
        .dram_req_valid (dram_req_valid),
        .dram_req_addr  (dram_req_addr),
        .dram_req_write (dram_req_write),
        .dram_req_wdata (dram_req_wdata),
        .dram_req_be    (dram_req_be),
        .dram_req_ready (dram_req_ready),
        .dram_rsp_valid (dram_rsp_valid),
        .dram_rsp_rdata (dram_rsp_rdata),
        .irq_soft_i  (irq_soft),
        .irq_timer_i (irq_timer),
        .irq_ext_i   (1'b0)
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
        .dram_req_valid     (dram_req_valid),
        .dram_req_addr      (dram_req_addr),
        .dram_req_write     (dram_req_write),
        .dram_req_wdata     (dram_req_wdata),
        .dram_req_be        (dram_req_be),
        .dram_req_ready     (dram_req_ready),
        .dram_rsp_valid     (dram_rsp_valid),
        .dram_rsp_rdata     (dram_rsp_rdata),
        .virtual_sw_input   (virtual_sw_cpu_d2),
        .virtual_key_input  (virtual_key_cpu_d2),
        .virtual_seg_output (virtual_seg),
        .virtual_led_output (bridge_virtual_led),
        .uart_rx_valid_i    (cpu_uart_rx_valid),
        .uart_rx_data_i     (cpu_uart_rx_data),
        .uart_rx_consume_o  (cpu_uart_rx_consume),
        .uart_tx_valid_o    (cpu_uart_tx_valid),
        .uart_tx_data_o     (cpu_uart_tx_data),
        .uart_tx_busy_i     (cpu_uart_tx_busy),
        .irq_soft_o         (irq_soft),
        .irq_timer_o        (irq_timer),
        .irq_ext_o          (irq_ext)
    );

    IROM_BRAM #(.INIT_FILE(P_IROM_INIT_FILE)) u_irom(
            .clk   (w_cpu_clk),
            .en    (if_req_valid),
            .addr  (if_req_addr[15:2]),
            .valid (inst_valid),
            .data  (inst)
        );
`ifdef BOARD_DIAG_LED
    always_ff @(posedge w_cpu_clk) begin
        if (safe_cpu_rst) begin
            board_diag_cnt        <= 26'd0;
            board_pc_last         <= 32'h8000_0000;
            board_pc_active_seen  <= 1'b0;
            board_inst_seen       <= 1'b0;
            board_mmio_write_seen <= 1'b0;
            board_uart_tx_seen    <= 1'b0;
            board_uart_rx_seen    <= 1'b0;
        end else begin
            board_diag_cnt <= board_diag_cnt + 26'd1;

            board_pc_last <= pc_curr;

            if (pc_curr != board_pc_last) begin
                board_pc_active_seen <= 1'b1;
            end

            if (inst != 32'd0) begin
                board_inst_seen <= 1'b1;
            end

            if (perip_wen && perip_addr[31:12] == 20'h80200) begin
                board_mmio_write_seen <= 1'b1;
            end

            if (cpu_uart_tx_valid) begin
                board_uart_tx_seen <= 1'b1;
            end

            if (cpu_uart_rx_valid) begin
                board_uart_rx_seen <= 1'b1;
            end
        end
    end

    assign board_diag_led = {
        board_diag_cnt[25],
        !safe_cpu_rst,
        board_pc_active_seen,
        board_inst_seen,
        board_mmio_write_seen,
        board_uart_tx_seen,
        board_uart_rx_seen,
        25'd0
    };

    assign virtual_led = bridge_virtual_led | board_diag_led;
`else
    assign virtual_led = bridge_virtual_led;
`endif

endmodule
