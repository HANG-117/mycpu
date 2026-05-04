// riscv_xilinx_2r1w_syn.sv
// 仅供 Vivado 综合使用
// 包含 RAM32M 原语，Verilator 无法解析，禁止加入仿真文件集
`timescale 1ns / 1ps

module riscv_xilinx_2r1w (
    input             clk_i,
    input             reg_rd_wen_i,
    input  [4:0]      reg_rs1_addr_i,
    input  [4:0]      reg_rs2_addr_i,
    input  [4:0]      reg_rd_addr_i,
    input  [31:0]     reg_rd_wdata_i,
    output [31:0]     reg_rs1_rdata_o,
    output [31:0]     reg_rs2_rdata_o
);
    wire we = reg_rd_wen_i && (reg_rd_addr_i != 5'b0);
    wire [31:0] rs1_raw_data;
    wire [31:0] rs2_raw_data;

    genvar i;
    generate
        for (i = 0; i < 16; i = i + 1) begin : gen_regfile
            RAM32M #(
                .INIT_A(64'h0), .INIT_B(64'h0), .INIT_C(64'h0), .INIT_D(64'h0)
            ) u_ram32m (
                .DOA(rs1_raw_data[i*2+1 : i*2]), .ADDRA(reg_rs1_addr_i), .DIA(reg_rd_wdata_i[i*2+1 : i*2]),
                .DOB(rs2_raw_data[i*2+1 : i*2]), .ADDRB(reg_rs2_addr_i), .DIB(reg_rd_wdata_i[i*2+1 : i*2]),
                .DOC(),                          .ADDRC(5'b0),          .DIC(2'b0),
                .DOD(),                          .ADDRD(reg_rd_addr_i), .DID(reg_rd_wdata_i[i*2+1 : i*2]),
                .WCLK(clk_i),
                .WE(we)
            );
        end
    endgenerate

    assign reg_rs1_rdata_o = (reg_rs1_addr_i == 5'b0) ? 32'b0 :
                             ((reg_rs1_addr_i == reg_rd_addr_i) && we) ? reg_rd_wdata_i : rs1_raw_data;
    assign reg_rs2_rdata_o = (reg_rs2_addr_i == 5'b0) ? 32'b0 :
                             ((reg_rs2_addr_i == reg_rd_addr_i) && we) ? reg_rd_wdata_i : rs2_raw_data;
endmodule
