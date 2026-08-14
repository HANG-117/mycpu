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
    output [P_SEG_CNT - 1:0]                    virtual_seg   ,

    input                                       cpu_uart_rx_valid,
    input  [7:0]                                cpu_uart_rx_data,
    output                                      cpu_uart_rx_consume,
    output                                      cpu_uart_tx_valid,
    output [7:0]                                cpu_uart_tx_data,
    input                                       cpu_uart_tx_busy,

    output [7:0]                                board_diag_status,

    output logic                                fan_pwm,
    inout  tri                                  i2c_sda,
    output tri                                  i2c_scl
);

    // ============================================================
    // 信号声明
    // ============================================================

    // 外设 (Peripheral) 相关信号
    logic [31:0] perip_addr, perip_wdata, perip_rdata;
    logic        perip_wen, perip_ren;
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
    logic [7:0]  board_diag_status_q;
    (* ASYNC_REG = "TRUE" *) logic [63:0] virtual_sw_cpu_d1;
    (* ASYNC_REG = "TRUE" *) logic [63:0] virtual_sw_cpu_d2;
    (* ASYNC_REG = "TRUE" *) logic [7:0]  virtual_key_cpu_d1;
    (* ASYNC_REG = "TRUE" *) logic [7:0]  virtual_key_cpu_d2;
    logic [31:0] pc_curr;
    logic [31:0] inst;
    logic [63:0] time_ticks_cpu;
    logic        fan_cfg_manual_cpu;
    logic [7:0]  fan_cfg_duty_cpu;
    logic        fan_cfg_update_toggle_cpu;
    logic        fan_status_manual_cpu;
    logic [7:0]  fan_status_duty_cpu;
    logic signed [15:0] fan_temp_x10_cpu;
    logic [15:0] fan_hum_x10_cpu;
    logic        fan_sensor_valid_cpu;
    logic        fan_i2c_error_cpu;

    function automatic logic [7:0] fan_temp_to_duty(
        input logic signed [15:0] t10,
        input logic               valid
    );
        begin
            if (!valid)
                fan_temp_to_duty = 8'd100;
            else if (t10 < 16'sd210)
                fan_temp_to_duty = 8'd0;
            else if (t10 < 16'sd220)
                fan_temp_to_duty = 8'd4;
            else if (t10 < 16'sd230)
                fan_temp_to_duty = 8'd8;
            else if (t10 < 16'sd240)
                fan_temp_to_duty = 8'd12;
            else if (t10 < 16'sd250)
                fan_temp_to_duty = 8'd16;
            else if (t10 < 16'sd260)
                fan_temp_to_duty = 8'd20;
            else if (t10 < 16'sd270)
                fan_temp_to_duty = 8'd24;
            else if (t10 < 16'sd280)
                fan_temp_to_duty = 8'd28;
            else if (t10 < 16'sd290)
                fan_temp_to_duty = 8'd32;
            else if (t10 < 16'sd300)
                fan_temp_to_duty = 8'd36;
            else if (t10 < 16'sd310)
                fan_temp_to_duty = 8'd40;
            else if (t10 < 16'sd320)
                fan_temp_to_duty = 8'd44;
            else if (t10 < 16'sd330)
                fan_temp_to_duty = 8'd48;
            else if (t10 < 16'sd340)
                fan_temp_to_duty = 8'd52;
            else if (t10 < 16'sd350)
                fan_temp_to_duty = 8'd56;
            else if (t10 < 16'sd360)
                fan_temp_to_duty = 8'd60;
            else if (t10 < 16'sd370)
                fan_temp_to_duty = 8'd64;
            else if (t10 < 16'sd380)
                fan_temp_to_duty = 8'd68;
            else if (t10 < 16'sd390)
                fan_temp_to_duty = 8'd72;
            else if (t10 < 16'sd400)
                fan_temp_to_duty = 8'd76;
            else if (t10 < 16'sd410)
                fan_temp_to_duty = 8'd80;
            else if (t10 < 16'sd420)
                fan_temp_to_duty = 8'd84;
            else if (t10 < 16'sd430)
                fan_temp_to_duty = 8'd88;
            else if (t10 < 16'sd440)
                fan_temp_to_duty = 8'd92;
            else if (t10 < 16'sd450)
                fan_temp_to_duty = 8'd96;
            else
                fan_temp_to_duty = 8'd100;
        end
    endfunction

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

    always_ff @(posedge w_cpu_clk) begin
        if (safe_cpu_rst) begin
            board_diag_status_q <= 8'd0;
        end else begin
            board_diag_status_q[0] <= 1'b1;
            if (pc_curr != 32'h8000_0000) begin
                board_diag_status_q[1] <= 1'b1;
            end
            if (dram_req_valid) begin
                board_diag_status_q[2] <= 1'b1;
            end
            if (dram_req_valid && dram_req_ready) begin
                board_diag_status_q[3] <= 1'b1;
            end
            if (dram_rsp_valid) begin
                board_diag_status_q[4] <= 1'b1;
            end
            if (perip_wen) begin
                board_diag_status_q[5] <= 1'b1;
            end
            if (perip_wen && perip_addr[31:12] == 20'h80200) begin
                board_diag_status_q[6] <= 1'b1;
            end
            if (cpu_uart_tx_valid) begin
                board_diag_status_q[7] <= 1'b1;
            end
        end
    end

    assign board_diag_status = board_diag_status_q;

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
        .perip_ren   (perip_ren),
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
        .irq_ext_i   (1'b0),
        .time_counter_i(time_ticks_cpu)
    );

    ref_time_counter u_ref_time_counter (
        .ref_clk_i        (w_clk_50Mhz),
        .cpu_clk_i        (w_cpu_clk),
        .rst_i            (w_clk_rst),
        .time_ticks_cpu_o (time_ticks_cpu)
    );

    // --- 外设桥接器 (perip_bridge) ---
    perip_bridge bridge_inst (
        .clk                (w_cpu_clk),
        .cnt_clk            (w_clk_50Mhz),
        .rst                (w_clk_rst),
        .time_counter_i     (time_ticks_cpu),
        .perip_addr         (perip_addr),
        .perip_wdata        (perip_wdata),
        .perip_wen          (perip_wen),
        .perip_ren          (perip_ren),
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
        .fan_cfg_manual_o   (fan_cfg_manual_cpu),
        .fan_cfg_duty_o     (fan_cfg_duty_cpu),
        .fan_cfg_update_toggle_o(fan_cfg_update_toggle_cpu),
        .fan_status_manual_i(fan_status_manual_cpu),
        .fan_status_duty_i  (fan_status_duty_cpu),
        .fan_temp_x10_i     (fan_temp_x10_cpu),
        .fan_hum_x10_i      (fan_hum_x10_cpu),
        .fan_sensor_valid_i (fan_sensor_valid_cpu),
        .fan_i2c_error_i    (fan_i2c_error_cpu),
        .irq_soft_o         (irq_soft),
        .irq_timer_o        (irq_timer),
        .irq_ext_o          (irq_ext)
    );

`ifdef VERILATOR
    assign fan_pwm = 1'b0;
    assign i2c_sda = 1'bz;
    assign i2c_scl = 1'bz;

    always_comb begin
        fan_status_manual_cpu = fan_cfg_manual_cpu;
        fan_status_duty_cpu = fan_cfg_manual_cpu ? fan_cfg_duty_cpu : 8'd100;
        fan_temp_x10_cpu = 16'sd0;
        fan_hum_x10_cpu = 16'd0;
        fan_sensor_valid_cpu = 1'b0;
        fan_i2c_error_cpu = 1'b0;
    end
`else
    logic        fan_cfg_manual_50;
    logic [7:0]  fan_cfg_duty_50;
    logic        fan_cfg_toggle_50_seen;
    (* ASYNC_REG = "TRUE" *) logic fan_cfg_toggle_50_d1;
    (* ASYNC_REG = "TRUE" *) logic fan_cfg_toggle_50_d2;
    (* ASYNC_REG = "TRUE" *) logic fan_cfg_manual_50_d1;
    (* ASYNC_REG = "TRUE" *) logic fan_cfg_manual_50_d2;
    (* ASYNC_REG = "TRUE" *) logic [7:0] fan_cfg_duty_50_d1;
    (* ASYNC_REG = "TRUE" *) logic [7:0] fan_cfg_duty_50_d2;

    logic signed [15:0] fan_temp_x10_50;
    logic [15:0] fan_hum_x10_50;
    logic        fan_sensor_valid_50;
    logic        fan_i2c_error_50;
    logic [7:0]  fan_auto_duty_50;
    logic [7:0]  fan_active_duty_50;

    (* ASYNC_REG = "TRUE" *) logic fan_status_manual_cpu_d1;
    (* ASYNC_REG = "TRUE" *) logic fan_status_manual_cpu_d2;
    (* ASYNC_REG = "TRUE" *) logic [7:0] fan_status_duty_cpu_d1;
    (* ASYNC_REG = "TRUE" *) logic [7:0] fan_status_duty_cpu_d2;
    (* ASYNC_REG = "TRUE" *) logic signed [15:0] fan_temp_x10_cpu_d1;
    (* ASYNC_REG = "TRUE" *) logic signed [15:0] fan_temp_x10_cpu_d2;
    (* ASYNC_REG = "TRUE" *) logic [15:0] fan_hum_x10_cpu_d1;
    (* ASYNC_REG = "TRUE" *) logic [15:0] fan_hum_x10_cpu_d2;
    (* ASYNC_REG = "TRUE" *) logic fan_sensor_valid_cpu_d1;
    (* ASYNC_REG = "TRUE" *) logic fan_sensor_valid_cpu_d2;
    (* ASYNC_REG = "TRUE" *) logic fan_i2c_error_cpu_d1;
    (* ASYNC_REG = "TRUE" *) logic fan_i2c_error_cpu_d2;

    always_ff @(posedge w_clk_50Mhz) begin
        if (w_clk_rst) begin
            fan_cfg_manual_50 <= 1'b0;
            fan_cfg_duty_50 <= 8'd0;
            fan_cfg_toggle_50_seen <= 1'b0;
            fan_cfg_toggle_50_d1 <= 1'b0;
            fan_cfg_toggle_50_d2 <= 1'b0;
            fan_cfg_manual_50_d1 <= 1'b0;
            fan_cfg_manual_50_d2 <= 1'b0;
            fan_cfg_duty_50_d1 <= 8'd0;
            fan_cfg_duty_50_d2 <= 8'd0;
        end else begin
            fan_cfg_toggle_50_d1 <= fan_cfg_update_toggle_cpu;
            fan_cfg_toggle_50_d2 <= fan_cfg_toggle_50_d1;
            fan_cfg_manual_50_d1 <= fan_cfg_manual_cpu;
            fan_cfg_manual_50_d2 <= fan_cfg_manual_50_d1;
            fan_cfg_duty_50_d1 <= fan_cfg_duty_cpu;
            fan_cfg_duty_50_d2 <= fan_cfg_duty_50_d1;

            if (fan_cfg_toggle_50_d2 != fan_cfg_toggle_50_seen) begin
                fan_cfg_toggle_50_seen <= fan_cfg_toggle_50_d2;
                fan_cfg_manual_50 <= fan_cfg_manual_50_d2;
                fan_cfg_duty_50 <= fan_cfg_duty_50_d2;
            end
        end
    end

    assign fan_auto_duty_50 =
        fan_temp_to_duty(fan_temp_x10_50, fan_sensor_valid_50);
    assign fan_active_duty_50 =
        fan_cfg_manual_50 ? fan_cfg_duty_50 : fan_auto_duty_50;

    sht30_oled_ctrl #(
        .CLK_HZ    (50_000_000),
        .I2C_HZ    (100_000),
        .OLED_ADDR (7'h3C),
        .SHT_ADDR  (7'h44)
    ) u_sht30_oled_ctrl (
        .clk          (w_clk_50Mhz),
        .rst_n        (!w_clk_rst),
        .duty         (fan_active_duty_50),
        .mode_manual  (fan_cfg_manual_50),
        .temp_x10     (fan_temp_x10_50),
        .hum_x10      (fan_hum_x10_50),
        .sensor_valid (fan_sensor_valid_50),
        .i2c_error    (fan_i2c_error_50),
        .i2c_sda      (i2c_sda),
        .i2c_scl      (i2c_scl)
    );

    fan_pwm #(
        .CLK_HZ (50_000_000),
        .PWM_HZ (25_000)
    ) u_fan_pwm (
        .clk     (w_clk_50Mhz),
        .duty    (fan_active_duty_50),
        .pwm_out (fan_pwm)
    );

    always_ff @(posedge w_cpu_clk) begin
        if (safe_cpu_rst) begin
            fan_status_manual_cpu_d1 <= 1'b0;
            fan_status_manual_cpu_d2 <= 1'b0;
            fan_status_duty_cpu_d1 <= 8'd0;
            fan_status_duty_cpu_d2 <= 8'd0;
            fan_temp_x10_cpu_d1 <= 16'sd0;
            fan_temp_x10_cpu_d2 <= 16'sd0;
            fan_hum_x10_cpu_d1 <= 16'd0;
            fan_hum_x10_cpu_d2 <= 16'd0;
            fan_sensor_valid_cpu_d1 <= 1'b0;
            fan_sensor_valid_cpu_d2 <= 1'b0;
            fan_i2c_error_cpu_d1 <= 1'b0;
            fan_i2c_error_cpu_d2 <= 1'b0;
            fan_status_manual_cpu <= 1'b0;
            fan_status_duty_cpu <= 8'd0;
            fan_temp_x10_cpu <= 16'sd0;
            fan_hum_x10_cpu <= 16'd0;
            fan_sensor_valid_cpu <= 1'b0;
            fan_i2c_error_cpu <= 1'b0;
        end else begin
            fan_status_manual_cpu_d1 <= fan_cfg_manual_50;
            fan_status_manual_cpu_d2 <= fan_status_manual_cpu_d1;
            fan_status_duty_cpu_d1 <= fan_active_duty_50;
            fan_status_duty_cpu_d2 <= fan_status_duty_cpu_d1;
            fan_temp_x10_cpu_d1 <= fan_temp_x10_50;
            fan_temp_x10_cpu_d2 <= fan_temp_x10_cpu_d1;
            fan_hum_x10_cpu_d1 <= fan_hum_x10_50;
            fan_hum_x10_cpu_d2 <= fan_hum_x10_cpu_d1;
            fan_sensor_valid_cpu_d1 <= fan_sensor_valid_50;
            fan_sensor_valid_cpu_d2 <= fan_sensor_valid_cpu_d1;
            fan_i2c_error_cpu_d1 <= fan_i2c_error_50;
            fan_i2c_error_cpu_d2 <= fan_i2c_error_cpu_d1;

            fan_status_manual_cpu <= fan_status_manual_cpu_d2;
            fan_status_duty_cpu <= fan_status_duty_cpu_d2;
            fan_temp_x10_cpu <= fan_temp_x10_cpu_d2;
            fan_hum_x10_cpu <= fan_hum_x10_cpu_d2;
            fan_sensor_valid_cpu <= fan_sensor_valid_cpu_d2;
            fan_i2c_error_cpu <= fan_i2c_error_cpu_d2;
        end
    end
`endif

    IROM u_irom(
            .clka (w_cpu_clk),
            .addra(pc_curr[15:2]),
            .ena  (1'b1),
            .douta(inst)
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
