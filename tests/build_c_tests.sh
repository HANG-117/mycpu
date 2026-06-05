#!/bin/bash

# ==============================================================================
# 批量编译 src 目录下的 C 语言测试用例 (增量编译版)
# ==============================================================================

# 确保必要的文件夹存在（如果不存在则创建）
mkdir -p elf bin hex hex_ram dump logs

# 检查必备文件
if [ ! -f "start.s" ]; then
    echo "❌ 错误: 找不到启动文件 start.s"
    exit 1
fi

if [ ! -f "link.ld" ]; then
    echo "❌ 错误: 找不到链接脚本 link.ld"
    exit 1
fi

if [ ! -f "bin2hex.py" ]; then
    echo "❌ 错误: 找不到转换脚本 bin2hex.py"
    exit 1
fi

# 检查 src 目录下是否有 .c 文件
shopt -s nullglob
c_files=(src/*.c)
if [ ${#c_files[@]} -eq 0 ]; then
    echo "⚠️  src 目录下没有找到任何 .c 文件"
    exit 0
fi

echo "======================================================="
echo " 🚀 开始批量编译 C 语言测试用例 (${#c_files[@]} 个)"
echo "======================================================="

success_count=0
fail_count=0
skip_count=0

# 遍历所有的 .c 文件
for c_file in "${c_files[@]}"; do
    # 提取纯文件名 (例如从 "src/main.c" 提取出 "main")
    base_name=$(basename "$c_file" .c)
    
    # 定义输出文件路径
    elf_out="elf/${base_name}"
    irom_bin_out="bin/${base_name}.irom.bin"
    dram_bin_out="bin/${base_name}.dram.bin"
    irom_hex_out="hex/${base_name}.irom.hex"
    dram_hex_out="hex_ram/${base_name}.dram.hex"
    dump_out="dump/${base_name}.dump"

    # ---------------------------------------------------------
    # 【新增】增量编译检查逻辑
    # ---------------------------------------------------------
    # 如果 ELF 存在，且 ELF 比 .c 文件、start.s、link.ld 都新，则跳过
    if [ -f "$elf_out" ] && \
       [ "$elf_out" -nt "$c_file" ] && \
       [ "$elf_out" -nt "start.s" ] && \
       [ "$elf_out" -nt "link.ld" ]; then
        
        # 额外检查：如果 ELF 存在但后续的 bin/hex 缺失，建议重新生成后续步骤，或者强制重编
        # 这里为了简单起见，如果 ELF 是最新的，我们假设整个流程都是有效的。
        # 如果你担心 bin/hex 被误删，可以取消下面这行的注释来强制重编：
        # if [ ! -f "$bin_out" ] || [ ! -f "$hex_out" ]; then : ; else 
        
        printf "⏭️  跳过编译: %-20s (Up-to-date)\n" "$base_name"
        skip_count=$((skip_count + 1))
        success_count=$((success_count + 1)) # 计入成功总数，因为它是可用的
        continue
        # fi
    fi

    printf "⏳ 正在编译: %-20s ... " "$base_name"

    # 1. 编译 (C文件 + 启动汇编) -> 放入 elf 目录，不带后缀
    riscv64-unknown-elf-gcc \
        -march=rv32im_zicsr -mabi=ilp32 \
        -mcmodel=medany -ffreestanding \
        -nostdlib -nostartfiles \
        -T link.ld \
        start.s "$c_file" -o "$elf_out" 2> logs/compile_${base_name}.log

    if [ $? -ne 0 ]; then
        echo -e "[\033[91m失败 FAILED @ GCC\033[0m]"
        fail_count=$((fail_count + 1))
        continue
    fi

    # 2. 从编译出的文件生成反汇编文件 -> .dump
    riscv64-unknown-elf-objdump -d "$elf_out" > "$dump_out"

    # 3. 提取 IROM / DRAM 纯二进制文件 -> .irom.bin .dram.bin
    riscv64-unknown-elf-objcopy --only-section=.text -O binary "$elf_out" "$irom_bin_out" 2>> logs/compile_${base_name}.log
    if [ $? -ne 0 ]; then
        echo -e "[\033[91m失败 FAILED @ OBJCOPY IROM\033[0m]"
        fail_count=$((fail_count + 1))
        continue
    fi

    riscv64-unknown-elf-objcopy --only-section=.rodata --only-section=.srodata --only-section=.data --only-section=.sdata -O binary "$elf_out" "$dram_bin_out" 2>> logs/compile_${base_name}.log
    if [ $? -ne 0 ]; then
        echo -e "[\033[91m失败 FAILED @ OBJCOPY DRAM\033[0m]"
        fail_count=$((fail_count + 1))
        continue
    fi

    # 4. 将 IROM / DRAM BIN 转换为 HEX -> .irom.hex .dram.hex
    python3 bin2hex.py "$irom_bin_out" "$irom_hex_out" >> logs/compile_${base_name}.log 2>&1
    if [ $? -ne 0 ]; then
        echo -e "[\033[91m失败 FAILED @ BIN2HEX IROM\033[0m]"
        fail_count=$((fail_count + 1))
        continue
    fi

    python3 bin2hex.py "$dram_bin_out" "$dram_hex_out" >> logs/compile_${base_name}.log 2>&1
    if [ $? -ne 0 ]; then
        echo -e "[\033[91m失败 FAILED @ BIN2HEX DRAM\033[0m]"
        fail_count=$((fail_count + 1))
        continue
    fi

    echo -e "[\033[92m成功 SUCCESS\033[0m]"
    success_count=$((success_count + 1))
done

echo "======================================================="
echo " 📊 批量编译完成"
echo "======================================================="
echo "总计     : ${#c_files[@]} 个"
echo -e "\033[92m成功/跳过 : $success_count 个\033[0m"
if [ $skip_count -gt 0 ]; then
    echo -e "   └─ 其中跳过: $skip_count 个 (无需重新编译)"
fi
if [ $fail_count -gt 0 ]; then
    echo -e "\033[91m失败     : $fail_count 个 (请查看 logs/ 目录下的日志)\033[0m"
fi
echo "======================================================="