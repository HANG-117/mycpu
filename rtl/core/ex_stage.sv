module ex_stage(
    input [31:0] ex_pc_i,
    input [31:0] ex_instr_i,
    input [4:0]  ex_rs1_i,
    input [4:0]  ex_rs2_i,
    input [4:0]  ex_rd_i,
    input [31:0] ex_imm_i,
    input ex_exec_i,
    input ex_load_i,
    input ex_store_i,
    input ex_branch_i,
    input ex_rd_valid_i,
    input ex_jump_i,
    input ex_jump_base_rs1_i,
    input ex_mem_unsigned_i,
    input [1:0]  ex_mem_size_i,
    input [2:0]  ex_br_type_i,
    input [3:0]  ex_alu_op_i,
    input [1:0]  ex_wb_sel_i,
    input [31:0] ex_rs1_val_i,
    input [31:0] ex_rs2_val_i,
    input ex_alu_rs1_sel_i,
    input ex_alu_rs2_sel_i,
    
    // 【新增输入】：来自 ID/EX 寄存器（ID级提前算好的目标地址）
    input logic [31:0] ex_branch_target_i, 

    output logic [31:0] ex_pc_o,
    output logic [31:0] ex_instr_o,
    output logic [4:0]  ex_rd_o,
    output logic [31:0] ex_imm_o,
    output logic ex_exec_o,
    output logic ex_load_o,
    output logic ex_store_o,
    output logic ex_branch_o,
    output logic ex_rd_valid_o,
    output logic ex_jump_o,
    output logic ex_jump_base_rs1_o,
    output logic ex_mem_unsigned_o,
    output logic [1:0]  ex_mem_size_o,
    output logic [2:0]  ex_br_type_o,
    output logic [3:0]  ex_alu_op_o,
    output logic [1:0]  ex_wb_sel_o,
    output logic [31:0] ex_alu_rs1_o,
    output logic [31:0] ex_alu_rs2_o,
    output logic [31:0] ex_rs2_val_o,
    output logic [31:0] ex_fwd_rs1_val_o,
    output logic [31:0] ex_alu_result_o,
    output logic        ex_alu_zero_o,
    output logic        ex_is_nop_o,

    // 【新增输出】：真实的跳转判定结果（代替 myCPU 里的冗长逻辑）
    output logic [31:0] ex_actual_target_o,
    output logic        ex_actual_taken_o
);

    // ALU 操作数选择
    always_comb begin 
        case(ex_alu_rs1_sel_i)
            1'b0: ex_alu_rs1_o = ex_rs1_val_i; // 选择 rs1 寄存器值
            1'b1: ex_alu_rs1_o = ex_pc_i;      // 选择 PC（AUIPC/JAL）
            default: ex_alu_rs1_o = 32'b0;
        endcase
        case(ex_alu_rs2_sel_i)
            1'b0: ex_alu_rs2_o = ex_rs2_val_i; // 选择 rs2 寄存器值
            1'b1: ex_alu_rs2_o = ex_imm_i;     // 选择立即数
            default: ex_alu_rs2_o = 32'b0;
        endcase
    end

    // 直通信号
    assign ex_pc_o = ex_pc_i;
    assign ex_instr_o = ex_instr_i;
    assign ex_rd_o = ex_rd_i;
    assign ex_imm_o = ex_imm_i;
    assign ex_exec_o = ex_exec_i;
    assign ex_load_o = ex_load_i;
    assign ex_store_o = ex_store_i;
    assign ex_branch_o = ex_branch_i;
    assign ex_rd_valid_o = ex_rd_valid_i;
    assign ex_jump_o = ex_jump_i;
    assign ex_jump_base_rs1_o = ex_jump_base_rs1_i;
    assign ex_mem_unsigned_o = ex_mem_unsigned_i;
    assign ex_mem_size_o = ex_mem_size_i;
    assign ex_br_type_o = ex_br_type_i;
    assign ex_alu_op_o = ex_alu_op_i;
    assign ex_wb_sel_o = ex_wb_sel_i;
    assign ex_rs2_val_o = ex_rs2_val_i;
    assign ex_fwd_rs1_val_o = ex_rs1_val_i; 
    
    assign ex_is_nop_o = !(ex_exec_i || ex_load_i || ex_store_i || ex_branch_i || ex_jump_i);

    // 例化主 ALU
    alu u_alu(
        .alu_op(ex_alu_op_i),
        .alu_a(ex_alu_rs1_o),
        .alu_b(ex_alu_rs2_o),
        .alu_result(ex_alu_result_o),
        .alu_zero(ex_alu_zero_o)
    );

    // =================================================================
    // 【核心提速逻辑】：极速分支判定与目标地址生成 (绕开主 ALU)
    // =================================================================
    logic condition_met;
    always_comb begin
        case(ex_br_type_i)
            3'b000: condition_met = (ex_rs1_val_i == ex_rs2_val_i);                         // BEQ
            3'b001: condition_met = (ex_rs1_val_i != ex_rs2_val_i);                         // BNE
            3'b100: condition_met = ($signed(ex_rs1_val_i) < $signed(ex_rs2_val_i));        // BLT
            3'b101: condition_met = ($signed(ex_rs1_val_i) >= $signed(ex_rs2_val_i));       // BGE
            3'b110: condition_met = (ex_rs1_val_i < ex_rs2_val_i);                          // BLTU
            3'b111: condition_met = (ex_rs1_val_i >= ex_rs2_val_i);                         // BGEU
            default: condition_met = 1'b0;
        endcase
    end

    // 裁判员：最终是否跳转
    assign ex_actual_taken_o = (ex_branch_i & condition_met) | ex_jump_i;

    // 裁判员：最终跳转目标
    // JALR: rs1 + imm。 JAL/B-Type: 直接透传 ID 级传下来的算好地址！
    assign ex_actual_target_o = (ex_jump_i & ex_jump_base_rs1_i) ? 
                                ((ex_rs1_val_i + ex_imm_i) & 32'hfffffffe) : 
                                ex_branch_target_i;

endmodule