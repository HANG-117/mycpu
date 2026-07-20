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
    logic        dram_req_valid;
    logic [31:0] dram_req_addr;
    logic        dram_req_write;
    logic [31:0] dram_req_wdata;
    logic [3:0]  dram_req_be;
    logic        dram_req_ready;
    logic        dram_rsp_valid;
    logic [31:0] dram_rsp_rdata;
    logic        dram_rsp_valid_bridge;
    logic [31:0] dram_rsp_rdata_bridge;

    logic        irq_soft;
    logic        irq_timer;
    logic        irq_ext;
    logic [31:0] bridge_virtual_led;
    logic [31:0] pc_curr;
    logic [31:0] inst;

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

    // The BRAM backend and CPU are placed far apart on the target device.
    // Pipeline the read response once at their common boundary so the router
    // can place this register between them instead of spanning roughly one
    // hundred slice rows in a single 4 ns cycle.
    (* keep = "true", max_fanout = "4" *) logic dram_rsp_pipe_valid_q;
    (* keep = "true", max_fanout = "4" *) logic [31:0] dram_rsp_pipe_data_q;
    always_ff @(posedge w_cpu_clk) begin
        if (w_clk_rst) begin
            dram_rsp_pipe_valid_q <= 1'b0;
            dram_rsp_pipe_data_q  <= 32'd0;
        end else begin
            dram_rsp_pipe_valid_q <= dram_rsp_valid_bridge;
            if (dram_rsp_valid_bridge)
                dram_rsp_pipe_data_q <= dram_rsp_rdata_bridge;
        end
    end

    assign dram_rsp_valid = dram_rsp_pipe_valid_q;
    assign dram_rsp_rdata = dram_rsp_pipe_data_q;

    // ============================================================
    // 模块例化
    // ============================================================

    myCPU cpu_inst (
        .cpu_clk     (w_cpu_clk),
        .cpu_rst     (safe_cpu_rst),
        .pc          (pc_curr),
        .inst        (inst),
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
        .dram_rsp_valid     (dram_rsp_valid_bridge),
        .dram_rsp_rdata     (dram_rsp_rdata_bridge),
        .virtual_sw_input   (virtual_sw),
        .virtual_key_input  (virtual_key),
        .virtual_seg_output (virtual_seg),
        .virtual_led_output (bridge_virtual_led),
        .irq_soft_o         (irq_soft),
        .irq_timer_o        (irq_timer),
        .irq_ext_o          (irq_ext)
    );

    IROM u_irom(
            .a({4'b0000, pc_curr[13:2]}),
            .spo(inst)
        );
`ifdef BOARD_DIAG_LED
    always_ff @(posedge w_cpu_clk) begin
        if (safe_cpu_rst) begin
            board_diag_cnt       <= 26'd0;
            board_irom_req_seen  <= 1'b0;
            board_mmio_write_seen <= 1'b0;
        end else begin
            board_diag_cnt <= board_diag_cnt + 26'd1;

            board_irom_req_seen <= 1'b1;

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

endmodule
