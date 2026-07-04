`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// perip_bridge
//
// 修改说明：
//   - 原 0x8020_xxxx 是板级 MMIO 区：SW/KEY/SEG/LED/CNT。
//   - 但 run_v2 的 Spike 端没有这些 MMIO 设备模型，Spike 会把 0x8020_xxxx
//     当普通内存处理。
//   - 因此 Verilator +v2_flat_mmio 下增加一块 0x8020_0000~0x8020_0fff 的 shadow RAM
//     +v2_mode 只表示官方 v2 长程序模式，不再自动开启 shadow RAM。
//   - 非 +v2_mode 下完全保持原 MMIO 行为；综合/上板不受影响。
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

    input  logic [63:0]  virtual_sw_input   ,
    input  logic [7:0]   virtual_key_input  ,

    output logic [39:0]  virtual_seg_output ,
    output logic [31:0]  virtual_led_output ,

    output logic         irq_soft_o,
    output logic         irq_timer_o,
    output logic         irq_ext_o
);
    localparam DRAM_ADDR_START = 32'h8010_0000;
    localparam DRAM_ADDR_END   = 32'h8014_0000;

    localparam SW0_ADDR  = 32'h8020_0000;
    localparam SW1_ADDR  = 32'h8020_0004;
    localparam KEY_ADDR  = 32'h8020_0010;
    localparam SEG_ADDR  = 32'h8020_0020;
    localparam LED_ADDR  = 32'h8020_0040;
    localparam CNT_ADDR  = 32'h8020_0050;

    // run_v2 专用 flat-MMIO shadow 范围。
    // Spike 端没有真实 LED/CNT 设备，所以这段地址必须在 RTL 里也像内存一样读写。
    localparam V2_MMIO_ADDR_START = 32'h8020_0000;
    localparam V2_MMIO_ADDR_END   = 32'h8020_1000;   // 半开区间 [80200000, 80201000)

    logic [31:0] LED;
    logic [31:0] seg_wdata, cnt_rdata, mmio_rdata, dram_rdata;
    logic [31:0] clint_rdata;
    logic        clint_hit;
    logic [39:0] seg_output;

    // ============================================================
    // #verilator run_v2 flat-MMIO shadow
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

    assign v2_flat_mmio_hit =
        v2_flat_mmio_en &&
        (perip_addr >= V2_MMIO_ADDR_START) &&
        (perip_addr <  V2_MMIO_ADDR_END);

    assign v2_flat_mmio_index = perip_addr[11:2];
    assign v2_flat_mmio_rdata = v2_flat_mmio_mem[v2_flat_mmio_index];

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
    logic dram_hit;

    assign dram_hit = (perip_addr >= DRAM_ADDR_START) &&
                    (perip_addr <  DRAM_ADDR_END);

    always_ff @(posedge clk) begin
        if (rst) begin
            LED <= 32'd0;
            seg_wdata <= 32'd0;
            cnt_enable_cpu <= 1'b0;
        end else if (perip_wen && !v2_flat_mmio_hit) begin
            // +v2_mode 下 0x8020_xxxx 由 flat shadow 处理，不再触发真实 LED/CNT 副作用。
            case (perip_addr)
                LED_ADDR:   LED <= perip_wdata;
                SEG_ADDR:   seg_wdata <= perip_wdata;
                CNT_ADDR: begin
                    if (perip_wdata == 32'h8000_0000)
                        cnt_enable_cpu <= 1'b1;
                    else if (perip_wdata == 32'hFFFF_FFFF)
                        cnt_enable_cpu <= 1'b0;
                end
                default: begin
                    // no-op
                end
            endcase
        end
    end

    // MMIO 读逻辑：仅包含 0 延迟外设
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

    dram_driver dram_driver_inst (
        .clk                (clk),
        .perip_addr         (perip_addr[17:0]),
        .perip_wdata        (perip_wdata),
        .perip_be           (perip_be),
        .dram_wen           (perip_wen & dram_hit),
        .perip_rdata        (dram_rdata)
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

    // 读数据选择：
    // +v2_mode 下 0x8020_xxxx 必须优先返回 shadow RAM，
    // 否则 0x80200050 会返回真实 counter，和 Spike 的 flat memory 不一致。
    always_comb begin
        if (v2_flat_mmio_hit) begin
            perip_rdata = v2_flat_mmio_rdata;
        end else if (clint_hit) begin
            perip_rdata = clint_rdata;
        end else if (dram_hit) begin
            perip_rdata = dram_rdata;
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
        end
    `endif


    `ifdef VERILATOR
        always_ff @(posedge clk) begin
            if (!rst && !v2_flat_mmio_hit && !perip_wen && perip_addr == CNT_ADDR) begin
                $display("[BRIDGE-RD-CNT-REAL] time=%0t addr=0x%08h cnt_rdata=0x%08h cnt_enable_cpu=%b",
                        $time, perip_addr, cnt_rdata, cnt_enable_cpu);
            end
        end
    `endif

endmodule
