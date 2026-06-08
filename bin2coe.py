#!/usr/bin/env python3
import sys

def bin2coe(bin_path, coe_path):
    with open(bin_path, 'rb') as f:
        data = f.read()

    words = []
    for i in range(0, len(data), 4):
        chunk = data[i:i+4]
        # 小端转大端
        val = 0
        for j, b in enumerate(chunk):
            val |= b << (j * 8)
        # 补全到4字节
        if len(chunk) < 4:
            for j in range(len(chunk), 4):
                val |= 0 << (j * 8)
        words.append(f"{val:08X}")

    with open(coe_path, 'w') as f:
        f.write("memory_initialization_radix=16;\n")
        f.write("memory_initialization_vector=\n")
        f.write(",\n".join(words) + ";\n")

    print(f"Converted {len(data)} bytes -> {len(words)} words -> {coe_path}")

if __name__ == "__main__":
    if len(sys.argv) < 3:
        print("Usage: python3 bin2coe.py <input.bin> <output.coe>")
        sys.exit(1)
    bin2coe(sys.argv[1], sys.argv[2])
