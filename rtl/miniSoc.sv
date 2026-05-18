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

    assign inst_addr = pc[13:2];

    myCPU cpu_inst (
        .cpu_clk     (cpu_clk),
        .cpu_rst     (cpu_rst),
        .irom_addr   (pc),
        .irom_data   (instr),
        .perip_addr  (perip_addr),
        .perip_wen   (perip_wen),
        .perip_be    (perip_be),
        .perip_wdata (perip_wdata),
        .perip_rdata (perip_rdata),
        .irq_soft_i  (irq_soft),
        .irq_timer_i (irq_timer),
        .irq_ext_i   (1'b0)
    );

    IROM IROM_inst (
        .a      (inst_addr),
        .spo    (instr)
    );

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

endmodule
