// =============================================================================
// tb_imm_gen.sv — 立即数生成器单元测试
// 覆盖：I/S/B/U/J 五种指令格式的立即数符号扩展
// 使用方法：iverilog -g2012 -I ../../rtl/core tb_imm_gen.sv ../../rtl/core/imm_gen.sv -o tb_imm_gen && vvp tb_imm_gen
// =============================================================================
`timescale 1ns/1ps

module tb_imm_gen;

    logic [31:0] instr_i;
    logic [31:0] imm_o;

    imm_gen u_imm_gen (
        .instr_i(instr_i),
        .imm_o  (imm_o)
    );

    int pass_cnt = 0;
    int fail_cnt = 0;

    task automatic check(
        input string   test_name,
        input [31:0]   got,
        input [31:0]   expected
    );
        if (got === expected) begin
            $display("  [PASS] %-30s got=0x%08h", test_name, got);
            pass_cnt++;
        end else begin
            $display("  [FAIL] %-30s got=0x%08h  exp=0x%08h", test_name, got, expected);
            fail_cnt++;
        end
    endtask

    initial begin
        $display("========================================");
        $display(" ImmGen Unit Test");
        $display("========================================");

        // =====================================================================
        // I-Type 测试
        // ADDI x1, x0, 5   → 0x00500093  imm = 5
        // =====================================================================
        $display("\n[I-Type positive]");
        instr_i = 32'h0050_0093; #1;
        check("ADDI imm=+5",       imm_o, 32'd5);

        // ADDI x1, x0, -1  → 0xFFF00093  imm = -1 (0xFFFFFFFF)
        $display("\n[I-Type negative]");
        instr_i = 32'hFFF0_0093; #1;
        check("ADDI imm=-1",       imm_o, 32'hFFFF_FFFF);

        // ADDI x1, x0, -2048  → 0x80000093  imm = -2048 (最小I型立即数)
        $display("\n[I-Type min -2048]");
        instr_i = 32'h8000_0093; #1;
        check("ADDI imm=-2048",    imm_o, 32'hFFFF_F800);

        // ADDI x1, x0, 2047  → 0x7FF00093  imm = 2047 (最大I型立即数)
        $display("\n[I-Type max +2047]");
        instr_i = 32'h7FF0_0093; #1;
        check("ADDI imm=+2047",    imm_o, 32'd2047);

        // =====================================================================
        // S-Type 测试
        // SW x2, 4(x1)  →  0x0020A223
        //   imm[11:5]=0000000  imm[4:0]=00100  → imm=4
        // =====================================================================
        $display("\n[S-Type positive]");
        instr_i = 32'h0020_A223; #1;
        check("SW imm=+4",         imm_o, 32'd4);

        // SW x2, -4(x1) → 0xFE20AE23
        //   imm[11:5]=1111111  imm[4:0]=11100  → imm=-4
        //   编码：instr[31:25]=1111111, instr[11:7]=11100(=0x1C), funct3=010, rs2=x2, rs1=x1
        $display("\n[S-Type negative]");
        instr_i = 32'hFE20_AE23; #1;
        check("SW imm=-4",         imm_o, 32'hFFFF_FFFC);

        // =====================================================================
        // B-Type 测试
        // BEQ x1, x2, 8  → 0x00208463
        //   imm = +8  (bit12=0, bit11=0, bits10:5=000000, bits4:1=0100)
        // =====================================================================
        $display("\n[B-Type +8]");
        instr_i = 32'h0020_8463; #1;
        check("BEQ imm=+8",        imm_o, 32'd8);

        // BNE x1, x2, -8 → 0xFE209CE3
        //   imm = -8
        $display("\n[B-Type -8]");
        instr_i = 32'hFE20_9CE3; #1;
        check("BNE imm=-8",        imm_o, 32'hFFFF_FFF8);

        // =====================================================================
        // U-Type 测试
        // LUI x1, 0x12345  → 0x123450B7
        //   imm = 0x12345000
        // =====================================================================
        $display("\n[U-Type LUI]");
        instr_i = 32'h1234_50B7; #1;
        check("LUI imm=0x12345000",imm_o, 32'h1234_5000);

        // LUI x1, 0x80000 → 0x800000B7
        //   imm = 0x80000000 (最高位为1)
        $display("\n[U-Type LUI high bit]");
        instr_i = 32'h8000_00B7; #1;
        check("LUI imm=0x80000000",imm_o, 32'h8000_0000);

        // AUIPC x1, 1  → 0x00001097
        //   imm = 0x00001000
        $display("\n[U-Type AUIPC]");
        instr_i = 32'h0000_1097; #1;
        check("AUIPC imm=0x1000",  imm_o, 32'h0000_1000);

        // =====================================================================
        // J-Type 测试
        // JAL x1, 4  → 0x004000EF
        //   imm = 4
        // =====================================================================
        $display("\n[J-Type +4]");
        instr_i = 32'h0040_00EF; #1;
        check("JAL imm=+4",        imm_o, 32'd4);

        // JAL x0, 0  (自跳转) → 0x0000006F
        //   imm = 0
        $display("\n[J-Type 0]");
        instr_i = 32'h0000_006F; #1;
        check("JAL imm=0",         imm_o, 32'd0);

        // JAL x0, -4  → 0xFFDFF06F
        //   imm = -4 (0xFFFFFFFC)
        $display("\n[J-Type -4]");
        instr_i = 32'hFFDFF06F; #1;
        check("JAL imm=-4",        imm_o, 32'hFFFF_FFFC);

        // =====================================================================
        // R-Type (不需要立即数) → 默认输出 0
        // ADD x3, x1, x2  → 0x002080B3
        // =====================================================================
        $display("\n[R-Type (no imm)]");
        instr_i = 32'h0020_80B3; #1;
        check("ADD imm=0",         imm_o, 32'd0);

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
