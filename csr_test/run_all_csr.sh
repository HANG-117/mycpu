#!/usr/bin/env bash
set -e

TESTS=(
  t01_mscratch_rw
  t02_csr_bypass
  t03_csr_ops
  t04_ecall_mret
  t05_illegal_csr
)

echo "========================================"
echo "[1] Build CSR test programs"
echo "========================================"
make ARCH=rv32im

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

    ../obj_dir/VminiSoc "${ELF}" +hex_file="${HEX}" > "${LOG}" 2>&1

    if grep -q "Write x31 = 0x00000001" "${LOG}"; then
        echo "[PASS] ${TEST}"
        grep -n "Write x31" "${LOG}" | tail -5
        PASS_COUNT=$((PASS_COUNT + 1))
    else
        echo "[FAIL] ${TEST}"
        echo "Last x31 writes:"
        grep -n "Write x31" "${LOG}" || true
        echo
        echo "Last 30 lines:"
        tail -30 "${LOG}"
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
