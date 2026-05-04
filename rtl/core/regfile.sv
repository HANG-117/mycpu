module regfile (
    input clk,
    input reg_rd_wen,          // 写使能
    input [4:0] reg_rd_addr,   // 写目的寄存器地址
    input [4:0] reg_rs1_addr,  // 读端口1 源寄存器地址
    input [4:0] reg_rs2_addr,  // 读端口2 源寄存器地址
    input [31:0] reg_rd_wdata, // 写入数据
    output [31:0] reg_rs1_rdata, // 读端口1 输出数据
    output [31:0] reg_rs2_rdata  // 读端口2 输出数据
);
    // 使用纯SystemVerilog实现的寄存器堆（分布式LUT RAM）
    riscv_xilinx_2r1w u_regfile(
        .clk_i           (clk),
        .reg_rd_wen_i    (reg_rd_wen),
        .reg_rd_addr_i   (reg_rd_addr),
        .reg_rs1_addr_i  (reg_rs1_addr),
        .reg_rs2_addr_i  (reg_rs2_addr),
        .reg_rd_wdata_i  (reg_rd_wdata),
        .reg_rs1_rdata_o (reg_rs1_rdata),
        .reg_rs2_rdata_o (reg_rs2_rdata)
    );

endmodule
