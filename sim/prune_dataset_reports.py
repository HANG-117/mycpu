#!/usr/bin/env python3
"""Bound the number of timestamped official-dataset report runs.

Only files created by the Makefile's run_core_diff/run_dataset targets are
managed. Unknown files and subdirectories are deliberately left untouched.
"""

from __future__ import annotations

import argparse
import re
from collections import defaultdict
from pathlib import Path


REPORT_RE = re.compile(
    r"^(run_core_diff|run_dataset)_(\d{8}_\d{6})(\.log|\.summary\.txt)$"
)


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Keep only the newest N report runs for each dataset mode."
    )
    parser.add_argument("report_dir", type=Path)
    parser.add_argument("--keep", type=int, default=2)
    parser.add_argument("--dry-run", action="store_true")
    return parser.parse_args()


def prune(report_dir: Path, keep: int, dry_run: bool = False) -> list[Path]:
    if keep < 0:
        raise ValueError("--keep must be zero or greater")
    if not report_dir.exists():
        return []
    if not report_dir.is_dir():
        raise ValueError(f"report path is not a directory: {report_dir}")

    runs: dict[str, dict[str, list[Path]]] = defaultdict(
        lambda: defaultdict(list)
    )
    for path in report_dir.iterdir():
        if not path.is_file():
            continue
        match = REPORT_RE.fullmatch(path.name)
        if match:
            mode, timestamp, _suffix = match.groups()
            runs[mode][timestamp].append(path)

    removed: list[Path] = []
    for timestamp_groups in runs.values():
        timestamps = sorted(timestamp_groups, reverse=True)
        for timestamp in timestamps[keep:]:
            for path in timestamp_groups[timestamp]:
                removed.append(path)
                if not dry_run:
                    path.unlink()
    return sorted(removed)


def main() -> int:
    args = parse_args()
    try:
        removed = prune(args.report_dir.resolve(), args.keep, args.dry_run)
    except (OSError, ValueError) as exc:
        print(f"[REPORT-PRUNE] ERROR: {exc}")
        return 1

    action = "would_remove" if args.dry_run else "removed"
    print(
        f"[REPORT-PRUNE] keep={args.keep} {action}={len(removed)} "
        f"dir={args.report_dir}"
    )
    for path in removed:
        print(f"[REPORT-PRUNE] {action}: {path.name}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
