module miniSoc(
    input  logic        cpu_clk,
    input  logic        cpu_rst
);
    logic [31:0] pc;
    logic [31:0] instr;
    logic        instr_valid;
    logic        if_req_valid;
    logic [31:0] if_req_addr;
    logic [31:0] perip_addr;
    logic [31:0] perip_wdata;
    logic [31:0] perip_rdata;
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
    logic [31:0] clint_rdata;
    logic        clint_hit;
    logic        irq_soft;
    logic        irq_timer;

    myCPU cpu_inst (
        .cpu_clk     (cpu_clk),
        .cpu_rst     (safe_cpu_rst),
        .pc          (pc),
        .inst        (instr),
        .inst_valid  (instr_valid),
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

    logic safe_cpu_rst;
    logic rst_sync_d1;
    always_ff @(posedge cpu_clk) begin
        rst_sync_d1  <= cpu_rst;
        safe_cpu_rst <= rst_sync_d1;
    end


    dram_backend dram_backend_inst (
        .clk          (cpu_clk),
        .rst          (safe_cpu_rst),
        .req_valid_i  (dram_req_valid),
        .req_addr_i   (dram_req_addr),
        .req_write_i  (dram_req_write),
        .req_wdata_i  (dram_req_wdata),
        .req_be_i     (dram_req_be),
        .req_ready_o  (dram_req_ready),
        .rsp_valid_o  (dram_rsp_valid),
        .rsp_rdata_o  (dram_rsp_rdata)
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

    assign perip_rdata = clint_hit ? clint_rdata : 32'd0;

    IROM_BRAM IROM_inst (
        .clk   (cpu_clk),
        .en    (if_req_valid),
        .addr  (if_req_addr[15:2]),
        .valid (instr_valid),
        .data  (instr)
    );

endmodule
