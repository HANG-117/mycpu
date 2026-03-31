// =============================================================================
// tb_decoder.sv — 指令译码器单元测试
// 覆盖：R/I/S/B/U/J 全指令类型的控制信号输出验证
// 使用方法：iverilog -g2012 -I ../../rtl/core tb_decoder.sv ../../rtl/core/decoder.sv -o tb_decoder && vvp tb_decoder
// =============================================================================
`timescale 1ns/1ps
`include "core_defs.sv"

module tb_decoder;

    // -------------------------------------------------------------------------
    // DUT 信号
    // -------------------------------------------------------------------------
    logic [31:0] opcode_i;
    logic        exec_o, load_o, store_o, branch_o, rd_valid_o;
    logic        jump_o, jump_base_rs1_o, mem_unsigned_o;
    logic [1:0]  mem_size_o, wb_sel_o;
    logic [3:0]  alu_op_o;
    logic        alu_rs1_sel_o, alu_rs2_sel_o;

    // -------------------------------------------------------------------------
    // 实例化 DUT
    // -------------------------------------------------------------------------
    decoder u_decoder (
        .opcode_i       (opcode_i),
        .exec_o         (exec_o),
        .load_o         (load_o),
        .store_o        (store_o),
        .branch_o       (branch_o),
        .rd_valid_o     (rd_valid_o),
        .jump_o         (jump_o),
        .jump_base_rs1_o(jump_base_rs1_o),
        .mem_size_o     (mem_size_o),
        .mem_unsigned_o (mem_unsigned_o),
        .alu_op_o       (alu_op_o),
        .wb_sel_o       (wb_sel_o),
        .alu_rs1_sel_o  (alu_rs1_sel_o),
        .alu_rs2_sel_o  (alu_rs2_sel_o)
    );

    int pass_cnt = 0;
    int fail_cnt = 0;

    // 检查单个 1-bit 信号
    task automatic chk1(input string name, input got, input exp);
        if (got === exp) begin
            $display("    [PASS] %-30s got=%0b", name, got);
            pass_cnt++;
        end else begin
            $display("    [FAIL] %-30s got=%0b  exp=%0b", name, got, exp);
            fail_cnt++;
        end
    endtask

    // 检查 4-bit 信号
    task automatic chk4(input string name, input [3:0] got, input [3:0] exp);
        if (got === exp) begin
            $display("    [PASS] %-30s got=%04b", name, got);
            pass_cnt++;
        end else begin
            $display("    [FAIL] %-30s got=%04b  exp=%04b", name, got, exp);
            fail_cnt++;
        end
    endtask

    // 检查 2-bit 信号
    task automatic chk2(input string name, input [1:0] got, input [1:0] exp);
        if (got === exp) begin
            $display("    [PASS] %-30s got=%02b", name, got);
            pass_cnt++;
        end else begin
            $display("    [FAIL] %-30s got=%02b  exp=%02b", name, got, exp);
            fail_cnt++;
        end
    endtask

    initial begin
        $display("========================================");
        $display(" Decoder Unit Test");
        $display("========================================");

        // =====================================================================
        // ADDI x1, x0, 5    → 0x00500093
        //   opcode=0010011  funct3=000  rs1=x0  rd=x1  imm=5
        // =====================================================================
        $display("\n[ADDI x1, x0, 5  (0x00500093)]");
        opcode_i = 32'h0050_0093; #1;
        chk1("exec",          exec_o,          1'b1);
        chk1("load",          load_o,          1'b0);
        chk1("store",         store_o,         1'b0);
        chk1("branch",        branch_o,        1'b0);
        chk1("rd_valid",      rd_valid_o,      1'b1);
        chk1("jump",          jump_o,           1'b0);
        chk1("alu_rs1_sel",   alu_rs1_sel_o,   1'b0); // rs1值
        chk1("alu_rs2_sel",   alu_rs2_sel_o,   1'b1); // 立即数
        chk4("alu_op (ADD)",  alu_op_o,        `ALU_ADD);
        chk2("wb_sel (ALU)",  wb_sel_o,        2'b00);

        // =====================================================================
        // ADD x3, x1, x2   → 0x002080B3
        //   opcode=0110011  funct3=000  funct7=0000000
        // =====================================================================
        $display("\n[ADD x3, x1, x2  (0x002080B3)]");
        opcode_i = 32'h0020_80B3; #1;
        chk1("exec",          exec_o,          1'b1);
        chk1("rd_valid",      rd_valid_o,      1'b1);
        chk1("alu_rs1_sel",   alu_rs1_sel_o,   1'b0); // rs1寄存器
        chk1("alu_rs2_sel",   alu_rs2_sel_o,   1'b0); // rs2寄存器
        chk4("alu_op (ADD)",  alu_op_o,        `ALU_ADD);

        // =====================================================================
        // SUB x3, x1, x2   → 0x402080B3
        //   opcode=0110011  funct3=000  funct7=0100000
        // =====================================================================
        $display("\n[SUB x3, x1, x2  (0x402080B3)]");
        opcode_i = 32'h4020_80B3; #1;
        chk1("exec",          exec_o,          1'b1);
        chk4("alu_op (SUB)",  alu_op_o,        `ALU_SUB);
        chk1("alu_rs2_sel",   alu_rs2_sel_o,   1'b0); // rs2寄存器

        // =====================================================================
        // LW x1, 0(x2)     → 0x00012083
        //   opcode=0000011  funct3=010
        // =====================================================================
        $display("\n[LW x1, 0(x2)  (0x00012083)]");
        opcode_i = 32'h0001_2083; #1;
        chk1("load",          load_o,          1'b1);
        chk1("exec",          exec_o,          1'b0);
        chk1("rd_valid",      rd_valid_o,      1'b1);
        chk1("alu_rs2_sel",   alu_rs2_sel_o,   1'b1); // 立即数作为偏移
        chk2("mem_size(W)",   mem_size_o,      `MEM_SIZE_WORD);
        chk1("mem_unsigned",  mem_unsigned_o,  1'b0); // 有符号
        chk2("wb_sel (MEM)",  wb_sel_o,        2'b01);

        // =====================================================================
        // LBU x1, 0(x2)    → 0x00014083
        //   opcode=0000011  funct3=100  → 无符号字节
        // =====================================================================
        $display("\n[LBU x1, 0(x2)  (0x00014083)]");
        opcode_i = 32'h0001_4083; #1;
        chk1("load",          load_o,          1'b1);
        chk2("mem_size(B)",   mem_size_o,      `MEM_SIZE_BYTE);
        chk1("mem_unsigned",  mem_unsigned_o,  1'b1); // 无符号

        // =====================================================================
        // SW x2, 0(x1)     → 0x0020A023
        //   opcode=0100011  funct3=010
        // =====================================================================
        $display("\n[SW x2, 0(x1)  (0x0020A023)]");
        opcode_i = 32'h0020_A023; #1;
        chk1("store",         store_o,         1'b1);
        chk1("load",          load_o,          1'b0);
        chk1("rd_valid",      rd_valid_o,      1'b0); // SW 不写 rd
        chk1("alu_rs2_sel",   alu_rs2_sel_o,   1'b1); // 立即数作为地址偏移
        chk2("mem_size(W)",   mem_size_o,      `MEM_SIZE_WORD);

        // =====================================================================
        // BEQ x1, x2, label  → 0x00208063
        //   opcode=1100011  funct3=000
        // =====================================================================
        $display("\n[BEQ x1, x2, 0  (0x00208063)]");
        opcode_i = 32'h0020_8063; #1;
        chk1("branch",        branch_o,        1'b1);
        chk1("exec",          exec_o,          1'b0);
        chk1("rd_valid",      rd_valid_o,      1'b0); // Branch 不写 rd

        // =====================================================================
        // JAL x1, offset   → 0x004000EF
        //   opcode=1101111
        // =====================================================================
        $display("\n[JAL x1, 4  (0x004000EF)]");
        opcode_i = 32'h0040_00EF; #1;
        chk1("jump",          jump_o,           1'b1);
        chk1("jump_base_rs1", jump_base_rs1_o, 1'b0); // JAL 用 PC，不用 rs1
        chk1("rd_valid",      rd_valid_o,      1'b1);
        chk1("alu_rs1_sel",   alu_rs1_sel_o,   1'b1); // PC 作为 ALU 操作数1
        chk1("alu_rs2_sel",   alu_rs2_sel_o,   1'b1); // 立即数
        chk2("wb_sel (PC+4)", wb_sel_o,        2'b10);

        // =====================================================================
        // JALR x1, 0(x2)  → 0x00010067
        //   opcode=1100111
        // =====================================================================
        $display("\n[JALR x1, 0(x2)  (0x00010067)]");
        opcode_i = 32'h0001_0067; #1;
        chk1("jump",          jump_o,           1'b1);
        chk1("jump_base_rs1", jump_base_rs1_o, 1'b1); // JALR 用 rs1 基地址
        chk1("rd_valid",      rd_valid_o,      1'b1);
        chk1("alu_rs1_sel",   alu_rs1_sel_o,   1'b0); // rs1 寄存器
        chk1("alu_rs2_sel",   alu_rs2_sel_o,   1'b1); // 立即数
        chk2("wb_sel (PC+4)", wb_sel_o,        2'b10);

        // =====================================================================
        // LUI x1, 0x12345  → 0x123450B7
        //   opcode=0110111
        // =====================================================================
        $display("\n[LUI x1, 0x12345  (0x123450B7)]");
        opcode_i = 32'h1234_50B7; #1;
        chk1("exec",          exec_o,          1'b1);
        chk1("rd_valid",      rd_valid_o,      1'b1);
        chk1("alu_rs2_sel",   alu_rs2_sel_o,   1'b1); // 立即数直通
        chk4("alu_op (LUI)",  alu_op_o,        `ALU_LUI);

        // =====================================================================
        // AUIPC x1, 0x12345 → 0x12345097
        //   opcode=0010111
        // =====================================================================
        $display("\n[AUIPC x1, 0x12345  (0x12345097)]");
        opcode_i = 32'h1234_5097; #1;
        chk1("exec",          exec_o,          1'b1);
        chk1("rd_valid",      rd_valid_o,      1'b1);
        chk1("alu_rs1_sel",   alu_rs1_sel_o,   1'b1); // PC 作为基地址
        chk1("alu_rs2_sel",   alu_rs2_sel_o,   1'b1); // 立即数偏移
        chk4("alu_op (ADD)",  alu_op_o,        `ALU_ADD);

        // =====================================================================
        // NOP (ADDI x0, x0, 0)  → 0x00000013
        // =====================================================================
        $display("\n[NOP (0x00000013)]");
        opcode_i = 32'h0000_0013; #1;
        chk1("exec",          exec_o,          1'b1);
        chk1("branch",        branch_o,        1'b0);
        chk1("load",          load_o,          1'b0);
        chk1("store",         store_o,         1'b0);

        // =====================================================================
        // SRAI x1, x1, 3  → 0x4030D093
        //   opcode=0010011  funct3=101  funct7[30]=1  → SRA variant
        // =====================================================================
        $display("\n[SRAI x1, x1, 3  (0x4030D093)]");
        opcode_i = 32'h4030_D093; #1;
        chk1("exec",          exec_o,          1'b1);
        chk4("alu_op (SRA)",  alu_op_o,        `ALU_SRA);

        // =====================================================================
        // 汇总
        // =====================================================================
        $display("\n========================================");
        $display(" Result: %0d PASS  %0d FAIL", pass_cnt, fail_cnt);
        $display("========================================");
        if (fail_cnt == 0)
            $display(" ALL TESTS PASSED");
        else
            $display(" SOME TESTS FAILED");
        $finish;
    end

endmodule
