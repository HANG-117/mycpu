module regfile (
    input clk,
    input rst,
    input [4:0] reg_rd_addr,
    input [4:0] reg_rs1_addr,
    input [4:0] reg_rs2_addr,
    input [31:0] reg_rd_wdata,
    output [31:0] reg_rs1_rdata,
    output [31:0] reg_rs2_rdata
);
    
endmodule