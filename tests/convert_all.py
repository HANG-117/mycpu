#!/usr/bin/env python3
import fnmatch
import shutil
import struct
import subprocess
import sys
from pathlib import Path


for stream in (sys.stdout, sys.stderr):
    if hasattr(stream, "reconfigure"):
        stream.reconfigure(encoding="utf-8", errors="backslashreplace")


def extract_elf32_sections(elf_path: Path, output_path: Path, patterns: tuple[str, ...]) -> None:
    """Write selected ELF32 sections with GNU objcopy -O binary semantics.

    The checked-in tests are little-endian RV32 ELF files with identical VMA
    and LMA values.  Keeping this small fallback in-tree lets a prebuilt ELF
    dataset run on hosts that have Spike but not a RISC-V cross-binutils
    package.  A real riscv64-unknown-elf-objcopy remains the preferred path.
    """
    image = elf_path.read_bytes()
    if len(image) < 52 or image[:4] != b"\x7fELF":
        raise ValueError(f"{elf_path} is not an ELF file")
    if image[4] != 1 or image[5] != 1:
        raise ValueError(f"{elf_path} is not a little-endian ELF32 file")

    section_offset = struct.unpack_from("<I", image, 32)[0]
    section_size = struct.unpack_from("<H", image, 46)[0]
    section_count = struct.unpack_from("<H", image, 48)[0]
    string_index = struct.unpack_from("<H", image, 50)[0]
    if section_size < 40 or section_count == 0 or string_index >= section_count:
        raise ValueError(f"{elf_path} has an unsupported section table")
    if section_offset + section_size * section_count > len(image):
        raise ValueError(f"{elf_path} has a truncated section table")

    headers: list[tuple[int, int, int, int, int, int]] = []
    for index in range(section_count):
        offset = section_offset + index * section_size
        headers.append(struct.unpack_from("<IIIIII", image, offset))

    _, string_type, _, _, string_offset, string_size = headers[string_index]
    if string_type == 8 or string_offset + string_size > len(image):
        raise ValueError(f"{elf_path} has an invalid section-name table")
    strings = image[string_offset:string_offset + string_size]

    selected: list[tuple[int, bytes, str]] = []
    for name_offset, section_type, _, address, file_offset, payload_size in headers:
        if name_offset >= len(strings):
            raise ValueError(f"{elf_path} has an invalid section name offset")
        name_end = strings.find(b"\0", name_offset)
        if name_end < 0:
            raise ValueError(f"{elf_path} has an unterminated section name")
        name = strings[name_offset:name_end].decode("ascii", errors="strict")
        if not any(fnmatch.fnmatchcase(name, pattern) for pattern in patterns):
            continue

        if section_type == 8:  # SHT_NOBITS has no payload in the ELF file.
            continue
        if file_offset + payload_size > len(image):
            raise ValueError(f"{elf_path} section {name} is truncated")
        selected.append((address, image[file_offset:file_offset + payload_size], name))

    if not selected:
        output_path.write_bytes(b"")
        return

    base = min(address for address, _, _ in selected)
    end = max(address + len(payload) for address, payload, _ in selected)
    output = bytearray(end - base)
    occupied: list[tuple[int, int, str]] = []
    for address, payload, name in sorted(selected):
        start = address - base
        stop = start + len(payload)
        for old_start, old_stop, old_name in occupied:
            if start < old_stop and old_start < stop:
                raise ValueError(f"{elf_path} sections {old_name} and {name} overlap")
        output[start:stop] = payload
        occupied.append((start, stop, name))
    output_path.write_bytes(output)


def main() -> int:
    # 获取当前目录路径 (tests目录)
    base_dir = Path(".")
    elf_dir = base_dir / "elf"
    bin_dir = base_dir / "bin"
    hex_dir = base_dir / "hex"
    hex_ram_dir = base_dir / "hex_ram"
    bin2hex_script = base_dir / "bin2hex.py"

    # 如果 bin、hex 和 hex_ram 文件夹不存在，自动创建
    bin_dir.mkdir(parents=True, exist_ok=True)
    hex_dir.mkdir(parents=True, exist_ok=True)
    hex_ram_dir.mkdir(parents=True, exist_ok=True)

    # 检查前提条件
    if not elf_dir.exists():
        print(f"❌ 错误: 找不到 {elf_dir} 文件夹！")
        return 1
    if not bin2hex_script.exists():
        print(f"❌ 错误: 找不到 {bin2hex_script} 转换脚本！")
        return 1

    objcopy = "riscv64-unknown-elf-objcopy"
    objcopy_available = shutil.which(objcopy) is not None
    if not objcopy_available:
        print(f"WARNING: {objcopy} not found; using the ELF32 section fallback")

    # 遍历 elf 文件夹下的所有文件 (忽略隐藏文件)
    elf_files = sorted([f for f in elf_dir.iterdir() if f.is_file() and not f.name.startswith('.')])

    if not elf_files:
        print("⚠️ elf 文件夹是空的，没有找到可转换的文件。")
        return 1

    print("=======================================================")
    print(f" 🚀找到 {len(elf_files)} 个 ELF 文件，开始批量转换...")
    print("=======================================================\n")

    success_count = 0
    fail_count = 0
    skip_count = 0

    for elf_file in elf_files:
        file_name = elf_file.name
        
        # 目标文件路径
        irom_bin_file = bin_dir / f"{file_name}.irom.bin"
        dram_bin_file = bin_dir / f"{file_name}.dram.bin"
        irom_hex_file = hex_dir / f"{file_name}.irom.hex"
        dram_hex_file = hex_ram_dir / f"{file_name}.dram.hex"

        # ---------------------------------------------------------
        # 增量转换检查逻辑
        # ---------------------------------------------------------
        should_convert = True
        
        outputs = (
            irom_bin_file,
            dram_bin_file,
            irom_hex_file,
            dram_hex_file,
        )
        if all(path.exists() for path in outputs):
            elf_mtime = elf_file.stat().st_mtime
            if all(path.stat().st_mtime >= elf_mtime for path in outputs):
                should_convert = False

        if not should_convert:
            print(f"⏭️  跳过转换: {file_name:<25} (Up-to-date)")
            skip_count += 1
            success_count += 1
            continue

        print(f"⏳ 正在转换: {file_name:<25} ... ", end="", flush=True)

        # ---------------------------------------------------------
        # 第一步: 使用 objcopy 将 ELF 分离为 IROM / DRAM BIN
        # ---------------------------------------------------------
        if objcopy_available:
            irom_objcopy_cmd = [
                objcopy,
                "--only-section=.text.init",
                "--only-section=.text",
                "--only-section=.text.*",
                "-O", "binary",
                str(elf_file),
                str(irom_bin_file)
            ]
            res_irom_bin = subprocess.run(irom_objcopy_cmd, capture_output=True, text=True)

            if res_irom_bin.returncode != 0:
                print("[\033[91m失败 FAILED @ ELF->IROM.BIN\033[0m]")
                print(res_irom_bin.stderr)
                fail_count += 1
                continue

            dram_objcopy_cmd = [
                objcopy,
                "--only-section=.rodata",
                "--only-section=.srodata",
                "--only-section=.data",
                "--only-section=.sdata",
                "-O", "binary",
                str(elf_file),
                str(dram_bin_file)
            ]
            res_dram_bin = subprocess.run(dram_objcopy_cmd, capture_output=True, text=True)

            if res_dram_bin.returncode != 0:
                print("[\033[91m失败 FAILED @ ELF->DRAM.BIN\033[0m]")
                print(res_dram_bin.stderr)
                fail_count += 1
                continue
        else:
            try:
                extract_elf32_sections(
                    elf_file, irom_bin_file, (".text.init", ".text", ".text.*")
                )
                extract_elf32_sections(
                    elf_file, dram_bin_file, (".rodata", ".srodata", ".data", ".sdata")
                )
            except (OSError, UnicodeError, ValueError, struct.error) as exc:
                print("[\033[91mFAILED @ ELF32 fallback\033[0m]")
                print(exc)
                fail_count += 1
                continue

        # ---------------------------------------------------------
        # 第二步: 使用你的 bin2hex.py 将 IROM / DRAM BIN 转为 HEX
        # ---------------------------------------------------------
        irom_hex_cmd = [
            sys.executable,
            str(bin2hex_script),
            str(irom_bin_file),
            str(irom_hex_file)
        ]
        res_irom_hex = subprocess.run(irom_hex_cmd, capture_output=True, text=True)

        if res_irom_hex.returncode != 0:
            print("[\033[91m失败 FAILED @ IROM.BIN->HEX\033[0m]")
            print(res_irom_hex.stderr)
            fail_count += 1
            continue

        dram_hex_cmd = [
            sys.executable,
            str(bin2hex_script),
            str(dram_bin_file),
            str(dram_hex_file)
        ]
        res_dram_hex = subprocess.run(dram_hex_cmd, capture_output=True, text=True)

        if res_dram_hex.returncode != 0:
            print("[\033[91m失败 FAILED @ DRAM.BIN->HEX\033[0m]")
            print(res_dram_hex.stderr)
            fail_count += 1
            continue

        print("[\033[92m成功 SUCCESS\033[0m]")
        success_count += 1

    # 打印总结
    print("\n=======================================================")
    print(" 📊 批量转换完成报告")
    print("=======================================================")
    print(f"总计处理 : {len(elf_files)} 个")
    print(f"\033[92m成功/跳过 : {success_count} 个\033[0m")
    if skip_count > 0:
        print(f"   └─ 其中跳过: {skip_count} 个 (无需重新转换)")
    if fail_count > 0:
        print(f"\033[91m失败     : {fail_count} 个\033[0m")
    print("=======================================================\n")
    return 1 if fail_count else 0

if __name__ == "__main__":
    raise SystemExit(main())
