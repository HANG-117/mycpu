#!/usr/bin/env python3
"""Report bare-metal CoreMark results from a MyCPU simulation log.

The MyCPU bare-metal CoreMark port (coremark-test) validates CoreMark and then
ECALL-exits with gp=1 and a0 == the number of CPU cycles (mcycle) spent in the
timed CoreMark section.  This script parses that log line, sca?  Actually it
parses the [TEST PASSED] / [SIM-STATS] lines and prints the frequency-independent
CoreMark/MHz score plus a human-friendly score at a reference clock.

Usage:
    python3 tools/report_coremark.py <log_path> [iterations] [--ref-mhz 100]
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


def main() -> int:
    parser = argparse.ArgumentParser(description="Report bare-metal CoreMark score")
    parser.add_argument("log_path", help="path to the CoreMark simulation log")
    parser.add_argument("--iterations", type=float, default=10.0,
                        help="CoreMark iterations used to build the image (default 10)")
    parser.add_argument("--ref-mhz", type=float, default=100.0,
                        help="reference clock frequency for the absolute score (default 100 MHz)")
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

    ticks = int(m.group(1), 16)
    iterations = float(args.iterations)
    if ticks <= 0:
        print("ERROR: elapsed_ticks is zero.", file=sys.stderr)
        return 1

    per_mhz = (1e6 * iterations) / ticks
    score_ref = (args.ref_mhz * 1e6 * iterations) / ticks

    print("CoreMark PASSED (validation ok)")
    print(f"  iterations             = {iterations:g}")
    print(f"  elapsed_ticks (mcycle) = {ticks}")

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
