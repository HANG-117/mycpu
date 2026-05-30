#!/usr/bin/env python3
import os
import subprocess
from pathlib import Path
import time # 新增

def main():
    # 获取当前目录路径 (tests目录)
    base_dir = Path(".")
    elf_dir = base_dir / "elf"
    bin_dir = base_dir / "bin"
    hex_dir = base_dir / "hex"
    bin2hex_script = base_dir / "bin2hex.py"

    # 如果 bin 和 hex 文件夹不存在，自动创建
    bin_dir.mkdir(parents=True, exist_ok=True)
    hex_dir.mkdir(parents=True, exist_ok=True)

    # 检查前提条件
    if not elf_dir.exists():
        print(f"❌ 错误: 找不到 {elf_dir} 文件夹！")
        return
    if not bin2hex_script.exists():
        print(f"❌ 错误: 找不到 {bin2hex_script} 转换脚本！")
        return

    # 遍历 elf 文件夹下的所有文件 (忽略隐藏文件)
    elf_files = sorted([f for f in elf_dir.iterdir() if f.is_file() and not f.name.startswith('.')])

    if not elf_files:
        print("⚠️ elf 文件夹是空的，没有找到可转换的文件。")
        return

    print("=======================================================")
    print(f" 🚀找到 {len(elf_files)} 个 ELF 文件，开始批量转换...")
    print("=======================================================\n")

    success_count = 0
    fail_count = 0
    skip_count = 0

    for elf_file in elf_files:
        file_name = elf_file.name
        
        # 目标文件路径
        bin_file = bin_dir / f"{file_name}.bin"
        hex_file = hex_dir / f"{file_name}.hex"

        # ---------------------------------------------------------
        # 【新增】增量转换检查逻辑
        # ---------------------------------------------------------
        should_convert = True
        
        if hex_file.exists():
            # 获取修改时间戳
            elf_mtime = elf_file.stat().st_mtime
            hex_mtime = hex_file.stat().st_mtime
            
            # 如果 hex 文件比 elf 文件新，说明不需要转换
            if hex_mtime >= elf_mtime:
                should_convert = False

        if not should_convert:
            print(f"⏭️  跳过转换: {file_name:<25} (Up-to-date)")
            skip_count += 1
            success_count += 1
            continue

        print(f"⏳ 正在转换: {file_name:<25} ... ", end="", flush=True)

        # ---------------------------------------------------------
        # 第一步: 使用 objcopy 将 ELF 提取为 BIN (纯二进制)
        # ---------------------------------------------------------
        objcopy_cmd = [
            "riscv64-unknown-elf-objcopy",
            "-O", "binary",
            str(elf_file),
            str(bin_file)
        ]
        res_bin = subprocess.run(objcopy_cmd, capture_output=True, text=True)

        if res_bin.returncode != 0:
            print("[\033[91m失败 FAILED @ ELF->BIN\033[0m]")
            print(res_bin.stderr)
            fail_count += 1
            continue

        # ---------------------------------------------------------
        # 第二步: 使用你的 bin2hex.py 将 BIN 转为 HEX
        # ---------------------------------------------------------
        hex_cmd = [
            "python3",
            str(bin2hex_script),
            str(bin_file),
            str(hex_file)
        ]
        res_hex = subprocess.run(hex_cmd, capture_output=True, text=True)

        if res_hex.returncode != 0:
            print("[\033[91m失败 FAILED @ BIN->HEX\033[0m]")
            print(res_hex.stderr)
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

if __name__ == "__main__":
    main()