// =============================================================================
// soc_top_tb.v — 五级流水线 SOC 测试
//
// 测试内容：
//   Group A  基础 ALU / 立即数
//   Group B  Load / Store
//   Group C  分支 / 跳转
//   数据冒险 & 控制冒险
//
// 编译：
//   iverilog -g2012 -o tb_soc soc_top_tb.v soc_top.v IROM.v DRAM.v riscv_xilinx_2r1w_sim.v ../rtl/core/*.sv ../top/myCPU.sv
//   vvp tb_soc
// =============================================================================
`timescale 1ns/1ps

module tb_soc;

    // 时钟 & 复位
    logic clk = 0;
    logic rst = 1;
    always #5 clk = ~clk;   // 100 MHz

    // SOC 实例
    soc_top u_soc (
        .cpu_clk (clk),
        .cpu_rst (rst)
    );

    // 访问 CPU 内部信号
    `define CPU u_soc.u_cpu

    // 访问寄存器堆
    `define RF u_soc.u_cpu.u_regfile.u_riscv_regfile.rf

    // 测试计数
    int pass_cnt = 0;
    int fail_cnt = 0;

    // 等待 N 个周期
    task automatic wait_cycles(input int n);
        repeat(n) @(posedge clk);
        #1;
    endtask

    // 检查寄存器值
    task automatic check_reg(string name, [4:0] rd, [31:0] expected);
        if (`RF[rd] === expected) begin
            $display("  [PASS] %-20s x%02d = 0x%08h", name, rd, `RF[rd]);
            pass_cnt++;
        end else begin
            $display("  [FAIL] %-20s x%02d : got=0x%08h  exp=0x%08h",
                     name, rd, `RF[rd], expected);
            fail_cnt++;
        end
    endtask

    // 反汇编
    task automatic disasm(input [31:0] instr);
        logic [6:0] opcode;
        logic [2:0] funct3;
        logic [4:0] rd, rs1, rs2;
        opcode = instr[6:0];
        funct3 = instr[14:12];
        rd  = instr[11:7];
        rs1 = instr[19:15];
        rs2 = instr[24:20];

        case (opcode)
            7'b0110011: begin
                if (instr[31:25] == 7'b0100000 && funct3 == 3'b000)
                    $write("SUB  x%02d,x%02d,x%02d", rd, rs1, rs2);
                else if (funct3 == 3'b000) $write("ADD  x%02d,x%02d,x%02d", rd, rs1, rs2);
                else if (funct3 == 3'b001) $write("SLL  x%02d,x%02d,x%02d", rd, rs1, rs2);
                else if (funct3 == 3'b010) $write("SLT  x%02d,x%02d,x%02d", rd, rs1, rs2);
                else if (funct3 == 3'b100) $write("XOR  x%02d,x%02d,x%02d", rd, rs1, rs2);
                else if (funct3 == 3'b110) $write("OR   x%02d,x%02d,x%02d", rd, rs1, rs2);
                else if (funct3 == 3'b111) $write("AND  x%02d,x%02d,x%02d", rd, rs1, rs2);
                else $write("R???");
            end
            7'b0010011: begin
                if (funct3 == 3'b000) $write("ADDI x%02d,x%02d,imm", rd, rs1);
                else $write("I???");
            end
            7'b0000011: $write("LW   x%02d,imm(x%02d)", rd, rs1);
            7'b0100011: $write("SW   x%02d,imm(x%02d)", rs2, rs1);
            7'b1100011: $write("B??? x%02d,x%02d", rs1, rs2);
            7'b1101111: $write("JAL  x%02d", rd);
            default: $write("???");
        endcase
    endtask

    // 流水线 Trace
    int cycle_cnt = 0;
    always @(posedge clk) begin
        if (!rst) begin
            cycle_cnt++;
            #1;
            $write("\n[C%03d]", cycle_cnt);
            if (`CPU.pc_hold)    $write(" STALL");
            if (`CPU.if_id_flush) $write(" FLUSH");
            if (`CPU.branch_taken_w) $write(" BRANCH");

            $write("\n  IF : %08x ", `CPU.pc_curr);     disasm(`CPU.if_instr);
            $write("\n  ID : %08x ", `CPU.if_id_pc);   disasm(`CPU.if_id_instr);
            $write("\n  EX : %08x ", `CPU.id_ex_pc);   disasm(`CPU.id_ex_instr);
            $write("\n  MEM: %08x ", `CPU.ex_mem_pc);   disasm(`CPU.ex_mem_instr);
            $write("\n  WB : %08x ", `CPU.mem_wb_pc);   disasm(`CPU.mem_wb_instr);
            $write("\n");

            if (`CPU.mem_wb_rd_valid && `CPU.mem_wb_rd != 0) begin
                $write("  >> WB: x%02d = 0x%08h\n", `CPU.mem_wb_rd, `CPU.wb_rd_wdata);
            end

            // 外设访问调试（当有访存指令时）
            if (`CPU.ex_mem_load || `CPU.ex_mem_store) begin
                $write("  [PERIP] addr=0x%08x wen=%b mask=%b wdata=0x%08x rdata=0x%08x\n",
                       `CPU.perip_addr, `CPU.perip_wen, `CPU.perip_mask, `CPU.perip_wdata, `CPU.perip_rdata);
            end
        end
    end

    // 主测试
    initial begin
        $display("========================================");
        $display("  5-Stage Pipeline CPU Test");
        $display("========================================");

        // 复位
        rst = 1;
        wait_cycles(5);
        rst = 0;
        $display("\n[INFO] Reset released, starting test...\n");

        // 等待指令执行完毕（约 150 周期）
        wait_cycles(150);

        // 检查结果
        $display("\n========================================");
        $display("  Checking Results");
        $display("========================================");

        // Group A: ALU
        $display("\n-- Group A: ALU Instructions --");
        check_reg("ADDI x1,x0,5",       1,  32'd5);
        check_reg("ADDI x2,x0,10",      2,  32'd10);
        check_reg("ADD  x3,x1,x2",     3,  32'd15);
        check_reg("SUB  x4,x2,x1",     4,  32'd5);
        check_reg("AND  x5,x1,x2",     5,  32'd0);
        check_reg("OR   x6,x1,x2",     6,  32'd15);
        check_reg("XOR  x7,x1,x2",     7,  32'd15);
        check_reg("SLL  x8,x1,x2",     8,  32'd5120);
        check_reg("SRL  x9,x8,x1",     9,  32'd160);
        check_reg("SRA  x10,x9,x1",   10,  32'd5);
        check_reg("SLT  x11,x1,x2",   11,  32'd1);
        check_reg("SLTU x12,x1,x2",   12,  32'd1);
        check_reg("LUI  x13,1",       13,  32'h00001000);
        check_reg("AUIPC x14,0",      14,  32'h80000034);

        // Group B: Load/Store
        $display("\n-- Group B: Load/Store --");
        check_reg("LW   x15,0(x0)",   15,  32'd10);
        check_reg("LBU  x16,4(x0)",   16,  32'd5);
        check_reg("LHU  x17,8(x0)",   17,  32'd10);

        // Group C: Branch
        $display("\n-- Group C: Branch/Jump --");
        check_reg("BEQ  -> x18=99",   18,  32'd99);
        check_reg("BNE  -> x19=77",   19,  32'd77);
        check_reg("BLT  -> x20=55",   20,  32'd55);
        check_reg("BGE  -> x21=33",   21,  32'd33);

        // 汇总
        $display("\n========================================");
        $display("  Result: %0d PASS  %0d FAIL", pass_cnt, fail_cnt);
        $display("========================================");
        if (fail_cnt == 0)
            $display("  ALL TESTS PASSED!");
        else
            $display("  SOME TESTS FAILED!");
        $finish;
    end

    // 超时保护
    initial begin
        #100000;
        $display("[TIMEOUT] Simulation exceeded 100 us");
        $finish;
    end

    // 波形导出
    initial begin
        $dumpfile("tb_soc.vcd");
        $dumpvars(0, tb_soc);
    end

endmodule
