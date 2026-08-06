#!/usr/bin/env python3
"""Keep only the newest dataset report files for each report kind."""

from __future__ import annotations

import argparse
from collections import defaultdict
from pathlib import Path


def report_kind(path: Path) -> str:
    name = path.name
    for suffix in (".summary.txt", ".log"):
        if name.endswith(suffix):
            name = name[: -len(suffix)]
            break

    parts = name.rsplit("_", 2)
    if len(parts) == 3 and parts[1].isdigit() and parts[2].isdigit():
        return parts[0]
    return name


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("report_dir", type=Path)
    parser.add_argument("--keep", type=int, default=2)
    args = parser.parse_args()

    if args.keep < 0:
        parser.error("--keep must be non-negative")

    if not args.report_dir.exists():
        return 0

    groups: dict[str, list[Path]] = defaultdict(list)
    for pattern in ("*.log", "*.summary.txt"):
        for path in args.report_dir.glob(pattern):
            if path.is_file():
                groups[report_kind(path)].append(path)

    for files in groups.values():
        files.sort(key=lambda p: p.stat().st_mtime, reverse=True)
        for old_file in files[args.keep :]:
            old_file.unlink()

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
