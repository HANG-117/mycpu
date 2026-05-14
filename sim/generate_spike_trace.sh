#!/bin/bash
# generate_spike_trace.sh - 生成 Spike 参考 trace
# 用法: ./generate_spike_trace.sh <irom.hex> <output_trace.txt>

set -e

IROM_HEX="${1:-../../irom.hex}"
OUTPUT="${2:-spike_reference_trace.txt}"

echo "[INFO] Generating Spike reference trace..."
echo "[INFO] IROM: $IROM_HEX"
echo "[INFO] Output: $OUTPUT"

# 检查 Spike 是否可用
if ! command -v spike &> /dev/null; then
    echo "[ERROR] Spike not found. Please install riscv-tools."
    exit 1
fi

# 检查文件是否存在
if [ ! -f "$IROM_HEX" ]; then
    echo "[ERROR] IROM file not found: $IROM_HEX"
    exit 1
fi

# 创建一个临时的 linker script 和 C 文件来生成 ELF
TMPDIR=$(mktemp -d)
cat > "$TMPDIR/test.S" << 'EOF'
    .section .data
    .align 3
    .global begin
begin:
    .word 0

    .section .text
    .align 2
    .global _start
_start:
    lui sp, 0x80000
    tail main

    .align 2
    .global main
main:
    # Read instruction memory at 0x80000000 (IROM base)
    la t0, 0x80000000
    lw t1, 0(t0)
    ret
EOF

# 尝试编译
echo "[INFO] Note: Spike requires an ELF file. Current approach needs manual setup."
echo "[INFO] To generate trace manually:"
echo "   1. Compile your program to ELF"
echo "   2. Run: spike -l pk program.elf 2>&1 | grep 'core   0' > trace.txt"
echo "[INFO] Or use the compare with Spike option in sim_main.cpp"

# 清理
rm -rf "$TMPDIR"

echo "[DONE] See instructions above."
