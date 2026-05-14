#!/usr/bin/env python3
"""
Spike Trace Generator - 生成Spike参考模型的执行trace

功能：
1. 调用Spike模拟器执行RISC-V程序
2. 单步执行并记录每个指令的PC和寄存器状态
3. 输出JSON格式的trace文件供差分测试使用

使用方法：
    python3 gen_spike_trace.py --elf program.elf --output trace.json
    python3 gen_spike_trace.py --hex irom.hex --dram dram.hex --output trace.json

依赖：
    - Spike模拟器 (riscv64-unknown-elf-run 或 spike)
    - spike-dasm (可选，用于反汇编)
"""

import subprocess
import json
import argparse
import os
import sys
import tempfile
import re

class SpikeTraceGenerator:
    def __init__(self, spike_path="spike", pk_path=None, isa="RV32IM"):
        self.spike_path = spike_path
        self.pk_path = pk_path  # Proxy Kernel路径（如果需要）
        self.isa = isa
        self.trace = []

    def check_spike_available(self):
        """检查Spike是否可用"""
        try:
            result = subprocess.run(
                [self.spike_path, "--version"],
                capture_output=True,
                text=True,
                timeout=5
            )
            print(f"[INFO] Spike found: {result.stdout.strip()}")
            return True
        except (FileNotFoundError, subprocess.TimeoutExpired):
            print(f"[ERROR] Spike not found at: {self.spike_path}")
            print(f"[INFO] Please install Spike or provide correct path")
            return False

    def generate_trace_via_gdb(self, elf_file, max_instructions=10000):
        """
        通过GDB + Spike生成trace（最准确的方法）

        使用Spike的GDB接口单步执行并读取寄存器
        """
        print(f"[INFO] Generating trace via GDB + Spike for: {elf_file}")

        # 创建GDB脚本
        gdb_script = """
set pagination off
set confirm off
set verbose off

# 连接到Spike GDB服务器
target remote localhost:9824

# 初始化
set $pc=0x80000000
break *0x80000000
continue

# 单步执行并记录
set $step_count=0
while $step_count < MAX_STEPS
    # 读取PC
    set $pc = $pc

    # 读取所有32个寄存器
    set $x0 = $x0
    set $x1 = $x1
    set $x2 = $x2
    set $x3 = $x3
    set $x4 = $x4
    set $x5 = $x5
    set $x6 = $x6
    set $x7 = $x7
    set $x8 = $x8
    set $x9 = $x9
    set $x10 = $x10
    set $x11 = $x11
    set $x12 = $x12
    set $x13 = $x13
    set $x14 = $x14
    set $x15 = $x15
    set $x16 = $x16
    set $x17 = $x17
    set $x18 = $x18
    set $x19 = $x19
    set $x20 = $x20
    set $x21 = $x21
    set $x22 = $x22
    set $x23 = $x23
    set $x24 = $x24
    set $x25 = $x25
    set $x26 = $x26
    set $x27 = $x27
    set $x28 = $x28
    set $x29 = $x29
    set $x30 = $x30
    set $x31 = $x31

    # 单步执行
    stepi

    set $step_count = $step_count + 1
end

quit
"""

        # 这个方法需要手动实现GDB自动化
        # 实际实现时可以使用pexpect或自定义的GDB命令
        print("[WARN] GDB method not fully implemented yet")
        print("[INFO] Using alternative method: instruction tracing")

        return self.generate_trace_via_log(elf_file, max_instructions)

    def generate_trace_via_log(self, elf_file, max_instructions=10000):
        """
        通过Spike的日志输出生成trace

        使用spike -l 选项输出每条指令的PC
        """
        print(f"[INFO] Generating trace via Spike log for: {elf_file}")

        # 构建Spike命令
        cmd = [
            self.spike_path,
            "--isa", self.isa,
            "-l",  # 输出每条指令
            "--log-commits",  # 记录commit的指令
            elf_file
        ]

        print(f"[INFO] Running: {' '.join(cmd)}")

        try:
            result = subprocess.run(
                cmd,
                capture_output=True,
                text=True,
                timeout=60
            )

            # 解析Spike输出
            # 典型输出格式：
            # core   0: 0x0000000080000000 (0x00000000) x0=0x0 x1=0x0 ...

            trace = []
            for line in result.stdout.split('\n'):
                if 'core   0:' in line:
                    entry = self.parse_spike_line(line)
                    if entry:
                        trace.append(entry)
                        if len(trace) >= max_instructions:
                            break

            print(f"[INFO] Generated {len(trace)} trace entries")
            self.trace = trace
            return trace

        except subprocess.TimeoutExpired:
            print(f"[WARN] Spike timed out, using partial trace")
            return self.trace
        except Exception as e:
            print(f"[ERROR] Failed to run Spike: {e}")
            return []

    def parse_spike_line(self, line):
        """解析Spike的输出行"""
        # 示例: core   0: 0x0000000080000000 (0x00000000)
        pattern = r'core\s+0:\s+0x([0-9a-f]+)\s+\(0x([0-9a-f]+)\)'
        match = re.search(pattern, line)

        if match:
            pc = int(match.group(1), 16)
            inst = int(match.group(2), 16)

            # 解析寄存器（如果有的话）
            regs = {}
            reg_pattern = r'x(\d+)=0x([0-9a-f]+)'
            for reg_match in re.finditer(reg_pattern, line):
                reg_num = int(reg_match.group(1))
                reg_val = int(reg_match.group(2), 16)
                regs[f'x{reg_num}'] = reg_val

            return {
                'pc': pc,
                'instruction': inst,
                'registers': regs,
                'raw': line.strip()
            }

        return None

    def generate_trace_from_hex(self, irom_hex, dram_hex=None, start_pc=0x80000000, max_instructions=10000):
        """
        从HEX文件生成trace

        这个方法创建一个简单的ELF文件然后交给Spike执行
        """
        print(f"[INFO] Generating trace from HEX files")

        # 创建临时ELF文件
        with tempfile.NamedTemporaryFile(suffix='.elf', delete=False) as f:
            temp_elf = f.name

        try:
            # 转换HEX到ELF (需要riscv64-unknown-elf-objcopy)
            # 这里简化：直接调用外部脚本
            print(f"[INFO] Converting HEX to ELF: {temp_elf}")

            # 实际实现需要：
            # 1. 创建linker script定义内存布局
            # 2. 使用objcopy将HEX转换为ELF
            # 3. 调用Spike执行

            # 暂时返回空trace
            print(f"[WARN] HEX-to-ELF conversion not implemented yet")
            print(f"[INFO] Please provide ELF file directly")

            return []

        finally:
            if os.path.exists(temp_elf):
                os.unlink(temp_elf)

    def save_trace(self, output_file):
        """保存trace到JSON文件"""
        print(f"[INFO] Saving trace to: {output_file}")

        with open(output_file, 'w') as f:
            json.dump({
                'isa': self.isa,
                'trace': self.trace,
                'num_entries': len(self.trace)
            }, f, indent=2)

        print(f"[INFO] Trace saved: {len(self.trace)} entries")

    def load_trace(self, input_file):
        """从JSON文件加载trace"""
        print(f"[INFO] Loading trace from: {input_file}")

        with open(input_file, 'r') as f:
            data = json.load(f)

        self.isa = data.get('isa', self.isa)
        self.trace = data.get('trace', [])

        print(f"[INFO] Trace loaded: {len(self.trace)} entries")
        return self.trace


def main():
    parser = argparse.ArgumentParser(description='Generate Spike Reference Trace')
    parser.add_argument('--elf', help='ELF file to simulate')
    parser.add_argument('--irom', help='IROM hex file (alternative to ELF)')
    parser.add_argument('--dram', help='DRAM hex file')
    parser.add_argument('--output', required=True, help='Output JSON trace file')
    parser.add_argument('--spike', default='spike', help='Path to Spike simulator')
    parser.add_argument('--isa', default='RV32IM', help='ISA string (default: RV32IM)')
    parser.add_argument('--max-steps', type=int, default=10000, help='Max instructions to trace')

    args = parser.parse_args()

    # 检查输入文件
    if not args.elf and not args.irom:
        print("[ERROR] Must provide --elf or --irom")
        sys.exit(1)

    # 创建生成器
    generator = SpikeTraceGenerator(spike_path=args.spike, isa=args.isa)

    # 检查Spike是否可用
    if not generator.check_spike_available():
        sys.exit(1)

    # 生成trace
    if args.elf:
        trace = generator.generate_trace_via_log(args.elf, args.max_steps)
    else:
        trace = generator.generate_trace_from_hex(args.irom, args.dram, args.max_steps)

    if not trace:
        print("[WARN] No trace generated")
        sys.exit(1)

    # 保存trace
    generator.save_trace(args.output)

    print(f"[INFO] Done! Trace saved to: {args.output}")


if __name__ == '__main__':
    main()
