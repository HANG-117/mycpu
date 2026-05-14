#!/usr/bin/env python3
"""
create_spike_elf.py - 创建标准 RISC-V ELF 文件供 Spike 使用
布局：text 从 offset 0 开始
"""
import struct
import os

def create_elf32_riscv_exe(text_data, entry=0x80000000, output="spike.elf"):
    """
    创建 32-bit RISC-V ELF 可执行文件
    Program header 指向 offset 0
    """
    # Section names in shstrtab
    shstrtab = b'\x00.text\x00.shstrtab\x00'
    name_text = 1
    name_shstrtab = 6

    SHT_NULL = 0
    SHT_PROGBITS = 1
    SHT_STRTAB = 3

    # ELF 结构大小
    ELF_HDR_SIZE = 52
    PHDR_SIZE = 32
    SHDR_SIZE = 40

    # 布局：text 从 offset 0 开始
    text_offset = 0
    text_end = len(text_data)

    # shstrtab 对齐到 4 字节
    shstrtab_offset = (text_end + 3) & ~3
    shstrtab_end = shstrtab_offset + len(shstrtab)

    # Section headers 对齐到 4 字节
    shdr_offset = (shstrtab_end + 3) & ~3

    # ELF Header (放在 text 之后)
    ehdr_file_offset = shdr_offset + SHDR_SIZE * 2  # NULL + .text

    e_ident = b'\x7fELF\x01\x01\x01\x00' + b'\x00' * 8

    ehdr = struct.pack('<16sHHIIIIIHHHHHH',
        e_ident,
        2,                          # ET_EXEC
        0xF3,                       # EM_RISCV
        1,                          # e_version
        entry,                      # e_entry
        ELF_HDR_SIZE,               # e_phoff (program header right after ELF header)
        shdr_offset,                # e_shoff
        0x5010000,                  # e_flags
        ELF_HDR_SIZE,               # e_ehsize
        PHDR_SIZE,                  # e_phentsize
        1,                          # e_phnum
        SHDR_SIZE,                  # e_shentsize
        2,                          # e_shnum (NULL + .text)
        1                           # e_shstrndx
    )

    # Program header
    file_size = ehdr_file_offset + ELF_HDR_SIZE
    phdr = struct.pack('<IIIIIIII',
        1,                          # PT_LOAD
        0,                          # p_offset (file start -> vaddr 0x80000000)
        entry,                      # p_vaddr
        entry,                      # p_paddr
        file_size,                  # p_filesz
        file_size,                  # p_memsz
        5,                          # p_flags (R+X)
        0x1000                      # p_align
    )

    # Section header 0: NULL
    shdr_null = struct.pack('<IIIIIIIIII', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)

    # Section header 1: .text
    shdr_text = struct.pack('<IIIIIIIIII',
        name_text,                   # sh_name
        SHT_PROGBITS,               # sh_type
        6,                          # sh_flags (SHF_ALLOC | SHF_EXECINSTR)
        entry,                      # sh_addr
        text_offset,                # sh_offset
        len(text_data),             # sh_size
        0,                          # sh_link
        0,                          # sh_info
        0x1000,                     # sh_addralign
        0                           # sh_entsize
    )

    # Section header 2: .shstrtab
    shdr_shstrtab = struct.pack('<IIIIIIIIII',
        name_shstrtab,
        SHT_STRTAB,
        0,
        0,
        shstrtab_offset,
        len(shstrtab),
        0, 0, 1, 0
    )

    # 写入 ELF
    with open(output, 'wb') as f:
        # 1. Text 数据 (从 offset 0)
        f.write(text_data)

        # 2. shstrtab (对齐)
        pos = f.tell()
        if pos < shstrtab_offset:
            f.write(b'\x00' * (shstrtab_offset - pos))
        f.write(shstrtab)

        # 3. Section headers
        pos = f.tell()
        if pos < shdr_offset:
            f.write(b'\x00' * (shdr_offset - pos))
        f.write(shdr_null)
        f.write(shdr_text)
        f.write(shdr_shstrtab)

        # 4. ELF header (在最后!)
        pos = f.tell()
        if pos < ehdr_file_offset:
            f.write(b'\x00' * (ehdr_file_offset - pos))
        f.write(ehdr)

        # 5. Program header (紧跟 ELF header)
        f.write(phdr)

    print(f"[OK] Created {output}")
    print(f"     Entry: 0x{entry:08x}")
    print(f"     Text: 0x{text_offset:08x} - 0x{text_offset + len(text_data):08x}")
    print(f"     File size: {file_size} bytes")

def hex_to_bin(hex_file):
    """将 hex 文件转换为 binary"""
    data = bytearray()
    with open(hex_file, 'r') as f:
        for line in f:
            line = line.strip()
            if line:
                val = int(line, 16)
                data.extend(struct.pack('<I', val))
    return bytes(data)

def main():
    script_dir = os.path.dirname(os.path.abspath(__file__))
    irom_hex = os.path.join(script_dir, "irom.hex")
    output_elf = os.path.join(script_dir, "spike_irom.elf")

    print("[INFO] Creating ELF for Spike...")
    print(f"       Input: {irom_hex}")

    text_data = hex_to_bin(irom_hex)
    create_elf32_riscv_exe(text_data, entry=0x80000000, output=output_elf)

    print("\n[INFO] Test with:")
    print(f"       spike --isa RV32I -l {output_elf}")

if __name__ == '__main__':
    main()
