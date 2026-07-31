#!/usr/bin/env python3
"""Compatibility wrapper for the canonical manifest-driven verification runner."""

from __future__ import annotations

import argparse
import subprocess
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parent
RUNNER = ROOT / "regression" / "scripts" / "run_regression.py"


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Compatibility alias; results now live under regression/reports/current."
    )
    parser.add_argument("--prefix", default="")
    parser.add_argument("--expected-count", type=int, default=0)
    parser.add_argument("--stats", default="run_all_stats.csv")
    parser.add_argument("--save-logs", action="store_true")
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    if args.prefix not in {"", "rv32ui-p-"}:
        print(
            "run_all.py only retains the historical empty and rv32ui-p- selections; "
            "use run_regression.py --suites/--case for other selections.",
            file=sys.stderr,
        )
        return 2
    if args.expected_count not in {0, 40}:
        print(
            "the canonical manifest fixes the RV32UI coverage gate at 40 cases",
            file=sys.stderr,
        )
        return 2

    profile = "rv32ui" if args.prefix else "run_all"
    command = [
        sys.executable,
        str(RUNNER),
        "--profile",
        profile,
    ]
    if args.save_logs:
        command.append("--save-pass-logs")
    result = subprocess.run(command, cwd=ROOT, check=False)
    if result.returncode == 0:
        print(
            "[COMPAT] canonical results: "
            "regression/reports/current/cases.csv"
        )
    return result.returncode


if __name__ == "__main__":
    raise SystemExit(main())
