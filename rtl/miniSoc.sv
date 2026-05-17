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
    
    assign inst_addr = pc[13:2];
    myCPU cpu_inst (
        .cpu_clk    (cpu_clk),
        .cpu_rst    (cpu_rst),
        .irom_addr  (pc),
        .irom_data  (instr),
        .perip_addr (perip_addr),
        .perip_wen  (perip_wen),
        .perip_be  (perip_be),
        .perip_wdata (perip_wdata),
        .perip_rdata (perip_rdata)
    );

    IROM IROM_inst (
        .a      (inst_addr),
        .spo    (instr)
    );

    dram_driver dram_driver_inst (
        .clk                (cpu_clk),
        .perip_addr         (perip_addr[17:0]),
        .perip_wdata        (perip_wdata),
        .perip_be           (perip_be),
        .dram_wen           (perip_wen),
        .perip_rdata        (perip_rdata)
    );
endmodule