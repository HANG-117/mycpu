#!/usr/bin/env bash
set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LOG_DIR="$ROOT/tests/logs"
SIM="$ROOT/obj_dir/VminiSoc"

TEST="rv32um-p-mul"
ELF="$ROOT/tests/elf/$TEST"
HEX="$ROOT/tests/hex/$TEST.hex"

LOG="$LOG_DIR/run_$TEST.log"
SUMMARY="$LOG_DIR/summary_$TEST.txt"
CTX="$LOG_DIR/error_context_$TEST.txt"

mkdir -p "$LOG_DIR"

echo "========================================"
echo "Run MUL test with log"
echo "========================================"
echo "TEST: $TEST"
echo "ELF : $ELF"
echo "HEX : $HEX"
echo "LOG : $LOG"
echo

if [ ! -f "$SIM" ]; then
    echo "[FAIL] Missing simulator: $SIM"
    echo "Please run: make build"
    exit 1
fi

if [ ! -f "$ELF" ]; then
    echo "[FAIL] Missing ELF: $ELF"
    exit 1
fi

if [ ! -f "$HEX" ]; then
    echo "[FAIL] Missing HEX: $HEX"
    exit 1
fi

timeout 60s "$SIM" "$ELF" +hex_file="$HEX" +max_cycles=2000000 \
    > "$LOG" 2>&1

STATUS=$?

echo "Simulation exit status: $STATUS"

grep -n -iE "Difftest Error|PC Mismatch|Register Data Mismatch|illegal|trap|mcause|mepc|pmp|satp|mnstatus|csr|Write x3|Write x31|TEST|FAILED|PASSED" \
    "$LOG" > "$SUMMARY" || true

ERR_LINE=$(grep -n -m1 -i "Difftest Error" "$LOG" | cut -d: -f1)

if [ -n "$ERR_LINE" ]; then
    START=$((ERR_LINE - 80))
    END=$((ERR_LINE + 80))

    if [ "$START" -lt 1 ]; then
        START=1
    fi

    sed -n "${START},${END}p" "$LOG" > "$CTX"

    echo
    echo "[FOUND DIFFTEST ERROR]"
    echo "Context saved to:"
    echo "$CTX"
else
    tail -n 160 "$LOG" > "$CTX"

    echo
    echo "[NO DIFFTEST ERROR FOUND]"
    echo "Last 160 lines saved to:"
    echo "$CTX"
fi

echo
echo "========================================"
echo "Summary file"
echo "========================================"
echo "$SUMMARY"

echo
echo "========================================"
echo "Important summary"
echo "========================================"
cat "$SUMMARY" || true

echo
echo "========================================"
echo "Last 50 lines"
echo "========================================"
tail -50 "$LOG"

echo
echo "========================================"
echo "Generated files"
echo "========================================"
echo "$LOG"
echo "$SUMMARY"
echo "$CTX"

exit "$STATUS"
