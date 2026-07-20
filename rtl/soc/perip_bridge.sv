`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// 外设桥接 perip_bridge
//
// 说明：
//   - 0x8020_xxxx 是板级 MMIO 区：SW/KEY/SEG/LED/CNT。
//   - Spike 没有这些外设模型，会把这段地址当作普通内存。
//   - Verilator +v2_flat_mmio 会启用 0x8020_0000~0x8020_0fff
//     影子 RAM，用于核心差分模式。
//   - 普通数据集板级轨迹和 FPGA 综合/上板都使用真实 MMIO。
//////////////////////////////////////////////////////////////////////////////////

module perip_bridge(
    input  logic         clk                ,
    input  logic         cnt_clk            ,
    input  logic         rst                ,

    input  logic [31:0]  perip_addr         ,
    input  logic [31:0]  perip_wdata        ,
    input  logic         perip_wen          ,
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

    output logic         irq_soft_o,
    output logic         irq_timer_o,
    output logic         irq_ext_o
);
    localparam IROM_ADDR_START = 32'h8000_0000;
    localparam IROM_ADDR_END   = 32'h8000_4000;

    localparam SW0_ADDR  = 32'h8020_0000;
    localparam SW1_ADDR  = 32'h8020_0004;
    localparam KEY_ADDR  = 32'h8020_0010;
    localparam SEG_ADDR  = 32'h8020_0020;
    localparam LED_ADDR  = 32'h8020_0040;
    localparam CNT_ADDR  = 32'h8020_0050;

    // 数据集核心差分模式使用的平坦 MMIO 影子范围。
    localparam V2_MMIO_ADDR_START = 32'h8020_0000;
    localparam V2_MMIO_ADDR_END   = 32'h8020_1000;   // 半开区间 [80200000, 80201000)

    logic [31:0] LED;
    logic [31:0] seg_wdata, cnt_rdata, mmio_rdata;
    logic [31:0] irom_rdata_raw;
    (* KEEP = "TRUE", DONT_TOUCH = "TRUE", SHREG_EXTRACT = "NO" *)
    logic [31:0] irom_rdata_q;
    logic [11:0] data_irom_addr;
    logic [31:0] clint_rdata;
    logic        clint_hit;
    logic [39:0] seg_output;

    // ============================================================
    // 仿真器 Verilator 使用的数据集平坦 MMIO 影子 RAM
    // ============================================================
    `ifdef VERILATOR

    logic        v2_flat_mmio_en;
    logic        v2_flat_mmio_hit;
    logic [9:0]  v2_flat_mmio_index;
    logic [31:0] v2_flat_mmio_rdata;

    logic [31:0] v2_flat_mmio_mem [0:1023];

    integer v2_init_i;

    initial begin
        v2_flat_mmio_en = $test$plusargs("v2_flat_mmio");

        for (v2_init_i = 0; v2_init_i < 1024; v2_init_i = v2_init_i + 1) begin
            v2_flat_mmio_mem[v2_init_i] = 32'd0;
        end

        if (v2_flat_mmio_en) begin
            $display("[V2-MMIO] Flat shadow enabled for 0x80200000..0x80200fff");
        end else begin
            $display("[V2-MMIO] Flat shadow disabled, using real board MMIO");
        end
    end

    always_comb begin
        v2_flat_mmio_hit = 1'b0;
        if (v2_flat_mmio_en) begin
            unique case (perip_addr[31:12])
                20'h80200: v2_flat_mmio_hit = 1'b1;
                default:   v2_flat_mmio_hit = 1'b0;
            endcase
        end
    end

    assign v2_flat_mmio_index = v2_flat_mmio_hit ? perip_addr[11:2] : 10'd0;
    assign v2_flat_mmio_rdata = v2_flat_mmio_hit ? v2_flat_mmio_mem[v2_flat_mmio_index] : 32'd0;

    always_ff @(posedge clk) begin
        if (v2_flat_mmio_hit && perip_wen) begin
            if (perip_be[0]) v2_flat_mmio_mem[v2_flat_mmio_index][7:0]   <= perip_wdata[7:0];
            if (perip_be[1]) v2_flat_mmio_mem[v2_flat_mmio_index][15:8]  <= perip_wdata[15:8];
            if (perip_be[2]) v2_flat_mmio_mem[v2_flat_mmio_index][23:16] <= perip_wdata[23:16];
            if (perip_be[3]) v2_flat_mmio_mem[v2_flat_mmio_index][31:24] <= perip_wdata[31:24];
        end
    end

    `else

        logic        v2_flat_mmio_hit;
        logic [31:0] v2_flat_mmio_rdata;

        assign v2_flat_mmio_hit   = 1'b0;
        assign v2_flat_mmio_rdata = 32'd0;

    `endif

    // ============================================================
    // 普通板级 MMIO 写逻辑
    // ============================================================
    logic cnt_enable_cpu;
    logic irom_hit;

    always_comb begin
        irom_hit = 1'b0;
        data_irom_addr = 12'd0;

        unique case (perip_addr[31:14])
            IROM_ADDR_START[31:14]: begin
                irom_hit = 1'b1;
                data_irom_addr = perip_addr[13:2];
            end
            default: begin
                irom_hit = 1'b0;
                data_irom_addr = 12'd0;
            end
        endcase
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            LED <= 32'd0;
            seg_wdata <= 32'd0;
            cnt_enable_cpu <= 1'b0;
        end else if (perip_wen && !v2_flat_mmio_hit) begin
            case (perip_addr)
                LED_ADDR:   LED <= perip_wdata;
                SEG_ADDR:   seg_wdata <= perip_wdata;
                CNT_ADDR: begin
                    if (perip_wdata == 32'h8000_0000)
                        cnt_enable_cpu <= 1'b1;
                    else if (perip_wdata == 32'hFFFF_FFFF)
                        cnt_enable_cpu <= 1'b0;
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
        .rsp_rdata_o  (dram_rsp_rdata)
    );

    IROM data_irom_inst (
        .a   (data_irom_addr),
        .spo (irom_rdata_raw)
    );

    // Data-side IROM loads are explicitly two-cycle operations in MEM.  Keep
    // this register at the ROM boundary so synthesis cannot fold the invalid
    // first-cycle data into the MEM/WB input mux.
    always_ff @(posedge clk) begin
        if (rst)
            irom_rdata_q <= 32'd0;
        else
            irom_rdata_q <= irom_rdata_raw;
    end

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

    // 读数据选择。v2_flat_mmio 模式下，影子 RAM 必须优先于真实板级 MMIO，
    // 这样 Spike 和 RTL 才能看到一致的平坦内存行为。
    always_comb begin
        if (v2_flat_mmio_hit) begin
            perip_rdata = v2_flat_mmio_rdata;
        end else if (clint_hit) begin
            perip_rdata = clint_rdata;
        end else if (irom_hit) begin
            perip_rdata = irom_rdata_q;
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
            if (!rst && !$test$plusargs("quiet_mmio") &&
                perip_wen && perip_addr[31:12] == 20'h80200) begin
                if (v2_flat_mmio_hit) begin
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
                        default:
                            $display("[BRIDGE-WR-MMIO-REAL] time=%0t addr=0x%08h wdata=0x%08h be=%b",
                                    $time, perip_addr, perip_wdata, perip_be);
                    endcase
                end
            end
            // 添加调试信息
            if (!$test$plusargs("quiet_mmio") &&
                !v2_flat_mmio_hit && perip_wen && perip_addr == 32'h80200020) begin
                $display("[DEBUG] SEG写入: wdata=0x%08h", perip_wdata);
            end
            if (!$test$plusargs("quiet_mmio") &&
                !v2_flat_mmio_hit && perip_wen && perip_addr == 32'h80200040) begin
                $display("[DEBUG] LED写入: wdata=0x%08h", perip_wdata);
            end
            if (!$test$plusargs("quiet_mmio") &&
                !v2_flat_mmio_hit && perip_wen && perip_addr == 32'h80200050) begin
                $display("[DEBUG] CNT写入: wdata=0x%08h", perip_wdata);
            end
        end
    `endif


    `ifdef VERILATOR
        always_ff @(posedge clk) begin
            if (!rst && !$test$plusargs("quiet_mmio") &&
                !v2_flat_mmio_hit && !perip_wen && perip_addr == CNT_ADDR) begin
                $display("[BRIDGE-RD-CNT-REAL] time=%0t addr=0x%08h cnt_rdata=0x%08h cnt_enable_cpu=%b",
                        $time, perip_addr, cnt_rdata, cnt_enable_cpu);
            end
        end
    `endif

endmodule
