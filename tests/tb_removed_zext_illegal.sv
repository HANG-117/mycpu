`timescale 1ns/1ps

module tb_removed_zext_illegal;
    logic [31:0] instr;
    logic        illegal;

    decoder dut (
        .opcode_i        (instr),
        .exec_o          (),
        .load_o          (),
        .store_o         (),
        .branch_o        (),
        .rd_valid_o      (),
        .jump_o          (),
        .jump_base_rs1_o (),
        .mul_o           (),
        .mul_rs1_sign_o  (),
        .mul_rs2_sign_o  (),
        .mul_sel_hign_o  (),
        .div_o           (),
        .div_signed_o    (),
        .div_rem_o       (),
        .mem_size_o      (),
        .mem_unsigned_o  (),
        .alu_op_o        (),
        .wb_sel_o        (),
        .alu_rs1_sel_o   (),
        .alu_rs2_sel_o   (),
        .uses_rs1_o      (),
        .uses_rs2_o      (),
        .csr_o           (),
        .csr_op_o        (),
        .csr_imm_o       (),
        .sys_ecall_o     (),
        .sys_ebreak_o    (),
        .sys_mret_o      (),
        .sys_wfi_o       (),
        .illegal_instr_o (illegal)
    );

    task automatic expect_illegal(input logic [31:0] value);
        begin
            instr = value;
            #1;
            if (!illegal)
                $fatal(1, "removed extension instruction decoded as legal: %08x", value);
        end
    endtask

    task automatic expect_legal(input logic [31:0] value);
        begin
            instr = value;
            #1;
            if (illegal)
                $fatal(1, "RV32IM_Zicsr instruction decoded as illegal: %08x", value);
        end
    endtask

    initial begin
        // Former Zbb subset.
        expect_illegal(32'h6000_1013); // clz
        expect_illegal(32'h6010_1013); // ctz
        expect_illegal(32'h6020_1013); // cpop
        expect_illegal(32'h2870_5013); // orc.b
        expect_illegal(32'h6000_5033); // ror
        expect_illegal(32'h0800_4033); // zext.h

        // Former Zbc and Zbkx subset.
        expect_illegal(32'h0a00_1033); // clmul
        expect_illegal(32'h2800_2033); // xperm4

        // Architectural baseline retained by this core.
        expect_legal(32'h0010_0093); // addi x1, x0, 1
        expect_legal(32'h0200_00b3); // mul x1, x0, x0
        expect_legal(32'h3400_10f3); // csrrw x1, mscratch, x0
        expect_legal(32'h0000_100f); // fence.i compatibility no-op

        $display("[REMOVED-ZEXT-TB] PASS");
        $finish;
    end
endmodule
