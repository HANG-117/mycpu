#!/usr/bin/env python3
import sys

def coe2hex(coe_path, hex_path):
    with open(coe_path, 'r') as f:
        lines = f.readlines()

    hex_lines = []
    for line in lines:
        line = line.strip()
        if not line or line.startswith('memory'):
            continue
        if line.endswith(','):
            line = line[:-1]
        if line.endswith(';'):
            line = line[:-1]
        if line:
            hex_lines.append(line)

    with open(hex_path, 'w') as f:
        f.write('\n'.join(hex_lines) + '\n')

    print(f"Converted {coe_path} -> {hex_path} ({len(hex_lines)} words)")

if __name__ == "__main__":
    if len(sys.argv) < 3:
        print("Usage: python3 coe2hex.py <input.coe> <output.hex>")
        sys.exit(1)
    coe2hex(sys.argv[1], sys.argv[2])
