// ============================================================
// tb_cpu_bram.sv
// CPU 仿真 Testbench（支持 BRAM / 异步 ROM 两种 IROM 模式）
//
// 功能：
//   1. 绕过 PLL / UART 等板级外设，直接例化 myCPU 进行纯功能仿真
//   2. 支持三组测试用例（src0 / src1 / src2），通过 TEST_CASE 参数切换
//   3. IROM 支持两种模式（通过 IROM_MODE 参数）：
//        IROM_MODE=0: 异步 LUT ROM（与当前硬件行为一致，推荐首先使用）
//        IROM_MODE=1: 同步 BRAM（测试 BRAM 1周期延迟对流水线的影响）
//   4. DRAM 始终使用同步 BRAM 模型（与硬件一致）
//   5. 监视 LED 写入（0x8020_0040）并在仿真中实时打印
//   6. 仿真结束时打印影子寄存器快照
//
// 地址映射（与 perip_bridge.sv 保持一致）：
//   IROM: pc[13:2] → 12位字地址 (4KB×32bit = 16KB)
//   DRAM: 0x8010_0000 ~ 0x8013_FFFF，perip_addr[17:2] → 16位字地址
//   LED:  0x8020_0040  SEG: 0x8020_0020  SW0: 0x8020_0000
//
// Vivado 使用方法：
//   1. 将本文件和 bram_sim/ 目录下文件加入仿真源集
//   2. 在 Simulation Settings → Generics/Parameters 中设置：
//        TEST_CASE = 0/1/2 (对应 src0/src1/src2)
//        IROM_MODE = 0 (异步，默认) / 1 (BRAM 同步)
//   3. 运行 Behavioral Simulation
// ============================================================
`timescale 1ns / 1ps

module tb_cpu_bram #(
    // ===== 修改 TEST_CASE 切换测试用例 =====
    // 0 = src0,  1 = src1,  2 = src2
    parameter int TEST_CASE = 0,

    // ===== IROM 模式 =====
    // 0 = 异步 LUT ROM（与现有硬件一致，if_stall_w=0 时正确工作）
    // 1 = 同步 BRAM（1周期延迟，需要 if_stall_w 支持；当前 myCPU 设为固定0，
    //               使用此模式会看到 PC+4 对齐的指令取指偏差，用于调试）
    parameter int IROM_MODE = 0
) ();

    // ============================================================
    // 时钟与复位
    // ============================================================
    localparam int CLK_PERIOD_NS = 10; // 100 MHz CPU 时钟

    logic cpu_clk;
    logic cpu_rst;

    initial begin
        cpu_clk = 1'b0;
        forever #(CLK_PERIOD_NS / 2) cpu_clk = ~cpu_clk;
    end

    // 复位序列：高电平有效，持续 20 个时钟周期
    initial begin
        cpu_rst = 1'b1;
        repeat(20) @(posedge cpu_clk);
        @(negedge cpu_clk);
        cpu_rst = 1'b0;
    end

    // ============================================================
    // 复位同步器（与 student_top.sv 中保持一致）
    // ============================================================
    logic safe_cpu_rst;
    logic rst_sync_d1;
    always_ff @(posedge cpu_clk) begin
        rst_sync_d1  <= cpu_rst;
        safe_cpu_rst <= rst_sync_d1;
    end

    // ============================================================
    // CPU 接口信号
    // ============================================================
    logic [31:0] irom_addr;     // CPU 输出的 PC
    logic [31:0] irom_data;     // 指令存储器返回数据

    logic [31:0] perip_addr;
    logic        perip_wen;
    logic [3:0]  perip_be;
    logic [31:0] perip_wdata;
    logic [31:0] perip_rdata;

    // 调试端口（通过正式端口获取，不使用层次路径，避免 xsim FATAL）
    logic [31:0] dbg_pc;
    logic [4:0]  dbg_wb_addr;
    logic        dbg_wb_wen;
    logic [31:0] dbg_wb_wdata;

    // ============================================================
    // CPU 核心例化
    // ============================================================
    myCPU u_cpu (
        .cpu_clk    (cpu_clk),
        .cpu_rst    (safe_cpu_rst),
        .irom_addr  (irom_addr),
        .irom_data  (irom_data),
        .perip_addr (perip_addr),
        .perip_wen  (perip_wen),
        .perip_be   (perip_be),
        .perip_wdata(perip_wdata),
        .perip_rdata(perip_rdata),
        .dbg_pc     (dbg_pc),
        .dbg_wb_addr (dbg_wb_addr),
        .dbg_wb_wen  (dbg_wb_wen),
        .dbg_wb_wdata(dbg_wb_wdata)
    );

    // ============================================================
    // IROM 内存（纯 SystemVerilog 数组，供两种模式共用）
    // ============================================================
    logic [31:0] irom_mem [0:4095]; // 4096 × 32bit = 16KB

    // 使用绝对路径加载 .mem 文件（$readmemh 兼容格式，由 coe2mem.py 生成）
    // 若工程路径有变化，请修改下面三行的根路径前缀
    localparam string IROM_FILES [3] = '{
        "e:/2026source/model/mycpu/coe/src0/irom.mem",
        "e:/2026source/model/mycpu/coe/src1/irom.mem",
        "e:/2026source/model/mycpu/coe/src2/irom.mem"
    };
    localparam string DRAM_FILES [3] = '{
        "e:/2026source/model/mycpu/coe/src0/dram.mem",
        "e:/2026source/model/mycpu/coe/src1/dram.mem",
        "e:/2026source/model/mycpu/coe/src2/dram.mem"
    };

    initial begin
        integer i;
        for (i = 0; i < 4096; i = i + 1)
            irom_mem[i] = 32'h0000_0013; // 默认填 NOP
        $readmemh(IROM_FILES[TEST_CASE], irom_mem);
        $display("[TB] IROM loaded: %s", IROM_FILES[TEST_CASE]);
    end

    // IROM 12位字地址（X 态保护：防止 xsim 在复位前对 X 地址做数组访问 FATAL）
    wire [11:0] irom_word_addr = ($isunknown(irom_addr)) ? 12'd0 : irom_addr[13:2];

    // ============================================================
    // IROM 访问：异步模式 vs BRAM 同步模式
    // ============================================================
    generate
        if (IROM_MODE == 0) begin : gen_irom_async
            // 【模式0】异步读取（组合逻辑，与 dist_mem_gen 一致）
            assign irom_data = irom_mem[irom_word_addr];
        end else begin : gen_irom_bram
            // 【模式1】同步读取（模拟 BRAM 1周期延迟）
            logic [31:0] irom_data_q;
            always_ff @(posedge cpu_clk) begin
                irom_data_q <= irom_mem[irom_word_addr];
            end
            assign irom_data = irom_data_q;
        end
    endgenerate

    // ============================================================
    // DRAM 内存（65536 × 32bit = 256KB，同步 BRAM 模型）
    // ============================================================
    logic [31:0] dram_mem [0:65535];

    initial begin
        integer i;
        for (i = 0; i < 65536; i = i + 1)
            dram_mem[i] = 32'h0;
        $readmemh(DRAM_FILES[TEST_CASE], dram_mem);
        $display("[TB] DRAM loaded: %s", DRAM_FILES[TEST_CASE]);
    end

    // DRAM 地址范围与字地址（X 态保护）
    wire        dram_sel   = (!$isunknown(perip_addr)) && (perip_addr >= 32'h8010_0000) && (perip_addr < 32'h8014_0000);
    wire [15:0] dram_waddr = ($isunknown(perip_addr)) ? 16'd0 : perip_addr[17:2];
    wire [3:0]  dram_wea   = (perip_wen && dram_sel) ? perip_be : 4'b0000;
    logic [31:0] dram_rdata;

    // 同步 BRAM（Read-First，1周期读延迟）
    always_ff @(posedge cpu_clk) begin
        // 字节使能写
        if (dram_wea[0]) dram_mem[dram_waddr][ 7: 0] <= perip_wdata[ 7: 0];
        if (dram_wea[1]) dram_mem[dram_waddr][15: 8] <= perip_wdata[15: 8];
        if (dram_wea[2]) dram_mem[dram_waddr][23:16] <= perip_wdata[23:16];
        if (dram_wea[3]) dram_mem[dram_waddr][31:24] <= perip_wdata[31:24];
        // 同步读（先读旧值）
        dram_rdata <= dram_mem[dram_waddr];
    end

    // ============================================================
    // 简易 MMIO 外设模型
    // ============================================================
    localparam logic [31:0] LED_ADDR = 32'h8020_0040;
    localparam logic [31:0] SEG_ADDR = 32'h8020_0020;
    localparam logic [31:0] CNT_ADDR = 32'h8020_0050;
    localparam logic [31:0] SW0_ADDR = 32'h8020_0000;
    localparam logic [31:0] SW1_ADDR = 32'h8020_0004;
    localparam logic [31:0] KEY_ADDR = 32'h8020_0010;

    logic [31:0] led_reg = 32'd0;
    logic [31:0] seg_reg = 32'd0;

    // LED / SEG 寄存器写入
    always_ff @(posedge cpu_clk) begin
        if (safe_cpu_rst) begin
            led_reg <= 32'd0;
            seg_reg <= 32'd0;
        end else if (perip_wen && !dram_sel) begin
            case (perip_addr)
                LED_ADDR: begin
                    led_reg <= perip_wdata;
                    $display("[TB] t=%0t ns | LED <= 0x%08X  (dec: %0d)",
                             $time, perip_wdata, perip_wdata);
                end
                SEG_ADDR: begin
                    seg_reg <= perip_wdata;
                    $display("[TB] t=%0t ns | SEG <= 0x%08X  (dec: %0d)",
                             $time, perip_wdata, perip_wdata);
                end
            endcase
        end
    end

    // perip_rdata 多路选择（纯组合）
    always_comb begin
        if (dram_sel) begin
            perip_rdata = dram_rdata;
        end else begin
            case (perip_addr)
                SW0_ADDR: perip_rdata = 32'h0000_0000;
                SW1_ADDR: perip_rdata = 32'h0000_0000;
                KEY_ADDR: perip_rdata = 32'h0000_0000;
                SEG_ADDR: perip_rdata = seg_reg;
                CNT_ADDR: perip_rdata = 32'h0000_0000;
                default:  perip_rdata = 32'h0000_0000;
            endcase
        end
    end

    // ============================================================
    // 影子寄存器（监视 WBU 写回，用于仿真结束打印）
    // ============================================================
    logic [31:0] shadow_rf [0:31];

    initial begin
        integer k;
        for (k = 0; k < 32; k = k + 1)
            shadow_rf[k] = 32'h0;
    end

    always_ff @(posedge cpu_clk) begin
        // 防止 X 态地址索引导致数组越界 (xsim FATAL_ERROR)
        // 使用 debug 端口而非层次路径访问，避免 xsim 初始化时的 FATAL
        if (!$isunknown(dbg_wb_wen) && !$isunknown(dbg_wb_addr) &&
            dbg_wb_wen && (dbg_wb_addr != 5'd0))
            shadow_rf[dbg_wb_addr] <= dbg_wb_wdata;
    end

    // ============================================================
    // 仿真控制
    // ============================================================
    localparam int SIM_TIMEOUT_NS = 5_000_000; // 5 ms

    string test_name;
    string irom_mode_name;

    initial begin
        case (TEST_CASE)
            0: test_name = "src0";
            1: test_name = "src1";
            2: test_name = "src2";
            default: test_name = "unknown";
        endcase
        irom_mode_name = (IROM_MODE == 0) ? "Async LUT-ROM" : "Sync BRAM (+1 cycle)";

        $display("==================================================");
        $display("[TB] ===  CPU Testbench (BRAM Edition)  ===");
        $display("[TB] Test Case  : %s (TEST_CASE=%0d)", test_name, TEST_CASE);
        $display("[TB] IROM Mode  : %s (IROM_MODE=%0d)", irom_mode_name, IROM_MODE);
        $display("[TB] CPU Clock  : %0d MHz", 1000/CLK_PERIOD_NS);
        $display("[TB] Timeout    : %0d us", SIM_TIMEOUT_NS/1000);
        $display("==================================================");

        @(negedge safe_cpu_rst);
        $display("[TB] Reset complete. CPU running...");
        $display("--------------------------------------------------");

        #(SIM_TIMEOUT_NS);

        $display("==================================================");
        $display("[TB] SIMULATION TIMEOUT at %0t ns", $time);
        $display("[TB] Final PC  = 0x%08X", dbg_pc);
        $display("[TB] Final LED = 0x%08X", led_reg);
        $display("[TB] Final SEG = 0x%08X", seg_reg);
        $display("==================================================");
        $finish;
    end

    // ============================================================
    // 仿真结束快照（final 块）
    // ============================================================
    final begin
        $display("");
        $display("==================================================");
        $display("[TB] ===  Register File Snapshot  ===");
        $display("[TB] Test Case: %s | IROM Mode: %0d", test_name, IROM_MODE);
        $display("--------------------------------------------------");
        begin
            integer idx;
            string reg_names [0:31];
            reg_names[0]="zero"; reg_names[1]="ra";   reg_names[2]="sp";   reg_names[3]="gp";
            reg_names[4]="tp";   reg_names[5]="t0";   reg_names[6]="t1";   reg_names[7]="t2";
            reg_names[8]="s0";   reg_names[9]="s1";   reg_names[10]="a0";  reg_names[11]="a1";
            reg_names[12]="a2";  reg_names[13]="a3";  reg_names[14]="a4";  reg_names[15]="a5";
            reg_names[16]="a6";  reg_names[17]="a7";  reg_names[18]="s2";  reg_names[19]="s3";
            reg_names[20]="s4";  reg_names[21]="s5";  reg_names[22]="s6";  reg_names[23]="s7";
            reg_names[24]="s8";  reg_names[25]="s9";  reg_names[26]="s10"; reg_names[27]="s11";
            reg_names[28]="t3";  reg_names[29]="t4";  reg_names[30]="t5";  reg_names[31]="t6";
            for (idx = 0; idx < 32; idx = idx + 1) begin
                $display("  x%-2d (%4s) = 0x%08X  (%0d)",
                    idx, reg_names[idx],
                    shadow_rf[idx], $signed(shadow_rf[idx]));
            end
        end
        $display("--------------------------------------------------");
        $display("[TB] PC  = 0x%08X", dbg_pc);
        $display("[TB] LED = 0x%08X  (%0d)", led_reg, led_reg);
        $display("[TB] SEG = 0x%08X  (%0d)", seg_reg, seg_reg);
        $display("==================================================");
    end

endmodule
