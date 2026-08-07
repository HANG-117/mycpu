#!/usr/bin/env python3
import sys
import os

def bin_to_coe(bin_filename, coe_filename):
    if not os.path.exists(bin_filename):
        print(f"Error: {bin_filename} not found!")
        sys.exit(1)

    with open(bin_filename, "rb") as f:
        data = f.read()

    # 补齐到 4 字节（32-bit 对齐）
    remainder = len(data) % 4
    if remainder != 0:
        data += b'\x00' * (4 - remainder)

    # 按 RISC-V 小端序（Little-Endian）解析 32 位 Instruction/Data
    words = []
    for i in range(0, len(data), 4):
        word = data[i] | (data[i+1] << 8) | (data[i+2] << 16) | (data[i+3] << 24)
        words.append(f"{word:08x}")

    # 写入 Vivado COE 格式要求
    with open(coe_filename, "w") as f:
        f.write("MEMORY_INITIALIZATION_RADIX=16;\n")
        f.write("MEMORY_INITIALIZATION_VECTOR=\n")
        f.write(",\n".join(words) + ";\n")

    print(f"[COE Generator] Successfully generated: {coe_filename} ({len(words)} words)")

if __name__ == "__main__":
    if len(sys.argv) < 3:
        print("Usage: python3 bin2coe.py <input.bin> <output.coe>")
        sys.exit(1)
    bin_to_coe(sys.argv[1], sys.argv[2])