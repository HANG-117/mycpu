#!/usr/bin/env python3
"""Run a small, repeatable Spike-difftest performance suite."""

from __future__ import annotations

import argparse
import csv
import os
import subprocess
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
REGRESSION_SCRIPTS = ROOT / "regression" / "scripts"
sys.path.insert(0, str(REGRESSION_SCRIPTS))

from stats import parse_stats as parse_all_stats


DEFAULT_TESTS = ("pipeline", "divtest", "branch", "linkedlist", "sort")

FIELDS = (
    "test",
    "status",
    "cycles",
    "commits",
    "ipc",
    "cpi",
    "bp_mispredict",
    "bp_accuracy",
    "jump_mispredict",
    "jump_accuracy",
    "fetch_groups",
    "fetch_instructions",
    "fetch_lane1",
    "fetch_lane1_rate",
    "fetch_backpressure",
    "fetch_l1_corrections",
    "pair_observed",
    "pair_raw",
    "pair_waw",
    "pair_control",
    "pair_serialized",
    "pair_dual_candidates",
    "pair_candidate_rate",
    "issue_window_spills",
    "issue_window_bypass_issues",
    "issue_window_blocked_issues",
    "issue_window_wait_cycles",
    "stall_raw",
    "stall_load_wait",
    "stall_mul",
    "stall_div",
    "stall_branch_flush",
)


def simulator_path() -> Path:
    override = os.environ.get("MYCPU_SIM", "").strip()
    if override:
        path = Path(override)
        return path if path.is_absolute() else ROOT / path
    default = ROOT / "obj_dir" / "Vstudent_top"
    windows_executable = default.with_suffix(".exe")
    return windows_executable if windows_executable.is_file() else default


def parse_stats(output: str) -> dict[str, str]:
    parsed = parse_all_stats(output)
    return {
        field: parsed[field]
        for field in FIELDS
        if field not in {"test", "status"}
    }


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Run the stable MyCPU performance micro-suite."
    )
    parser.add_argument(
        "--tests",
        default=",".join(DEFAULT_TESTS),
        help="comma-separated test names",
    )
    parser.add_argument(
        "--output",
        default="regression/reports/current/performance.csv",
        help="CSV output path relative to the repository",
    )
    parser.add_argument(
        "--no-build",
        action="store_true",
        help="reuse the existing Verilator binary",
    )
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    tests = tuple(name.strip() for name in args.tests.split(",") if name.strip())
    if not tests:
        print("[PERF] no tests selected")
        return 2

    if not args.no_build:
        build = subprocess.run(["make", "sim"], cwd=ROOT)
        if build.returncode:
            return build.returncode

    simulator = simulator_path()
    if not simulator.is_file():
        print(f"[PERF] missing simulator: {simulator}")
        return 2
    rows: list[dict[str, str]] = []
    failed = False

    for test in tests:
        elf = ROOT / "tests" / "elf" / test
        irom = ROOT / "tests" / "hex" / f"{test}.irom.hex"
        dram = ROOT / "tests" / "hex_ram" / f"{test}.dram.hex"
        missing = [path for path in (elf, irom, dram) if not path.exists()]
        if missing:
            print(f"[PERF] {test}: missing {', '.join(str(p) for p in missing)}")
            failed = True
            continue

        result = subprocess.run(
            [
                str(simulator),
                str(elf),
                f"+hex_file={irom}",
                f"+dram_file={dram}",
                "+ecall_exit",
                "+no_wave",
            ],
            cwd=ROOT,
            capture_output=True,
            text=True,
        )
        output = result.stdout + "\n" + result.stderr
        passed = result.returncode == 0 and "[TEST PASSED]" in output
        row = {
            "test": test,
            "status": "PASS" if passed else "FAIL",
            **parse_stats(output),
        }
        rows.append(row)
        failed |= not passed
        print(
            f"[PERF] {test:<12} {row['status']:<4} "
            f"cycles={row['cycles'] or 'n/a':>8} "
            f"ipc={row['ipc'] or 'n/a':>8} "
            f"mispredict={row['bp_mispredict'] or 'n/a':>5}"
        )

    output_path = ROOT / args.output
    output_path.parent.mkdir(parents=True, exist_ok=True)
    with output_path.open("w", newline="", encoding="utf-8") as csv_file:
        writer = csv.DictWriter(csv_file, fieldnames=FIELDS)
        writer.writeheader()
        writer.writerows(rows)

    valid_rows = [row for row in rows if row["cycles"] and row["commits"]]
    total_cycles = sum(int(row["cycles"]) for row in valid_rows)
    total_commits = sum(int(row["commits"]) for row in valid_rows)
    total_mispredict = sum(int(row["bp_mispredict"]) for row in valid_rows)
    weighted_ipc = total_commits / total_cycles if total_cycles else 0.0
    print(
        f"[PERF-SUMMARY] tests={len(valid_rows)} cycles={total_cycles} "
        f"commits={total_commits} weighted_ipc={weighted_ipc:.6f} "
        f"mispredict={total_mispredict}"
    )
    try:
        displayed_output = output_path.relative_to(ROOT)
    except ValueError:
        displayed_output = output_path
    print(f"[PERF] report={displayed_output}")
    return 1 if failed or len(valid_rows) != len(tests) else 0


if __name__ == "__main__":
    raise SystemExit(main())
