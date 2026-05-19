#!/usr/bin/env bash
set -e

TESTS=(
  t01_mscratch_rw
  t02_csr_bypass
  t03_csr_ops
  t04_ecall_mret
  t05_illegal_csr
  t06_mstatus_mret
  t07_clint_timer_irq
)

echo "========================================"
echo "[1] Build CSR test programs"
echo "========================================"
make ARCH=rv32im_zicsr -j$(nproc) all

echo
echo "========================================"
echo "[2] Build Verilator simulator"
echo "========================================"
make -C .. build

echo
echo "========================================"
echo "[3] Run CSR tests"
echo "========================================"

PASS_COUNT=0
FAIL_COUNT=0

for TEST in "${TESTS[@]}"; do
    LOG="run_${TEST}.log"
    ELF="out/${TEST}.elf"
    HEX="out/${TEST}.hex"

    echo
    echo "----------------------------------------"
    echo "Running ${TEST}"
    echo "ELF: ${ELF}"
    echo "HEX: ${HEX}"
    echo "LOG: ${LOG}"
    echo "----------------------------------------"

    if [ ! -f "${ELF}" ]; then
        echo "[FAIL] Missing ${ELF}"
        FAIL_COUNT=$((FAIL_COUNT + 1))
        continue
    fi

    if [ ! -f "${HEX}" ]; then
        echo "[FAIL] Missing ${HEX}"
        FAIL_COUNT=$((FAIL_COUNT + 1))
        continue
    fi

    if [ "${TEST}" = "t07_clint_timer_irq" ]; then
        timeout 30s ../obj_dir/VminiSoc "${ELF}" +hex_file="${HEX}" +no_difftest +max_cycles=200000 \
            > "${LOG}" 2>&1 || true
    else
        timeout 30s ../obj_dir/VminiSoc "${ELF}" +hex_file="${HEX}" +max_cycles=200000 \
            > "${LOG}" 2>&1 || true
    fi

    if grep -q "RTL-ONLY TEST PASSED" "${LOG}" || grep -q "Write x31 = 0x00000001" "${LOG}"; then
        echo "[PASS] ${TEST}"
        grep -n -E "RTL-ONLY TEST PASSED|Write x31" "${LOG}" | tail -8 || true
        PASS_COUNT=$((PASS_COUNT + 1))
    else
        echo "[FAIL] ${TEST}"
        echo "Important lines:"
        grep -n -iE "RTL-ONLY|Difftest Error|PC Mismatch|Register Data Mismatch|Write x31|fail|trap|mcause|mepc" "${LOG}" || true
        echo
        echo "Last 40 lines:"
        tail -40 "${LOG}"
        FAIL_COUNT=$((FAIL_COUNT + 1))
    fi
done

echo
echo "========================================"
echo "CSR TEST SUMMARY"
echo "========================================"
echo "PASS: ${PASS_COUNT}"
echo "FAIL: ${FAIL_COUNT}"

if [ "${FAIL_COUNT}" -eq 0 ]; then
    echo "ALL CSR TESTS PASSED"
    exit 0
else
    echo "SOME CSR TESTS FAILED"
    exit 1
fi
