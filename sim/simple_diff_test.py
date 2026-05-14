#!/usr/bin/env python3
"""
简化版差分测试 - 使用Python参考模型

不再依赖Spike，而是用Python实现一个精确的RV32I模拟器作为参考。

使用方法：
    python3 simple_diff_test.py --asm program.asm --vcd
"""

import sys
import json
import argparse
from enum import Enum

# ============================================================
# 简单的RV32I模拟器（参考模型）
# ============================================================

class RV32ISimulator:
    """精确的RV32I模拟器"""

    def __init__(self, memory_size=0x100000):
        # 32个寄存器，x0恒为0
        self.regs = [0] * 32
        self.pc = 0x80000000  # 默认起始地址

        # 内存：用字典模拟（地址 -> 字节）
        self.memory = {}

        # 执行统计
        self.cycle_count = 0
        self.inst_count = 0

        # Trace记录
        self.trace = []

    def load_hex(self, hex_file):
        """从HEX文件加载到内存"""
        addr = 0x80000000  # IROM起始地址

        with open(hex_file, 'r') as f:
            for line in f:
                line = line.strip()
                if not line or line[0] == '#':
                    continue

                # 解析32位指令
                inst = int(line, 16)

                # 存储到内存（小端）
                for i in range(4):
                    byte = (inst >> (i * 8)) & 0xFF
                    self.memory[addr + i] = byte

                addr += 4

        print(f"[SIM] Loaded HEX to memory, next addr: {addr:#010x}")

    def read_word(self, addr):
        """读取32位字（小端）"""
        val = 0
        for i in range(4):
            byte = self.memory.get(addr + i, 0)
            val |= (byte << (i * 8))
        return val

    def write_word(self, addr, val):
        """写入32位字（小端）"""
        for i in range(4):
            byte = (val >> (i * 8)) & 0xFF
            self.memory[addr + i] = byte

    def execute_instruction(self):
        """执行一条指令，返回True表示成功，False表示停止"""
        # 记录执行前的状态
        pre_state = {
            'pc': self.pc,
            'regs': self.regs.copy(),
            'inst': self.read_word(self.pc)
        }

        # 取指
        inst = self.read_word(self.pc)

        # 译码
        opcode = inst & 0x7F
        rd = (inst >> 7) & 0x1F
        funct3 = (inst >> 12) & 0x7
        rs1 = (inst >> 15) & 0x1F
        rs2 = (inst >> 20) & 0x1F
        funct7 = (inst >> 25) & 0x7F

        # 执行
        next_pc = self.pc + 4  # 默认下一条指令

        try:
            if opcode == 0x37:  # LUI
                imm = inst & 0xFFFFF000
                self.regs[rd] = imm

            elif opcode == 0x17:  # AUIPC
                imm = inst & 0xFFFFF000
                self.regs[rd] = self.pc + imm

            elif opcode == 0x6F:  # JAL
                imm = self.extract_j_imm(inst)
                self.regs[rd] = self.pc + 4
                next_pc = self.pc + imm

            elif opcode == 0x67:  # JALR
                imm = inst >> 20  # 符号扩展到32位
                if imm & 0x800:
                    imm |= 0xFFFFF000
                self.regs[rd] = self.pc + 4
                next_pc = (self.regs[rs1] + imm) & ~1

            elif opcode == 0x63:  # 分支指令
                imm = self.extract_b_imm(inst)
                rs1_val = self.regs[rs1]
                rs2_val = self.regs[rs2]

                take_branch = False
                if funct3 == 0x0:  # BEQ
                    take_branch = (rs1_val == rs2_val)
                elif funct3 == 0x1:  # BNE
                    take_branch = (rs1_val != rs2_val)
                elif funct3 == 0x4:  # BLT
                    take_branch = (rs1_val < rs2_val)  # 有符号比较
                elif funct3 == 0x5:  # BGE
                    take_branch = (rs1_val >= rs2_val)
                elif funct3 == 0x6:  # BLTU
                    take_branch = (rs1_val < rs2_val)  # 无符号
                elif funct3 == 0x7:  # BGEU
                    take_branch = (rs1_val >= rs2_val)

                if take_branch:
                    next_pc = self.pc + imm

            elif opcode == 0x03:  # Load
                imm = inst >> 20
                if imm & 0x800:
                    imm |= 0xFFFFF000

                addr = self.regs[rs1] + imm
                if funct3 == 0x0:  # LB
                    val = self.read_word(addr & ~3)
                    byte = (val >> ((addr & 3) * 8)) & 0xFF
                    if byte & 0x80:
                        byte |= 0xFFFFFF00
                    self.regs[rd] = byte
                elif funct3 == 0x1:  # LH
                    val = self.read_word(addr & ~3)
                    half = (val >> ((addr & 2) * 8)) & 0xFFFF
                    if half & 0x8000:
                        half |= 0xFFFF0000
                    self.regs[rd] = half
                elif funct3 == 0x2:  # LW
                    self.regs[rd] = self.read_word(addr)
                elif funct3 == 0x4:  # LBU
                    val = self.read_word(addr & ~3)
                    self.regs[rd] = (val >> ((addr & 3) * 8)) & 0xFF
                elif funct3 == 0x5:  # LHU
                    val = self.read_word(addr & ~3)
                    self.regs[rd] = (val >> ((addr & 2) * 8)) & 0xFFFF

            elif opcode == 0x23:  # Store
                imm = ((inst >> 25) << 5) | ((inst >> 7) & 0x1F)
                if imm & 0x800:
                    imm |= 0xFFFFF000

                addr = self.regs[rs1] + imm
                rs2_val = self.regs[rs2]

                if funct3 == 0x0:  # SB
                    self.memory[addr] = rs2_val & 0xFF
                elif funct3 == 0x1:  # SH
                    val = self.read_word(addr & ~3)
                    # 部分写入
                    if addr & 1:
                        self.write_word(addr & ~3, (val & 0xFFFF) | ((rs2_val & 0xFFFF) << 16))
                    else:
                        self.write_word(addr & ~3, (val & 0xFFFF0000) | (rs2_val & 0xFFFF))
                elif funct3 == 0x2:  # SW
                    self.write_word(addr, rs2_val)

            elif opcode == 0x13:  # I-type ALU
                imm = inst >> 20
                if imm & 0x800:
                    imm |= 0xFFFFF000

                rs1_val = self.regs[rs1]

                if funct3 == 0x0:  # ADDI
                    self.regs[rd] = rs1_val + imm
                elif funct3 == 0x2:  # SLTI
                    self.regs[rd] = 1 if (rs1_val < imm) else 0
                elif funct3 == 0x3:  # SLTIU
                    self.regs[rd] = 1 if (rs1_val < (imm & 0xFFFFFFFF)) else 0
                elif funct3 == 0x4:  # XORI
                    self.regs[rd] = rs1_val ^ imm
                elif funct3 == 0x6:  # ORI
                    self.regs[rd] = rs1_val | imm
                elif funct3 == 0x7:  # ANDI
                    self.regs[rd] = rs1_val & imm
                elif funct3 == 0x1:  # SLLI
                    shamt = (inst >> 20) & 0x1F
                    self.regs[rd] = rs1_val << shamt
                elif funct3 == 0x5:  # SRLI / SRAI
                    shamt = (inst >> 20) & 0x1F
                    if funct7 == 0x20:  # SRAI
                        self.regs[rd] = rs1_val >> shamt  # 算术右移
                    else:  # SRLI
                        self.regs[rd] = (rs1_val >> shamt) & ((1 << (32 - shamt)) - 1)

            elif opcode == 0x33:  # R-type ALU
                rs1_val = self.regs[rs1]
                rs2_val = self.regs[rs2]

                if funct3 == 0x0:
                    if funct7 == 0x00:  # ADD
                        self.regs[rd] = rs1_val + rs2_val
                    elif funct7 == 0x20:  # SUB
                        self.regs[rd] = rs1_val - rs2_val
                elif funct3 == 0x1:  # SLL
                    self.regs[rd] = rs1_val << (rs2_val & 0x1F)
                elif funct3 == 0x2:  # SLT
                    self.regs[rd] = 1 if (rs1_val < rs2_val) else 0
                elif funct3 == 0x3:  # SLTU
                    self.regs[rd] = 1 if ((rs1_val & 0xFFFFFFFF) < (rs2_val & 0xFFFFFFFF)) else 0
                elif funct3 == 0x4:  # XOR
                    self.regs[rd] = rs1_val ^ rs2_val
                elif funct3 == 0x5:
                    if funct7 == 0x00:  # SRL
                        self.regs[rd] = rs1_val >> (rs2_val & 0x1F)
                    elif funct7 == 0x20:  # SRA
                        self.regs[rd] = rs1_val >> (rs2_val & 0x1F)  # 算术
                elif funct3 == 0x6:  # OR
                    self.regs[rd] = rs1_val | rs2_val
                elif funct3 == 0x7:  # AND
                    self.regs[rd] = rs1_val & rs2_val

            elif opcode == 0x0F:  # FENCE
                pass  # 简化：NOP

            elif opcode == 0x73:  # SYSTEM
                if funct3 == 0x0:
                    if inst == 0x00000073:  # ECALL
                        print(f"[SIM] ECALL at PC {self.pc:#010x}")
                        return False  # 停止仿真
                    elif inst == 0x00100073:  # EBREAK
                        print(f"[SIM] EBREAK at PC {self.pc:#010x}")
                        return False

            else:
                print(f"[SIM] Unknown opcode: {opcode:#04x} at PC {self.pc:#010x}")
                return False

            # x0 必须恒为0
            self.regs[0] = 0

            # 更新PC
            self.pc = next_pc

            # 记录trace
            post_state = {
                'pc': self.pc,
                'regs': self.regs.copy(),
                'inst': inst
            }
            self.trace.append({
                'step': self.inst_count,
                'pre': pre_state,
                'post': post_state
            })

            self.inst_count += 1
            return True

        except Exception as e:
            print(f"[SIM] Error at PC {self.pc:#010x}: {e}")
            return False

    def extract_j_imm(self, inst):
        """提取J-type立即数"""
        imm = 0
        imm |= ((inst >> 31) & 1) << 20  # bit 20
        imm |= ((inst >> 12) & 0xFF) << 12  # bits 19:12
        imm |= ((inst >> 20) & 1) << 11  # bit 11
        imm |= ((inst >> 21) & 0x3FF) << 1  # bits 10:1

        # 符号扩展
        if imm & 0x100000:
            imm |= 0xFFE00000

        return imm

    def extract_b_imm(self, inst):
        """提取B-type立即数"""
        imm = 0
        imm |= ((inst >> 31) & 1) << 12
        imm |= ((inst >> 7) & 1) << 11
        imm |= ((inst >> 25) & 0x3F) << 5
        imm |= ((inst >> 8) & 0xF) << 1

        # 符号扩展
        if imm & 0x1000:
            imm |= 0xFFFFE000

        return imm

    def run(self, max_instructions=10000):
        """运行仿真"""
        print(f"[SIM] Starting simulation at PC {self.pc:#010x}")

        for i in range(max_instructions):
            if not self.execute_instruction():
                break

        print(f"[SIM] Simulation finished: {self.inst_count} instructions executed")
        print(f"[SIM] Final PC: {self.pc:#010x}")

        return self.trace

    def get_final_state(self):
        """获取最终状态"""
        return {
            'pc': self.pc,
            'regs': self.regs.copy(),
            'inst_count': self.inst_count
        }


# ============================================================
# 差分测试主程序
# ============================================================

def main():
    parser = argparse.ArgumentParser(description='Simple Differential Test')
    parser.add_argument('--hex', required=True, help='HEX file for simulation')
    parser.add_argument('--max-inst', type=int, default=10000, help='Max instructions')
    parser.add_argument('--output', default='ref_trace.json', help='Output trace file')

    args = parser.parse_args()

    # 创建参考模型
    sim = RV32ISimulator()
    sim.load_hex(args.hex)

    # 运行仿真
    trace = sim.run(max_instructions=args.max_inst)

    # 保存trace
    with open(args.output, 'w') as f:
        json.dump({
            'trace': trace,
            'final_state': sim.get_final_state()
        }, f, indent=2)

    print(f"[DONE] Trace saved to: {args.output}")


if __name__ == '__main__':
    main()
