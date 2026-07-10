module miniSoc(
    input  logic        cpu_clk,
    input  logic        cpu_rst
);
    logic [31:0] pc;
    logic [31:0] instr;
    logic [31:0] perip_addr;
    logic [31:0] perip_wdata;
    logic [31:0] perip_rdata;
    logic        perip_wen;
    logic [3:0]  perip_be;
    logic [11:0] inst_addr;

    logic [31:0] dram_rdata;
    logic [31:0] clint_rdata;
    logic        clint_hit;
    logic        irq_soft;
    logic        irq_timer;

    wire [13:0]  cache_mem_addr;   // 块首地址
    wire         cache_mem_req;    // 读请求
    wire         cache_mem_ready;  // 存储器就绪
    wire [127:0] cache_mem_data;   // 128-bit 指令块
    myCPU cpu_inst (
        .cpu_clk     (cpu_clk),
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
        .dram_rdata  (dram_rdata),
        .irq_soft_i  (irq_soft),
        .irq_timer_i (irq_timer),
        .irq_ext_i   (1'b0)
    );

    logic safe_cpu_rst;
    logic rst_sync_d1;
    always_ff @(posedge cpu_clk) begin
        rst_sync_d1  <= cpu_rst;
        safe_cpu_rst <= rst_sync_d1;
    end


    // 仿真 miniSoc 原本把所有数据访存都交给 dram_driver。
    // 第二阶段仅在访问 CLINT 地址时劫持到 clint_timer，避免破坏原有测试地址映射。
    dram_driver dram_driver_inst (
        .clk                (cpu_clk),
        .perip_addr         (perip_addr[17:0]),
        .perip_wdata        (perip_wdata),
        .perip_be           (perip_be),
        .dram_wen           (perip_wen && !clint_hit),
        .perip_rdata        (dram_rdata)
    );

    clint_timer clint_timer_inst (
        .clk          (cpu_clk),
        .rst          (cpu_rst),
        .bus_addr_i   (perip_addr),
        .bus_wdata_i  (perip_wdata),
        .bus_we_i     (perip_wen),
        .bus_be_i     (perip_be),
        .bus_rdata_o  (clint_rdata),
        .bus_hit_o    (clint_hit),
        .msip_o       (irq_soft),
        .mtip_o       (irq_timer)
    );

    assign perip_rdata = clint_hit ? clint_rdata : dram_rdata;

    assign cache_mem_ready = 1'b1; // 仿真暂设为 1，代表存储器无延迟

    // 假设你重新生成了一个 128-bit 宽度的 IROM
    IROM_128bit IROM_inst (
        .a                  (cache_mem_addr[13:4]), // 块地址
        .spo                (cache_mem_data)        // 输出 128 位数据
    );

endmodule
