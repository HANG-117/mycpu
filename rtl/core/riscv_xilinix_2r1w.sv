// riscv_xilinix_2r1w.sv
// 纯行为实现，Verilator 和 Vivado xsim 仿真通用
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

    reg [31:0] rf [0:31];
    integer _j;
    initial begin
        for (_j = 0; _j < 32; _j = _j + 1)
            rf[_j] = 32'h0;
    end

    always @(posedge clk_i) begin
        if (we)
            rf[reg_rd_addr_i] <= reg_rd_wdata_i;
    end

    // 组合读 + x0=0 + 写透前递（行为与 RAM32M 版本完全一致）
    assign reg_rs1_rdata_o = (reg_rs1_addr_i == 5'b0) ? 32'b0 :
                             ((reg_rs1_addr_i == reg_rd_addr_i) && we) ? reg_rd_wdata_i :
                             rf[reg_rs1_addr_i];
    assign reg_rs2_rdata_o = (reg_rs2_addr_i == 5'b0) ? 32'b0 :
                             ((reg_rs2_addr_i == reg_rd_addr_i) && we) ? reg_rd_wdata_i :
                             rf[reg_rs2_addr_i];
endmodule
