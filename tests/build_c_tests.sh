#!/bin/bash

# ==============================================================================
# 批量编译 src 目录下的 C 语言测试用例 (无 .elf 后缀版)
# ==============================================================================

# 确保必要的文件夹存在（如果不存在则创建）
mkdir -p elf bin hex dump logs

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

# 遍历所有的 .c 文件
for c_file in "${c_files[@]}"; do
    # 提取纯文件名 (例如从 "src/main.c" 提取出 "main")
    base_name=$(basename "$c_file" .c)
    
    printf "⏳ 正在编译: %-20s ... " "$base_name"

    # 1. 编译 (C文件 + 启动汇编) -> 放入 elf 目录，不带后缀
    riscv64-unknown-elf-gcc \
        -march=rv32im_zicsr -mabi=ilp32 \
        -mcmodel=medany -ffreestanding \
        -nostdlib -nostartfiles \
        -T link.ld \
        start.s "$c_file" -o "elf/${base_name}" 2> logs/compile_${base_name}.log

    if [ $? -ne 0 ]; then
        echo -e "[\033[91m失败 FAILED @ GCC\033[0m]"
        fail_count=$((fail_count + 1))
        continue
    fi

    # 2. 从编译出的文件生成反汇编文件 -> .dump
    riscv64-unknown-elf-objdump -d "elf/${base_name}" > "dump/${base_name}.dump"

    # 3. 提取纯二进制文件 -> .bin
    riscv64-unknown-elf-objcopy -O binary "elf/${base_name}" "bin/${base_name}.bin" 2>> logs/compile_${base_name}.log
    
    if [ $? -ne 0 ]; then
        echo -e "[\033[91m失败 FAILED @ OBJCOPY\033[0m]"
        fail_count=$((fail_count + 1))
        continue
    fi

    # 4. 将 BIN 转换为 HEX -> .hex
    python3 bin2hex.py "bin/${base_name}.bin" "hex/${base_name}.hex" >> logs/compile_${base_name}.log 2>&1

    if [ $? -ne 0 ]; then
        echo -e "[\033[91m失败 FAILED @ BIN2HEX\033[0m]"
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
echo -e "\033[92m成功     : $success_count 个\033[0m"
if [ $fail_count -gt 0 ]; then
    echo -e "\033[91m失败     : $fail_count 个 (请查看 logs/ 目录下的日志)\033[0m"
fi
echo "======================================================="