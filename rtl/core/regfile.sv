module regfile (
    input clk,
    input reg_rd_wen,
    input [4:0] reg_rd_addr,
    input [4:0] reg_rs1_addr,
    input [4:0] reg_rs2_addr,
    input [31:0] reg_rd_wdata,
    output [31:0] reg_rs1_rdata,
    output [31:0] reg_rs2_rdata
);
    riscv_xilinx_2r1w u_riscv_regfile(
        .clk_i(clk),
        .reg_rd_wen_i(reg_rd_wen),
        .reg_rd_addr_i(reg_rd_addr),
        .reg_rs1_addr_i(reg_rs1_addr),
        .reg_rs2_addr_i(reg_rs2_addr),
        .reg_rd_wdata_i(reg_rd_wdata),
        .reg_rs1_rdata_o(reg_rs1_rdata),
        .reg_rs2_rdata_o(reg_rs2_rdata)
    );

endmodule
