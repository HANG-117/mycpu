#!/usr/bin/env python3
"""
import_rtthread_dataset.py — 将带操作系统（RT-Thread Nano）的 myCPU 镜像
导入到数据集目录，供 Spike 差分测试使用。

源产物（由 mycpu_rtthread_nano 工程构建生成）：
    mycpu_rtthread_nano/build/rtthread_mycpu.elf   (完整 ELF，含正确 VMA/LMA)
    mycpu_rtthread_nano/build/rtthread_mycpu.irom.bin
        (objcopy flat binary: IROM code + rodata + data initializer)

关键说明：
  - RT-Thread 的 .text/.rodata 位于 0x8000_0000（IROM），.data 初值以
    `AT> irom` 存放在 IROM（LMA=0x80007294），运行时由 _start 拷贝到 DRAM。
  - 因此 IROM 需要容纳 code+rodata+data-init（即扁平的 .bin），
    而 DRAM 启动时为空，由启动代码填充 .data / 清零 .bss。
  - Spike 差分引用的是“原始 rtthread_mycpu.elf”，不做 prepare.py 那种
    重新链接，避免破坏其真实的段地址布局。

输出：
    coe/rtthread_dataset/nanokernel.coe        (单镜像 IROM coe，Vivado 格式)
    coe/rtthread_dataset/nanokernel.irom.hex
    coe/rtthread_dataset/nanokernel.dram.hex  (全 0，DRAM 启动内容)
    coe/rtthread_dataset/nanokernel.dram.coe
    coe/rtthread_dataset/nanokernel.elf       (Spike 差分加载用)
    coe/rtthread_dataset/manifest.txt
"""

from pathlib import Path
import re
import shutil
import subprocess

IROM_BASE   = 0x80000000
DRAM_BASE   = 0x80100000
IROM_DEPTH  = 16384   # 64KB words
DRAM_DEPTH  = 65536   # 256KB words

RT_SRC_DIR   = Path(__file__).resolve().parent.parent / "mycpu_rtthread_nano" / "build"
RT_ELF       = RT_SRC_DIR / "rtthread_mycpu.elf"
RT_BIN       = RT_SRC_DIR / "rtthread_mycpu.irom.bin"

OUT_DIR      = Path(__file__).resolve().parent.parent / "coe" / "rtthread_dataset"
OUT_COE      = OUT_DIR / "nanokernel.coe"
OUT_IROM_HEX = OUT_DIR / "nanokernel.irom.hex"
OUT_DRAM_HEX = OUT_DIR / "nanokernel.dram.hex"
OUT_DRAM_COE = OUT_DIR / "nanokernel.dram.coe"
OUT_ELF      = OUT_DIR / "nanokernel.elf"
OUT_MANI     = OUT_DIR / "manifest.txt"


def words_from_bin(path: Path):
    """读取扁平二进制，按 32-bit 小端拆成 words 列表。"""
    data = path.read_bytes()
    if len(data) % 4:
        data += b"\x00" * (4 - len(data) % 4)
    words = []
    for i in range(0, len(data), 4):
        word = data[i] | (data[i + 1] << 8) | (data[i + 2] << 16) | (data[i + 3] << 24)
        words.append(word)
    return words


def write_hex(path: Path, words, depth=None):
    if depth is not None:
        if len(words) > depth:
            words = words[:depth]
        else:
            words = list(words) + [0] * (depth - len(words))
    path.write_text("".join(f"{w:08x}\n" for w in words), encoding="utf-8")


def write_coe(path: Path, words, depth=None):
    if depth is not None:
        if len(words) > depth:
            words = words[:depth]
        else:
            words = list(words) + [0] * (depth - len(words))
    body = ",\n".join(f"{w:08x}" for w in words)
    path.write_text(
        "MEMORY_INITIALIZATION_RADIX=16;\n"
        "MEMORY_INITIALIZATION_VECTOR=\n" + body + ";\n",
        encoding="utf-8",
    )


def main():
    if not RT_ELF.exists() or not RT_BIN.exists():
        raise SystemExit(
            f"[RT-OS] Missing RT-Thread build artifacts under {RT_SRC_DIR.parent}\n"
            "        Run: make rtthread_nano_build\n"
        )

    OUT_DIR.mkdir(parents=True, exist_ok=True)

    irom_words = words_from_bin(RT_BIN)
    print(f"[RT-OS] IROM words = {len(irom_words)} (0x{len(irom_words)*4:x} bytes at 0x{IROM_BASE:08x})")

    # --- DRAM 启动为空，由 _start 填充；显式全 0 保证 RTL/Spike 一致 ---
    dram_words = [0] * DRAM_DEPTH

    # --- 单镜像 IROM coe（供 Vivado/综合参考）---
    write_coe(OUT_COE, irom_words, IROM_DEPTH)
    print(f"[RT-OS] wrote {OUT_COE} ({IROM_DEPTH} words, zero-padded)")

    # --- RTL readmemh hex ---
    write_hex(OUT_IROM_HEX, irom_words)
    print(f"[RT-OS] wrote {OUT_IROM_HEX} ({len(irom_words)} words)")

    write_hex(OUT_DRAM_HEX, dram_words)
    print(f"[RT-OS] wrote {OUT_DRAM_HEX} ({DRAM_DEPTH} words, zero-filled)")

    write_coe(OUT_DRAM_COE, dram_words, DRAM_DEPTH)
    print(f"[RT-OS] wrote {OUT_DRAM_COE} ({DRAM_DEPTH} words, zero-filled)")

    # --- Spike 差分直接复用原始 ELF ---
    shutil.copy2(RT_ELF, OUT_ELF)
    print(f"[RT-OS] copied {RT_ELF.name} -> {OUT_ELF}")

    # --- manifest ---
    OUT_MANI.write_text(
        "image=rtthread_nano_nanokernel\n"
        f"elf={OUT_ELF.relative_to(Path.cwd()) if OUT_ELF.is_absolute() else OUT_ELF}\n"
        f"irom_hex={OUT_IROM_HEX}\n"
        f"dram_hex={OUT_DRAM_HEX}\n"
        f"irom_coe={OUT_COE}\n"
        f"dram_coe={OUT_DRAM_COE}\n"
        f"irom_words={len(irom_words)}/{IROM_DEPTH}\n"
        f"dram_words={DRAM_DEPTH}/{DRAM_DEPTH}\n"
        "reset_pc=0x80000000\n"
        "os=rt-thread-nano\n"
        "note=Spike difftest uses original rtthread_mycpu.elf (no re-link)\n",
        encoding="utf-8",
    )
    print(f"[RT-OS] wrote {OUT_MANI}")

    print("[RT-OS] Import complete.")


if __name__ == "__main__":
    main()
