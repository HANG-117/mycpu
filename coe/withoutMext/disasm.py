#!/usr/bin/env python3
"""
disasm.py — 纯 Python 实现的 RV32 反汇编器
支持指令集：RV32I 基础指令 + CSR 扩展 + M 扩展（MUL/DIV）

用法:
    python3 disasm.py irom.hex [--base 0x00000000] [-o output.asm]
    python3 disasm.py <in.coe>  [--base 0x00000000] [-o output.asm]

示例:
    python3 disasm.py irom.hex --base 0x80000000 -o irom.asm
    python3 disasm.py ../fpga_build/import/test_src/irom.coe --base 0x0 -o irom.asm
"""

import sys
import re
import argparse

# ============================================================
# 寄存器名称表（ABI 名）
# ============================================================
REG = [
    "zero", "ra", "sp",  "gp",  "tp",  "t0",  "t1",  "t2",
    "s0",   "s1", "a0",  "a1",  "a2",  "a3",  "a4",  "a5",
    "a6",   "a7", "s2",  "s3",  "s4",  "s5",  "s6",  "s7",
    "s8",   "s9", "s10", "s11", "t3",  "t4",  "t5",  "t6",
]

# ============================================================
# CSR 名称表（常用）
# ============================================================
CSR_NAMES = {
    0x000: "ustatus",   0x001: "fflags",    0x002: "frm",      0x003: "fcsr",
    0x004: "uie",       0x005: "utvec",
    0x040: "uscratch",  0x041: "uepc",      0x042: "ucause",   0x043: "utval",
    0x044: "uip",
    0x100: "sstatus",   0x102: "sedeleg",   0x103: "sideleg",  0x104: "sie",
    0x105: "stvec",     0x106: "scounteren",
    0x140: "sscratch",  0x141: "sepc",      0x142: "scause",   0x143: "stval",
    0x144: "sip",
    0x180: "satp",
    0x300: "mstatus",   0x301: "misa",      0x302: "medeleg",  0x303: "mideleg",
    0x304: "mie",       0x305: "mtvec",     0x306: "mcounteren",
    0x340: "mscratch",  0x341: "mepc",      0x342: "mcause",   0x343: "mtval",
    0x344: "mip",
    0xB00: "mcycle",    0xB02: "minstret",  0xB80: "mcycleh",  0xB82: "minstreth",
    0xC00: "cycle",     0xC01: "time",      0xC02: "instret",
    0xC80: "cycleh",    0xC81: "timeh",     0xC82: "instreth",
    0xF11: "mvendorid", 0xF12: "marchid",   0xF13: "mimpid",   0xF14: "mhartid",
}

def csr_name(idx):
    return CSR_NAMES.get(idx, f"csr0x{idx:03x}")

# ============================================================
# 符号扩展辅助
# ============================================================
def sext(val, bits):
    """将 val 按 bits 位进行符号扩展，返回有符号整数"""
    if val & (1 << (bits - 1)):
        val -= (1 << bits)
    return val

# ============================================================
# 立即数提取
# ============================================================
def imm_i(instr):
    return sext((instr >> 20) & 0xFFF, 12)

def imm_s(instr):
    hi = (instr >> 25) & 0x7F
    lo = (instr >> 7)  & 0x1F
    return sext((hi << 5) | lo, 12)

def imm_b(instr):
    b12  = (instr >> 31) & 1
    b11  = (instr >> 7)  & 1
    b10_5= (instr >> 25) & 0x3F
    b4_1 = (instr >> 8)  & 0xF
    val  = (b12 << 12) | (b11 << 11) | (b10_5 << 5) | (b4_1 << 1)
    return sext(val, 13)

def imm_u(instr):
    return (instr >> 12) & 0xFFFFF   # 20-bit，不做符号扩展，直接返回高20位

def imm_j(instr):
    b20    = (instr >> 31) & 1
    b10_1  = (instr >> 21) & 0x3FF
    b11    = (instr >> 20) & 1
    b19_12 = (instr >> 12) & 0xFF
    val = (b20 << 20) | (b19_12 << 12) | (b11 << 11) | (b10_1 << 1)
    return sext(val, 21)

# ============================================================
# 核心反汇编函数
# ============================================================
def disasm_one(instr: int, pc: int) -> str:
    """反汇编单条 32-bit 指令，返回字符串。未知指令返回 '???'"""
    opcode  = instr & 0x7F
    rd      = (instr >> 7)  & 0x1F
    funct3  = (instr >> 12) & 0x7
    rs1     = (instr >> 15) & 0x1F
    rs2     = (instr >> 20) & 0x1F
    funct7  = (instr >> 25) & 0x7F

    # ---- LUI / AUIPC / JAL ----
    if opcode == 0x37:   # LUI
        return f"lui     {REG[rd]}, 0x{imm_u(instr):05x}"
    if opcode == 0x17:   # AUIPC
        target = pc + (imm_u(instr) << 12)
        return f"auipc   {REG[rd]}, 0x{imm_u(instr):05x}   # pc+imm=0x{target:08x}"
    if opcode == 0x6F:   # JAL
        off = imm_j(instr)
        target = pc + off
        return f"jal     {REG[rd]}, {off:+d}   # -> 0x{target:08x}"

    # ---- JALR ----
    if opcode == 0x67 and funct3 == 0:
        return f"jalr    {REG[rd]}, {REG[rs1]}, {imm_i(instr)}"

    # ---- BRANCH ----
    if opcode == 0x63:
        off    = imm_b(instr)
        target = pc + off
        name   = {0:"beq",1:"bne",4:"blt",5:"bge",6:"bltu",7:"bgeu"}.get(funct3)
        if name:
            return f"{name:<7} {REG[rs1]}, {REG[rs2]}, {off:+d}   # -> 0x{target:08x}"

    # ---- LOAD ----
    if opcode == 0x03:
        name = {0:"lb",1:"lh",2:"lw",4:"lbu",5:"lhu"}.get(funct3)
        if name:
            return f"{name:<7} {REG[rd]}, {imm_i(instr)}({REG[rs1]})"

    # ---- STORE ----
    if opcode == 0x23:
        name = {0:"sb",1:"sh",2:"sw"}.get(funct3)
        if name:
            return f"{name:<7} {REG[rs2]}, {imm_s(instr)}({REG[rs1]})"

    # ---- OP-IMM (I 型 ALU) ----
    if opcode == 0x13:
        imm = imm_i(instr)
        shamt = (instr >> 20) & 0x1F
        f7    = funct7
        if   funct3 == 0: return f"addi    {REG[rd]}, {REG[rs1]}, {imm}"
        elif funct3 == 2: return f"slti    {REG[rd]}, {REG[rs1]}, {imm}"
        elif funct3 == 3: return f"sltiu   {REG[rd]}, {REG[rs1]}, {imm}"
        elif funct3 == 4: return f"xori    {REG[rd]}, {REG[rs1]}, {imm}"
        elif funct3 == 6: return f"ori     {REG[rd]}, {REG[rs1]}, {imm}"
        elif funct3 == 7: return f"andi    {REG[rd]}, {REG[rs1]}, {imm}"
        elif funct3 == 1 and f7 == 0x00: return f"slli    {REG[rd]}, {REG[rs1]}, {shamt}"
        elif funct3 == 5 and f7 == 0x00: return f"srli    {REG[rd]}, {REG[rs1]}, {shamt}"
        elif funct3 == 5 and f7 == 0x20: return f"srai    {REG[rd]}, {REG[rs1]}, {shamt}"

    # ---- OP (R 型 ALU) ----
    if opcode == 0x33:
        f7 = funct7
        # M 扩展
        if f7 == 0x01:
            name = {0:"mul",1:"mulh",2:"mulhsu",3:"mulhu",
                    4:"div",5:"divu",6:"rem",7:"remu"}.get(funct3)
            if name:
                return f"{name:<7} {REG[rd]}, {REG[rs1]}, {REG[rs2]}"
        # 基础 RV32I
        if   funct3==0 and f7==0x00: return f"add     {REG[rd]}, {REG[rs1]}, {REG[rs2]}"
        elif funct3==0 and f7==0x20: return f"sub     {REG[rd]}, {REG[rs1]}, {REG[rs2]}"
        elif funct3==1 and f7==0x00: return f"sll     {REG[rd]}, {REG[rs1]}, {REG[rs2]}"
        elif funct3==2 and f7==0x00: return f"slt     {REG[rd]}, {REG[rs1]}, {REG[rs2]}"
        elif funct3==3 and f7==0x00: return f"sltu    {REG[rd]}, {REG[rs1]}, {REG[rs2]}"
        elif funct3==4 and f7==0x00: return f"xor     {REG[rd]}, {REG[rs1]}, {REG[rs2]}"
        elif funct3==5 and f7==0x00: return f"srl     {REG[rd]}, {REG[rs1]}, {REG[rs2]}"
        elif funct3==5 and f7==0x20: return f"sra     {REG[rd]}, {REG[rs1]}, {REG[rs2]}"
        elif funct3==6 and f7==0x00: return f"or      {REG[rd]}, {REG[rs1]}, {REG[rs2]}"
        elif funct3==7 and f7==0x00: return f"and     {REG[rd]}, {REG[rs1]}, {REG[rs2]}"

    # ---- SYSTEM / CSR / FENCE ----
    if opcode == 0x73:
        csr_idx = (instr >> 20) & 0xFFF
        uimm    = rs1   # zimm for csri variants
        if   funct3 == 0:
            # ECALL / EBREAK / MRET / SRET / WFI
            if   instr == 0x00000073: return "ecall"
            elif instr == 0x00100073: return "ebreak"
            elif instr == 0x30200073: return "mret"
            elif instr == 0x10200073: return "sret"
            elif instr == 0x10500073: return "wfi"
            else:                     return f"system  0x{instr:08x}"
        elif funct3 == 1: return f"csrrw   {REG[rd]}, {csr_name(csr_idx)}, {REG[rs1]}"
        elif funct3 == 2: return f"csrrs   {REG[rd]}, {csr_name(csr_idx)}, {REG[rs1]}"
        elif funct3 == 3: return f"csrrc   {REG[rd]}, {csr_name(csr_idx)}, {REG[rs1]}"
        elif funct3 == 5: return f"csrrwi  {REG[rd]}, {csr_name(csr_idx)}, {uimm}"
        elif funct3 == 6: return f"csrrsi  {REG[rd]}, {csr_name(csr_idx)}, {uimm}"
        elif funct3 == 7: return f"csrrci  {REG[rd]}, {csr_name(csr_idx)}, {uimm}"

    # ---- FENCE ----
    if opcode == 0x0F:
        if   funct3 == 0: return "fence"
        elif funct3 == 1: return "fence.i"

    # ---- 伪指令识别（常见编码）----
    if instr == 0x00000013: return "nop"
    if instr == 0x00008067: return "ret"  # jalr zero, ra, 0

    return f".word   0x{instr:08x}   # unknown"


# ============================================================
# 文件加载（支持 .hex 和 .coe）
# ============================================================
def load_hex(path: str):
    words = []
    with open(path, "r", encoding="utf-8", errors="replace") as f:
        for line in f:
            line = line.strip()
            if line and not line.startswith("//") and not line.startswith("#"):
                try:
                    words.append(int(line, 16))
                except ValueError:
                    pass
    return words

def load_coe(path: str):
    with open(path, "r", encoding="utf-8", errors="replace") as f:
        content = f.read()
    radix = 16
    m = re.search(r"memory_initialization_radix\s*=\s*(\d+)", content, re.IGNORECASE)
    if m:
        radix = int(m.group(1))
    m = re.search(r"memory_initialization_vector\s*=\s*(.*)", content,
                  re.IGNORECASE | re.DOTALL)
    if not m:
        raise ValueError("未找到 memory_initialization_vector")
    raw = m.group(1).split(";")[0]
    tokens = re.split(r"[,\s]+", raw)
    return [int(t, radix) for t in tokens if t.strip()]


# ============================================================
# 停止条件：连续 N 条全零指令视为数据区，停止反汇编
# ============================================================
ZERO_STOP = 8


def disasm_all(words, base_addr=0, strip_zeros=True):
    lines = []
    zero_run = 0
    last_valid = -1
    for i, w in enumerate(words):
        if w == 0:
            zero_run += 1
        else:
            zero_run = 0
            last_valid = i
        if strip_zeros and zero_run >= ZERO_STOP:
            lines.append(f"  # ... (尾部补零，已省略，共 {len(words)-i-1+ZERO_STOP} 条)")
            break
        pc  = base_addr + i * 4
        asm = disasm_one(w, pc)
        lines.append(f"  0x{pc:08x}:  {w:08x}    {asm}")
    return lines


# ============================================================
# 主程序
# ============================================================
def main():
    parser = argparse.ArgumentParser(
        description="RV32I+CSR+M 反汇编器（纯Python，支持 .hex / .coe 输入）"
    )
    parser.add_argument("input",  help="输入文件（.hex 或 .coe）")
    parser.add_argument("--base", default="0x0",
                        help="程序基地址，默认 0x0（IROM 从 0 开始）")
    parser.add_argument("-o", "--output", default=None,
                        help="输出文件（不指定则打印到 stdout）")
    parser.add_argument("--no-strip", action="store_true",
                        help="不截断尾部连续零，全量输出")
    args = parser.parse_args()

    base = int(args.base, 0)

    # 加载
    path = args.input
    if path.endswith(".coe"):
        words = load_coe(path)
        print(f"[disasm] 加载 COE: {path}，共 {len(words)} 条", file=sys.stderr)
    else:
        words = load_hex(path)
        print(f"[disasm] 加载 HEX: {path}，共 {len(words)} 条", file=sys.stderr)

    # 反汇编
    lines = disasm_all(words, base_addr=base, strip_zeros=not args.no_strip)

    header = [
        f"# 反汇编：{path}",
        f"# 基地址：0x{base:08x}",
        f"# 指令集：RV32I + CSR + M 扩展",
        f"# 总条数：{len(words)}",
        "",
    ]
    result = "\n".join(header + lines) + "\n"

    if args.output:
        with open(args.output, "w", encoding="utf-8") as f:
            f.write(result)
        print(f"[disasm] 已写出: {args.output}  ({len(lines)} 行)", file=sys.stderr)
    else:
        print(result)


if __name__ == "__main__":
    main()
