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

    logic [31:0] id_pc;
    logic [31:0] id_instr;
    logic [4:0] id_rs1;
    logic [4:0] id_rs2;
    logic [4:0] id_rd;
    logic [31:0] id_imm;
    logic id_exec;
    logic id_load;
    logic id_store;
    logic id_branch;
    logic id_rd_valid;
    logic id_jump;
    logic id_jump_base_rs1;
    logic id_mem_unsigned;
    logic [1:0] id_mem_size;
    logic [2:0] id_br_type;
    logic [3:0] id_alu_op;
    logic id_alu_rs1_sel;
    logic id_alu_rs2_sel;
    logic [1:0] id_wb_sel;
    

    logic [31:0] id_ex_pc;
    logic [31:0] id_ex_instr;
    logic [4:0] id_ex_rs1;
    logic [4:0] id_ex_rs2;
    logic [4:0] id_ex_rd;
    logic [31:0] id_ex_imm;
    logic id_ex_exec;
    logic id_ex_load;
    logic id_ex_store;
    logic id_ex_branch;
    logic id_ex_rd_valid;
    logic id_ex_jump;
    logic id_ex_jump_base_rs1;
    logic id_ex_mem_unsigned;
    logic [1:0] id_ex_mem_size;
    logic [2:0] id_ex_br_type;
    logic [3:0] id_ex_alu_op;
    logic [1:0] id_ex_wb_sel;
    logic [31:0] id_ex_rs1_val;
    logic [31:0] id_ex_rs2_val;
    logic id_ex_alu_rs1_sel;
    logic id_ex_alu_rs2_sel;

    logic [31:0] ex_pc;
    logic [31:0] ex_instr;
    logic [4:0] ex_rd;
    logic [31:0] ex_imm;
    logic ex_exec;
    logic ex_load;
    logic ex_store;
    logic ex_branch;
    logic ex_rd_valid;
    logic ex_jump;
    logic ex_jump_base_rs1;
    logic ex_mem_unsigned;
    logic [1:0] ex_mem_size;
    logic [2:0] ex_br_type;
    logic [3:0] ex_alu_op;
    logic [1:0] ex_wb_sel;
    logic [31:0] ex_alu_rs1;
    logic [31:0] ex_alu_rs2;
    logic [31:0] ex_alu_result;
    logic ex_alu_zero;

    logic [31:0] ex_mem_pc;
    logic [31:0] ex_mem_instr;
    logic [31:0] ex_mem_alu_result;
    logic [31:0] ex_mem_rs2_val;
    logic [4:0] ex_mem_rd;
    logic [31:0] ex_mem_imm;
    logic ex_mem_exec;
    logic ex_mem_load;
    logic ex_mem_store;
    logic ex_mem_branch;
    logic ex_mem_rd_valid;
    logic ex_mem_jump;
    logic ex_mem_jump_base_rs1;
    logic ex_mem_mem_unsigned;
    logic [1:0] ex_mem_mem_size;
    logic [2:0] ex_mem_br_type;
    logic [3:0] ex_mem_alu_op;
    logic [1:0] ex_mem_wb_sel;


    logic [31:0] reg_rdata1;
    logic [31:0] reg_rdata2;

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
        .if_id_pc_o(id_pc),
        .if_instr_i(if_id_instr),
        .if_id_instr_o(id_instr)
    );
    
    id_stage u_id_stage(
        .id_pc_i(id_pc),
        .id_instr_i(id_instr),
        .id_pc_o(id_ex_pc),
        .id_instr_o(id_ex_instr),
        .id_rs1_o(id_rs1),
        .id_rs2_o(id_rs2),
        .id_rd_o(id_rd),
        .id_imm_o(id_imm),
        .id_exec_o(id_exec),
        .id_load_o(id_load),
        .id_store_o(id_store),
        .id_branch_o(id_branch),
        .id_rd_valid_o(id_rd_valid),
        .id_jump_o(id_jump),
        .id_jump_base_rs1_o(id_jump_base_rs1),
        .id_mem_unsigned_o(id_mem_unsigned),
        .id_mem_size_o(id_mem_size),
        .id_br_type_o(id_br_type),
        .id_alu_op_o(id_alu_op),
        .id_wb_sel_o(id_wb_sel),
        .id_alu_rs1_sel_o(id_alu_rs1_sel),
        .id_alu_rs2_sel_o(id_alu_rs2_sel)
    );
    


    id_ex_reg u_id_ex_reg(
        .clk(clk),
        .rst(rst),
        .stall_i(1'b0),
        .flush_i(1'b0),
        .id_ex_pc_i(id_pc),
        .id_ex_instr_i(id_instr),
        .id_ex_rs1_i(id_rs1),
        .id_ex_rs2_i(id_rs2),
        .id_ex_rd_i(id_rd),
        .id_ex_imm_i(id_imm),
        .id_ex_exec_i(id_exec),
        .id_ex_load_i(id_load),
        .id_ex_store_i(id_store),
        .id_ex_branch_i(id_branch),
        .id_ex_rd_valid_i(id_rd_valid),
        .id_ex_jump_i(id_jump),
        .id_ex_jump_base_rs1_i(id_jump_base_rs1),
        .id_ex_mem_unsigned_i(id_mem_unsigned),
        .id_ex_mem_size_i(id_mem_size),
        .id_ex_br_type_i(id_br_type),
        .id_ex_alu_op_i(id_alu_op),
        .id_ex_wb_sel_i(id_wb_sel),
        .id_ex_rs1_val_i(reg_rdata1),
        .id_ex_rs2_val_i(reg_rdata2),
        .id_ex_alu_rs1_sel_i(id_alu_rs1_sel),
        .id_ex_alu_rs2_sel_i(id_alu_rs2_sel),
        
        .id_ex_pc_o(id_ex_pc),
        .id_ex_instr_o(id_ex_instr),
        .id_ex_rs1_o(id_ex_rs1),
        .id_ex_rs2_o(id_ex_rs2),
        .id_ex_rd_o(id_ex_rd),
        .id_ex_imm_o(id_ex_imm),
        .id_ex_exec_o(id_ex_exec),
        .id_ex_load_o(id_ex_load),
        .id_ex_store_o(id_ex_store),
        .id_ex_branch_o(id_ex_branch),
        .id_ex_rd_valid_o(id_ex_rd_valid),
        .id_ex_jump_o(id_ex_jump),
        .id_ex_jump_base_rs1_o(id_ex_jump_base_rs1),
        .id_ex_mem_unsigned_o(id_ex_mem_unsigned),
        .id_ex_mem_size_o(id_ex_mem_size),
        .id_ex_br_type_o(id_ex_br_type),
        .id_ex_alu_op_o(id_ex_alu_op),
        .id_ex_wb_sel_o(id_ex_wb_sel),
        .id_ex_rs1_val_o(id_ex_rs1_val),
        .id_ex_rs2_val_o(id_ex_rs2_val),
        .id_ex_alu_rs1_sel_o(id_ex_alu_rs1_sel),
        .id_ex_alu_rs2_sel_o(id_ex_alu_rs2_sel)
    );

    ex_stage u_ex_stage(
        .ex_pc_i(id_ex_pc),
        .ex_instr_i(id_ex_instr),
        .ex_rs1_val_i(id_ex_rs1_val),
        .ex_rs2_val_i(id_ex_rs2_val),
        .ex_imm_i(id_ex_imm),
        .ex_exec_i(id_ex_exec),
        .ex_load_i(id_ex_load),
        .ex_store_i(id_ex_store),
        .ex_branch_i(id_ex_branch),
        .ex_rd_valid_i(id_ex_rd_valid),
        .ex_jump_i(id_ex_jump),
        .ex_jump_base_rs1_i(id_ex_jump_base_rs1),
        .ex_mem_unsigned_i(id_ex_mem_unsigned),
        .ex_mem_size_i(id_ex_mem_size),
        .ex_br_type_i(id_ex_br_type),
        .ex_alu_op_i(id_ex_alu_op),
        .ex_wb_sel_i(id_ex_wb_sel),
        .ex_alu_rs1_sel_i(id_ex_alu_rs1_sel),
        .ex_alu_rs2_sel_i(id_ex_alu_rs2_sel),

        .ex_pc_o(ex_pc),
        .ex_instr_o(ex_instr),
        .ex_rd_o(ex_rd),
        .ex_imm_o(ex_imm),
        .ex_exec_o(ex_exec),
        .ex_load_o(ex_load),
        .ex_store_o(ex_store),
        .ex_branch_o(ex_branch),
        .ex_rd_valid_o(ex_rd_valid),
        .ex_jump_o(ex_jump),
        .ex_jump_base_rs1_o(ex_jump_base_rs1),
        .ex_mem_unsigned_o(ex_mem_unsigned),
        .ex_mem_size_o(ex_mem_size),
        .ex_br_type_o(ex_br_type),
        .ex_alu_op_o(ex_alu_op),
        .ex_wb_sel_o(ex_wb_sel),
        .ex_alu_rs1_o(ex_alu_rs1),
        .ex_alu_rs2_o(ex_alu_rs2),
        .ex_alu_rs2_val_o(ex_rs2_val),
        .ex_alu_result_o(ex_alu_result),
        .ex_alu_zero_o(ex_alu_zero)
    );

    ex_mem_reg u_ex_mem_reg(
        .clk(clk),
        .rst(rst),
        .stall_i(1'b0),
        .flush_i(1'b0),
        .ex_mem_pc_i(ex_pc),
        .ex_mem_instr_i(ex_instr),
        .ex_mem_alu_result_i(ex_alu_result),
        .ex_mem_rs2_val_i(ex_rs2_val),
        .ex_mem_rd_i(ex_rd),
        .ex_mem_imm_i(ex_imm),
        .ex_mem_exec_i(ex_exec),
        .ex_mem_load_i(ex_load),
        .ex_mem_store_i(ex_store),
        .ex_mem_branch_i(ex_branch),
        .ex_mem_rd_valid_i(ex_rd_valid),
        .ex_mem_jump_i(ex_jump),
        .ex_mem_jump_base_rs1_i(ex_jump_base_rs1),
        .ex_mem_mem_unsigned_i(ex_mem_unsigned),
        .ex_mem_mem_size_i(ex_mem_size),
        .ex_mem_br_type_i(ex_br_type),
        .ex_mem_alu_op_i(ex_alu_op),
        .ex_mem_wb_sel_o_i(ex_wb_sel),
        // Outputs to MEM stage would go here
        
        .ex_mem_pc_o(ex_mem_pc),
        .ex_mem_instr_o(ex_mem_instr),
        .ex_mem_alu_result_o(ex_mem_alu_result),
        .ex_mem_rs2_val_o(ex_mem_rs2_val),
        .ex_mem_rd_o(ex_mem_rd),
        .ex_mem_imm_o(ex_mem_imm),
        .ex_mem_exec_o(ex_mem_exec),
        .ex_mem_load_o(ex_mem_load),
        .ex_mem_store_o(ex_mem_store),
        .ex_mem_branch_o(ex_mem_branch),
        .ex_mem_rd_valid_o(ex_mem_rd_valid),
        .ex_mem_jump_o(ex_mem_jump),
        .ex_mem_jump_base_rs1_o(ex_mem_jump_base_rs1),
        .ex_mem_mem_unsigned_o(ex_mem_mem_unsigned),
        .ex_mem_mem_size_o(ex_mem_mem_size),
        .ex_mem_br_type_o(ex_mem_br_type),
        .ex_mem_alu_op_o(ex_mem_alu_op),
        .ex_mem_wb_sel_o(ex_mem_wb_sel)

    );



    



    regfile u_regfile(
        .clk(clk),
        .reg_rd_wen(id_rd_valid),
        .reg_rd_addr(id_rd),
        .reg_rs1_addr(id_rs1),
        .reg_rs2_addr(id_rs2),
        .reg_rd_wdata(32'b0), 
        .reg_rs1_rdata(reg_rdata1),
        .reg_rs2_rdata(reg_rdata2)
    );




    
endmodule
