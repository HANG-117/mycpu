// =============================================================================
// tb_pipeline_if_id_ex.sv — 流水线前段集成测试（IF → ID → EX）
//
// 测试策略：
//   1. 内置一个小型 ROM（8 条指令）
//   2. 让流水线顺序取指、译码、执行
//   3. 在 EX 阶段捕获 ALU 结果，与期望值比对
//
// 测试指令序列（无数据相关，寄存器初始值均为 0）：
//   PC 0x8000_0000: ADDI x1, x0, 10    →  x1 = 10   (ALU_ADD: 0+10=10)
//   PC 0x8000_0004: ADDI x2, x0, 20    →  x2 = 20   (ALU_ADD: 0+20=20)
//   PC 0x8000_0008: LUI  x3, 1         →  x3 = 0x1000 (ALU_LUI: passthru imm)
//   PC 0x8000_000C: ADDI x4, x0, -1   →  x4 = -1   (0xFFFFFFFF)
//   PC 0x8000_0010: AUIPC x5, 1       →  ALU = PC + 0x1000
//   PC 0x8000_0014: NOP
//   PC 0x8000_0018: NOP
//   PC 0x8000_001C: NOP
//
// 注意：由于写回级尚未实现，寄存器堆读出的值始终为 0。
//       本测试只验证 ALU 计算结果在 EX 阶段是否正确，不依赖 WB。
//
// 使用方法（iverilog）：
//   iverilog -g2012 -I ../../rtl/core \
//     tb_pipeline_if_id_ex.sv \
//     ../../rtl/core/pc_reg.sv \
//     ../../rtl/core/if_stage.sv \
//     ../../rtl/core/if_id_regfile.sv \
//     ../../rtl/core/id_stage.sv \
//     ../../rtl/core/decoder.sv \
//     ../../rtl/core/imm_gen.sv \
//     ../../rtl/core/id_ex_reg.sv \
//     ../../rtl/core/ex_stage.sv \
//     ../../rtl/core/alu.sv \
//     -o tb_pipe && vvp tb_pipe
// =============================================================================
`timescale 1ns/1ps
`include "core_defs.sv"

module tb_pipeline_if_id_ex;

    // -------------------------------------------------------------------------
    // 时钟 & 复位
    // -------------------------------------------------------------------------
    logic clk = 0;
    logic rst = 1;

    always #5 clk = ~clk;   // 100 MHz

    // -------------------------------------------------------------------------
    // 内置指令 ROM（8 条 × 32-bit）
    // -------------------------------------------------------------------------
    logic [31:0] irom [0:7];
    initial begin
        irom[0] = 32'h00A0_0093; // ADDI x1, x0, 10      (imm=10,  rs1=x0, rd=x1)
        irom[1] = 32'h0140_0113; // ADDI x2, x0, 20      (imm=20,  rs1=x0, rd=x2)
        irom[2] = 32'h0000_10B7; // LUI  x1, 1           (imm<<12 = 0x1000)
        irom[3] = 32'hFFF0_0213; // ADDI x4, x0, -1      (imm=-1)
        irom[4] = 32'h0000_1297; // AUIPC x5, 1          (rd=PC+0x1000, PC=0x80000010)
        irom[5] = 32'h0000_0013; // NOP
        irom[6] = 32'h0000_0013; // NOP
        irom[7] = 32'h0000_0013; // NOP
    end

    // ROM 读取逻辑（按 PC[4:2] 索引，PC 从 0x8000_0000 起步）
    logic [31:0] irom_addr;
    logic [31:0] irom_data;
    always_comb begin
        // 偏移量：(addr - BASE) / 4
        irom_data = irom[(irom_addr - 32'h8000_0000) >> 2];
    end

    // -------------------------------------------------------------------------
    // 流水线信号（所有阶段间互联）
    // -------------------------------------------------------------------------
    // IF 阶段
    logic [31:0] pc_curr;
    logic [31:0] if_pc, if_instr;

    // IF/ID 寄存器输出
    logic [31:0] id_pc, id_instr;

    // ID 阶段输出
    logic [31:0] id_pc_to_reg, id_instr_to_reg;
    logic [4:0]  id_rs1, id_rs2, id_rd;
    logic [31:0] id_imm;
    logic        id_exec, id_load, id_store, id_branch, id_rd_valid;
    logic        id_jump, id_jump_base_rs1, id_mem_unsigned;
    logic [1:0]  id_mem_size;
    logic [2:0]  id_br_type;
    logic [3:0]  id_alu_op;
    logic [1:0]  id_wb_sel;
    logic        id_alu_rs1_sel, id_alu_rs2_sel;

    // ID/EX 寄存器输出
    logic [31:0] idex_pc, idex_instr;
    logic [4:0]  idex_rs1, idex_rs2, idex_rd;
    logic [31:0] idex_imm;
    logic        idex_exec, idex_load, idex_store, idex_branch, idex_rd_valid;
    logic        idex_jump, idex_jump_base_rs1, idex_mem_unsigned;
    logic [1:0]  idex_mem_size;
    logic [2:0]  idex_br_type;
    logic [3:0]  idex_alu_op;
    logic [1:0]  idex_wb_sel;
    logic [31:0] idex_rs1_val, idex_rs2_val;  // 寄存器堆读出（目前均为0）
    logic        idex_alu_rs1_sel, idex_alu_rs2_sel;

    // EX 阶段输出
    logic [31:0] ex_pc_o, ex_instr_o;
    logic [4:0]  ex_rd_o;
    logic [31:0] ex_imm_o;
    logic        ex_exec_o, ex_load_o, ex_store_o, ex_branch_o, ex_rd_valid_o;
    logic        ex_jump_o, ex_jbr1_o, ex_memuns_o;
    logic [1:0]  ex_memsz_o;
    logic [2:0]  ex_brtype_o;
    logic [3:0]  ex_aluop_o;
    logic [1:0]  ex_wbsel_o;
    logic [31:0] ex_alu_rs1_o, ex_alu_rs2_o, ex_rs2val_o;
    logic [31:0] ex_alu_result;
    logic        ex_alu_zero;

    // 寄存器堆读出（写回未实现，读出恒为0）
    logic [31:0] reg_rdata1 = 32'd0;
    logic [31:0] reg_rdata2 = 32'd0;

    // -------------------------------------------------------------------------
    // 模块实例化
    // -------------------------------------------------------------------------
    pc_reg u_pc_reg (
        .clk        (clk),
        .rst        (rst),
        .stall_i    (1'b0),
        .pc_sel_i   (1'b0),
        .pc_target_i(32'b0),
        .pc_curr_o  (pc_curr)
    );

    if_stage u_if_stage (
        .pc_from_reg_i  (pc_curr),
        .if_pc_o        (if_pc),
        .if_irom_addr_o (irom_addr),
        .if_irom_data_i (irom_data),
        .if_instr_o     (if_instr)
    );

    if_id_reg u_if_id_reg (
        .clk            (clk),
        .rst            (rst),
        .stall_i        (1'b0),
        .flush_i        (1'b0),
        .if_pc_i        (if_pc),
        .if_id_pc_o     (id_pc),
        .if_instr_i     (if_instr),
        .if_id_instr_o  (id_instr)
    );

    id_stage u_id_stage (
        .id_pc_i            (id_pc),
        .id_instr_i         (id_instr),
        .id_pc_o            (id_pc_to_reg),
        .id_instr_o         (id_instr_to_reg),
        .id_rs1_o           (id_rs1),
        .id_rs2_o           (id_rs2),
        .id_rd_o            (id_rd),
        .id_imm_o           (id_imm),
        .id_exec_o          (id_exec),
        .id_load_o          (id_load),
        .id_store_o         (id_store),
        .id_branch_o        (id_branch),
        .id_rd_valid_o      (id_rd_valid),
        .id_jump_o          (id_jump),
        .id_jump_base_rs1_o (id_jump_base_rs1),
        .id_mem_unsigned_o  (id_mem_unsigned),
        .id_mem_size_o      (id_mem_size),
        .id_br_type_o       (id_br_type),
        .id_alu_op_o        (id_alu_op),
        .id_wb_sel_o        (id_wb_sel),
        .id_alu_rs1_sel_o   (id_alu_rs1_sel),
        .id_alu_rs2_sel_o   (id_alu_rs2_sel)
    );

    id_ex_reg u_id_ex_reg (
        .clk                    (clk),
        .rst                    (rst),
        .stall_i                (1'b0),
        .flush_i                (1'b0),
        .id_ex_pc_i             (id_pc),
        .id_ex_instr_i          (id_instr),
        .id_ex_rs1_i            (id_rs1),
        .id_ex_rs2_i            (id_rs2),
        .id_ex_rd_i             (id_rd),
        .id_ex_imm_i            (id_imm),
        .id_ex_exec_i           (id_exec),
        .id_ex_load_i           (id_load),
        .id_ex_store_i          (id_store),
        .id_ex_branch_i         (id_branch),
        .id_ex_rd_valid_i       (id_rd_valid),
        .id_ex_jump_i           (id_jump),
        .id_ex_jump_base_rs1_i  (id_jump_base_rs1),
        .id_ex_mem_unsigned_i   (id_mem_unsigned),
        .id_ex_mem_size_i       (id_mem_size),
        .id_ex_br_type_i        (id_br_type),
        .id_ex_alu_op_i         (id_alu_op),
        .id_ex_wb_sel_i         (id_wb_sel),
        .id_ex_rs1_val_i        (reg_rdata1),
        .id_ex_rs2_val_i        (reg_rdata2),
        .id_ex_alu_rs1_sel_i    (id_alu_rs1_sel),
        .id_ex_alu_rs2_sel_i    (id_alu_rs2_sel),
        .id_ex_pc_o             (idex_pc),
        .id_ex_instr_o          (idex_instr),
        .id_ex_rs1_o            (idex_rs1),
        .id_ex_rs2_o            (idex_rs2),
        .id_ex_rd_o             (idex_rd),
        .id_ex_imm_o            (idex_imm),
        .id_ex_exec_o           (idex_exec),
        .id_ex_load_o           (idex_load),
        .id_ex_store_o          (idex_store),
        .id_ex_branch_o         (idex_branch),
        .id_ex_rd_valid_o       (idex_rd_valid),
        .id_ex_jump_o           (idex_jump),
        .id_ex_jump_base_rs1_o  (idex_jump_base_rs1),
        .id_ex_mem_unsigned_o   (idex_mem_unsigned),
        .id_ex_mem_size_o       (idex_mem_size),
        .id_ex_br_type_o        (idex_br_type),
        .id_ex_alu_op_o         (idex_alu_op),
        .id_ex_wb_sel_o         (idex_wb_sel),
        .id_ex_rs1_val_o        (idex_rs1_val),
        .id_ex_rs2_val_o        (idex_rs2_val),
        .id_ex_alu_rs1_sel_o    (idex_alu_rs1_sel),
        .id_ex_alu_rs2_sel_o    (idex_alu_rs2_sel)
    );

    ex_stage u_ex_stage (
        .ex_pc_i            (idex_pc),
        .ex_instr_i         (idex_instr),
        .ex_rs1_i           (idex_rs1),
        .ex_rs2_i           (idex_rs2),
        .ex_rd_i            (idex_rd),
        .ex_rs1_val_i       (idex_rs1_val),
        .ex_rs2_val_i       (idex_rs2_val),
        .ex_imm_i           (idex_imm),
        .ex_exec_i          (idex_exec),
        .ex_load_i          (idex_load),
        .ex_store_i         (idex_store),
        .ex_branch_i        (idex_branch),
        .ex_rd_valid_i      (idex_rd_valid),
        .ex_jump_i          (idex_jump),
        .ex_jump_base_rs1_i (idex_jump_base_rs1),
        .ex_mem_unsigned_i  (idex_mem_unsigned),
        .ex_mem_size_i      (idex_mem_size),
        .ex_br_type_i       (idex_br_type),
        .ex_alu_op_i        (idex_alu_op),
        .ex_wb_sel_i        (idex_wb_sel),
        .ex_alu_rs1_sel_i   (idex_alu_rs1_sel),
        .ex_alu_rs2_sel_i   (idex_alu_rs2_sel),
        .ex_pc_o            (ex_pc_o),
        .ex_instr_o         (ex_instr_o),
        .ex_rd_o            (ex_rd_o),
        .ex_imm_o           (ex_imm_o),
        .ex_exec_o          (ex_exec_o),
        .ex_load_o          (ex_load_o),
        .ex_store_o         (ex_store_o),
        .ex_branch_o        (ex_branch_o),
        .ex_rd_valid_o      (ex_rd_valid_o),
        .ex_jump_o          (ex_jump_o),
        .ex_jump_base_rs1_o (ex_jbr1_o),
        .ex_mem_unsigned_o  (ex_memuns_o),
        .ex_mem_size_o      (ex_memsz_o),
        .ex_br_type_o       (ex_brtype_o),
        .ex_alu_op_o        (ex_aluop_o),
        .ex_wb_sel_o        (ex_wbsel_o),
        .ex_alu_rs1_o       (ex_alu_rs1_o),
        .ex_alu_rs2_o       (ex_alu_rs2_o),
        .ex_rs2_val_o       (ex_rs2val_o),
        .ex_alu_result_o    (ex_alu_result),
        .ex_alu_zero_o      (ex_alu_zero)
    );

    // -------------------------------------------------------------------------
    // 测试计数
    // -------------------------------------------------------------------------
    int pass_cnt = 0;
    int fail_cnt = 0;

    task automatic check_ex(
        input string   test_name,
        input [31:0]   instr,
        input [31:0]   alu_result,
        input [31:0]   expected
    );
        if (alu_result === expected) begin
            $display("  [PASS] %-35s instr=0x%08h  alu_result=0x%08h",
                     test_name, instr, alu_result);
            pass_cnt++;
        end else begin
            $display("  [FAIL] %-35s instr=0x%08h  got=0x%08h  exp=0x%08h",
                     test_name, instr, alu_result, expected);
            fail_cnt++;
        end
    endtask

    // -------------------------------------------------------------------------
    // 主流程
    // -------------------------------------------------------------------------
    // 流水线延迟：取指在第1拍，IF/ID锁存在第1个上升沿，
    //  ID/EX锁存在第2个上升沿，EX阶段输出在第3拍稳定
    // 因此第 i 条指令的 EX 结果在时钟第 (3+i) 拍采样（释放复位后从 cycle 1 计）
    //
    //  Cycle  1: rst 释放，PC=0x8000_0000，IROM 取出 instr[0]（ADDI x1,x0,10）
    //  Cycle  2: IF/ID 锁存 instr[0]
    //  Cycle  3: ID/EX 锁存 instr[0] 的译码结果
    //  此后：EX 阶段组合逻辑立刻输出 alu_result（无寄存器延迟）
    //         → 在 Cycle 3 的时钟上升沿后，EX 结果对 instr[0] 有效

    int cycle_cnt;

    initial begin
        $display("========================================");
        $display(" Pipeline IF->ID->EX Integration Test");
        $display("========================================");

        // 复位 3 拍
        rst = 1;
        repeat(3) @(posedge clk);
        #1; // 让信号稳定
        rst = 0;

        cycle_cnt = 0;

        // 等待 instr[0] (ADDI x1,x0,10) 到达 EX 阶段
        // 时序分析：
        //   rst=0 后 clk↑1：if_id_reg 锁存 instr[0]
        //   rst=0 后 clk↑2：id_ex_reg 锁存 instr[0] 译码结果，EX 组合输出立即有效
        // 因此在第 2 个上升沿后 #1 采样即可
        @(posedge clk); #1;
        @(posedge clk); #1; // instr[0] 进入 EX，采样有效

        $display("\n--- Cycle 2: ADDI x1, x0, 10 in EX ---");
        // rs1_val=0 (x0), imm=10 → ALU ADD → 10
        check_ex("ADDI x1,x0,10  (0+10=10)",
                 ex_instr_o, ex_alu_result, 32'd10);

        @(posedge clk); #1; // instr[1] 进入 EX
        $display("\n--- Cycle 3: ADDI x2, x0, 20 in EX ---");
        check_ex("ADDI x2,x0,20  (0+20=20)",
                 ex_instr_o, ex_alu_result, 32'd20);

        @(posedge clk); #1; // instr[2] 进入 EX
        $display("\n--- Cycle 4: LUI x1, 1 in EX ---");
        // LUI: alu_b = imm = 0x1000, alu_op = ALU_LUI → passthru → 0x1000
        check_ex("LUI x1,1  (imm=0x1000)",
                 ex_instr_o, ex_alu_result, 32'h0000_1000);

        @(posedge clk); #1; // instr[3] 进入 EX
        $display("\n--- Cycle 5: ADDI x4, x0, -1 in EX ---");
        // 0 + (-1) = 0xFFFFFFFF
        check_ex("ADDI x4,x0,-1  (0+(-1)=0xFFFFFFFF)",
                 ex_instr_o, ex_alu_result, 32'hFFFF_FFFF);

        @(posedge clk); #1; // instr[4] AUIPC x5, 1 进入 EX
        $display("\n--- Cycle 6: AUIPC x5, 1 in EX ---");
        // AUIPC: ALU = PC + imm  PC=0x8000_0010, imm=0x1000 → 0x8000_1010
        check_ex("AUIPC x5,1  (PC=0x80000010 + 0x1000)",
                 ex_instr_o, ex_alu_result, 32'h8000_1010);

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

    // -------------------------------------------------------------------------
    // 波形导出（可选）
    // -------------------------------------------------------------------------
    initial begin
        $dumpfile("tb_pipeline_if_id_ex.vcd");
        $dumpvars(0, tb_pipeline_if_id_ex);
    end

endmodule
