//-----------------------------------------------------------------
// RISC-V 指令译码器（针对裸机 RV32I 精简版）
// 已移除：乘除扩展（M扩展），虚拟内存扩展
//-----------------------------------------------------------------

`include "core_defs.sv"

module decoder
(
    input  [31:0]                opcode_i,
    output                       exec_o,
    output                       load_o,
    output                       store_o,
    output                       branch_o,
    output                       rd_valid_o,
    output                       jump_o,
    output                       jump_base_rs1_o,
    output                       mul_o,
    output                       mul_rs1_sign_o,
    output                       mul_rs2_sign_o,
    output                       mul_sel_hign_o,
    output [1:0]                 mem_size_o,
    output                       mem_unsigned_o,
    output logic[3:0]            alu_op_o,
    output [1:0]                 wb_sel_o,
    output logic                 alu_rs1_sel_o,
    output logic                 alu_rs2_sel_o
);
logic [6:0] opcode;
logic [2:0] funct3;
logic funct7;

logic is_r_type_alu;
logic is_i_type_alu;

assign opcode = opcode_i[6:0];
assign funct3 = opcode_i[14:12];
assign funct7 = opcode_i[30];

assign is_r_type_alu = (opcode == 7'b0110011);
assign is_i_type_alu = (opcode == 7'b0010011);

logic use_alt;

always_comb begin
    use_alt = 1'b0; // 默认使用主版本的 ALU 操作编码
    if(is_r_type_alu &&(funct3 == 3'b000)) begin
        use_alt = funct7; // ADD/SUB 通过 funct7 区分
    end
    else if((is_i_type_alu || is_r_type_alu) &&(funct3 == 3'b101)) begin
        use_alt = funct7; // SRL/SRA 通过 funct7 区分
    end
end

always_comb begin
    alu_rs1_sel_o = 1'b0; // 默认选择寄存器值作为 ALU 操作数1
    alu_rs2_sel_o = 1'b0; // 默认选择寄存器值作为 ALU 操作数2
    case(opcode)
        7'b0010011, // I-type ALU（ADDI/SLTI 等）
        7'b0000011, // I-type Load（LW/LB 等）
        7'b1100111, // JALR
        7'b0100011: // S-type Store（SW/SB 等）
        begin
            alu_rs1_sel_o = 1'b0; // 寄存器值作为 ALU 操作数1
            alu_rs2_sel_o = 1'b1; // 立即数作为 ALU 操作数2
        end
        7'b0110111: // U-type LUI
        begin
            alu_rs1_sel_o = 1'b0; // 寄存器值作为 ALU 操作数1（LUI 不用 rs1）
            alu_rs2_sel_o = 1'b1; // 立即数作为 ALU 操作数2
        end
        7'b1100011: // B-type Branch（BEQ/BNE/BLT/BGE/BLTU/BGEU）
        begin
            alu_rs1_sel_o = 1'b0; // rs1 寄存器值作为 ALU 操作数1
            alu_rs2_sel_o = 1'b0; // rs2 寄存器值作为 ALU 操作数2（用于 SUB 比较）
        end
        7'b1101111: // JAL
        begin
            alu_rs1_sel_o = 1'b1; // JAL 使用 PC 作为 ALU 操作数1
            alu_rs2_sel_o = 1'b1; // 立即数作为 ALU 操作数2
        end
        7'b0010111: // AUIPC
        begin
            alu_rs1_sel_o = 1'b1; // AUIPC 使用 PC 作为 ALU 操作数1
            alu_rs2_sel_o = 1'b1; // 立即数作为 ALU 操作数2
        end
        default : begin
            alu_rs1_sel_o = 1'b0; // 默认：寄存器值作为 ALU 操作数1
            alu_rs2_sel_o = 1'b0; // 默认：寄存器值作为 ALU 操作数2
        end
    endcase 
end




always_comb begin
    if(opcode == 7'b0110111)begin
        alu_op_o = `ALU_LUI; // LUI 指令特殊处理，直接输出立即数
    end 
    else if(is_r_type_alu || is_i_type_alu) begin
        alu_op_o = {use_alt, funct3}; // 由 use_alt + funct3 组合确定 ALU 操作
    end else if(opcode == 7'b1100011) begin
        alu_op_o = `ALU_SUB; // 分支指令：ALU 执行 SUB(rs1-rs2) 用于条件判断
    end else begin
        alu_op_o = `ALU_ADD; // 非分支非 ALU 指令默认使用加法（用于地址计算等）
    end
end

wire is_lsu = (opcode == 7'b0000011) || (opcode == 7'b0100011);
assign mem_size_o = is_lsu ? funct3[1:0] : `MEM_SIZE_WORD;
assign mem_unsigned_o = (opcode == 7'b0000011) && funct3[2];
// 目标寄存器是否有效
assign rd_valid_o = ((opcode_i & `INST_JALR_MASK) == `INST_JALR)     ||
                    ((opcode_i & `INST_JAL_MASK) == `INST_JAL)       ||
                    ((opcode_i & `INST_LUI_MASK) == `INST_LUI)       ||
                    ((opcode_i & `INST_AUIPC_MASK) == `INST_AUIPC)   ||
                    ((opcode_i & `INST_ADDI_MASK) == `INST_ADDI)     ||
                    ((opcode_i & `INST_SLLI_MASK) == `INST_SLLI)     ||
                    ((opcode_i & `INST_SLTI_MASK) == `INST_SLTI)     ||
                    ((opcode_i & `INST_SLTIU_MASK) == `INST_SLTIU)   ||
                    ((opcode_i & `INST_XORI_MASK) == `INST_XORI)     ||
                    ((opcode_i & `INST_SRLI_MASK) == `INST_SRLI)     ||
                    ((opcode_i & `INST_SRAI_MASK) == `INST_SRAI)     ||
                    ((opcode_i & `INST_ORI_MASK) == `INST_ORI)       ||
                    ((opcode_i & `INST_ANDI_MASK) == `INST_ANDI)     ||
                    ((opcode_i & `INST_ADD_MASK) == `INST_ADD)       ||
                    ((opcode_i & `INST_SUB_MASK) == `INST_SUB)       ||
                    ((opcode_i & `INST_SLL_MASK) == `INST_SLL)       ||
                    ((opcode_i & `INST_SLT_MASK) == `INST_SLT)       ||
                    ((opcode_i & `INST_SLTU_MASK) == `INST_SLTU)     ||
                    ((opcode_i & `INST_XOR_MASK) == `INST_XOR)       ||
                    ((opcode_i & `INST_SRL_MASK) == `INST_SRL)       ||
                    ((opcode_i & `INST_SRA_MASK) == `INST_SRA)       ||
                    ((opcode_i & `INST_OR_MASK) == `INST_OR)         ||
                    ((opcode_i & `INST_AND_MASK) == `INST_AND)       ||
                    ((opcode_i & `INST_LB_MASK) == `INST_LB)         ||
                    ((opcode_i & `INST_LH_MASK) == `INST_LH)         ||
                    ((opcode_i & `INST_LW_MASK) == `INST_LW)         ||
                    ((opcode_i & `INST_LBU_MASK) == `INST_LBU)       ||
                    ((opcode_i & `INST_LHU_MASK) == `INST_LHU)       ||
                    ((opcode_i & `INST_MUL_MASK) == `INST_MUL)       ||
                    ((opcode_i & `INST_MULH_MASK) == `INST_MULH)     ||
                    ((opcode_i & `INST_MULHSU_MASK) == `INST_MULHSU) ||
                    ((opcode_i & `INST_MULHU_MASK) == `INST_MULHU);

//-----------------------------------------------------------------
// 执行单元路由（exec_o：需要 ALU 计算的指令）
//-----------------------------------------------------------------
assign exec_o =     ((opcode_i & `INST_ANDI_MASK) == `INST_ANDI)  ||
                    ((opcode_i & `INST_ADDI_MASK) == `INST_ADDI)  ||
                    ((opcode_i & `INST_SLTI_MASK) == `INST_SLTI)  ||
                    ((opcode_i & `INST_SLTIU_MASK) == `INST_SLTIU)||
                    ((opcode_i & `INST_ORI_MASK) == `INST_ORI)    ||
                    ((opcode_i & `INST_XORI_MASK) == `INST_XORI)  ||
                    ((opcode_i & `INST_SLLI_MASK) == `INST_SLLI)  ||
                    ((opcode_i & `INST_SRLI_MASK) == `INST_SRLI)  ||
                    ((opcode_i & `INST_SRAI_MASK) == `INST_SRAI)  ||
                    ((opcode_i & `INST_LUI_MASK) == `INST_LUI)    ||
                    ((opcode_i & `INST_AUIPC_MASK) == `INST_AUIPC)||
                    ((opcode_i & `INST_ADD_MASK) == `INST_ADD)    ||
                    ((opcode_i & `INST_SUB_MASK) == `INST_SUB)    ||
                    ((opcode_i & `INST_SLT_MASK) == `INST_SLT)    ||
                    ((opcode_i & `INST_SLTU_MASK) == `INST_SLTU)  ||
                    ((opcode_i & `INST_XOR_MASK) == `INST_XOR)    ||
                    ((opcode_i & `INST_OR_MASK) == `INST_OR)      ||
                    ((opcode_i & `INST_AND_MASK) == `INST_AND)    ||
                    ((opcode_i & `INST_SLL_MASK) == `INST_SLL)    ||
                    ((opcode_i & `INST_SRL_MASK) == `INST_SRL)    ||
                    ((opcode_i & `INST_SRA_MASK) == `INST_SRA);

//-----------------------------------------------------------------
// 加载单元路由（load_o：需要从内存读数据的指令）
//-----------------------------------------------------------------
assign load_o =      ((opcode_i & `INST_LB_MASK) == `INST_LB)   ||
                    ((opcode_i & `INST_LH_MASK) == `INST_LH)   ||
                    ((opcode_i & `INST_LW_MASK) == `INST_LW)   ||
                    ((opcode_i & `INST_LBU_MASK) == `INST_LBU) ||
                    ((opcode_i & `INST_LHU_MASK) == `INST_LHU);

assign store_o =     ((opcode_i & `INST_SB_MASK) == `INST_SB)   ||
                    ((opcode_i & `INST_SH_MASK) == `INST_SH)   ||
                    ((opcode_i & `INST_SW_MASK) == `INST_SW);
                    

//-----------------------------------------------------------------
// 分支单元路由（branch_o：条件分支指令）
//-----------------------------------------------------------------
assign branch_o =   ((opcode_i & `INST_BEQ_MASK) == `INST_BEQ)   ||
                    ((opcode_i & `INST_BNE_MASK) == `INST_BNE)   ||
                    ((opcode_i & `INST_BLT_MASK) == `INST_BLT)   ||
                    ((opcode_i & `INST_BGE_MASK) == `INST_BGE)   ||
                    ((opcode_i & `INST_BLTU_MASK) == `INST_BLTU) ||
                    ((opcode_i & `INST_BGEU_MASK) == `INST_BGEU);

assign jump_o =     ((opcode_i & `INST_JAL_MASK) == `INST_JAL)   ||
                    ((opcode_i & `INST_JALR_MASK) == `INST_JALR);

// JALR 使用寄存器值作为跳转基地址，JAL 使用 PC 作为跳转基地址
assign jump_base_rs1_o = ((opcode_i & `INST_JALR_MASK) == `INST_JALR);

wire is_jump = ((opcode_i & `INST_JAL_MASK) == `INST_JAL) || ((opcode_i & `INST_JALR_MASK) == `INST_JALR);


assign wb_sel_o = is_jump ? 2'b10: // 跳转指令优先选择 PC+4 作为写回数据
                  load_o  ? 2'b01: // Load 指令选择内存数据作为写回数据
                            2'b00; // 其他指令选择 ALU 结果作为写回数据

wire is_mul = (opcode_i & `INST_MUL_MASK) == `INST_MUL;
wire is_mulh = (opcode_i & `INST_MULH_MASK) == `INST_MULH;
wire is_mulhsu = (opcode_i & `INST_MULHSU_MASK) == `INST_MULHSU;
wire is_mulhu = (opcode_i & `INST_MULHU_MASK) == `INST_MULHU;

wire mul_o = is_mul || is_mulh || is_mulhsu || is_mulhu;
wire mul_rs1_sign_o = is_mulh || is_mulhsu;
wire mul_rs2_sign_o = is_mulh;
wire mul_sel_hign_o = is_mulh || is_mulhsu || is_mulhu;

endmodule
