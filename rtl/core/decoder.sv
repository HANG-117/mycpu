//-----------------------------------------------------------------
// RISC-V 指令译码器：RV32I + M + Zicsr + 基础 SYSTEM
//-----------------------------------------------------------------

`include "core_defs.sv"

module decoder(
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
    output                       div_o,
    output                       div_signed_o,
    output                       div_rem_o,
    output                       bitmanip_o,
    output logic [2:0]           bitmanip_op_o,
    output [1:0]                 mem_size_o,
    output                       mem_unsigned_o,
    output logic [3:0]           alu_op_o,
    output [2:0]                 wb_sel_o,
    output logic                 alu_rs1_sel_o,
    output logic                 alu_rs2_sel_o,

    // 真实读取的通用寄存器源。供 ID 阶段 RAW 检测使用，不能用指令位域
    // 直接比较，否则立即数/zimm 会被误认成 rs2/rs1。
    output logic                 uses_rs1_o,
    output logic                 uses_rs2_o,

    // CSR / SYSTEM
    output logic                 csr_o,
    output logic [2:0]           csr_op_o,
    output logic                 csr_imm_o,
    output logic                 sys_ecall_o,
    output logic                 sys_ebreak_o,
    output logic                 sys_mret_o,
    output logic                 sys_wfi_o,
    output logic                 illegal_instr_o
);

    import cpu_csr_pkg::*;

    logic [6:0] opcode;
    logic [2:0] funct3;
    logic       funct7_bit30;

    assign opcode       = opcode_i[6:0];
    assign funct3       = opcode_i[14:12];
    assign funct7_bit30 = opcode_i[30];

    wire is_system    = (opcode == 7'b1110011);
    wire is_csr_instr = is_system && (funct3 != 3'b000);

    assign csr_o     = is_csr_instr;
    assign csr_op_o  = is_csr_instr ? funct3 : CSR_OP_NONE;
    assign csr_imm_o = is_csr_instr ? funct3[2] : 1'b0;

    assign sys_ecall_o  = (opcode_i == 32'h0000_0073);
    assign sys_ebreak_o = (opcode_i == 32'h0010_0073);
    assign sys_mret_o   = (opcode_i == 32'h3020_0073);
    assign sys_wfi_o    = (opcode_i == 32'h1050_0073);

    // FENCE / FENCE.I compatibility.
    // 当前 CPU 是单核顺序流水，暂时无乱序/cache一致性/store buffer，
    // 所以 FENCE / FENCE.I 可以作为合法 no-op 退休。
    //
    // fence:   opcode=0001111, funct3=000, rd=x0, rs1=x0
    //          imm[11:0] 可以包含 fm/pred/succ，例如 0x0ff0000f。
    // fence.i: 标准编码 0x0000100f，作为 no-op 兼容。
    wire is_fence = (opcode == 7'b0001111) &&
                    (funct3 == 3'b000) &&
                    (opcode_i[11:7]  == 5'b00000) &&
                    (opcode_i[19:15] == 5'b00000);

    wire is_fence_i = (opcode_i == 32'h0000_100f);

    wire is_r_type_alu = (opcode == 7'b0110011);
    wire is_i_type_alu = (opcode == 7'b0010011);

    always_comb begin
    // 1. 定义局部变量汇总条件，初始化为 0
    logic uses_rs1, uses_rs2;
    uses_rs1 = 1'b0;
    uses_rs2 = 1'b0;

    // 2. 汇总所有需要读取 rs1/rs2 的条件
    // OP: RV32I register ALU，以及 M 扩展
    if (is_r_type_alu) begin
        uses_rs1 = 1'b1;
        uses_rs2 = 1'b1;
    end else begin
        // 使用 unique0 避免未覆盖 opcode 时报错，并补充 default
        unique0 case (opcode)
            7'b0010011, // OP-IMM
            7'b0000011, // LOAD
            7'b1100111: // JALR
                uses_rs1 = 1'b1;

            7'b0100011, // STORE: address base + store data
            7'b1100011: begin // BRANCH compare operands
                uses_rs1 = 1'b1;
                uses_rs2 = 1'b1;
            end

            default: begin
                // 未匹配的指令默认不读取，防止 unique0 产生不定态
            end
        endcase

        // CSRRS/CSRRC/CSRRW 使用 rs1；立即数版本的 [19:15] 是 zimm。
        if (is_csr_instr && !funct3[2]) begin
            uses_rs1 = 1'b1;
        end
    end

    // 3. 在 always_comb 的最后，统一将结果赋值给输出端口
    uses_rs1_o = uses_rs1;
    uses_rs2_o = uses_rs2;
end

    logic use_alt;
    always_comb begin
        use_alt = 1'b0;
        if (is_r_type_alu && (funct3 == 3'b000)) begin
            use_alt = funct7_bit30; // ADD/SUB
        end else if ((is_i_type_alu || is_r_type_alu) && (funct3 == 3'b101)) begin
            use_alt = funct7_bit30; // SRL/SRA
        end
    end

    always_comb begin
        alu_rs1_sel_o = 1'b0;
        alu_rs2_sel_o = 1'b0;
        case (opcode)
            7'b0010011, // I-type ALU
            7'b0000011, // Load
            7'b1100111, // JALR
            7'b0100011: begin // Store
                alu_rs1_sel_o = 1'b0;
                alu_rs2_sel_o = 1'b1;
            end
            7'b0110111: begin // LUI
                alu_rs1_sel_o = 1'b0;
                alu_rs2_sel_o = 1'b1;
            end
            7'b1100011: begin // Branch
                alu_rs1_sel_o = 1'b0;
                alu_rs2_sel_o = 1'b0;
            end
            7'b1101111: begin // JAL
                alu_rs1_sel_o = 1'b1;
                alu_rs2_sel_o = 1'b1;
            end
            7'b0010111: begin // AUIPC
                alu_rs1_sel_o = 1'b1;
                alu_rs2_sel_o = 1'b1;
            end
            default: begin
                alu_rs1_sel_o = 1'b0;
                alu_rs2_sel_o = 1'b0;
            end
        endcase
    end

    always_comb begin
        if (opcode == 7'b0110111) begin
            alu_op_o = `ALU_LUI;
        end else if (is_r_type_alu || is_i_type_alu) begin
            alu_op_o = {use_alt, funct3};
        end else if (opcode == 7'b1100011) begin
            alu_op_o = `ALU_SUB;
        end else begin
            alu_op_o = `ALU_ADD;
        end
    end

    wire is_lsu = (opcode == 7'b0000011) || (opcode == 7'b0100011);
    assign mem_size_o     = is_lsu ? funct3[1:0] : `MEM_SIZE_WORD;
    assign mem_unsigned_o = (opcode == 7'b0000011) && funct3[2];

    wire is_jalr  = ((opcode_i & `INST_JALR_MASK) == `INST_JALR);
    wire is_jal   = ((opcode_i & `INST_JAL_MASK)  == `INST_JAL);
    wire is_lui   = ((opcode_i & `INST_LUI_MASK)  == `INST_LUI);
    wire is_auipc = ((opcode_i & `INST_AUIPC_MASK)== `INST_AUIPC);

    wire is_addi  = ((opcode_i & `INST_ADDI_MASK) == `INST_ADDI);
    wire is_slli  = ((opcode_i & `INST_SLLI_MASK) == `INST_SLLI);
    wire is_slti  = ((opcode_i & `INST_SLTI_MASK) == `INST_SLTI);
    wire is_sltiu = ((opcode_i & `INST_SLTIU_MASK)== `INST_SLTIU);
    wire is_xori  = ((opcode_i & `INST_XORI_MASK) == `INST_XORI);
    wire is_srli  = ((opcode_i & `INST_SRLI_MASK) == `INST_SRLI);
    wire is_srai  = ((opcode_i & `INST_SRAI_MASK) == `INST_SRAI);
    wire is_ori   = ((opcode_i & `INST_ORI_MASK)  == `INST_ORI);
    wire is_andi  = ((opcode_i & `INST_ANDI_MASK) == `INST_ANDI);

    wire is_add   = ((opcode_i & `INST_ADD_MASK)  == `INST_ADD);
    wire is_sub   = ((opcode_i & `INST_SUB_MASK)  == `INST_SUB);
    wire is_sll   = ((opcode_i & `INST_SLL_MASK)  == `INST_SLL);
    wire is_slt   = ((opcode_i & `INST_SLT_MASK)  == `INST_SLT);
    wire is_sltu  = ((opcode_i & `INST_SLTU_MASK) == `INST_SLTU);
    wire is_xor   = ((opcode_i & `INST_XOR_MASK)  == `INST_XOR);
    wire is_srl   = ((opcode_i & `INST_SRL_MASK)  == `INST_SRL);
    wire is_sra   = ((opcode_i & `INST_SRA_MASK)  == `INST_SRA);
    wire is_or    = ((opcode_i & `INST_OR_MASK)   == `INST_OR);
    wire is_and   = ((opcode_i & `INST_AND_MASK)  == `INST_AND);

    wire is_lb    = ((opcode_i & `INST_LB_MASK)   == `INST_LB);
    wire is_lh    = ((opcode_i & `INST_LH_MASK)   == `INST_LH);
    wire is_lw    = ((opcode_i & `INST_LW_MASK)   == `INST_LW);
    wire is_lbu   = ((opcode_i & `INST_LBU_MASK)  == `INST_LBU);
    wire is_lhu   = ((opcode_i & `INST_LHU_MASK)  == `INST_LHU);

    wire is_sb    = ((opcode_i & `INST_SB_MASK)   == `INST_SB);
    wire is_sh    = ((opcode_i & `INST_SH_MASK)   == `INST_SH);
    wire is_sw    = ((opcode_i & `INST_SW_MASK)   == `INST_SW);

    wire is_beq   = ((opcode_i & `INST_BEQ_MASK)  == `INST_BEQ);
    wire is_bne   = ((opcode_i & `INST_BNE_MASK)  == `INST_BNE);
    wire is_blt   = ((opcode_i & `INST_BLT_MASK)  == `INST_BLT);
    wire is_bge   = ((opcode_i & `INST_BGE_MASK)  == `INST_BGE);
    wire is_bltu  = ((opcode_i & `INST_BLTU_MASK) == `INST_BLTU);
    wire is_bgeu  = ((opcode_i & `INST_BGEU_MASK) == `INST_BGEU);

    wire is_mul    = ((opcode_i & `INST_MUL_MASK)    == `INST_MUL);
    wire is_mulh   = ((opcode_i & `INST_MULH_MASK)   == `INST_MULH);
    wire is_mulhsu = ((opcode_i & `INST_MULHSU_MASK) == `INST_MULHSU);
    wire is_mulhu  = ((opcode_i & `INST_MULHU_MASK)  == `INST_MULHU);
    wire is_div    = ((opcode_i & `INST_DIV_MASK)    == `INST_DIV);
    wire is_divu   = ((opcode_i & `INST_DIVU_MASK)   == `INST_DIVU);
    wire is_rem    = ((opcode_i & `INST_REM_MASK)    == `INST_REM);
    wire is_remu   = ((opcode_i & `INST_REMU_MASK)   == `INST_REMU);

    wire is_clz    = ((opcode_i & `INST_CLZ_MASK)    == `INST_CLZ);
    wire is_ctz    = ((opcode_i & `INST_CTZ_MASK)    == `INST_CTZ);
    wire is_cpop   = ((opcode_i & `INST_CPOP_MASK)   == `INST_CPOP);
    wire is_orc_b  = ((opcode_i & `INST_ORC_B_MASK)  == `INST_ORC_B);
    wire is_ror    = ((opcode_i & `INST_ROR_MASK)    == `INST_ROR);
    wire is_zext_h = ((opcode_i & `INST_ZEXT_H_MASK) == `INST_ZEXT_H);
    wire is_clmul  = ((opcode_i & `INST_CLMUL_MASK)  == `INST_CLMUL);
    wire is_xperm4 = ((opcode_i & `INST_XPERM4_MASK) == `INST_XPERM4);
    wire is_bitmanip = is_clz || is_ctz || is_cpop || is_orc_b ||
                       is_ror || is_zext_h || is_clmul || is_xperm4;

    always_comb begin
        unique case (1'b1)
            is_clz:    bitmanip_op_o = `BM_CLZ;
            is_ctz:    bitmanip_op_o = `BM_CTZ;
            is_cpop:   bitmanip_op_o = `BM_CPOP;
            is_orc_b:  bitmanip_op_o = `BM_ORC_B;
            is_ror:    bitmanip_op_o = `BM_ROR;
            is_zext_h: bitmanip_op_o = `BM_ZEXT_H;
            is_clmul:  bitmanip_op_o = `BM_CLMUL;
            is_xperm4: bitmanip_op_o = `BM_XPERM4;
            default:   bitmanip_op_o = `BM_CLZ;
        endcase
    end

    assign bitmanip_o = is_bitmanip;

    assign rd_valid_o = is_jalr  || is_jal   || is_lui   || is_auipc ||
                        is_addi  || is_slli  || is_slti  || is_sltiu ||
                        is_xori  || is_srli  || is_srai  || is_ori   || is_andi ||
                        is_add   || is_sub   || is_sll   || is_slt   || is_sltu ||
                        is_xor   || is_srl   || is_sra   || is_or    || is_and  ||
                        is_lb    || is_lh    || is_lw    || is_lbu   || is_lhu  ||
                        is_mul   || is_mulh  || is_mulhsu|| is_mulhu ||
                        is_div   || is_divu  || is_rem   || is_remu  ||
                        is_bitmanip ||
                        is_csr_instr;

    assign exec_o = is_andi || is_addi || is_slti || is_sltiu || is_ori || is_xori ||
                    is_slli || is_srli || is_srai || is_lui  || is_auipc ||
                    is_add  || is_sub  || is_slt  || is_sltu || is_xor ||
                    is_or   || is_and  || is_sll  || is_srl  || is_sra ||
                    is_bitmanip;

    assign load_o  = is_lb || is_lh || is_lw || is_lbu || is_lhu;
    assign store_o = is_sb || is_sh || is_sw;

    assign branch_o = is_beq || is_bne || is_blt || is_bge || is_bltu || is_bgeu;
    assign jump_o   = is_jal || is_jalr;
    assign jump_base_rs1_o = is_jalr;

    wire is_jump = is_jal || is_jalr;

    assign wb_sel_o = is_jump ? WB_SEL_PC4 :
                      load_o  ? WB_SEL_MEM :
                      (is_mul || is_mulh || is_mulhsu || is_mulhu) ? WB_SEL_MUL :
                      (is_div || is_divu || is_rem || is_remu)     ? WB_SEL_DIV :
                      is_csr_instr ? WB_SEL_CSR :
                      WB_SEL_ALU;

    assign mul_o          = is_mul || is_mulh || is_mulhsu || is_mulhu;
    assign mul_rs1_sign_o = is_mulh || is_mulhsu;
    assign mul_rs2_sign_o = is_mulh;
    assign mul_sel_hign_o = is_mulh || is_mulhsu || is_mulhu;

    assign div_o        = is_div || is_divu || is_rem || is_remu;
    assign div_signed_o = is_div || is_rem;
    assign div_rem_o    = is_rem || is_remu;

    wire legal_instr = rd_valid_o ||
                       store_o ||
                       branch_o ||
                       is_fence ||
                       is_fence_i ||
                       sys_ecall_o ||
                       sys_ebreak_o ||
                       sys_mret_o ||
                       sys_wfi_o;

    always_comb begin
        illegal_instr_o = !legal_instr;
    end

endmodule
