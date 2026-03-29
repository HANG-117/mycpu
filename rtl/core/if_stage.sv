module if_stage(
    input [31:0] pc_from_reg_i,
    output [31:0] if_pc_o,

    output [31:0] if_irom_addr_o,
    input [31:0] if_irom_data_i,
    
    output [31:0] if_instr_o

);
    assign if_irom_addr_o = pc_from_reg_i;
    assign if_instr_o = if_irom_data_i;
    assign if_pc_o = pc_from_reg_i;
endmodule
