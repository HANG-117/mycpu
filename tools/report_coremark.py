#!/usr/bin/env python3
"""Report bare-metal CoreMark results from a MyCPU simulation log.

The MyCPU bare-metal CoreMark port (coremark-test) validates CoreMark and then
ECALL-exits with gp=1 and a0 == the number of CPU cycles (mcycle) spent in the
timed CoreMark section.  This script parses that log line, sca?  Actually it
parses the [TEST PASSED] / [SIM-STATS] lines and prints the frequency-independent
CoreMark/MHz score plus a human-friendly score at a reference clock.

Usage:
    python3 tools/report_coremark.py <log_path> [iterations] [--ref-mhz 350]
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

# [TEST PASSED] gp=1, a0=0x003d3753
TEST_PASSED = re.compile(r"\[TEST PASSED\]\s+gp=1,?\s*a0=0x([0-9a-fA-F]+)")
SIM_STATS = re.compile(r"\[SIM-STATS\][^\n]*\bcycles=(\d+)")
SIM_IPC = re.compile(r"\[SIM-STATS\][^\n]*\bipc=([0-9.]+)")
BP_ACC = re.compile(r"\[BP-STATS\][^\n]*\baccuracy=([0-9.]+)%")
COREMARK_RESULT = re.compile(
    r"\[COREMARK-RESULT\]"
    r"\s+iterations=(\d+)"
    r"\s+elapsed_ticks=(\d+)"
    r"\s+seedcrc=0x([0-9a-fA-F]+)"
    r"\s+crclist=0x([0-9a-fA-F]+)"
    r"\s+crcmatrix=0x([0-9a-fA-F]+)"
    r"\s+crcstate=0x([0-9a-fA-F]+)"
    r"\s+crcfinal=0x([0-9a-fA-F]+)"
    r"\s+validation=(PASS|FAIL)"
)

# Values from the unmodified CoreMark v1.01 reference implementation.
KNOWN_CRCS = {
    0x8A02: (0xD4B0, 0xBE52, 0x5E47),
    0x7B05: (0x3340, 0x1199, 0x39BF),
    0x4EAF: (0x6A79, 0x5608, 0xE5A4),
    0xE9F5: (0xE714, 0x1FD7, 0x8E3A),
    0x18F2: (0xE3C1, 0x0747, 0x8D84),
}


def main() -> int:
    parser = argparse.ArgumentParser(description="Report bare-metal CoreMark score")
    parser.add_argument("log_path", help="path to the CoreMark simulation log")
    parser.add_argument("--iterations", type=float, default=10.0,
                        help="CoreMark iterations used to build the image (default 10)")
    parser.add_argument("--ref-mhz", type=float, default=350.0,
                        help="reference clock frequency for the absolute score (default 350 MHz)")
    args = parser.parse_args()

    path = Path(args.log_path)
    if not path.exists():
        print(f"ERROR: log not found: {path}", file=sys.stderr)
        return 2

    text = path.read_text(encoding="utf-8", errors="replace")

    m = TEST_PASSED.search(text)
    if not m:
        print("WARN: bare-metal CoreMark did not report a PASS 'a0=<cycle-count>' line.")
        print("      The run may have reached max_cycles or failed CoreMark validation.")
        # Fall back to SIM-STATS cycles for a partial report.
        cyc = SIM_STATS.search(text)
        print("      Check the log for [TEST PASSED] / [SIM-STATS] lines.")
        if cyc:
            print(f"      (partial) sim cycles = {cyc.group(1)}")
        return 1

    result = COREMARK_RESULT.search(text)
    if not result:
        print("ERROR: missing [COREMARK-RESULT] iteration/CRC record.", file=sys.stderr)
        return 1

    iterations = int(result.group(1))
    result_ticks = int(result.group(2))
    seedcrc = int(result.group(3), 16)
    crclist = int(result.group(4), 16)
    crcmatrix = int(result.group(5), 16)
    crcstate = int(result.group(6), 16)
    crcfinal = int(result.group(7), 16)
    validation = result.group(8)
    ticks = int(m.group(1), 16)

    if ticks != result_ticks:
        print(f"ERROR: elapsed tick mismatch: exit={ticks}, result={result_ticks}", file=sys.stderr)
        return 1
    if iterations != int(args.iterations):
        print(f"ERROR: iteration mismatch: image={iterations}, requested={args.iterations:g}", file=sys.stderr)
        return 1
    expected = KNOWN_CRCS.get(seedcrc)
    if expected is None:
        print(f"ERROR: unknown CoreMark seed CRC 0x{seedcrc:04x}.", file=sys.stderr)
        return 1
    actual = (crclist, crcmatrix, crcstate)
    if validation != "PASS" or actual != expected:
        print("ERROR: CoreMark CRC validation failed.", file=sys.stderr)
        print(f"       actual   = list 0x{crclist:04x}, matrix 0x{crcmatrix:04x}, state 0x{crcstate:04x}", file=sys.stderr)
        print(f"       expected = list 0x{expected[0]:04x}, matrix 0x{expected[1]:04x}, state 0x{expected[2]:04x}", file=sys.stderr)
        return 1
    if ticks <= 0:
        print("ERROR: elapsed_ticks is zero.", file=sys.stderr)
        return 1

    per_mhz = (1e6 * iterations) / ticks
    score_ref = (args.ref_mhz * 1e6 * iterations) / ticks

    print("CoreMark PASSED (validation ok)")
    print(f"  iterations             = {iterations}")
    print(f"  elapsed_ticks (mcycle) = {ticks}")
    print(f"  seed CRC               = 0x{seedcrc:04x}")
    print(f"  list CRC               = 0x{crclist:04x} (expected 0x{expected[0]:04x})")
    print(f"  matrix CRC             = 0x{crcmatrix:04x} (expected 0x{expected[1]:04x})")
    print(f"  state CRC              = 0x{crcstate:04x} (expected 0x{expected[2]:04x})")
    print(f"  final CRC              = 0x{crcfinal:04x} (informational)")

    cyc = SIM_STATS.search(text)
    ipc = SIM_IPC.search(text)
    bp = BP_ACC.search(text)
    if cyc:
        print(f"  sim cycles (total)     = {cyc.group(1)}")
    if ipc:
        print(f"  IPC                    = {ipc.group(1)}")
    if bp:
        print(f"  branch pred accuracy   = {bp.group(1)}%")

    print(f"  CoreMark/MHz (scaled)  = {per_mhz:.4f}   (independent of clock)")
    print(f"  CoreMark @ {args.ref_mhz:g} MHz    = {score_ref:.2f}")
    print(f"  Log                    = {path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
