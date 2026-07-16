#!/usr/bin/env python3
"""Create a self-contained HTML view of a regression CSV."""

from __future__ import annotations

import csv
import html
import sys
from collections import Counter
from pathlib import Path


def render(csv_path: Path, html_path: Path) -> None:
    with csv_path.open(newline="", encoding="utf-8") as csv_file:
        rows = list(csv.DictReader(csv_file))

    counts = Counter(row.get("status", "") for row in rows)
    headers = [
        "suite", "test_name", "status", "elapsed_seconds", "exit_code",
        "log_path", "git_commit", "reason",
    ]
    summary = " ".join(
        f"<span class='status {html.escape(status)}'>{html.escape(status)}: {count}</span>"
        for status, count in sorted(counts.items())
    ) or "No results"

    body_rows = []
    for row in rows:
        cells = "".join(
            f"<td>{html.escape(row.get(column, ''))}</td>" for column in headers
        )
        body_rows.append(f"<tr class='{html.escape(row.get('status', ''))}'>{cells}</tr>")

    table_headers = "".join(f"<th>{html.escape(header)}</th>" for header in headers)
    document = f"""<!doctype html>
<html lang='en'><head><meta charset='utf-8'><title>MyCPU Regression Report</title>
<style>
body {{ font-family: system-ui, sans-serif; margin: 2rem; }}
table {{ border-collapse: collapse; width: 100%; font-size: .9rem; }}
th, td {{ border: 1px solid #ccc; padding: .45rem; text-align: left; word-break: break-word; }}
th {{ background: #f1f3f5; }}
.PASS {{ background: #e8f7e8; }} .FAIL {{ background: #ffe7e7; }}
.TIMEOUT {{ background: #fff3cd; }} .INFRA_ERROR {{ background: #ffe0b2; }}
.NOT_CONFIGURED {{ background: #eef1f5; }}
.status {{ display: inline-block; padding: .35rem .5rem; margin-right: .5rem; border-radius: .25rem; }}
</style></head><body><h1>MyCPU Regression Report</h1><p>{summary}</p>
<table><thead><tr>{table_headers}</tr></thead><tbody>{''.join(body_rows)}</tbody></table>
</body></html>"""
    html_path.write_text(document, encoding="utf-8")


def main() -> int:
    if len(sys.argv) != 3:
        print("usage: generate_report.py <input.csv> <output.html>", file=sys.stderr)
        return 2
    render(Path(sys.argv[1]), Path(sys.argv[2]))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
