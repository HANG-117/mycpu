module myCPU(
    input clk,
    input rst,
    
    output [31:0] irom_addr,
    input [31:0] irom_data,

    
    output [31:0] perip_addr,
    output perip_wen,
    output [1:0] perip_wmask,
    output [31:0] perip_wdata,
    input [31:0] perip_rdata
);

    logic [31:0] pc_curr;
    logic [31:0] pc_target_w;

    logic [31:0] if_id_pc;
    logic [31:0] if_id_instr;

    logic [31:0] id_pc_i;
    logic [31:0] id_instr_i;

    pc_reg u_pc_reg(
        .clk(clk),
        .rst(rst),
        .stall_i(1'b0),
        .pc_sel_i(1'b0),
        .pc_target_i(pc_target_w),
        .pc_curr_o(pc_curr)
    );

    if_stage u_if_stage(
        .pc_from_reg_i(pc_curr),
        .if_pc_o(if_id_pc),
        .if_irom_addr_o(irom_addr),
        .if_irom_data_i(irom_data),
        .if_instr_o(if_id_instr)
    );

    if_id_reg u_if_id_reg(
        .clk(clk),
        .rst(rst),
        .stall_i(1'b0),
        .flush_i(1'b0),
        .if_pc_i(if_id_pc),
        .if_id_pc_o(id_pc_i),
        .if_instr_i(if_id_instr),
        .if_id_instr_o(id_instr_i)
    );
    

endmodule~