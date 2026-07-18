module wbu (
    input  wire [4:0]  wb_rd_i,
    input  wire        wb_rd_valid_i,
    input  wire [31:0] wb_value_i,
    input  wire        mem_wb_valid_i,
    output wire [4:0]  reg_rd_addr_o,
    output wire        reg_rd_wen_o,
    output wire [31:0] reg_rd_wdata_o
);

    // The complete architectural writeback value is selected and formatted
    // before the MEM/WB register.  WB is deliberately only a registered value
    // fanout point for the regfile and forwarding network.
    assign reg_rd_addr_o  = wb_rd_i;
    assign reg_rd_wen_o   = wb_rd_valid_i & mem_wb_valid_i;
    assign reg_rd_wdata_o = wb_value_i;

endmodule
