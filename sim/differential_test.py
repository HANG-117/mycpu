#!/usr/bin/env python3
"""
差分测试脚本 - Differential Test for myCPU

功能：
1. 运行Spike获取参考状态
2. 运行myCPU仿真获取实际状态
3. 比对差异并报告错误
4. 错误时生成波形文件

使用方法：
    # 简化模式（比对最终状态）
    python3 differential_test.py --elf program.elf --sim ./Vstudent_top

    # 完整模式（单步比对，需要修改CPU设计）
    python3 differential_test.py --elf program.elf --sim ./Vstudent_top --full

依赖：
    - Spike模拟器 (spike)
    - myCPU Verilator仿真器 (Vstudent_top)
"""

import subprocess
import json
import argparse
import os
import sys
import re
import tempfile
from pathlib import Path

class DifferentialTester:
    def __init__(self, spike_path="spike", sim_path="./Vstudent_top"):
        self.spike_path = spike_path
        self.sim_path = sim_path
        self.spike_trace = []
        self.cpu_trace = []
        self.errors = []

    def run_spike(self, elf_file, max_instructions=10000):
        """
        运行Spike模拟器并获取执行trace

        返回：{
            'final_regs': [x0, x1, ..., x31],
            'memory': {...},
            'trace': [...]
        }
        """
        print(f"[SPIKE] Running Spike on: {elf_file}")

        # 方法1：使用Spike的GDB接口（最准确）
        # 这里先实现简化方法

        # 方法2：解析Spike的输出日志
        cmd = [
            self.spike_path,
            "-l",  # 输出每条指令
            "--isa", "RV32IM",
            elf_file
        ]

        print(f"[SPIKE] Command: {' '.join(cmd)}")

        try:
            result = subprocess.run(
                cmd,
                capture_output=True,
                text=True,
                timeout=60
            )

            # 解析输出
            trace = []
            final_regs = [0] * 32

            for line in result.stdout.split('\n'):
                if 'core   0:' in line:
                    entry = self.parse_spike_line(line)
                    if entry:
                        trace.append(entry)
                        # 更新最终寄存器状态
                        if 'registers' in entry:
                            for reg, val in entry['registers'].items():
                                reg_num = int(reg[1:])  # x0 -> 0
                                final_regs[reg_num] = val

            print(f"[SPIKE] Generated {len(trace)} trace entries")
            print(f"[SPIKE] Final PC: {trace[-1]['pc']:#010x}" if trace else "No trace")

            return {
                'final_regs': final_regs,
                'trace': trace,
                'stdout': result.stdout
            }

        except subprocess.TimeoutExpired:
            print(f"[SPIKE] Timeout")
            return None
        except Exception as e:
            print(f"[SPIKE] Error: {e}")
            return None

    def parse_spike_line(self, line):
        """解析Spike输出的一行"""
        # 示例: core   0: 0x0000000080000000 (0x00000000)
        pattern = r'core\s+0:\s+0x([0-9a-f]+)\s+\((0x[0-9a-f]+)\)'
        match = re.search(pattern, line)

        if match:
            pc = int(match.group(1), 16)
            inst = int(match.group(2), 16)

            # 尝试解析寄存器（某些Spike版本会输出）
            regs = {}
            reg_pattern = r'x(\d+)=0x([0-9a-f]+)'
            for reg_match in re.finditer(reg_pattern, line):
                reg_num = int(reg_match.group(1))
                reg_val = int(reg_match.group(2), 16)
                regs[f'x{reg_num}'] = reg_val

            return {
                'pc': pc,
                'instruction': inst,
                'registers': regs
            }

        return None

    def run_cpu_simulator(self, elf_file, output_json="cpu_state.json"):
        """
        运行myCPU仿真器

        需要仿真器支持--step模式并输出JSON状态
        """
        print(f"[CPU] Running myCPU simulator: {self.sim_path}")

        if not os.path.exists(self.sim_path):
            print(f"[CPU] ERROR: Simulator not found: {self.sim_path}")
            return None

        # 转换ELF到HEX（如果需要）
        irom_hex = "irom.hex"
        dram_hex = "dram.hex"

        # 运行仿真器
        cmd = [
            self.sim_path,
            "--step",
            "--irom", irom_hex,
            "--dram", dram_hex,
            "--output", output_json,
            "--vcd",
            "--max-steps", "10000"
        ]

        print(f"[CPU] Command: {' '.join(cmd)}")

        try:
            result = subprocess.run(
                cmd,
                capture_output=True,
                text=True,
                timeout=120
            )

            if result.returncode != 0:
                print(f"[CPU] Simulation failed:")
                print(result.stderr)
                return None

            # 读取输出的JSON文件
            if os.path.exists(output_json):
                with open(output_json, 'r') as f:
                    cpu_trace = json.load(f)
                print(f"[CPU] Loaded {len(cpu_trace)} state entries")
                return cpu_trace
            else:
                print(f"[CPU] ERROR: Output file not found: {output_json}")
                return None

        except subprocess.TimeoutExpired:
            print(f"[CPU] Timeout")
            return None
        except Exception as e:
            print(f"[CPU] Error: {e}")
            return None

    def compare_final_state(self, spike_state, cpu_state):
        """
        比对最终状态

        简化版：只比对寄存器文件
        """
        print(f"\n[COMPARE] Comparing final state...")

        errors = []

        # 比对寄存器
        spike_regs = spike_state.get('final_regs', [0]*32)
        cpu_regs = cpu_state.get('final_regs', [0]*32)

        print(f"[COMPARE] Spike final PC: {spike_state.get('trace', [{}])[-1].get('pc', 0):#010x}")
        print(f"[COMPARE] CPU final PC: {cpu_state.get('trace', [{}])[-1].get('pc', 0):#010x}")

        for i in range(32):
            if spike_regs[i] != cpu_regs[i]:
                error = {
                    'type': 'register_mismatch',
                    'register': f'x{i}',
                    'expected': spike_regs[i],
                    'actual': cpu_regs[i]
                }
                errors.append(error)
                print(f"[MISMATCH] x{i}: expected {spike_regs[i]:#010x}, actual {cpu_regs[i]:#010x}")

        if not errors:
            print(f"[COMPARE] ✓ All registers match!")
        else:
            print(f"[COMPARE] ✗ {len(errors)} mismatches found")

        return errors

    def compare_step_by_step(self, spike_trace, cpu_trace):
        """
        单步比对（需要CPU支持单步执行和状态输出）

        这是完整的差分测试，但需要先修改CPU设计
        """
        print(f"\n[COMPARE] Step-by-step comparison...")
        print(f"[COMPARE] Spike trace: {len(spike_trace)} steps")
        print(f"[COMPARE] CPU trace: {len(cpu_trace)} steps")

        errors = []
        min_steps = min(len(spike_trace), len(cpu_trace))

        for step in range(min_steps):
            spike_entry = spike_trace[step]
            cpu_entry = cpu_trace[step]

            # 比对PC
            if spike_entry.get('pc') != cpu_entry.get('pc'):
                errors.append({
                    'step': step,
                    'type': 'pc_mismatch',
                    'expected': spike_entry.get('pc'),
                    'actual': cpu_entry.get('pc')
                })

            # 比对寄存器
            spike_regs = spike_entry.get('registers', {})
            cpu_regs = cpu_entry.get('registers', {})

            for reg in spike_regs:
                if reg in cpu_regs and spike_regs[reg] != cpu_regs[reg]:
                    errors.append({
                        'step': step,
                        'type': 'register_mismatch',
                        'register': reg,
                        'expected': spike_regs[reg],
                        'actual': cpu_regs[reg]
                    })

            # 如果错误太多，提前停止
            if len(errors) > 10:
                print(f"[COMPARE] Too many errors, stopping at step {step}")
                break

        return errors

    def generate_error_report(self, errors, output_file="error_report.txt"):
        """生成错误报告"""
        print(f"\n[REPORT] Generating error report: {output_file}")

        with open(output_file, 'w') as f:
            f.write("=" * 60 + "\n")
            f.write("  Differential Test Error Report\n")
            f.write("=" * 60 + "\n\n")

            f.write(f"Total errors: {len(errors)}\n\n")

            for i, error in enumerate(errors[:20]):  # 最多显示20个错误
                f.write(f"Error #{i+1}:\n")
                f.write(f"  Type: {error['type']}\n")

                if 'step' in error:
                    f.write(f"  Step: {error['step']}\n")

                if error['type'] == 'register_mismatch':
                    f.write(f"  Register: {error['register']}\n")
                    f.write(f"  Expected: {error['expected']:#010x}\n")
                    f.write(f"  Actual: {error['actual']:#010x}\n")

                elif error['type'] == 'pc_mismatch':
                    f.write(f"  Expected PC: {error['expected']:#010x}\n")
                    f.write(f"  Actual PC: {error['actual']:#010x}\n")

                f.write("\n")

            if len(errors) > 20:
                f.write(f"... and {len(errors) - 20} more errors\n")

        print(f"[REPORT] Report saved to: {output_file}")

    def run_differential_test(self, elf_file, mode='final'):
        """
        运行完整的差分测试

        mode:
            'final' - 只比对最终状态（简化版）
            'step'  - 单步比对（完整版，需要CPU支持）
        """
        print("=" * 60)
        print("  Differential Test for myCPU")
        print("=" * 60)
        print()

        # Step 1: 运行Spike
        print("[STEP 1] Running Spike simulator...")
        spike_state = self.run_spike(elf_file)
        if not spike_state:
            print("[ERROR] Spike simulation failed")
            return False

        # Step 2: 运行myCPU
        print("\n[STEP 2] Running myCPU simulator...")
        cpu_state = self.run_cpu_simulator(elf_file)
        if not cpu_state:
            print("[ERROR] myCPU simulation failed")
            return False

        # Step 3: 比对
        print("\n[STEP 3] Comparing results...")
        if mode == 'final':
            errors = self.compare_final_state(spike_state, cpu_state)
        else:
            errors = self.compare_step_by_step(
                spike_state.get('trace', []),
                cpu_state.get('trace', [])
            )

        # Step 4: 生成报告
        if errors:
            self.generate_error_report(errors)

            # 生成波形（如果可用）
            if os.path.exists("wave.vcd"):
                print("\n[INFO] Waveform file: wave.vcd")
                print("[INFO] Open with: gtkwave wave.vcd")

            return False
        else:
            print("\n[SUCCESS] All tests passed!")
            return True


def main():
    parser = argparse.ArgumentParser(description='Differential Test for myCPU')
    parser.add_argument('--elf', required=True, help='ELF file to test')
    parser.add_argument('--spike', default='spike', help='Path to Spike simulator')
    parser.add_argument('--sim', default='./Vstudent_top', help='Path to myCPU simulator')
    parser.add_argument('--mode', choices=['final', 'step'], default='final',
                        help='Comparison mode: final (default) or step-by-step')
    parser.add_argument('--output', default='error_report.txt', help='Error report file')

    args = parser.parse_args()

    # 检查文件
    if not os.path.exists(args.elf):
        print(f"[ERROR] ELF file not found: {args.elf}")
        sys.exit(1)

    # 创建测试器
    tester = DifferentialTester(spike_path=args.spike, sim_path=args.sim)

    # 运行测试
    success = tester.run_differential_test(args.elf, mode=args.mode)

    if success:
        sys.exit(0)
    else:
        sys.exit(1)


if __name__ == '__main__':
    main()
