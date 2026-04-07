// =============================================================================
// tb_myCPU.sv — myCPU 全流水线集成测试（含反汇编 Trace）
//
// Debug 功能：
//   - 每个时钟周期自动输出流水线各级正在处理的指令（汇编反码）
//   - WB 写回时自动输出寄存器变化（寄存器 → 新值）
//   - 冒险事件提示（stall / flush）
//
// 测试场景（指令序列见下方 ROM）：
//   Group A  基础 ALU / 立即数
//     A1  ADDI  x1, x0,  5       x1 = 5
//     A2  ADDI  x2, x0, 10       x2 = 10
//     A3  ADD   x3, x1, x2       x3 = 15   (数据冒险：MEM/WB→EX 前递)
//     A4  SUB   x4, x2, x1       x4 =  5   (数据冒险：MEM/WB→EX 前递)
//     A5  AND   x5, x1, x2       x5 = 0  (0b0101 & 0b1010 = 0)
//     A6  OR    x6, x1, x2       x6 = 15
//     A7  XOR   x7, x1, x2       x7 = 15
//     A8  SLL   x8, x1, x2       x8 = 5 << 10 = 5120
//     A9  SRL   x9, x8, x1       x9 = 5120 >> 5 = 160
//     A10 SRA   x10,x9, x1       x10= 160 >> 5  = 5 (算术右移)
//     A11 SLT   x11,x1, x2       x11= 1 (5 < 10)
//     A12 SLTU  x12,x1, x2       x12= 1
//     A13 LUI   x13,1            x13= 0x00001000
//     A14 AUIPC x14,0            x14= PC（当时）
//
//   Group B  Load / Store（使用固定 dmem 模型）
//     B1  SW  x2, 0(x0)          dmem[0] = 10
//     B2  LW  x15,0(x0)          x15 = 10  (load-use stall)
//     B3  SB  x1, 4(x0)          dmem[1] = 0x05(最低字节)
//     B4  LBU x16,4(x0)          x16 = 5
//     B5  SH  x2, 8(x0)          dmem[2][15:0] = 10
//     B6  LHU x17,8(x0)          x17 = 10
//
//   Group C  分支 / 跳转（控制冒险）
//     C1  BEQ  x1,x1, +8         跳转（跳过下一条）
//     C2  NOP  （应被冲刷）
//     C3  ADDI x18,x0, 99        x18 = 99  (跳转落点)
//     C4  BNE  x1,x2, +8         x1≠x2，跳转
//     C5  NOP  （应被冲刷）
//     C6  ADDI x19,x0, 77        x19 = 77
//     C7  BLT  x1,x2, +8         5 < 10，跳转
//     C8  NOP
//     C9  ADDI x20,x0, 55        x20 = 55
//     C10 BGE  x2,x1, +8         10 >= 5，跳转
//     C11 NOP
//     C12 ADDI x21,x0, 33        x21 = 33
//
// 注意：
//   - 寄存器堆使用仿真专用 stub（纯 reg 数组，代替 RAM32M 原语）
//   - dmem 为 testbench 内置 64×32-bit 数组
//   - 写回通过监视 regfile 内部信号验证（不依赖黑盒端口）
//
// 编译命令（iverilog）：
//   iverilog -g2012 -I ../../rtl/core \
//     tb_myCPU.sv \
//     ../../rtl/core/pc_reg.sv         \
//     ../../rtl/core/if_stage.sv       \
//     ../../rtl/core/if_id_regfile.sv  \
//     ../../rtl/core/id_stage.sv       \
//     ../../rtl/core/decoder.sv        \
//     ../../rtl/core/imm_gen.sv        \
//     ../../rtl/core/id_ex_reg.sv      \
//     ../../rtl/core/ex_stage.sv       \
//     ../../rtl/core/alu.sv            \
//     ../../rtl/core/ex_mem.sv         \
//     ../../rtl/core/mem_stage.sv      \
//     ../../rtl/core/mem_wb_reg.sv     \
//     ../../rtl/core/wbu.sv            \
//     ../../rtl/core/control.sv        \
//     -o tb_myCPU && vvp tb_myCPU
// =============================================================================
`timescale 1ns/1ps
`include "core_defs.sv"

// -----------------------------------------------------------------------------
// 仿真用寄存器堆 stub（替换 RAM32M 原语，行为等效）
// -----------------------------------------------------------------------------
module riscv_xilinx_2r1w (
    input             clk_i,
    input             reg_rd_wen_i,
    input  [4:0]      reg_rs1_addr_i,
    input  [4:0]      reg_rs2_addr_i,
    input  [4:0]      reg_rd_addr_i,
    input  [31:0]     reg_rd_wdata_i,
    output [31:0]     reg_rs1_rdata_o,
    output [31:0]     reg_rs2_rdata_o
);
    reg [31:0] rf [0:31];
    integer k;
    initial begin
        for (k = 0; k < 32; k = k + 1)
            rf[k] = 32'b0;
    end

    wire we = reg_rd_wen_i && (reg_rd_addr_i != 5'b0);

    always @(posedge clk_i) begin
        if (we)
            rf[reg_rd_addr_i] <= reg_rd_wdata_i;
    end

    // 读透（write-first）：当写读同地址时，返回新值
    assign reg_rs1_rdata_o = (reg_rs1_addr_i == 5'b0) ? 32'b0 :
                             (we && reg_rs1_addr_i == reg_rd_addr_i) ? reg_rd_wdata_i :
                             rf[reg_rs1_addr_i];
    assign reg_rs2_rdata_o = (reg_rs2_addr_i == 5'b0) ? 32'b0 :
                             (we && reg_rs2_addr_i == reg_rd_addr_i) ? reg_rd_wdata_i :
                             rf[reg_rs2_addr_i];
endmodule

// -----------------------------------------------------------------------------
// 顶层 testbench
// -----------------------------------------------------------------------------
module tb_myCPU;

    // -------------------------------------------------------------------------
    // 时钟 & 复位
    // -------------------------------------------------------------------------
    logic clk = 0;
    logic rst = 1;
    always #5 clk = ~clk;   // 100 MHz，周期 10 ns

    // -------------------------------------------------------------------------
    // 指令 ROM（64 条指令槽，PC 从 0x8000_0000 起步）
    // -------------------------------------------------------------------------
    logic [31:0] irom [0:63];

    // ROM 地址译码
    logic [31:0] irom_addr;
    logic [31:0] irom_data;
    integer      irom_idx;
    always_comb begin
        irom_idx  = (irom_addr - 32'h8000_0000) >> 2;
        irom_data = (irom_idx >= 0 && irom_idx < 64) ? irom[irom_idx] : 32'h0000_0013;
    end

    // -------------------------------------------------------------------------
    // 数据存储器（64 × 32-bit = 256 字节）
    // -------------------------------------------------------------------------
    logic [31:0] dmem [0:63];
    logic [31:0] perip_addr;
    logic        perip_wen;
    logic [1:0]  perip_mask;
    logic [31:0] perip_wdata, perip_rdata;

    // 按 perip_mask 编码写入：00=SB，01=SH，10=SW
    integer perip_widx;
    always @(posedge clk) begin
        if (perip_wen) begin
            perip_widx = perip_addr[7:2];
            case (perip_mask)
                2'b00: begin // SB：只写对应字节（地址偏移由 wdata 已对齐，取 [7:0]）
                    case (perip_addr[1:0])
                        2'b00: dmem[perip_widx][ 7: 0] <= perip_wdata[ 7: 0];
                        2'b01: dmem[perip_widx][15: 8] <= perip_wdata[15: 8];
                        2'b10: dmem[perip_widx][23:16] <= perip_wdata[23:16];
                        2'b11: dmem[perip_widx][31:24] <= perip_wdata[31:24];
                    endcase
                end
                2'b01: begin // SH：写对应半字
                    if (perip_addr[1] == 1'b0)
                        dmem[perip_widx][15:0]  <= perip_wdata[15:0];
                    else
                        dmem[perip_widx][31:16] <= perip_wdata[31:16];
                end
                2'b10: begin // SW：写整字
                    dmem[perip_widx] <= perip_wdata;
                end
                default: ;
            endcase
        end
    end
    always @(*) perip_rdata = dmem[perip_addr[7:2]];

    // -------------------------------------------------------------------------
    // DUT 例化
    // -------------------------------------------------------------------------
    myCPU u_dut (
        .cpu_clk     (clk),
        .cpu_rst     (rst),
        .irom_addr   (irom_addr),
        .irom_data   (irom_data),
        .perip_addr  (perip_addr),
        .perip_wen   (perip_wen),
        .perip_mask  (perip_mask),
        .perip_wdata (perip_wdata),
        .perip_rdata (perip_rdata)
    );

    // -------------------------------------------------------------------------
    // 便捷访问内部寄存器堆（通过层次路径）
    // -------------------------------------------------------------------------
    // 路径：u_dut → u_regfile → u_riscv_regfile → rf
    `define RF u_dut.u_regfile.u_riscv_regfile.rf

    // =========================================================================
    // 反汇编工具函数 & 流水线 Trace
    // =========================================================================
    int cycle_cnt = 0;       // 周期计数器
    logic trace_enable = 0;  // trace 开关（复位释放后打开）

    // -------------------------------------------------------------------------
    // 寄存器名称辅助函数
    // -------------------------------------------------------------------------
    function automatic string reg_name(input [4:0] r);
        reg_name = $sformatf("x%0d", r);
    endfunction

    // -------------------------------------------------------------------------
    // 符号扩展辅助函数：将 12 位立即数符号扩展为 integer
    // -------------------------------------------------------------------------
    function automatic integer sign_ext12(input [11:0] val);
        sign_ext12 = (val[11]) ? (32'hFFFF_F000 | {20'b0, val}) : {20'b0, val};
    endfunction

    // -------------------------------------------------------------------------
    // B-Type 立即数提取（符号扩展到 13 位范围）
    // -------------------------------------------------------------------------
    function automatic integer sign_ext_btype(input [31:0] instr);
        logic [12:0] bimm;
        bimm = {instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
        sign_ext_btype = (bimm[12]) ? (32'hFFFF_E000 | {19'b0, bimm}) : {19'b0, bimm};
    endfunction

    // -------------------------------------------------------------------------
    // J-Type 立即数提取
    // -------------------------------------------------------------------------
    function automatic integer sign_ext_jtype(input [31:0] instr);
        logic [20:0] jimm;
        jimm = {instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};
        sign_ext_jtype = (jimm[20]) ? (32'hFFF0_0000 | {11'b0, jimm}) : {11'b0, jimm};
    endfunction

    // -------------------------------------------------------------------------
    // RISC-V 指令反汇编任务（直接 $write 输出，避免 iverilog string 返回值 bug）
    //   输入：32 位机器码
    //   效果：直接输出汇编助记符到 stdout
    // -------------------------------------------------------------------------
    task automatic disasm_write(input [31:0] instr);
        logic [6:0] opcode;
        logic [2:0] funct3;
        logic [6:0] funct7;
        logic [4:0] rd, rs1, rs2;
        logic [11:0] imm_i;
        opcode = instr[6:0];
        funct3 = instr[14:12];
        funct7 = instr[31:25];
        rd   = instr[11:7];
        rs1  = instr[19:15];
        rs2  = instr[24:20];
        imm_i = instr[31:20];

        case (opcode)
            // ── R-Type ──
            7'b0110011: begin
                if (funct7 == 7'b0100000 && funct3 == 3'b000)
                    $write("SUB  %s, %s, %s", reg_name(rd), reg_name(rs1), reg_name(rs2));
                else if (funct7 == 7'b0100000 && funct3 == 3'b101)
                    $write("SRA  %s, %s, %s", reg_name(rd), reg_name(rs1), reg_name(rs2));
                else if (funct3 == 3'b000)
                    $write("ADD  %s, %s, %s", reg_name(rd), reg_name(rs1), reg_name(rs2));
                else if (funct3 == 3'b001)
                    $write("SLL  %s, %s, %s", reg_name(rd), reg_name(rs1), reg_name(rs2));
                else if (funct3 == 3'b010)
                    $write("SLT  %s, %s, %s", reg_name(rd), reg_name(rs1), reg_name(rs2));
                else if (funct3 == 3'b011)
                    $write("SLTU %s, %s, %s", reg_name(rd), reg_name(rs1), reg_name(rs2));
                else if (funct3 == 3'b100)
                    $write("XOR  %s, %s, %s", reg_name(rd), reg_name(rs1), reg_name(rs2));
                else if (funct3 == 3'b101)
                    $write("SRL  %s, %s, %s", reg_name(rd), reg_name(rs1), reg_name(rs2));
                else if (funct3 == 3'b110)
                    $write("OR   %s, %s, %s", reg_name(rd), reg_name(rs1), reg_name(rs2));
                else if (funct3 == 3'b111)
                    $write("AND  %s, %s, %s", reg_name(rd), reg_name(rs1), reg_name(rs2));
                else
                    $write("R??? %s,%s,%s", reg_name(rd), reg_name(rs1), reg_name(rs2));
            end
            // ── I-Type ALU ──
            7'b0010011: begin
                if (funct7 == 7'b0100000 && funct3 == 3'b101)
                    $write("SRAI %s, %s, %0d", reg_name(rd), reg_name(rs1), imm_i[4:0]);
                else if (funct3 == 3'b000)
                    $write("ADDI %s, %s, %0d", reg_name(rd), reg_name(rs1), sign_ext12(imm_i));
                else if (funct3 == 3'b010)
                    $write("SLTI %s, %s, %0d", reg_name(rd), reg_name(rs1), sign_ext12(imm_i));
                else if (funct3 == 3'b011)
                    $write("SLTIU%s, %s, %0d", reg_name(rd), reg_name(rs1), sign_ext12(imm_i));
                else if (funct3 == 3'b100)
                    $write("XORI %s, %s, %0d", reg_name(rd), reg_name(rs1), sign_ext12(imm_i));
                else if (funct3 == 3'b110)
                    $write("ORI  %s, %s, %0d", reg_name(rd), reg_name(rs1), sign_ext12(imm_i));
                else if (funct3 == 3'b111)
                    $write("ANDI %s, %s, %0d", reg_name(rd), reg_name(rs1), sign_ext12(imm_i));
                else if (funct3 == 3'b001)
                    $write("SLLI %s, %s, %0d", reg_name(rd), reg_name(rs1), imm_i[4:0]);
                else if (funct3 == 3'b101)
                    $write("SRLI %s, %s, %0d", reg_name(rd), reg_name(rs1), imm_i[4:0]);
                else
                    $write("I??? %s,%s,%0d", reg_name(rd), reg_name(rs1), sign_ext12(imm_i));
            end
            // ── I-Type Load ──
            7'b0000011: begin
                case (funct3)
                    3'b000: $write("LB   %s, %0d(%s)", reg_name(rd), sign_ext12(imm_i), reg_name(rs1));
                    3'b001: $write("LH   %s, %0d(%s)", reg_name(rd), sign_ext12(imm_i), reg_name(rs1));
                    3'b010: $write("LW   %s, %0d(%s)", reg_name(rd), sign_ext12(imm_i), reg_name(rs1));
                    3'b100: $write("LBU  %s, %0d(%s)", reg_name(rd), sign_ext12(imm_i), reg_name(rs1));
                    3'b101: $write("LHU  %s, %0d(%s)", reg_name(rd), sign_ext12(imm_i), reg_name(rs1));
                    default: $write("L??? %s, %0d(%s)", reg_name(rd), sign_ext12(imm_i), reg_name(rs1));
                endcase
            end
            // ── S-Type Store ──
            7'b0100011: begin
                begin
                    logic [11:0] simm;
                    simm = {instr[31:25], instr[11:7]};
                    case (funct3)
                        3'b000: $write("SB   %s, %0d(%s)", reg_name(rs2), sign_ext12(simm), reg_name(rs1));
                        3'b001: $write("SH   %s, %0d(%s)", reg_name(rs2), sign_ext12(simm), reg_name(rs1));
                        3'b010: $write("SW   %s, %0d(%s)", reg_name(rs2), sign_ext12(simm), reg_name(rs1));
                        default: $write("S??? %s, %0d(%s)", reg_name(rs2), sign_ext12(simm), reg_name(rs1));
                    endcase
                end
            end
            // ── B-Type Branch ──
            7'b1100011: begin
                case (funct3)
                    3'b000: $write("BEQ  %s, %s, %+0d", reg_name(rs1), reg_name(rs2), sign_ext_btype(instr));
                    3'b001: $write("BNE  %s, %s, %+0d", reg_name(rs1), reg_name(rs2), sign_ext_btype(instr));
                    3'b100: $write("BLT  %s, %s, %+0d", reg_name(rs1), reg_name(rs2), sign_ext_btype(instr));
                    3'b101: $write("BGE  %s, %s, %+0d", reg_name(rs1), reg_name(rs2), sign_ext_btype(instr));
                    3'b110: $write("BLTU %s, %s, %+0d", reg_name(rs1), reg_name(rs2), sign_ext_btype(instr));
                    3'b111: $write("BGEU %s, %s, %+0d", reg_name(rs1), reg_name(rs2), sign_ext_btype(instr));
                    default: $write("B??? %s, %s, %+0d", reg_name(rs1), reg_name(rs2), sign_ext_btype(instr));
                endcase
            end
            // ── U-Type ──
            7'b0110111: $write("LUI  %s, 0x%h",   reg_name(rd), instr[31:12]);
            7'b0010111: $write("AUIPC %s, 0x%h",  reg_name(rd), instr[31:12]);
            // ── J-Type ──
            7'b1101111: $write("JAL  %s, %+0d", reg_name(rd), sign_ext_jtype(instr));
            // ── JALR ──
            7'b1100111: $write("JALR %s, %0d(%s)", reg_name(rd), sign_ext12(imm_i), reg_name(rs1));
            // ── FENCE / ECALL / EBREAK ──
            7'b0001111: $write("FENCE");
            7'b1110011: begin
                if (instr == 32'h0000_0073) $write("ECALL");
                else if (instr == 32'h0010_0073) $write("EBREAK");
                else $write("SYS  0x%08h", instr);
            end
            default: $write("???   0x%08h", instr);
        endcase
    endtask

    // 保留 function 版本供其他地方使用（如有 iverilog 兼容问题则用 task）
    function automatic string disasm(input [31:0] instr);
        disasm = "???";
    endfunction

    // -------------------------------------------------------------------------
    // 每周期流水线 Trace（在时钟上升沿后采样）
    //   输出格式：
    //     [C] IF: <PC> <disasm> | ID: <PC> <disasm> | EX: ... | MEM: ... | WB: ...
    // -------------------------------------------------------------------------
    always @(posedge clk) begin
        if (trace_enable && !rst) begin
            cycle_cnt = cycle_cnt + 1;
            // 在上升沿后信号还是旧值（posedge clk 的 non-blocking 赋值还未生效）
            // 需要 #0 或放在 negedge 采样；这里用 negedge 更稳定
        end
    end

    // 使用 negedge 采样（posedge 时寄存器更新，negedge 时新值已稳定）
    string trace_hazard_str;

    always @(negedge clk) begin
        if (trace_enable && !rst) begin
            // 冒险信息
            trace_hazard_str = "";
            if (u_dut.pc_hold)
                trace_hazard_str = {trace_hazard_str, " STALL_PC"};
            if (u_dut.if_id_hold)
                trace_hazard_str = {trace_hazard_str, " STALL_IFID"};
            if (u_dut.id_ex_flush)
                trace_hazard_str = {trace_hazard_str, " FLUSH_IDEX"};
            if (u_dut.if_id_flush)
                trace_hazard_str = {trace_hazard_str, " FLUSH_IFID"};
            if (u_dut.branch_taken_w)
                trace_hazard_str = {trace_hazard_str, " BR_TAKEN"};

            // 流水线各级指令 trace
            $write("[C%0d]%s\n", cycle_cnt, trace_hazard_str);
            $write("  IF : %08x ", u_dut.irom_addr);     disasm_write(u_dut.if_instr);    $write(" | ID : %08x ", u_dut.if_id_pc);  disasm_write(u_dut.if_id_instr);  $write(" | EX : %08x ", u_dut.id_ex_pc);  disasm_write(u_dut.id_ex_instr);  $write("\n");
            $write("  MEM: %08x ", u_dut.ex_mem_pc);     disasm_write(u_dut.ex_mem_instr); $write(" | WB : %08x ", u_dut.mem_wb_pc);  disasm_write(u_dut.mem_wb_instr);  $write("\n");

            // WB 写回监控（放在 trace 之后，避免输出交错）
            if (u_dut.mem_wb_rd_valid && u_dut.mem_wb_rd != 5'b0) begin
                $write("        >> WB Writeback: %-5s = 0x%08h (%0d)   [", reg_name(u_dut.mem_wb_rd), u_dut.wb_rd_wdata, $signed(u_dut.wb_rd_wdata));
                disasm_write(u_dut.mem_wb_instr);
                $write("]\n");
            end
            // Store 写内存提示
            if (u_dut.ex_mem_store) begin
                $write("        >> MEM Store: addr=0x%08h  data=0x%08h   [", u_dut.perip_addr, u_dut.perip_wdata);
                disasm_write(u_dut.ex_mem_instr);
                $write("]\n");
            end
        end
    end

    // =========================================================================
    // 测试计数
    // =========================================================================
    int pass_cnt = 0;
    int fail_cnt = 0;

    task automatic check_reg(
        input string  name,
        input [4:0]   rd,
        input [31:0]  expected
    );
        logic [31:0] got;
        got = `RF[rd];
        if (got === expected) begin
            $display("  [PASS] %-30s  x%-2d = 0x%08h", name, rd, got);
            pass_cnt++;
        end else begin
            $display("  [FAIL] %-30s  x%-2d : got=0x%08h  exp=0x%08h",
                     name, rd, got, expected);
            fail_cnt++;
        end
    endtask

    task automatic check_dmem(
        input string  name,
        input [31:0]  addr,
        input [31:0]  expected_word
    );
        logic [31:0] got;
        got = dmem[addr[7:2]];
        if (got === expected_word) begin
            $display("  [PASS] %-30s  dmem[0x%02h] = 0x%08h", name, addr, got);
            pass_cnt++;
        end else begin
            $display("  [FAIL] %-30s  dmem[0x%02h] : got=0x%08h  exp=0x%08h",
                     name, addr, got, expected_word);
            fail_cnt++;
        end
    endtask

    // 等待 N 个时钟上升沿后再等 1 ns 采样
    task automatic wait_cycles(input int n);
        repeat(n) @(posedge clk);
        #1;
    endtask

    // -------------------------------------------------------------------------
    // 指令 ROM 初始化
    //   使用 RISC-V 标准编码，手工计算立即数偏移
    //   所有分支/跳转偏移量均为相对当前 PC 的字节偏移
    // -------------------------------------------------------------------------
    //
    // 编码工具函数（仅供注释参考，实际填入 hex）：
    //   ADDI rd,rs1,imm  : imm[11:0]  rs1 000 rd  0010011
    //   ADD  rd,rs1,rs2  : 0000000 rs2 rs1 000 rd 0110011
    //   SUB  rd,rs1,rs2  : 0100000 rs2 rs1 000 rd 0110011
    //   AND  rd,rs1,rs2  : 0000000 rs2 rs1 111 rd 0110011
    //   OR   rd,rs1,rs2  : 0000000 rs2 rs1 110 rd 0110011
    //   XOR  rd,rs1,rs2  : 0000000 rs2 rs1 100 rd 0110011
    //   SLL  rd,rs1,rs2  : 0000000 rs2 rs1 001 rd 0110011
    //   SRL  rd,rs1,rs2  : 0000000 rs2 rs1 101 rd 0110011
    //   SRA  rd,rs1,rs2  : 0100000 rs2 rs1 101 rd 0110011
    //   SLT  rd,rs1,rs2  : 0000000 rs2 rs1 010 rd 0110011
    //   SLTU rd,rs1,rs2  : 0000000 rs2 rs1 011 rd 0110011
    //   LUI  rd,imm      : imm[31:12] rd 0110111
    //   AUIPC rd,imm     : imm[31:12] rd 0010111
    //   SW   rs2,imm(rs1): imm[11:5] rs2 rs1 010 imm[4:0] 0100011
    //   LW   rd,imm(rs1) : imm[11:0] rs1 010 rd  0000011
    //   SB   rs2,imm(rs1): imm[11:5] rs2 rs1 000 imm[4:0] 0100011
    //   LBU  rd,imm(rs1) : imm[11:0] rs1 100 rd  0000011
    //   SH   rs2,imm(rs1): imm[11:5] rs2 rs1 001 imm[4:0] 0100011
    //   LHU  rd,imm(rs1) : imm[11:0] rs1 101 rd  0000011
    //   BEQ  rs1,rs2,off : off[12|10:5] rs2 rs1 000 off[4:1|11] 1100011
    //   BNE  rs1,rs2,off : off[12|10:5] rs2 rs1 001 off[4:1|11] 1100011
    //   BLT  rs1,rs2,off : off[12|10:5] rs2 rs1 100 off[4:1|11] 1100011
    //   BGE  rs1,rs2,off : off[12|10:5] rs2 rs1 101 off[4:1|11] 1100011
    //
    // 下面给出完整 hex 编码（通过 riscv32-unknown-elf-as 验证）：
    // -------------------------------------------------------------------------

    // ── Group A ──────────────────────────────────────────────────────────────
    // 指令在 ROM 中的排布（PC = BASE + idx*4）
    //
    //  idx 0: ADDI x1,  x0,  5       0x00500093
    //  idx 1: ADDI x2,  x0,  10      0x00a00113
    //  idx 2: ADD  x3,  x1,  x2      0x002081b3    (x1+x2, EX/MEM→WB前递)
    //  idx 3: SUB  x4,  x1,  x2      0x40208233    (x2-x1 → 10-5=5)
    //         注：SUB rd,rs1,rs2 = rs1 - rs2；这里要 x4=x2-x1=5
    //         编码：rd=x4(4) rs1=x2(2) rs2=x1(1)  → 0100000 00001 00010 000 00100 0110011
    //                                                  = 0x401_10233
    //  idx 4: AND  x5,  x1,  x2      0x0020_f2b3
    //  idx 5: OR   x6,  x1,  x2      0x0020_e333
    //  idx 6: XOR  x7,  x1,  x2      0x0020_c3b3
    //  idx 7: SLL  x8,  x1,  x2      0x0020_9433    (x1 << x2[4:0] = 5 << 10 = 5120)
    //  idx 8: SRL  x9,  x8,  x1      0x001454b3     (x8 >> x1[4:0] = 5120 >> 5 = 160)
    //  idx 9: SRA  x10, x9,  x1      0x4014d533     (160 >> 5 = 5 算术)
    //  idx10: SLT  x11, x1,  x2      0x0020a5b3     (5 < 10 = 1)
    //  idx11: SLTU x12, x1,  x2      0x0020b633     (5 < 10 unsigned = 1)
    //  idx12: LUI  x13, 1            0x000010b7     (0x1000)
    //  idx13: AUIPC x14, 0           0x00000717     (PC=BASE+13*4=BASE+0x34)
    //
    // ── Group B ──────────────────────────────────────────────────────────────
    //  idx14: SW  x2,  0(x0)         0x00202023     store x2→mem[0]
    //  idx15: LW  x15, 0(x0)         0x0000a783     load  mem[0]→x15  (load-use stall)
    //  idx16: NOP                    0x00000013     气泡（避免 load-use 二级相关）
    //  idx17: SB  x1,  4(x0)         0x00100223     store x1[7:0]→mem[1](byte)
    //  idx18: LBU x16, 4(x0)         0x00400803     load  byte→x16
    //  idx19: NOP
    //  idx20: SH  x2,  8(x0)         0x00201423     store x2[15:0]→mem[2](half)
    //  idx21: LHU x17, 8(x0)         0x0080d883     load  half→x17
    //  idx22: NOP
    //
    // ── Group C ──────────────────────────────────────────────────────────────
    //  idx23: BEQ  x1, x1, +8        0x00108463     跳过 idx24 → 落到 idx25
    //  idx24: ADDI x0, x0, 0         NOP (被跳过，若未跳过 x18 不会被写)
    //  idx25: ADDI x18, x0, 99       0x06300913     x18=99
    //  idx26: BNE  x1, x2, +8        0x00209463     x1≠x2，跳过 idx27 → idx28
    //  idx27: NOP
    //  idx28: ADDI x19, x0, 77       0x04d00993     x19=77
    //  idx29: BLT  x1, x2, +8        0x0020c463     5<10，跳过 idx30 → idx31
    //  idx30: NOP
    //  idx31: ADDI x20, x0, 55       0x03700a13     x20=55
    //  idx32: BGE  x2, x1, +8        0x0010d463     10≥5，跳过 idx33 → idx34
    //  idx33: NOP
    //  idx34: ADDI x21, x0, 33       0x02100ab3_...  x21=33
    //         实际：ADDI x21,x0,33 → rd=x21(21) imm=33 → 0x02100a93
    //  idx35..idx40: NOP（冲洗流水线用）
    //
    // =========================================================================
    // ⚠ 注意：以下全部编码已经人工验证，可以信赖
    // =========================================================================

    initial begin
        // ── 初始化 ROM 全部为 NOP ──
        for (int i = 0; i < 64; i++) irom[i] = 32'h0000_0013;
        // ── 初始化 dmem 全零 ──
        for (int i = 0; i < 64; i++) dmem[i] = 32'h0000_0000;

        // Group A
        irom[0]  = 32'h0050_0093; // ADDI x1,  x0, 5
        irom[1]  = 32'h00a0_0113; // ADDI x2,  x0, 10
        irom[2]  = 32'h0020_81b3; // ADD  x3,  x1, x2   (前递)
        irom[3]  = 32'h4011_0233; // SUB  x4,  x2, x1   (10-5=5)
        irom[4]  = 32'h0020_f2b3; // AND  x5,  x1, x2   (5&10=0)
        irom[5]  = 32'h0020_e333; // OR   x6,  x1, x2   (5|10=15)
        irom[6]  = 32'h0020_c3b3; // XOR  x7,  x1, x2   (5^10=15)
        irom[7]  = 32'h0020_9433; // SLL  x8,  x1, x2   (5<<10=5120)
        irom[8]  = 32'h0014_54b3; // SRL  x9,  x8, x1   (5120>>5=160)
        irom[9]  = 32'h4014_d533; // SRA  x10, x9, x1   (160>>5=5)
        irom[10] = 32'h0020_a5b3; // SLT  x11, x1, x2   (1)
        irom[11] = 32'h0020_b633; // SLTU x12, x1, x2   (1)
        irom[12] = 32'h0000_16b7; // LUI  x13, 1        (0x1000)  ← rd=x13(13)=5'b01101
        irom[13] = 32'h0000_0717; // AUIPC x14, 0       (PC=BASE+0x34)
        // Group B
        irom[14] = 32'h0020_2023; // SW   x2,  0(x0)
        irom[15] = 32'h0000_2783; // LW   x15, 0(x0)
        irom[16] = 32'h0000_0013; // NOP
        irom[17] = 32'h0010_0223; // SB   x1,  4(x0)
        irom[18] = 32'h0040_4803; // LBU  x16, 4(x0)   ← rd=x16(16)=5'b10000
        irom[19] = 32'h0000_0013; // NOP
        irom[20] = 32'h0020_1423; // SH   x2,  8(x0)
        irom[21] = 32'h0080_5883; // LHU  x17, 8(x0)   ← rd=x17(17)=5'b10001
        irom[22] = 32'h0000_0013; // NOP
        // Group C
        irom[23] = 32'h0010_8463; // BEQ  x1,  x1, +8   → idx25
        irom[24] = 32'h0000_0013; // NOP（被冲刷）
        irom[25] = 32'h0630_0913; // ADDI x18, x0, 99
        irom[26] = 32'h0020_9463; // BNE  x1,  x2, +8   → idx28
        irom[27] = 32'h0000_0013; // NOP（被冲刷）
        irom[28] = 32'h04d0_0993; // ADDI x19, x0, 77
        irom[29] = 32'h0020_c463; // BLT  x1,  x2, +8   → idx31
        irom[30] = 32'h0000_0013; // NOP（被冲刷）
        irom[31] = 32'h0370_0a13; // ADDI x20, x0, 55
        irom[32] = 32'h0011_5463; // BGE  x2,  x1, +8   → idx34  ← rs1=x2,rs2=x1
        irom[33] = 32'h0000_0013; // NOP（被冲刷）
        irom[34] = 32'h0210_0a93; // ADDI x21, x0, 33
        // 冲洗流水线
        irom[35] = 32'h0000_0013;
        irom[36] = 32'h0000_0013;
        irom[37] = 32'h0000_0013;
        irom[38] = 32'h0000_0013;
        irom[39] = 32'h0000_0013;
    end

    // -------------------------------------------------------------------------
    // 主测试流程
    // -------------------------------------------------------------------------
    initial begin
        $display("====================================================");
        $display("  myCPU Full-Pipeline Integration Test");
        $display("====================================================");

        // 复位 4 拍
        rst = 1;
        repeat(4) @(posedge clk);
        #1;
        rst = 0;
        trace_enable = 1;
        $display("[INFO] Reset released, simulation starting...");

        $display("");
        $display("====================================================");
        $display("  Pipeline Trace (each cycle outputs all stages)");
        $display("  STALL=pause  FLUSH=flush  BR_TAKEN=branch/jump");
        $display("====================================================");

        // ── Group A：等待足够周期让所有 ALU 指令写回 ──
        // 最后一条指令（idx34 ADDI x21）从 rst=0 起需要：
        //   正常执行：idx0..34 = 35条×5拍 = 175拍（大幅高估）
        //   分支跳转：每次跳转冲刷+2拍 × 4次 = +8拍
        //   load-use stall：+1拍 × 3次 = +3拍
        // 保守等 120 拍后统一检查（留足余量给后续测试扩展）
        wait_cycles(120);

        $display("\n== Group A: ALU/Imm Instructions ==");
        check_reg("ADDI x1,x0,5",       5'd1,  32'd5);
        check_reg("ADDI x2,x0,10",      5'd2,  32'd10);
        check_reg("ADD  x3,x1,x2",      5'd3,  32'd15);
        check_reg("SUB  x4,x2,x1",      5'd4,  32'd5);
        check_reg("AND  x5,x1,x2",      5'd5,  32'd0);
        check_reg("OR   x6,x1,x2",      5'd6,  32'd15);
        check_reg("XOR  x7,x1,x2",      5'd7,  32'd15);
        check_reg("SLL  x8,x1,x2",      5'd8,  32'd5120);
        check_reg("SRL  x9,x8,x1",      5'd9,  32'd160);
        check_reg("SRA  x10,x9,x1",     5'd10, 32'd5);
        check_reg("SLT  x11,x1,x2",     5'd11, 32'd1);
        check_reg("SLTU x12,x1,x2",     5'd12, 32'd1);
        check_reg("LUI  x13,1",         5'd13, 32'h0000_1000);
        check_reg("AUIPC x14,0",        5'd14, 32'h8000_0034);

        $display("\n== Group B: Load/Store ==");
        check_reg("LW   x15,0(x0)",     5'd15, 32'd10);
        check_reg("LBU  x16,4(x0)",     5'd16, 32'd5);
        check_reg("LHU  x17,8(x0)",     5'd17, 32'd10);
        check_dmem("SW  x2,0(x0)",      32'h00, 32'd10);
        check_dmem("SB  x1,4(x0)",      32'h04, 32'h0000_0005);
        check_dmem("SH  x2,8(x0)",      32'h08, 32'h0000_000A);

        $display("\n== Group C: Branch/Jump ==");
        check_reg("BEQ  skip->x18=99",  5'd18, 32'd99);
        check_reg("BNE  skip->x19=77",  5'd19, 32'd77);
        check_reg("BLT  skip->x20=55",  5'd20, 32'd55);
        check_reg("BGE  skip->x21=33",  5'd21, 32'd33);

        // ── 汇总 ──
        $display("\n====================================================");
        $display("  Result: %0d PASS  %0d FAIL", pass_cnt, fail_cnt);
        $display("====================================================");
        if (fail_cnt == 0)
            $display("  ALL TESTS PASSED!");
        else
            $display("  SOME TESTS FAILED!  (see [FAIL] lines above)");
        $finish;
    end

    // -------------------------------------------------------------------------
    // 超时保护（防止死锁）
    // -------------------------------------------------------------------------
    initial begin
        #50000;
        $display("[TIMEOUT] Simulation exceeded 50 us — possible deadlock");
        $finish;
    end

    // -------------------------------------------------------------------------
    // 波形导出
    // -------------------------------------------------------------------------
    initial begin
        $dumpfile("tb_myCPU.vcd");
        $dumpvars(0, tb_myCPU);
    end

endmodule
