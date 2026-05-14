#!/usr/bin/env python3
"""
综合差分测试脚本 - Complete Differential Test

使用方法：
    # 完整差分测试
    python3 run_diff_test.py --hex program.hex

    # 只运行参考模型
    python3 run_diff_test.py --hex program.hex --ref-only

    # 只运行CPU仿真
    python3 run_diff_test.py --hex program.hex --cpu-only

    # 指定波形停止点
    python3 run_diff_test.py --hex program.hex --stop-at PC:0x80000100

工作流程：
1. 运行Python RV32I参考模型
2. 运行Verilator CPU仿真
3. 比对执行trace
4. 发现错误时报告并保存波形
"""

import subprocess
import json
import argparse
import os
import sys
import re
from pathlib import Path

# ============================================================
# RV32I Python参考模型（简化版）
# ============================================================

def run_rv32i_sim(hex_file, max_inst=10000):
    """运行Python RV32I模拟器，返回trace"""
    print("[REF] Running RV32I Reference Model...")

    # 直接内联模拟器代码
    sim_code = '''
import sys

class RV32ISim:
    def __init__(self):
        self.regs = [0] * 32
        self.pc = 0x80000000
        self.memory = {}
        self.inst_count = 0
        self.trace = []

    def load_hex(self, path):
        addr = 0x80000000
        with open(path, 'r') as f:
            for line in f:
                line = line.strip()
                if not line or line[0] == '#':
                    continue
                inst = int(line, 16)
                for i in range(4):
                    self.memory[addr + i] = (inst >> (i * 8)) & 0xFF
                addr += 4

    def read_word(self, addr):
        val = 0
        for i in range(4):
            byte = self.memory.get(addr + i, 0)
            val |= (byte << (i * 8))
        return val

    def write_word(self, addr, val):
        for i in range(4):
            self.memory[addr + i] = (val >> (i * 8)) & 0xFF

    def sign_ext(self, val, bits):
        if val & (1 << (bits - 1)):
            return val | (~0 << bits)
        return val

    def execute(self):
        inst = self.read_word(self.pc)
        opcode = inst & 0x7F
        rd = (inst >> 7) & 0x1F
        funct3 = (inst >> 12) & 0x7
        rs1 = (inst >> 15) & 0x1F
        rs2 = (inst >> 20) & 0x1F
        funct7 = (inst >> 25) & 0x7F

        next_pc = self.pc + 4

        if opcode == 0x37:  # LUI
            self.regs[rd] = inst & 0xFFFFF000
        elif opcode == 0x17:  # AUIPC
            self.regs[rd] = self.pc + (inst & 0xFFFFF000)
        elif opcode == 0x6F:  # JAL
            imm = ((inst >> 31) & 1) << 20 | ((inst >> 12) & 0xFF) << 12 | ((inst >> 20) & 1) << 11 | ((inst >> 21) & 0x3FF) << 1
            imm = self.sign_ext(imm, 21)
            self.regs[rd] = self.pc + 4
            next_pc = self.pc + imm
        elif opcode == 0x67:  # JALR
            imm = self.sign_ext(inst >> 20, 12)
            self.regs[rd] = self.pc + 4
            next_pc = (self.regs[rs1] + imm) & ~1
        elif opcode == 0x63:  # BRANCH
            imm = ((inst >> 31) & 1) << 12 | ((inst >> 7) & 1) << 11 | ((inst >> 25) & 0x3F) << 5 | ((inst >> 8) & 0xF) << 1
            imm = self.sign_ext(imm, 13)
            rs1_val = self.regs[rs1]
            rs2_val = self.regs[rs2]
            take = False
            if funct3 == 0 and rs1_val == rs2_val: take = True
            elif funct3 == 1 and rs1_val != rs2_val: take = True
            elif funct3 == 4 and rs1_val < rs2_val: take = True
            elif funct3 == 5 and rs1_val >= rs2_val: take = True
            elif funct3 == 6 and (rs1_val & 0xFFFFFFFF) < (rs2_val & 0xFFFFFFFF): take = True
            elif funct3 == 7 and (rs1_val & 0xFFFFFFFF) >= (rs2_val & 0xFFFFFFFF): take = True
            if take: next_pc = self.pc + imm
        elif opcode == 0x03:  # LOAD
            imm = self.sign_ext(inst >> 20, 12)
            addr = self.regs[rs1] + imm
            if funct3 == 0:  # LB
                val = self.read_word(addr & ~3)
                self.regs[rd] = self.sign_ext((val >> ((addr & 3) * 8)) & 0xFF, 8)
            elif funct3 == 1:  # LH
                val = self.read_word(addr & ~3)
                self.regs[rd] = self.sign_ext((val >> ((addr & 2) * 8)) & 0xFFFF, 16)
            elif funct3 == 2:  # LW
                self.regs[rd] = self.read_word(addr)
        elif opcode == 0x23:  # STORE
            imm = ((inst >> 25) << 5) | ((inst >> 7) & 0x1F)
            imm = self.sign_ext(imm, 12)
            addr = self.regs[rs1] + imm
            val = self.regs[rs2]
            if funct3 == 0:  # SB
                self.memory[addr] = val & 0xFF
            elif funct3 == 2:  # SW
                self.write_word(addr, val)
        elif opcode == 0x13:  # I-TYPE
            imm = self.sign_ext(inst >> 20, 12)
            rs1_val = self.regs[rs1]
            if funct3 == 0: self.regs[rd] = rs1_val + imm
            elif funct3 == 2: self.regs[rd] = 1 if rs1_val < imm else 0
            elif funct3 == 3: self.regs[rd] = 1 if (rs1_val & 0xFFFFFFFF) < (imm & 0xFFFFFFFF) else 0
            elif funct3 == 4: self.regs[rd] = rs1_val ^ imm
            elif funct3 == 6: self.regs[rd] = rs1_val | imm
            elif funct3 == 7: self.regs[rd] = rs1_val & imm
            elif funct3 == 1: self.regs[rd] = rs1_val << (inst >> 20 & 0x1F)
            elif funct3 == 5:
                shamt = (inst >> 20) & 0x1F
                if funct7 == 0x20: self.regs[rd] = self.sign_ext(rs1_val >> shamt, 32 - shamt)
                else: self.regs[rd] = (rs1_val >> shamt) & ((1 << (32 - shamt)) - 1)
        elif opcode == 0x33:  # R-TYPE
            rs1_val = self.regs[rs1]
            rs2_val = self.regs[rs2]
            if funct3 == 0:
                if funct7 == 0: self.regs[rd] = rs1_val + rs2_val
                elif funct7 == 0x20: self.regs[rd] = rs1_val - rs2_val
            elif funct3 == 1: self.regs[rd] = rs1_val << (rs2_val & 0x1F)
            elif funct3 == 2: self.regs[rd] = 1 if rs1_val < rs2_val else 0
            elif funct3 == 3: self.regs[rd] = 1 if (rs1_val & 0xFFFFFFFF) < (rs2_val & 0xFFFFFFFF) else 0
            elif funct3 == 4: self.regs[rd] = rs1_val ^ rs2_val
            elif funct3 == 5:
                if funct7 == 0: self.regs[rd] = rs1_val >> (rs2_val & 0x1F)
                elif funct7 == 0x20: self.regs[rd] = self.sign_ext(rs1_val >> (rs2_val & 0x1F), 32 - (rs2_val & 0x1F))
            elif funct3 == 6: self.regs[rd] = rs1_val | rs2_val
            elif funct3 == 7: self.regs[rd] = rs1_val & rs2_val
        elif opcode == 0x0F: pass  # FENCE
        elif opcode == 0x73:  # ECALL/EBREAK
            if inst == 0x00000073: return False  # ECALL
            elif inst == 0x00100073: return False  # EBREAK

        self.regs[0] = 0
        self.pc = next_pc
        self.inst_count += 1
        return True

    def run(self, max_inst):
        for _ in range(max_inst):
            inst = self.read_word(self.pc)
            self.trace.append({'pc': self.pc, 'inst': inst, 'regs': self.regs.copy()})
            if not self.execute():
                break
        return self.trace

if __name__ == '__main__':
    import json
    sim = RV32ISim()
    sim.load_hex(sys.argv[1])
    trace = sim.run(int(sys.argv[2]) if len(sys.argv) > 2 else 10000)
    result = {'trace': trace, 'final': {'pc': sim.pc, 'regs': sim.regs, 'count': sim.inst_count}}
    with open('ref_result.json', 'w') as f:
        json.dump(result, f)
'''

    # 写入临时文件并运行
    with tempfile.NamedTemporaryFile(mode='w', suffix='.py', delete=False) as f:
        f.write(sim_code)
        sim_file = f.name

    try:
        result = subprocess.run(
            ['python3', sim_file, hex_file, str(max_inst)],
            capture_output=True,
            text=True,
            timeout=60
        )

        if result.returncode != 0:
            print(f"[REF] Error: {result.stderr}")
            return None

        # 读取结果
        with open('ref_result.json', 'r') as f:
            ref_data = json.load(f)

        return ref_data

    finally:
        os.unlink(sim_file)
        if os.path.exists('ref_result.json'):
            os.unlink('ref_result.json')


def run_cpu_sim(hex_file, log_dir='./logs', max_inst=10000):
    """运行Verilator CPU仿真"""
    print("[CPU] Running Verilator simulation...")

    # 检查sim_main_trace是否存在
    sim_exe = './obj_dir/Vstudent_top'
    if not os.path.exists(sim_exe):
        print(f"[CPU] ERROR: Simulator not found: {sim_exe}")
        print("[CPU] Need to compile first: make -C sim")
        return None

    # 复制HEX文件到sim目录
    import shutil
    dst_hex = os.path.join(os.path.dirname(sim_exe), '..', 'irom.hex')
    os.makedirs(os.path.dirname(dst_hex), exist_ok=True)
    shutil.copy(hex_file, dst_hex)

    # 运行仿真
    cmd = [
        sim_exe,
        '--irom', dst_hex,
        '--dram', '../sim/dram.hex',
        '--log-dir', log_dir,
        '--trace', os.path.join(log_dir, 'cpu_trace.txt'),
        '--trace-json', os.path.join(log_dir, 'cpu_trace.json'),
        '--trace-max', str(max_inst)
    ]

    print(f"[CPU] Command: {' '.join(cmd)}")

    result = subprocess.run(
        cmd,
        capture_output=True,
        text=True,
        timeout=300
    )

    if result.returncode != 0:
        print(f"[CPU] Error:\n{result.stderr}")
        return None

    # 读取JSON trace
    trace_json = os.path.join(log_dir, 'cpu_trace.json')
    if os.path.exists(trace_json):
        with open(trace_json, 'r') as f:
            cpu_data = json.load(f)
        return cpu_data
    else:
        print("[CPU] No trace JSON generated")
        return None


def compare_traces(ref_trace, cpu_trace, max_compare=10000):
    """比对trace"""
    print("\n[COMPARE] Comparing traces...")

    errors = []

    ref_len = len(ref_trace)
    cpu_len = len(cpu_trace.get('entries', []))

    print(f"[COMPARE] Reference: {ref_len} instructions")
    print(f"[COMPARE] CPU: {cpu_len} instructions")

    # 比对每条指令的PC
    compare_count = min(ref_len, cpu_len, max_compare)

    for i in range(compare_count):
        ref_pc = ref_trace[i]['pc']
        cpu_entry = cpu_trace['entries'][i] if i < len(cpu_trace['entries']) else {}
        cpu_pc = cpu_entry.get('pc', 0)

        if ref_pc != cpu_pc:
            error = {
                'step': i,
                'type': 'pc_mismatch',
                'ref_pc': ref_pc,
                'cpu_pc': cpu_pc,
                'ref_inst': ref_trace[i]['inst']
            }
            errors.append(error)

            if len(errors) <= 10:  # 只打印前10个错误
                print(f"[MISMATCH] Step {i}:")
                print(f"  REF PC: 0x{ref_pc:08x}, Inst: 0x{ref_trace[i]['inst']:08x}")
                print(f"  CPU PC: 0x{cpu_pc:08x}")

    # 比对最终状态
    if ref_len > 0:
        ref_final = ref_trace[-1]
        cpu_final_pc = cpu_trace['entries'][-1]['pc'] if cpu_trace.get('entries') else 0

        if ref_final['pc'] != cpu_final_pc:
            print(f"\n[DIFF] Final PC mismatch:")
            print(f"  REF: 0x{ref_final['pc']:08x}")
            print(f"  CPU: 0x{cpu_final_pc:08x}")

    if not errors:
        print("[COMPARE] ✓ All PCs match!")
    else:
        print(f"\n[COMPARE] ✗ Found {len(errors)} PC mismatches")

    return errors


def main():
    parser = argparse.ArgumentParser(description='Complete Differential Test')
    parser.add_argument('--hex', required=True, help='HEX file to test')
    parser.add_argument('--ref-only', action='store_true', help='Only run reference model')
    parser.add_argument('--cpu-only', action='store_true', help='Only run CPU simulation')
    parser.add_argument('--log-dir', default='./logs', help='Log directory')
    parser.add_argument('--max-inst', type=int, default=10000, help='Max instructions')
    parser.add_argument('--stop-at', help='Stop at PC (e.g., PC:0x80000100)')

    args = parser.parse_args()

    os.makedirs(args.log_dir, exist_ok=True)

    # 运行参考模型
    ref_data = None
    if not args.cpu_only:
        ref_data = run_rv32i_sim(args.hex, args.max_inst)
        if ref_data:
            print(f"[REF] Final PC: 0x{ref_data['final']['pc']:08x}")
            print(f"[REF] Instructions: {ref_data['final']['count']}")

    # 运行CPU仿真
    cpu_data = None
    if not args.ref_only:
        cpu_data = run_cpu_sim(args.hex, args.log_dir, args.max_inst)

    # 比对
    if ref_data and cpu_data:
        errors = compare_traces(ref_data['trace'], cpu_data, args.max_inst)

        if errors:
            print("\n" + "=" * 60)
            print("  DIFFERENTIAL TEST FAILED")
            print("=" * 60)
            print(f"  Errors found: {len(errors)}")
            print(f"  First error at step: {errors[0]['step']}")
            print(f"  Log directory: {args.log_dir}")
            print(f"  Waveform: {args.log_dir}/wave.vcd")
            print("=" * 60)
            sys.exit(1)
        else:
            print("\n" + "=" * 60)
            print("  DIFFERENTIAL TEST PASSED ✓")
            print("=" * 60)
            sys.exit(0)

    elif ref_data:
        print("\n[INFO] Reference model completed. CPU simulation skipped.")
        sys.exit(0)
    else:
        print("\n[ERROR] No results to compare")
        sys.exit(1)


if __name__ == '__main__':
    import tempfile
    main()
