#!/bin/bash
# 保存为 build_elf.sh，然后运行: bash build_elf.sh

# 1. 确保 coe2bin.py 存在
if [ ! -f "coe2bin.py" ]; then
    echo "❌ 错误: 找不到 coe2bin.py，请确保它在当前目录"
    exit 1
fi

# 2. 转换 COE -> BIN
echo "正在转换 COE 到 BIN..."
python3 coe2bin.py irom.coe irom.bin
python3 coe2bin.py dram.coe dram.bin

# 3. 封装成 32 位 Object 文件
# 使用 -O elf32-littleriscv 强制生成 32 位格式
echo "正在打包 Object 文件..."
riscv64-unknown-elf-objcopy -I binary -O elf32-littleriscv \
    --rename-section .data=.text,alloc,load,readonly,code,contents \
    irom.bin irom.o

riscv64-unknown-elf-objcopy -I binary -O elf32-littleriscv \
    dram.bin dram.o

# 4. 强制 32 位链接
# -m elf32lriscv 确保链接器以 32 位模式工作
# --entry 0x80000000 确保入口点正确
echo "正在链接生成 ELF..."
riscv64-unknown-elf-ld -m elf32lriscv \
    -Ttext 0x80000000 --entry 0x80000000 \
    -o final_image.elf irom.o dram.o

# 5. 最终检查
echo "---------------------------------------"
echo "✅ 转换完成: final_image.elf"
echo "检查 ELF 内存布局:"
riscv64-unknown-elf-readelf -l final_image.elf | grep "LOAD"
echo "---------------------------------------"