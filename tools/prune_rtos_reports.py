#!/usr/bin/env python3
"""prune_rtos_reports.py — 清理 RT-Thread OS 差分/板级 trace 报告，仅保留最近 keep 份。"""

import argparse
import os
import re
from pathlib import Path


def main():
    ap = argparse.ArgumentParser(description="Prune old RT-Thread OS report files.")
    ap.add_argument("report_dir", help="Directory containing rtos_* report logs.")
    ap.add_argument("--keep", type=int, default=3, help="Keep the newest N files.")
    args = ap.parse_args()

    d = Path(args.report_dir)
    if not d.is_dir():
        print(f"[RT-OS-PRUNE] report dir missing: {d}")
        return

    # pattern: rtos_core_diff_<ts>.log / rtos_board_trace_<ts>.log / .summary.txt
    ts_pat = re.compile(r"(_core_diff|_board_trace)_(\d{8}_\d{6})(\.\w+)$")

    for kind in ("core_diff", "board_trace"):
        files = []
        for f in d.iterdir():
            if not f.is_file():
                continue
            m = ts_pat.search(f.name)
            if m and m.group(1) == ("_" + kind):
                files.append((m.group(2), f))
        if not files:
            continue
        # sort by timestamp string (yyyyMMdd_HHmmss)
        files.sort(key=lambda t: t[0], reverse=True)
        for _, f in files[args.keep:]:
            try:
                f.unlink()
                print(f"[RT-OS-PRUNE] removed {f.name}")
            except OSError:
                pass


if __name__ == "__main__":
    main()
