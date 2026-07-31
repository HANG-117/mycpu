module regfile (
    input clk,
    // 三个年龄有序写口。port0/port1 来自 ROB lane0/lane1，port2 是
    // CSR/trap 尚未迁移期间的中断边界桥接；同址时较年轻的高编号写口获胜。
    input reg_rd0_wen,
    input [4:0] reg_rd0_addr,
    input [31:0] reg_rd0_wdata,
    input reg_rd1_wen,
    input [4:0] reg_rd1_addr,
    input [31:0] reg_rd1_wdata,
    input reg_rd2_wen,
    input [4:0] reg_rd2_addr,
    input [31:0] reg_rd2_wdata,
    input [4:0] reg_rs1_addr,  // 读端口1 源寄存器地址
    input [4:0] reg_rs2_addr,  // 读端口2 源寄存器地址
    output [31:0] reg_rs1_rdata, // 读端口1 输出数据
    output [31:0] reg_rs2_rdata  // 读端口2 输出数据
);
    // 使用纯SystemVerilog实现的寄存器堆（分布式LUT RAM）
    riscv_regfile u_regfile(
        .clk_i           (clk),
        .reg_rd0_wen_i   (reg_rd0_wen),
        .reg_rd0_addr_i  (reg_rd0_addr),
        .reg_rd0_wdata_i (reg_rd0_wdata),
        .reg_rd1_wen_i   (reg_rd1_wen),
        .reg_rd1_addr_i  (reg_rd1_addr),
        .reg_rd1_wdata_i (reg_rd1_wdata),
        .reg_rd2_wen_i   (reg_rd2_wen),
        .reg_rd2_addr_i  (reg_rd2_addr),
        .reg_rd2_wdata_i (reg_rd2_wdata),
        .reg_rs1_addr_i  (reg_rs1_addr),
        .reg_rs2_addr_i  (reg_rs2_addr),
        .reg_rs1_rdata_o (reg_rs1_rdata),
        .reg_rs2_rdata_o (reg_rs2_rdata)
    );

endmodule
