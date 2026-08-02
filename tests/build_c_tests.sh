#!/bin/bash

# ==============================================================================
# 批量编译 src 目录下的 C 语言测试用例并生成反汇编 (增量编译版)
# ELF -> BIN/HEX 的唯一导出入口是 convert_all.py。
# ==============================================================================

# 确保必要的文件夹存在（如果不存在则创建）
mkdir -p elf dump logs

# 检查必备文件
if [ ! -f "start.s" ]; then
    echo "❌ 错误: 找不到启动文件 start.s"
    exit 1
fi

if [ ! -f "link.ld" ]; then
    echo "❌ 错误: 找不到链接脚本 link.ld"
    exit 1
fi

if ! command -v riscv64-unknown-elf-gcc >/dev/null 2>&1; then
    echo "❌ 错误: 找不到 riscv64-unknown-elf-gcc"
    exit 1
fi

if ! command -v riscv64-unknown-elf-objdump >/dev/null 2>&1; then
    echo "❌ 错误: 找不到 riscv64-unknown-elf-objdump"
    exit 1
fi

march=rv32im_zicsr
if ! printf '' | riscv64-unknown-elf-gcc -x c - -c \
    -march="$march" -mabi=ilp32 -o /tmp/mycpu_c_march_probe.o \
    >/dev/null 2>&1; then
    march=rv32im
fi
echo "Using RISC-V ISA string: $march"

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
    
    # 定义本脚本负责的输出文件路径
    elf_out="elf/${base_name}"
    dump_out="dump/${base_name}.dump"

    # ---------------------------------------------------------
    # 增量编译检查逻辑
    # ---------------------------------------------------------
    # 只有 ELF 和 dump 都存在、ELF 未过期且 dump 不早于 ELF 时才跳过。
    elf_up_to_date=false
    if [ -f "$elf_out" ] && \
       [ "$elf_out" -nt "$c_file" ] && \
       [ "$elf_out" -nt "start.s" ] && \
       [ "$elf_out" -nt "link.ld" ]; then
        elf_up_to_date=true
    fi

    if [ "$elf_up_to_date" = true ] && \
       [ -f "$dump_out" ] && \
       ! [ "$elf_out" -nt "$dump_out" ]; then
        printf "⏭️  跳过编译: %-20s (Up-to-date)\n" "$base_name"
        skip_count=$((skip_count + 1))
        success_count=$((success_count + 1))
        continue
    fi

    if [ "$elf_up_to_date" = true ]; then
        printf "⏳ 正在补全反汇编: %-16s ... " "$base_name"
    else
        printf "⏳ 正在编译: %-20s ... " "$base_name"

        # 编译 C 文件和启动汇编，生成不带后缀的 ELF。
        if ! riscv64-unknown-elf-gcc \
            -march="$march" -mabi=ilp32 \
            -mcmodel=medany -ffreestanding \
            -nostdlib -nostartfiles \
            -T link.ld \
            start.s "$c_file" -o "$elf_out" \
            2> "logs/compile_${base_name}.log"; then
            echo -e "[\033[91m失败 FAILED @ GCC\033[0m]"
            fail_count=$((fail_count + 1))
            continue
        fi
    fi

    # 从 ELF 生成反汇编；失败时不能把该用例计为成功。
    if ! riscv64-unknown-elf-objdump -d "$elf_out" > "$dump_out" \
        2>> "logs/compile_${base_name}.log"; then
        echo -e "[\033[91m失败 FAILED @ OBJDUMP\033[0m]"
        rm -f "$dump_out"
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

if [ "$fail_count" -gt 0 ]; then
    exit 1
fi
exit 0
