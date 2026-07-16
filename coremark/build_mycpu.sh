#!/usr/bin/env bash
set -euo pipefail

COREMARK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${COREMARK_DIR}/.." && pwd)"
OUT_DIR="${COREMARK_DIR}/build/mycpu"
PORT_DIR="${COREMARK_DIR}/mycpu"
ITERATIONS="${COREMARK_ITERATIONS:-10}"

mkdir -p "${OUT_DIR}"

CC="${RISCV_GCC:-riscv64-unknown-elf-gcc}"
OBJCOPY="${RISCV_OBJCOPY:-riscv64-unknown-elf-objcopy}"
OBJDUMP="${RISCV_OBJDUMP:-riscv64-unknown-elf-objdump}"

CFLAGS=(
    -march=rv32im_zicsr
    -mabi=ilp32
    -mcmodel=medany
    -msmall-data-limit=0
    -ffreestanding
    -fno-builtin
    -fno-common
    -fno-pic
    -Os
    -Wall
    -Wextra
    -I"${COREMARK_DIR}"
    -I"${PORT_DIR}"
    -DITERATIONS="${ITERATIONS}"
    -DTOTAL_DATA_SIZE=2000
    -DPERFORMANCE_RUN=1
    -DFLAGS_STR=\"myCPU-rv32im_zicsr-Os\"
)

SRCS=(
    "${PORT_DIR}/start.S"
    "${COREMARK_DIR}/core_list_join.c"
    "${COREMARK_DIR}/core_main.c"
    "${COREMARK_DIR}/core_matrix.c"
    "${COREMARK_DIR}/core_state.c"
    "${COREMARK_DIR}/core_util.c"
    "${PORT_DIR}/core_portme.c"
    "${PORT_DIR}/ee_printf.c"
)

ELF="${OUT_DIR}/coremark.elf"
IROM_BIN="${OUT_DIR}/coremark.irom.bin"
DRAM_BIN="${OUT_DIR}/coremark.dram.bin"
IROM_HEX="${OUT_DIR}/coremark.irom.hex"
DRAM_HEX="${OUT_DIR}/coremark.dram.hex"
DUMP="${OUT_DIR}/coremark.dump"

"${CC}" "${CFLAGS[@]}" -nostdlib -nostartfiles -T "${PORT_DIR}/link.ld" \
    "${SRCS[@]}" -o "${ELF}"

"${OBJDUMP}" -d "${ELF}" > "${DUMP}"
"${OBJCOPY}" --only-section=.text -O binary "${ELF}" "${IROM_BIN}"
"${OBJCOPY}" --only-section=.rodata --only-section=.srodata \
    --only-section=.data --only-section=.sdata -O binary "${ELF}" "${DRAM_BIN}"

python3 "${REPO_ROOT}/tests/bin2hex.py" "${IROM_BIN}" "${IROM_HEX}"
python3 "${REPO_ROOT}/tests/bin2hex.py" "${DRAM_BIN}" "${DRAM_HEX}"

IROM_WORDS="$(wc -l < "${IROM_HEX}")"
DRAM_WORDS="$(wc -l < "${DRAM_HEX}")"
if [ "${IROM_WORDS}" -gt 4096 ]; then
    echo "[COREMARK] ERROR: IROM image has ${IROM_WORDS} words, limit is 4096." >&2
    exit 1
fi
if [ "${DRAM_WORDS}" -gt 65536 ]; then
    echo "[COREMARK] ERROR: DRAM image has ${DRAM_WORDS} words, limit is 65536." >&2
    exit 1
fi

echo "[COREMARK] ELF      : ${ELF}"
echo "[COREMARK] IROM HEX : ${IROM_HEX}"
echo "[COREMARK] DRAM HEX : ${DRAM_HEX}"
echo "[COREMARK] ITER     : ${ITERATIONS}"
echo "[COREMARK] IROM     : ${IROM_WORDS}/4096 words"
echo "[COREMARK] DRAM     : ${DRAM_WORDS}/65536 words"
