#!/usr/bin/env python3
"""
coe2hex.py — 将 Xilinx .coe 文件转换为 Verilog $readmemh 格式的 .hex 文件

用法:
    python3 coe2hex.py <input.coe> <output.hex> [--depth N]

参数:
    input.coe   : 输入的 Xilinx COE 文件
    output.hex  : 输出的 HEX 文件（$readmemh 格式，每行一个 hex 字）
    --depth N   : 可选，指定内存深度（不足部分补 0）
                  irom.coe → 4096，dram.coe → 65536

示例:
    python3 coe2hex.py irom.coe irom.hex --depth 4096 
    python3 coe2hex.py dram.coe dram.hex --depth 65536 
"""

import sys
import re
import argparse


def parse_coe(path: str):
    """
    解析 .coe 文件，返回 (radix, [数据字符串列表])
    支持 radix=2/10/16，数据可跨行，以逗号或分号分隔
    """
    with open(path, "r", encoding="utf-8", errors="replace") as f:
        content = f.read()

    # 提取 radix
    radix = 16
    m = re.search(r"memory_initialization_radix\s*=\s*(\d+)", content, re.IGNORECASE)
    if m:
        radix = int(m.group(1))

    # 提取数据向量部分（memory_initialization_vector= 之后的内容）
    m = re.search(r"memory_initialization_vector\s*=\s*(.*)", content,
                  re.IGNORECASE | re.DOTALL)
    if not m:
        raise ValueError(f"未找到 memory_initialization_vector，文件格式有误：{path}")

    raw = m.group(1)

    # 去掉注释（; 之后如果不是数据分隔符则跳过整行，这里用简单方式）
    # COE 格式中 ',' 是数据分隔符，';' 是终止符，以 ; 前的内容为准
    raw = raw.split(";")[0]  # 取分号前的部分

    # 按逗号或空白分割，过滤空串
    tokens = re.split(r"[,\s]+", raw)
    tokens = [t.strip() for t in tokens if t.strip()]

    return radix, tokens


def to_hex_word(token: str, radix: int) -> str:
    """将 token 按指定进制转为 8 位 hex 字符串（32-bit word）"""
    value = int(token, radix)
    if value < 0 or value > 0xFFFFFFFF:
        raise ValueError(f"数据超出 32-bit 范围: {token} (radix={radix})")
    return f"{value:08x}"


def convert(input_path: str, output_path: str, depth: int = None):
    print(f"[coe2hex] 读取: {input_path}")
    radix, tokens = parse_coe(input_path)
    print(f"[coe2hex] radix={radix}, 数据条数={len(tokens)}")

    words = []
    for i, tok in enumerate(tokens):
        try:
            words.append(to_hex_word(tok, radix))
        except ValueError as e:
            print(f"[coe2hex] 警告：第 {i+1} 条数据转换失败({e})，跳过", file=sys.stderr)

    # 如果指定了 depth，不足则补 0，超出则截断并警告
    if depth is not None:
        if len(words) > depth:
            print(f"[coe2hex] 警告：数据条数({len(words)}) > 指定深度({depth})，截断", file=sys.stderr)
            words = words[:depth]
        elif len(words) < depth:
            pad = depth - len(words)
            print(f"[coe2hex] 补零 {pad} 条至深度 {depth}")
            words.extend(["00000000"] * pad)

    with open(output_path, "w", encoding="utf-8") as f:
        for w in words:
            f.write(w + "\n")

    print(f"[coe2hex] 写出: {output_path}  ({len(words)} 条)")


def main():
    parser = argparse.ArgumentParser(
        description="将 Xilinx .coe 转换为 $readmemh 格式 .hex"
    )
    parser.add_argument("input",  help="输入 .coe 文件路径")
    parser.add_argument("output", help="输出 .hex 文件路径")
    parser.add_argument("--depth", type=int, default=None,
                        help="内存深度（不足补0，超出截断）")
    args = parser.parse_args()

    try:
        convert(args.input, args.output, args.depth)
        print("[coe2hex] 转换完成。")
    except Exception as e:
        print(f"[coe2hex] 错误: {e}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
