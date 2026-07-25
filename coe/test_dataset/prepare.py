#!/usr/bin/env python3
# ==============================================================================
# 准备脚本 prepare.py
#
# 将官方数据集（dataset）的 COE 文件转换为：
#   1. 供 RTL $readmemh 读取的纯十六进制文件
#   2. 小端序二进制文件
#   3. 供 Spike 差分测试加载的 irom.elf
#   4. 供调试和比对的 irom.dump（带反汇编）和 dram.dump（带地址的原始数据）
#
# 输入：
#   coe/test_dataset/irom.coe
#   coe/test_dataset/dram.coe
#
# 输出：
#   coe/test_dataset/irom.hex
#   coe/test_dataset/dram.hex
#   coe/test_dataset/irom.bin
#   coe/test_dataset/dram.bin
#   coe/test_dataset/irom.elf
#   coe/test_dataset/irom.dump
#   coe/test_dataset/dram.dump 
# ==============================================================================

from pathlib import Path
import os
import re
import shutil
import subprocess

IROM_BASE = 0x80000000
DRAM_BASE = 0x80100000


def parse_coe(path: Path):
    text = path.read_text(errors="replace")

    text = re.sub(r"//.*", "", text)
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)

    match = re.search(
        r"memory_initialization_vector\s*=\s*(.*?);",
        text,
        flags=re.I | re.S,
    )
    if match:
        body = match.group(1)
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
    path.write_text("".join(f"{word:08x}\n" for word in words), encoding="utf-8")


def write_bin_le32(path: Path, words):
    with path.open("wb") as f:
        for word in words:
            f.write(int(word).to_bytes(4, byteorder="little", signed=False))


def write_dump_raw(path: Path, words, base_addr):
    """生成带地址的原始十六进制转储（用于 dram 等纯数据区）"""
    with path.open("w", encoding="utf-8") as f:
        for i, word in enumerate(words):
            addr = base_addr + i * 4
            f.write(f"{addr:08x}: {word:08x}\n")


def find_tool(names):
    for name in names:
        path = shutil.which(name)
        if path:
            return path
    return None


def build_elf(out_dir: Path, out_elf: Path):
    gcc = find_tool([
        "riscv32-unknown-elf-gcc",
        "riscv64-unknown-elf-gcc",
    ])

    if gcc is None:
        raise RuntimeError(
            "Cannot find riscv32-unknown-elf-gcc or riscv64-unknown-elf-gcc; "
            "cannot build irom.elf for Spike."
        )

    asm = out_dir / "irom_image.S"
    lds = out_dir / "irom_link.ld"

    asm.write_text(
        '.section .text, "ax", @progbits\n'
        '.globl _start\n'
        '_start:\n'
        '.incbin "irom.bin"\n'
        '\n'
        '.section .data, "aw", @progbits\n'
        '.incbin "dram.bin"\n',
        encoding="utf-8",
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
        encoding="utf-8",
    )

    cmd = [
        gcc,
        "-nostdlib",
        "-nostartfiles",
        "-march=rv32im_zicsr",
        "-mabi=ilp32",
        "-T",
        str(lds.name),
        str(asm.name),
        "-o",
        str(out_elf.name),
    ]

    print("[DATASET] Building Spike ELF:")
    print("          " + " ".join(cmd))
    subprocess.run(cmd, cwd=out_dir, check=True)


def generate_irom_disassembly(elf_path: Path, dump_path: Path) -> bool:
    # 优先 llvm-objdump，其次 GNU
    objdump_path = find_tool(["llvm-objdump", "riscv32-unknown-elf-objdump", "riscv64-unknown-elf-objdump"])
    if not objdump_path:
        print("[WARN] 未找到反汇编工具")
        return False

    if "llvm" in objdump_path:
        # LLVM 使用 --mattr
        cmd = [
            objdump_path,
            "-d",
            "--mattr=+zba,+zbb,+zbc,+zbs,+zbkb,+zbkx",
            "-m", "riscv32",
            str(elf_path)
        ]
    else:
        # GNU 使用 -M
        cmd = [
            objdump_path,
            "-D", "-S",
            "-m", "riscv",
            "-M", "no-aliases,arch=rv32im_zba_zbb_zbc_zbs_zbkb_zbkx",
            str(elf_path)
        ]

    with dump_path.open("w") as f:
        subprocess.run(cmd, cwd=elf_path.parent, stdout=f, stderr=subprocess.PIPE)
    return True


def main():
    out_dir = Path(__file__).resolve().parent

    irom_coe = out_dir / "irom.coe"
    dram_coe = out_dir / "dram.coe"

    irom_hex = out_dir / "irom.hex"
    dram_hex = out_dir / "dram.hex"

    irom_bin = out_dir / "irom.bin"
    dram_bin = out_dir / "dram.bin"

    irom_dump = out_dir / "irom.dump"
    dram_dump = out_dir / "dram.dump"

    out_elf = out_dir / "irom.elf"

    # ---------- 1. 解析 COE ----------
    irom_words = parse_coe(irom_coe)
    dram_words = parse_coe(dram_coe)

    # ---------- 2. 生成 .hex / .bin ----------
    write_hex(irom_hex, irom_words)
    write_hex(dram_hex, dram_words)
    write_bin_le32(irom_bin, irom_words)
    write_bin_le32(dram_bin, dram_words)

    print(f"[DATASET] {irom_coe} -> {irom_hex} ({len(irom_words)} words)")
    print(f"[DATASET] {dram_coe} -> {dram_hex} ({len(dram_words)} words)")

    # ---------- 3. 构建 ELF ----------
    skip_elf = os.environ.get("DATASET_SKIP_ELF") == "1"
    elf_ready = False
    if skip_elf:
        print("[DATASET] Skipping Spike ELF build (DATASET_SKIP_ELF=1)")
        if out_elf.exists():
            elf_ready = True
            print(f"[DATASET] Reusing existing ELF for dump: {out_elf}")
    else:
        build_elf(out_dir, out_elf)
        elf_ready = True
        print(f"[DATASET] ELF ready: {out_elf}")

    # ---------- 4. 生成 Dump 文件（核心改动）----------
    # 4.1 irom.dump：优先使用 objdump 反汇编（完美复现你贴出的效果）
    success = generate_irom_disassembly(out_elf, irom_dump) if elf_ready else False
    if not success:
        # 如果环境缺少 objdump（比如纯 Windows 无 RISCV 工具链），降级为原始 hex dump
        write_dump_raw(irom_dump, irom_words, IROM_BASE)
        print(f"[DATASET] 降级生成 irom 原始 hex dump: {irom_dump}")
    else:
        print(f"[DATASET] 反汇编 dump 已生成: {irom_dump}")

    # 4.2 dram.dump：DRAM 通常放数据，反汇编无意义，保留原始带地址的十六进制快照
    write_dump_raw(dram_dump, dram_words, DRAM_BASE)
    print(f"[DATASET] dram 原始数据 dump 已生成: {dram_dump}")


if __name__ == "__main__":
    main()
