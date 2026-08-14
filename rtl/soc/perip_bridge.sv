`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// 外设桥接 perip_bridge
//
// 说明：
//   - 0x8020_xxxx 是板级 MMIO 区：SW/KEY/SEG/LED/CNT。
//   - Spike 没有这些外设模型，会把这段地址当作普通内存。
//   - Verilator +dataset_flat_mmio 会启用 0x8020_0000~0x8020_0fff
//     影子 RAM，用于核心差分模式。
//   - 普通数据集板级轨迹和 FPGA 综合/上板都使用真实 MMIO。
//////////////////////////////////////////////////////////////////////////////////

module perip_bridge(
    input  logic         clk                ,
    input  logic         cnt_clk            ,
    input  logic         rst                ,
    input  logic [63:0]  time_counter_i     ,

    input  logic [31:0]  perip_addr         ,
    input  logic [31:0]  perip_wdata        ,
    input  logic         perip_wen          ,
    input  logic         perip_ren          ,
    input  logic [3:0]   perip_be           ,
    output logic [31:0]  perip_rdata        ,

    input  logic         dram_req_valid     ,
    input  logic [31:0]  dram_req_addr      ,
    input  logic         dram_req_write     ,
    input  logic [31:0]  dram_req_wdata     ,
    input  logic [3:0]   dram_req_be        ,
    output logic         dram_req_ready     ,
    output logic         dram_rsp_valid     ,
    output logic [31:0]  dram_rsp_rdata     ,

    input  logic [63:0]  virtual_sw_input   ,
    input  logic [7:0]   virtual_key_input  ,

    output logic [39:0]  virtual_seg_output ,
    output logic [31:0]  virtual_led_output ,

    input  logic         uart_rx_valid_i    ,
    input  logic [7:0]   uart_rx_data_i     ,
    output logic         uart_rx_consume_o  ,
    output logic         uart_tx_valid_o    ,
    output logic [7:0]   uart_tx_data_o     ,
    input  logic         uart_tx_busy_i     ,

    output logic         fan_cfg_manual_o,
    output logic [7:0]   fan_cfg_duty_o,
    output logic         fan_cfg_update_toggle_o,
    input  logic         fan_status_manual_i,
    input  logic [7:0]   fan_status_duty_i,
    input  logic signed [15:0] fan_temp_x10_i,
    input  logic [15:0]  fan_hum_x10_i,
    input  logic         fan_sensor_valid_i,
    input  logic         fan_i2c_error_i,

    output logic         irq_soft_o,
    output logic         irq_timer_o,
    output logic         irq_ext_o
);
    localparam IROM_ADDR_START = 32'h8000_0000;
    localparam IROM_ADDR_END   = 32'h8001_0000;

    localparam SW0_ADDR  = 32'h8020_0000;
    localparam SW1_ADDR  = 32'h8020_0004;
    localparam KEY_ADDR  = 32'h8020_0010;
    localparam SEG_ADDR  = 32'h8020_0020;
    localparam LED_ADDR  = 32'h8020_0040;
    localparam CNT_ADDR  = 32'h8020_0050;
    localparam UART_TXDATA_ADDR = 32'h8020_0060;
    localparam UART_RXDATA_ADDR = 32'h8020_0064;
    localparam UART_STATUS_ADDR = 32'h8020_0068;
    localparam DIAG_VALID_ADDR  = 32'h8020_0070;
    localparam FAN_CTRL_ADDR    = 32'h8020_00B0;
    localparam FAN_STATUS_ADDR  = 32'h8020_00B4;
    localparam FAN_TEMP_X10_ADDR = 32'h8020_00B8;
    localparam FAN_HUM_X10_ADDR = 32'h8020_00BC;

    // 数据集核心差分模式使用的平坦 MMIO 影子范围。
    localparam DATASET_MMIO_ADDR_START = 32'h8020_0000;
    localparam DATASET_MMIO_ADDR_END   = 32'h8020_1000;   // 半开区间 [80200000, 80201000)

    always @(posedge clk) begin
        if(perip_addr == SEG_ADDR && perip_wen) begin
            $display("[SEG] %08h", perip_wdata);
        end
    end
    logic [31:0] LED;
    logic [31:0] seg_wdata, cnt_rdata, mmio_rdata, irom_rdata;
    logic [31:0] clint_rdata;
    logic        clint_hit;
    logic        irom_hit;
    logic [39:0] seg_output;
    logic        uart_rx_valid_q;
    logic [7:0]  uart_rx_data_q;
    logic        uart_host_seen_q;
    logic [7:0]  dram_diag_valid;
    logic [31:0] dram_diag_w0;
    logic [31:0] dram_diag_w1;
    logic [31:0] dram_diag_w2;
    logic [31:0] dram_diag_w3;
    logic [31:0] dram_diag_b0;
    logic [31:0] dram_diag_b1;
    logic [31:0] dram_diag_b2;
    logic [31:0] dram_diag_b3;

    assign irom_hit = (perip_addr >= IROM_ADDR_START) &&
                      (perip_addr <  IROM_ADDR_END);

    // Standard generated-IROM interface.  IROM itself has its output register
    // enabled, so this data-side read is fixed at two cycles.
    IROM u_irom_data_read (
        .clka  (clk),
        .addra (perip_addr[15:2]),
        .ena   (irom_hit),
        .douta (irom_rdata)
    );

    // ============================================================
    // 仿真器 Verilator 使用的数据集平坦 MMIO 影子 RAM
    // ============================================================
    `ifdef VERILATOR

    logic        dataset_flat_mmio_en;
    logic        dataset_flat_mmio_hit;
    logic [9:0]  dataset_flat_mmio_index;
    logic [31:0] dataset_flat_mmio_rdata;

    logic [31:0] dataset_flat_mmio_mem [0:1023];

    integer dataset_init_i;

    initial begin
        dataset_flat_mmio_en = $test$plusargs("dataset_flat_mmio");

        for (dataset_init_i = 0; dataset_init_i < 1024; dataset_init_i = dataset_init_i + 1) begin
            dataset_flat_mmio_mem[dataset_init_i] = 32'd0;
        end

        if (dataset_flat_mmio_en) begin
            $display("[DATASET-MMIO] Flat shadow enabled for 0x80200000..0x80200fff");
        end else begin
            $display("[DATASET-MMIO] Flat shadow disabled, using real board MMIO");
        end
    end

    assign dataset_flat_mmio_hit =
        dataset_flat_mmio_en &&
        (perip_addr >= DATASET_MMIO_ADDR_START) &&
        (perip_addr <  DATASET_MMIO_ADDR_END);

    assign dataset_flat_mmio_index = perip_addr[11:2];
    assign dataset_flat_mmio_rdata = dataset_flat_mmio_mem[dataset_flat_mmio_index];

    always_ff @(posedge clk) begin
        if (dataset_flat_mmio_hit && perip_wen) begin
            if (perip_be[0]) dataset_flat_mmio_mem[dataset_flat_mmio_index][7:0]   <= perip_wdata[7:0];
            if (perip_be[1]) dataset_flat_mmio_mem[dataset_flat_mmio_index][15:8]  <= perip_wdata[15:8];
            if (perip_be[2]) dataset_flat_mmio_mem[dataset_flat_mmio_index][23:16] <= perip_wdata[23:16];
            if (perip_be[3]) dataset_flat_mmio_mem[dataset_flat_mmio_index][31:24] <= perip_wdata[31:24];
        end
    end

    `else

        logic        dataset_flat_mmio_hit;
        logic [31:0] dataset_flat_mmio_rdata;

        assign dataset_flat_mmio_hit   = 1'b0;
        assign dataset_flat_mmio_rdata = 32'd0;

    `endif

    // ============================================================
    // 普通板级 MMIO 写逻辑
    // ============================================================
    logic cnt_enable_cpu;
    logic fan_cfg_manual_q;
    logic [7:0] fan_cfg_duty_q;
    logic fan_cfg_update_toggle_q;

    assign fan_cfg_manual_o = fan_cfg_manual_q;
    assign fan_cfg_duty_o = fan_cfg_duty_q;
    assign fan_cfg_update_toggle_o = fan_cfg_update_toggle_q;

    // Pop exactly once when the RXDATA load really advances into MEM/WB.
    // perip_addr alone is not a read transaction: the pipeline may retain or
    // transiently present an address while no load is retiring.
    assign uart_rx_consume_o = !rst &&
                               !dataset_flat_mmio_hit &&
                               perip_ren &&
                               (perip_addr == UART_RXDATA_ADDR) &&
                               uart_rx_valid_q;

    always_ff @(posedge clk) begin
        if (rst) begin
            uart_rx_valid_q <= 1'b0;
            uart_rx_data_q <= 8'd0;
            uart_host_seen_q <= 1'b0;
            uart_tx_valid_o <= 1'b0;
            uart_tx_data_o <= 8'd0;
        end else begin
            uart_tx_valid_o <= 1'b0;

            // Latch physical host activity even if the shell consumes the
            // byte before another RT-Thread task polls UART_STATUS.
            if (uart_rx_valid_i)
                uart_host_seen_q <= 1'b1;

            if (uart_rx_valid_i && !uart_rx_valid_q) begin
                uart_rx_valid_q <= 1'b1;
                uart_rx_data_q <= uart_rx_data_i;
            end else if (uart_rx_consume_o) begin
                uart_rx_valid_q <= 1'b0;
            end

            if (perip_wen &&
                !dataset_flat_mmio_hit &&
                (perip_addr == UART_TXDATA_ADDR) &&
                !uart_tx_busy_i) begin
                uart_tx_valid_o <= 1'b1;
                uart_tx_data_o <= perip_wdata[7:0];
            end
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            LED <= 32'd0;
            seg_wdata <= 32'd0;
            cnt_enable_cpu <= 1'b0;
            fan_cfg_manual_q <= 1'b0;
            fan_cfg_duty_q <= 8'd0;
            fan_cfg_update_toggle_q <= 1'b0;
        end else if (perip_wen && !dataset_flat_mmio_hit) begin
            case (perip_addr)
                LED_ADDR:   LED <= perip_wdata;
                SEG_ADDR:   seg_wdata <= perip_wdata;
                CNT_ADDR: begin
                    if (perip_wdata == 32'h8000_0000)
                        cnt_enable_cpu <= 1'b1;
                    else if (perip_wdata == 32'hFFFF_FFFF)
                        cnt_enable_cpu <= 1'b0;
                end
                FAN_CTRL_ADDR: begin
                    fan_cfg_manual_q <= perip_wdata[0];
                    fan_cfg_duty_q <= (perip_wdata[15:8] > 8'd100) ?
                                      8'd100 : perip_wdata[15:8];
                    fan_cfg_update_toggle_q <= !fan_cfg_update_toggle_q;
                end
            endcase
        end
    end

    // 外设 MMIO 读逻辑：仅包含 0 延迟外设
    always_comb begin
        case (perip_addr)
            SW0_ADDR:  mmio_rdata = virtual_sw_input[31:0];
            SW1_ADDR:  mmio_rdata = virtual_sw_input[63:32];
            KEY_ADDR:  mmio_rdata = {24'd0, virtual_key_input};
            SEG_ADDR:  mmio_rdata = seg_wdata;
            LED_ADDR:  mmio_rdata = LED;
            UART_RXDATA_ADDR: mmio_rdata = {24'd0, uart_rx_data_q};
            UART_STATUS_ADDR: mmio_rdata = {28'd0, uart_host_seen_q,
                                             !uart_tx_busy_i, uart_tx_busy_i,
                                             uart_rx_valid_q};
            DIAG_VALID_ADDR:  mmio_rdata = {24'd0, dram_diag_valid};
            32'h8020_0074:    mmio_rdata = dram_diag_w0;
            32'h8020_0078:    mmio_rdata = dram_diag_w1;
            32'h8020_007c:    mmio_rdata = dram_diag_w2;
            32'h8020_0080:    mmio_rdata = dram_diag_w3;
            32'h8020_0084:    mmio_rdata = dram_diag_b0;
            32'h8020_0088:    mmio_rdata = dram_diag_b1;
            32'h8020_008c:    mmio_rdata = dram_diag_b2;
            32'h8020_0090:    mmio_rdata = dram_diag_b3;
            FAN_CTRL_ADDR:    mmio_rdata = {16'd0, fan_cfg_duty_q, 7'd0, fan_cfg_manual_q};
            FAN_STATUS_ADDR:  mmio_rdata = {16'd0, fan_status_duty_i, 5'd0,
                                             fan_i2c_error_i,
                                             fan_sensor_valid_i,
                                             fan_status_manual_i};
            FAN_TEMP_X10_ADDR: mmio_rdata = {{16{fan_temp_x10_i[15]}}, fan_temp_x10_i};
            FAN_HUM_X10_ADDR: mmio_rdata = {16'd0, fan_hum_x10_i};
            default:   mmio_rdata = 32'h0;
        endcase
    end

    display_seg seg_driver (
        .clk    (clk),
        .rst    (rst),
        .s      (seg_wdata),
        .seg1   (seg_output[6:0]),
        .seg2   (seg_output[16:10]),
        .seg3   (seg_output[26:20]),
        .seg4   (seg_output[36:30]),
        .ans    ({seg_output[39:38], seg_output[29:28], seg_output[19:18], seg_output[9:8]})
    );

    assign seg_output[7]  = 0;
    assign seg_output[17] = 0;
    assign seg_output[27] = 0;
    assign seg_output[37] = 0;

    dram_backend dram_backend_inst (
        .clk          (clk),
        .rst          (rst),
        .req_valid_i  (dram_req_valid),
        .req_addr_i   (dram_req_addr),
        .req_write_i  (dram_req_write),
        .req_wdata_i  (dram_req_wdata),
        .req_be_i     (dram_req_be),
        .req_ready_o  (dram_req_ready),
        .rsp_valid_o  (dram_rsp_valid),
        .rsp_rdata_o  (dram_rsp_rdata),
        .diag_valid_o (dram_diag_valid),
        .diag_w0_o    (dram_diag_w0),
        .diag_w1_o    (dram_diag_w1),
        .diag_w2_o    (dram_diag_w2),
        .diag_w3_o    (dram_diag_w3),
        .diag_b0_o    (dram_diag_b0),
        .diag_b1_o    (dram_diag_b1),
        .diag_b2_o    (dram_diag_b2),
        .diag_b3_o    (dram_diag_b3)
    );


    counter counter_inst (
        .cpu_clk            (clk),
        .cnt_clk            (cnt_clk),
        .rst                (rst),
        .cnt_enable_cpu     (cnt_enable_cpu),
        .perip_rdata        (cnt_rdata)
    );

    clint_timer clint_timer_inst (
        .clk          (clk),
        .rst          (rst),
        .time_counter_i(time_counter_i),
        .bus_addr_i   (perip_addr),
        .bus_wdata_i  (perip_wdata),
        .bus_we_i     (perip_wen),
        .bus_be_i     (perip_be),
        .bus_rdata_o  (clint_rdata),
        .bus_hit_o    (clint_hit),
        .msip_o       (irq_soft_o),
        .mtip_o       (irq_timer_o)
    );

    assign irq_ext_o = 1'b0;

    // 读数据选择。dataset_flat_mmio 模式下，影子 RAM 必须优先于真实板级 MMIO，
    // 这样 Spike 和 RTL 才能看到一致的平坦内存行为。
    always_comb begin
        if (dataset_flat_mmio_hit) begin
            perip_rdata = dataset_flat_mmio_rdata;
        end else if (irom_hit) begin
            perip_rdata = irom_rdata;
        end else if (clint_hit) begin
            perip_rdata = clint_rdata;
        end else if (perip_addr == CNT_ADDR) begin
            perip_rdata = cnt_rdata;
        end else begin
            perip_rdata = mmio_rdata;
        end
    end

    assign virtual_led_output = LED;
    assign virtual_seg_output = seg_output;

    `ifdef VERILATOR
        always_ff @(posedge clk) begin
            if (!rst && perip_wen && perip_addr[31:12] == 20'h80200) begin
                if (dataset_flat_mmio_hit) begin
                    $display("[BRIDGE-WR-SHADOW] time=%0t addr=0x%08h wdata=0x%08h be=%b",
                            $time, perip_addr, perip_wdata, perip_be);
                end else begin
                    case (perip_addr)
                        32'h8020_0000:
                            $display("[BRIDGE-WR-SW0?] time=%0t addr=0x%08h wdata=0x%08h be=%b",
                                    $time, perip_addr, perip_wdata, perip_be);
                        32'h8020_0004:
                            $display("[BRIDGE-WR-SW1?] time=%0t addr=0x%08h wdata=0x%08h be=%b",
                                    $time, perip_addr, perip_wdata, perip_be);
                        32'h8020_0020:
                            $display("[BRIDGE-WR-SEG-REAL] time=%0t addr=0x%08h wdata=0x%08h be=%b",
                                    $time, perip_addr, perip_wdata, perip_be);
                        32'h8020_0040:
                            $display("[BRIDGE-WR-LED-REAL] time=%0t addr=0x%08h wdata=0x%08h be=%b",
                                    $time, perip_addr, perip_wdata, perip_be);
                        32'h8020_0050:
                            $display("[BRIDGE-WR-CNT-REAL] time=%0t addr=0x%08h wdata=0x%08h be=%b cnt_enable_next=%b",
                                    $time, perip_addr, perip_wdata, perip_be,
                                    perip_wdata == 32'h8000_0000 ? 1'b1 :
                                    perip_wdata == 32'hFFFF_FFFF ? 1'b0 :
                                    cnt_enable_cpu);
                        32'h8020_0060: begin
                            $write("%c", perip_wdata[7:0]);
                            $fflush();
                        end
                        32'h8020_00b0:
                            $display("[BRIDGE-WR-FAN-REAL] time=%0t addr=0x%08h wdata=0x%08h be=%b manual=%b duty=%0d",
                                    $time, perip_addr, perip_wdata, perip_be,
                                    perip_wdata[0],
                                    (perip_wdata[15:8] > 8'd100) ? 8'd100 : perip_wdata[15:8]);
                        default:
                            $display("[BRIDGE-WR-MMIO-REAL] time=%0t addr=0x%08h wdata=0x%08h be=%b",
                                    $time, perip_addr, perip_wdata, perip_be);
                    endcase

                    if ($test$plusargs("rtthread_coremark_exit") &&
                        (perip_addr == LED_ADDR)) begin
                        if (perip_wdata == 32'hc0de_0001) begin
                            $display("[RTTHREAD-COREMARK] PASS marker observed, stopping simulation.");
                            $finish;
                        end else if (perip_wdata[31:16] == 16'hbad0) begin
                            $display("[RTTHREAD-COREMARK] FAIL marker observed: 0x%08h", perip_wdata);
                            $fatal(1, "RT-Thread CoreMark fail marker");
                        end
                    end
                end
            end
        end
    `endif


    `ifdef VERILATOR
        always_ff @(posedge clk) begin
            if (!rst && !dataset_flat_mmio_hit && !perip_wen && perip_addr == CNT_ADDR) begin
                $display("[BRIDGE-RD-CNT-REAL] time=%0t addr=0x%08h cnt_rdata=0x%08h cnt_enable_cpu=%b",
                        $time, perip_addr, cnt_rdata, cnt_enable_cpu);
            end
        end
    `endif

endmodule
