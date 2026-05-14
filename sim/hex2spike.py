#!/usr/bin/env python3
"""
hex2spike.py - 将 irom.hex 转换为可被 Spike 执行的 ELF 文件
适配 myCPU 的内存布局：IROM=0x80000000, DRAM=0x80200000
"""
import struct
import sys
import os

def hex_to_bin(hex_file, bin_file):
    """将 hex 文件转换为 binary"""
    with open(hex_file, 'r') as f:
        content = f.read()

    with open(bin_file, 'wb') as f:
        for line in content.strip().split('\n'):
            line = line.strip()
            if line:
                # 每行一个32位指令，little-endian
                val = int(line, 16)
                f.write(struct.pack('<I', val))

    print(f"[OK] Converted {hex_file} -> {bin_file}")

def bin_to_elf(bin_file, elf_file, entry=0x80000000):
    """将 binary 文件包装成 ELF (32-bit RISC-V)
    入口地址使用 0x80000000 匹配 myCPU 复位向量
    """
    with open(bin_file, 'rb') as f:
        data = f.read()

    # ELF32 header
    EI_MAG = b'\x7fELF'
    EI_CLASS = b'\x01'  # 32-bit
    EI_DATA = b'\x01'   # Little-endian
    EI_VERSION = b'\x01'
    EI_OSABI = b'\x00'
    EI_ABIVERSION = b'\x00'
    EI_PAD = b'\x00' * 7

    e_type = struct.pack('<H', 2)       # ET_EXEC
    e_machine = struct.pack('<H', 0xF3) # EM_RISCV
    e_version = struct.pack('<I', 1)
    e_entry = struct.pack('<I', entry)
    e_phoff = struct.pack('<I', 52)     # Program header offset
    e_shoff = struct.pack('<I', 0)      # No section header
    e_flags = struct.pack('<I', 0x5010000) # RISC-V with RV32I
    e_ehsize = struct.pack('<H', 52)
    e_phentsize = struct.pack('<H', 32)
    e_phnum = struct.pack('<H', 1)      # One program header
    e_shentsize = struct.pack('<H', 0)
    e_shnum = struct.pack('<H', 0)
    e_shstrndx = struct.pack('<H', 0)

    ehdr = (EI_MAG + EI_CLASS + EI_DATA + EI_VERSION + EI_OSABI +
            EI_ABIVERSION + EI_PAD + e_type + e_machine + e_version +
            e_entry + e_phoff + e_shoff + e_flags + e_ehsize +
            e_phentsize + e_phnum + e_shentsize + e_shnum + e_shstrndx)

    # Program header: LOAD segment
    p_type = struct.pack('<I', 1)       # PT_LOAD
    p_offset = struct.pack('<I', 0)
    p_vaddr = struct.pack('<I', entry)
    p_paddr = struct.pack('<I', entry)
    p_filesz = struct.pack('<I', len(data))
    p_memsz = struct.pack('<I', len(data))
    p_flags = struct.pack('<I', 5)      # R+X
    p_align = struct.pack('<I', 0x1000)

    phdr = p_type + p_offset + p_vaddr + p_paddr + p_filesz + p_memsz + p_flags + p_align

    with open(elf_file, 'wb') as f:
        f.write(ehdr)
        f.write(phdr)
        f.write(data)

    print(f"[OK] Created ELF: {elf_file} (entry: 0x{entry:08x}, size: {len(data)} bytes)")

def main():
    # 路径
    irom_hex = "/Users/gaohang/Desktop/mycpu/sim/irom.hex"
    output_elf = "/Users/gaohang/Desktop/mycpu/sim/spike_irom.elf"

    # myCPU 内存布局
    IROM_BASE = 0x80000000  # myCPU 的 IROM 基地址

    # 创建临时目录
    tmpdir = "/tmp/spike_trace"
    os.makedirs(tmpdir, exist_ok=True)

    irom_bin = f"{tmpdir}/irom.bin"

    # 转换 irom
    hex_to_bin(irom_hex, irom_bin)

    # 创建 ELF，入口地址 0x80000000
    bin_to_elf(irom_bin, output_elf, entry=IROM_BASE)

    print(f"\n[INFO] ELF file ready: {output_elf}")
    print(f"[INFO] Run: spike --isa RV32I {output_elf}")

if __name__ == '__main__':
    main()
