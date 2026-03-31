// =============================================================================
// tb_alu.sv — ALU 单元测试
// 覆盖：ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU, LUI
// 使用方法：iverilog -g2012 -I ../../rtl/core tb_alu.sv ../../rtl/core/alu.sv -o tb_alu && vvp tb_alu
// =============================================================================
`timescale 1ns/1ps
`include "core_defs.sv"

module tb_alu;

    // -------------------------------------------------------------------------
    // DUT 信号
    // -------------------------------------------------------------------------
    logic [3:0]  alu_op;
    logic [31:0] alu_a;
    logic [31:0] alu_b;
    logic [31:0] alu_result;
    logic        alu_zero;

    // -------------------------------------------------------------------------
    // 实例化 DUT
    // -------------------------------------------------------------------------
    alu u_alu (
        .alu_op    (alu_op),
        .alu_a     (alu_a),
        .alu_b     (alu_b),
        .alu_result(alu_result),
        .alu_zero  (alu_zero)
    );

    // -------------------------------------------------------------------------
    // 测试计数器
    // -------------------------------------------------------------------------
    int pass_cnt = 0;
    int fail_cnt = 0;

    // -------------------------------------------------------------------------
    // 辅助任务：检查结果
    // -------------------------------------------------------------------------
    task automatic check(
        input string   test_name,
        input [31:0]   got,
        input [31:0]   expected
    );
        if (got === expected) begin
            $display("  [PASS] %-20s got=0x%08h", test_name, got);
            pass_cnt++;
        end else begin
            $display("  [FAIL] %-20s got=0x%08h  expected=0x%08h", test_name, got, expected);
            fail_cnt++;
        end
    endtask

    task automatic check_zero(
        input string   test_name,
        input          got,
        input          expected
    );
        if (got === expected) begin
            $display("  [PASS] %-20s zero=%0b", test_name, got);
            pass_cnt++;
        end else begin
            $display("  [FAIL] %-20s zero=%0b  expected=%0b", test_name, got, expected);
            fail_cnt++;
        end
    endtask

    // -------------------------------------------------------------------------
    // 主测试流程
    // -------------------------------------------------------------------------
    initial begin
        $display("========================================");
        $display(" ALU Unit Test");
        $display("========================================");

        // --- ADD ---
        $display("\n[ALU_ADD]");
        alu_op = `ALU_ADD; alu_a = 32'd10;  alu_b = 32'd20;  #1;
        check("10+20",       alu_result, 32'd30);
        alu_a = 32'hFFFF_FFFF; alu_b = 32'd1; #1;
        check("overflow",    alu_result, 32'd0);
        check_zero("zero flag", alu_zero, 1'b1);
        alu_a = 32'd5;  alu_b = 32'd5; #1;
        check("5+5",         alu_result, 32'd10);

        // --- SUB ---
        $display("\n[ALU_SUB]");
        alu_op = `ALU_SUB; alu_a = 32'd100; alu_b = 32'd30; #1;
        check("100-30",      alu_result, 32'd70);
        alu_a = 32'd5;  alu_b = 32'd5; #1;
        check("5-5=0",       alu_result, 32'd0);
        check_zero("zero flag on 0", alu_zero, 1'b1);
        alu_a = 32'd0;  alu_b = 32'd1; #1;
        check("0-1 (wrap)",  alu_result, 32'hFFFF_FFFF);

        // --- AND ---
        $display("\n[ALU_AND]");
        alu_op = `ALU_AND; alu_a = 32'hFF00_FF00; alu_b = 32'h0F0F_0F0F; #1;
        check("AND",         alu_result, 32'h0F00_0F00);

        // --- OR ---
        $display("\n[ALU_OR]");
        alu_op = `ALU_OR;  alu_a = 32'hFF00_0000; alu_b = 32'h00FF_0000; #1;
        check("OR",          alu_result, 32'hFFFF_0000);

        // --- XOR ---
        $display("\n[ALU_XOR]");
        alu_op = `ALU_XOR; alu_a = 32'hAAAA_AAAA; alu_b = 32'h5555_5555; #1;
        check("XOR all-1",   alu_result, 32'hFFFF_FFFF);
        alu_a = 32'hDEAD_BEEF; alu_b = 32'hDEAD_BEEF; #1;
        check("XOR self=0",  alu_result, 32'd0);

        // --- SLL ---
        $display("\n[ALU_SLL]");
        alu_op = `ALU_SLL; alu_a = 32'd1;  alu_b = 32'd4; #1;
        check("1<<4",        alu_result, 32'd16);
        alu_a = 32'h0000_0001; alu_b = 32'd31; #1;
        check("1<<31",       alu_result, 32'h8000_0000);

        // --- SRL (逻辑右移) ---
        $display("\n[ALU_SRL]");
        alu_op = `ALU_SRL; alu_a = 32'h8000_0000; alu_b = 32'd1; #1;
        check("0x80000000>>1", alu_result, 32'h4000_0000);
        alu_a = 32'hFFFF_FFFF; alu_b = 32'd4; #1;
        check("0xFFFFFFFF>>4", alu_result, 32'h0FFF_FFFF);

        // --- SRA (算术右移) ---
        $display("\n[ALU_SRA]");
        alu_op = `ALU_SRA; alu_a = 32'h8000_0000; alu_b = 32'd1; #1;
        check("SRA 0x80000000>>1", alu_result, 32'hC000_0000);
        alu_a = 32'hFFFF_8000; alu_b = 32'd4; #1;
        check("SRA neg>>4",  alu_result, 32'hFFFF_F800);
        alu_a = 32'h0000_0004; alu_b = 32'd1; #1;
        check("SRA pos>>1",  alu_result, 32'h0000_0002);

        // --- SLT (有符号比较) ---
        $display("\n[ALU_SLT]");
        alu_op = `ALU_SLT;
        alu_a = 32'hFFFF_FFFF; alu_b = 32'd0; #1; // -1 < 0 => true
        check("SLT -1<0",    alu_result, 32'd1);
        alu_a = 32'd5;  alu_b = 32'd10; #1;
        check("SLT 5<10",    alu_result, 32'd1);
        alu_a = 32'd10; alu_b = 32'd5;  #1;
        check("SLT 10<5=0",  alu_result, 32'd0);
        alu_a = 32'd5;  alu_b = 32'd5;  #1;
        check("SLT 5<5=0",   alu_result, 32'd0);

        // --- SLTU (无符号比较) ---
        $display("\n[ALU_SLTU]");
        alu_op = `ALU_SLTU;
        alu_a = 32'hFFFF_FFFF; alu_b = 32'd0; #1; // 0xFFFFFFFF > 0 => false
        check("SLTU max<0=0",alu_result, 32'd0);
        alu_a = 32'd1;  alu_b = 32'hFFFF_FFFF; #1;
        check("SLTU 1<max",  alu_result, 32'd1);
        alu_a = 32'd0;  alu_b = 32'd1;  #1;
        check("SLTU 0<1",    alu_result, 32'd1);

        // --- LUI (直通 alu_b) ---
        $display("\n[ALU_LUI]");
        alu_op = `ALU_LUI; alu_a = 32'hDEAD_DEAD; alu_b = 32'hABCD_E000; #1;
        check("LUI passthru",alu_result, 32'hABCD_E000);

        // --- zero flag 综合 ---
        $display("\n[ALU_ZERO flag]");
        alu_op = `ALU_ADD; alu_a = 32'd0; alu_b = 32'd0; #1;
        check_zero("0+0 zero=1", alu_zero, 1'b1);
        alu_a = 32'd1; alu_b = 32'd0; #1;
        check_zero("1+0 zero=0", alu_zero, 1'b0);

        // -------------------------------------------------------------------------
        // 汇总
        // -------------------------------------------------------------------------
        $display("\n========================================");
        $display(" Result: %0d PASS  %0d FAIL", pass_cnt, fail_cnt);
        $display("========================================");
        if (fail_cnt == 0)
            $display(" ALL TESTS PASSED");
        else
            $display(" SOME TESTS FAILED - check above");
        $finish;
    end

endmodule
