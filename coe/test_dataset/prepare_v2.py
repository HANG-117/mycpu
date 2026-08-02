#!/usr/bin/env python3
# ==============================================================================
# prepare_v2.py
#
# 把官方 COE 转成：
#   1. IROM/DRAM 可供 $readmemh 读取的纯 hex 文件
#   2. IROM/DRAM 小端 binary 文件
#   3. 供 Spike difftest 加载的 v2.elf
#
# 默认输入：
#   coe/test_dataset/irom-v2.coe
#   coe/test_dataset/dram-v2.coe
#
# 默认输出：
#   coe/test_dataset/irom-v2.hex
#   coe/test_dataset/dram-v2.hex
#   coe/test_dataset/v2.elf
# ==============================================================================

from pathlib import Path
import os
import re
import shutil
import subprocess
import sys

IROM_BASE = 0x80000000
DRAM_BASE = 0x80100000

def parse_coe(path: Path):
    text = path.read_text(errors="replace")

    # 去掉常见注释，避免注释里的十六进制数被误识别。
    text = re.sub(r"//.*", "", text)
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)

    m = re.search(r"memory_initialization_vector\s*=\s*(.*?);", text, flags=re.I | re.S)
    if m:
        body = m.group(1)
    else:
        parts = re.split(r"memory_initialization_vector\s*=", text, flags=re.I)
        body = parts[-1] if len(parts) > 1 else text

    words = []
    for token in re.findall(r"\b[0-9a-fA-F]+\b", body):
        value = int(token, 16)
        if value > 0xFFFFFFFF:
            raise ValueError(f"{path}: COE word wider than 32-bit: {token}")
        words.append(value)

    if not words:
        raise ValueError(f"{path}: no hex words found")

    return words

def write_hex(path: Path, words):
    path.write_text("".join(f"{w:08x}\n" for w in words), encoding="utf-8")

def write_bin_le32(path: Path, words):
    with path.open("wb") as f:
        for w in words:
            # RTL 的 IROM/BRAM 以 32-bit word 读入；Spike 的内存是小端 byte memory。
            f.write(int(w).to_bytes(4, byteorder="little", signed=False))

def find_tool(names):
    for name in names:
        p = shutil.which(name)
        if p:
            return p
    return None

def select_march(gcc):
    for march in ("rv32im_zicsr", "rv32im"):
        cmd = [
            gcc,
            "-x", "c", "-",
            "-c",
            f"-march={march}",
            "-mabi=ilp32",
            "-o", os.devnull,
        ]
        result = subprocess.run(
            cmd,
            input=b"",
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            check=False,
        )
        if result.returncode == 0:
            return march

    raise RuntimeError("toolchain does not support rv32im_zicsr or rv32im")

def build_elf(out_dir: Path, irom_bin: Path, dram_bin: Path, out_elf: Path):
    gcc = find_tool([
        "riscv32-unknown-elf-gcc",
        "riscv64-unknown-elf-gcc",
    ])

    if gcc is None:
        raise RuntimeError(
            "找不到 riscv32-unknown-elf-gcc 或 riscv64-unknown-elf-gcc，"
            "无法生成给 Spike 加载的 v2.elf。"
        )

    march = select_march(gcc)

    asm = out_dir / "v2_image.S"
    lds = out_dir / "v2_link.ld"

    asm.write_text(
        '.section .text, "ax", @progbits\n'
        '.globl _start\n'
        '_start:\n'
        '.incbin "irom-v2.bin"\n'
        '\n'
        '.section .data, "aw", @progbits\n'
        '.incbin "dram-v2.bin"\n',
        encoding="utf-8"
    )

    lds.write_text(
        "ENTRY(_start)\n"
        "SECTIONS\n"
        "{\n"
        f"  . = 0x{IROM_BASE:08x};\n"
        "  .text : { *(.text*) }\n"
        "\n"
        f"  . = 0x{DRAM_BASE:08x};\n"
        "  .data : { *(.data*) }\n"
        "\n"
        "  /DISCARD/ : { *(.comment*) *(.riscv.attributes*) *(.note*) }\n"
        "}\n",
        encoding="utf-8"
    )

    cmd = [
        gcc,
        "-nostdlib",
        "-nostartfiles",
        f"-march={march}",
        "-mabi=ilp32",
        "-T", str(lds.name),
        str(asm.name),
        "-o", str(out_elf.name),
    ]

    print("[V2] Building Spike ELF:")
    print("     " + " ".join(cmd))
    subprocess.run(cmd, cwd=out_dir, check=True)

def main():
    out_dir = Path(__file__).resolve().parent

    irom_coe = out_dir / "irom-v2.coe"
    dram_coe = out_dir / "dram-v2.coe"

    irom_hex = out_dir / "irom-v2.hex"
    dram_hex = out_dir / "dram-v2.hex"

    irom_bin = out_dir / "irom-v2.bin"
    dram_bin = out_dir / "dram-v2.bin"

    out_elf = out_dir / "v2.elf"

    irom_words = parse_coe(irom_coe)
    dram_words = parse_coe(dram_coe)

    write_hex(irom_hex, irom_words)
    write_hex(dram_hex, dram_words)
    write_bin_le32(irom_bin, irom_words)
    write_bin_le32(dram_bin, dram_words)

    print(f"[V2] {irom_coe} -> {irom_hex} ({len(irom_words)} words)")
    print(f"[V2] {dram_coe} -> {dram_hex} ({len(dram_words)} words)")

    build_elf(out_dir, irom_bin, dram_bin, out_elf)
    print(f"[V2] ELF ready: {out_elf}")

if __name__ == "__main__":
    main()
