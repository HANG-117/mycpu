module ex_mem_reg(
    input clk,
    input rst,
    input stall_i,
    input flush_i,
    input valid_i,           // 输入指令是否有效（0 = NOP）
    
    // 数据信号
    input [31:0] ex_mem_pc_i,
    input [31:0] ex_mem_instr_i,
    input [31:0] ex_mem_alu_result_i, // ALU 计算结果或访存地址
    input [31:0] ex_mem_rs2_val_i,    // Store 指令要写入的数据
    input [31:0] ex_mem_fwd_rs1_i,    // 前递后的 rs1 值（用于分支无符号比较）
    input [4:0]  ex_mem_rd_i,
    input [31:0] ex_mem_imm_i,
    input [31:0] ex_mem_pc_plus4_i,// 【新增输入】：接收上一级传来的 PC+4
    
    // 控制信号
    input ex_mem_exec_i,
    input ex_mem_load_i,
    input ex_mem_store_i,
    input ex_mem_branch_i,
    input ex_mem_rd_valid_i,
    input ex_mem_jump_i,
    input ex_mem_jump_base_rs1_i,
    input ex_mem_mem_unsigned_i,
    input [1:0] ex_mem_mem_size_i,
    input [2:0] ex_mem_br_type_i,
    input [3:0] ex_mem_alu_op_i,
    input [1:0] ex_mem_wb_sel_o_i, // 写回选择输入

    // 输出信号
    output logic [31:0] ex_mem_pc_o,
    output logic [31:0] ex_mem_instr_o,
    output logic [31:0] ex_mem_alu_result_o, // ALU 结果输出
    output logic [31:0] ex_mem_rs2_val_o,    // rs2 值输出（供 Store 使用）
    output logic [31:0] ex_mem_fwd_rs1_o,    // 前递后的 rs1 值（用于分支无符号比较）
    output logic [4:0]  ex_mem_rd_o,
    output logic [31:0] ex_mem_imm_o,
    output logic ex_mem_exec_o,
    output logic ex_mem_load_o,
    output logic ex_mem_store_o,
    output logic ex_mem_branch_o,
    output logic ex_mem_rd_valid_o,
    output logic ex_mem_jump_o,
    output logic ex_mem_jump_base_rs1_o,
    output logic ex_mem_mem_unsigned_o,
    output logic [1:0] ex_mem_mem_size_o,
    output logic [2:0] ex_mem_br_type_o,
    output logic [3:0] ex_mem_alu_op_o,
    output logic [1:0] ex_mem_wb_sel_o,
    output logic ex_mem_valid_o,     // 当前输出指令是否有效（0 = NOP）
    output logic [31:0] ex_mem_pc_plus4_o   // 【新增输出】：将 PC+4 传递给 MEM 级
);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            // 复位：所有控制信号清零
            ex_mem_pc_o             <= 32'b0;
            ex_mem_instr_o          <= 32'h0000_0013; // NOP
            ex_mem_alu_result_o     <= 32'b0;
            ex_mem_rs2_val_o        <= 32'b0;
            ex_mem_fwd_rs1_o        <= 32'b0;
            ex_mem_rd_o             <= 5'b0;
            ex_mem_imm_o            <= 32'b0;
            ex_mem_exec_o           <= 1'b0;
            ex_mem_load_o           <= 1'b0;
            ex_mem_store_o          <= 1'b0;
            ex_mem_branch_o         <= 1'b0;
            ex_mem_rd_valid_o       <= 1'b0;
            ex_mem_jump_o           <= 1'b0;
            ex_mem_jump_base_rs1_o  <= 1'b0;
            ex_mem_mem_unsigned_o   <= 1'b0;
            ex_mem_mem_size_o       <= 2'b0;
            ex_mem_br_type_o        <= 3'b0;
            ex_mem_alu_op_o         <= 4'b0;
            ex_mem_wb_sel_o         <= 2'b0;
            ex_mem_valid_o          <= 1'b0;
            ex_mem_pc_plus4_o       <= 32'b0;  // 【新增】：复位清零
        end 
        else if (flush_i) begin
            // 冲刷：必须清零写使能信号（rd_valid 和 store）
            // 这样即使指令留在流水线里，也不会产生任何写操作
            ex_mem_instr_o          <= 32'h0000_0013; // NOP
            ex_mem_rd_valid_o       <= 1'b0;
            ex_mem_store_o          <= 1'b0;
            ex_mem_load_o           <= 1'b0;
            ex_mem_branch_o         <= 1'b0;
            ex_mem_jump_o           <= 1'b0;
            // 其他数据信号清零或保持可选
            ex_mem_pc_o             <= 32'b0;
            ex_mem_alu_result_o     <= 32'b0;
            ex_mem_fwd_rs1_o        <= 32'b0;
            ex_mem_valid_o          <= 1'b0;
            ex_mem_pc_plus4_o       <= 32'b0;  // 【新增】：冲刷时清零
        end 
        else if (!stall_i) begin
            // 正常采样：流水线流动
            ex_mem_pc_o             <= ex_mem_pc_i;
            ex_mem_instr_o          <= ex_mem_instr_i;
            ex_mem_alu_result_o     <= ex_mem_alu_result_i;
            ex_mem_rs2_val_o        <= ex_mem_rs2_val_i;
            ex_mem_fwd_rs1_o        <= ex_mem_fwd_rs1_i;
            ex_mem_rd_o             <= ex_mem_rd_i;
            ex_mem_imm_o            <= ex_mem_imm_i;
            ex_mem_exec_o           <= ex_mem_exec_i;
            ex_mem_load_o           <= ex_mem_load_i;
            ex_mem_store_o          <= ex_mem_store_i;
            ex_mem_branch_o         <= ex_mem_branch_i;
            ex_mem_rd_valid_o       <= ex_mem_rd_valid_i;
            ex_mem_jump_o           <= ex_mem_jump_i;
            ex_mem_jump_base_rs1_o  <= ex_mem_jump_base_rs1_i;
            ex_mem_mem_unsigned_o   <= ex_mem_mem_unsigned_i;
            ex_mem_mem_size_o       <= ex_mem_mem_size_i;
            ex_mem_br_type_o        <= ex_mem_br_type_i;
            ex_mem_alu_op_o         <= ex_mem_alu_op_i;
            ex_mem_wb_sel_o         <= ex_mem_wb_sel_o_i;
            ex_mem_valid_o          <= valid_i;
            ex_mem_pc_plus4_o       <= ex_mem_pc_plus4_i; // 【新增】：打拍传递 PC+4
        end
        // stall_i == 1 时保持原值，不进行任何操作
    end

endmodule
