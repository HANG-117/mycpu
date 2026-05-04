#!/usr/bin/env python3
"""
coe2mem.py — 将 Xilinx COE 文件转换为 $readmemh 兼容的纯 hex .mem 文件
用法: python coe2mem.py <input.coe> <output.mem>
"""
import sys
import re

def coe2mem(coe_path: str, mem_path: str):
    with open(coe_path, 'r') as f:
        text = f.read()

    # 去掉注释（; 开头的行）
    lines = [ln.strip() for ln in text.splitlines()]
    lines = [ln for ln in lines if not ln.startswith(';') and ln != '']

    joined = ' '.join(lines)

    # 提取 radix
    radix_match = re.search(r'memory_initialization_radix\s*=\s*(\d+)', joined, re.IGNORECASE)
    radix = int(radix_match.group(1)) if radix_match else 16

    # 提取 vector 部分
    vec_match = re.search(r'memory_initialization_vector\s*=(.*)', joined, re.IGNORECASE | re.DOTALL)
    if not vec_match:
        raise ValueError("找不到 memory_initialization_vector")

    raw = vec_match.group(1)
    # 分割数值（用逗号或空白分隔，去掉末尾的 ;）
    raw = raw.replace(';', ' ')
    tokens = re.split(r'[\s,]+', raw.strip())
    tokens = [t for t in tokens if t]

    with open(mem_path, 'w') as f:
        for tok in tokens:
            if radix == 16:
                val = int(tok, 16)
            elif radix == 10:
                val = int(tok, 10)
            elif radix == 2:
                val = int(tok, 2)
            else:
                val = int(tok, radix)
            f.write(f"{val:08X}\n")

    print(f"[OK] {coe_path} → {mem_path}  ({len(tokens)} words)")

if __name__ == '__main__':
    if len(sys.argv) != 3:
        print("用法: python coe2mem.py <input.coe> <output.mem>")
        sys.exit(1)
    coe2mem(sys.argv[1], sys.argv[2])
