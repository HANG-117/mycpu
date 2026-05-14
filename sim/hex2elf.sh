#!/bin/bash
# hex2elf.sh - 将 hex 文件转换为 Spike 可执行的 ELF (EXEC 类型)

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
IROM_HEX="${SCRIPT_DIR}/irom.hex"
OUTPUT_ELF="${SCRIPT_DIR}/spike_irom.elf"
WORK_DIR="/tmp/spike_trace"

mkdir -p "$WORK_DIR"

echo "[INFO] Converting hex to ELF for Spike..."

# 转换 irom.hex 到 binary
> "${WORK_DIR}/irom.bin"
while IFS= read -r line; do
    line=$(echo "$line" | tr -d ' \r\n')
    if [ -n "$line" ] && [ ${#line} -eq 8 ]; then
        # 每行是32位指令，little-endian
        printf "\x${line:6:2}\x${line:4:2}\x${line:2:2}\x${line:0:2}" >> "${WORK_DIR}/irom.bin"
    fi
done < "$IROM_HEX"

echo "[INFO] Created irom.bin: $(wc -c < "${WORK_DIR}/irom.bin") bytes"

# 创建 linker script
cat > "${WORK_DIR}/spike.ld" << 'LDSCRIPT'
ENTRY(_start)

MEMORY
{
    rom (rx) : ORIGIN = 0x80000000, LENGTH = 128K
}

SECTIONS
{
    .text 0x80000000 : {
        _start = .;
        *(.text.startup)
        *(.text)
        *(.text.*)
    } > rom

    .rodata : {
        *(.rodata)
        *(.rodata.*)
    } > rom
}
LDSCRIPT

# 链接生成 EXEC 类型的 ELF
riscv64-unknown-elf-ld \
    -T "${WORK_DIR}/spike.ld" \
    "${WORK_DIR}/irom.bin" \
    -o "${WORK_DIR}/irom.elf"

# 复制到目标位置
cp "${WORK_DIR}/irom.elf" "$OUTPUT_ELF"

# 检查生成的 ELF
echo ""
echo "[INFO] ELF created: $OUTPUT_ELF"
riscv64-unknown-elf-readelf -h "$OUTPUT_ELF" 2>/dev/null | grep -E "Entry|Type"

echo "[OK] Done!"
