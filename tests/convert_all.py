#!/usr/bin/env python3
import shutil
import subprocess
import sys
from pathlib import Path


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
    if shutil.which(objcopy) is None:
        print(f"❌ 错误: 找不到 {objcopy}")
        return 1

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
