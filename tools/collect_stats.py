#!/usr/bin/env python3
"""Collect MyCPU simulation performance statistics from existing logs and
aggregate them into the data/ directory, categorised by test suite.

The simulator prints a fixed block of "[SIM-STATS]", "[CUSTOM-STATS]", "[BP-STATS]",
"[STALL-STATS]", "[RAW-STATS]", "[LOAD-POT-STATS]" and "[DCACHE-STATS]" lines at the end of every
run (see print_sim_stats in sim/sim_main.cpp). This script locates those blocks
in every supported log source, extracts the key/value statistics, tags each run
with its category, and writes:

    data/raw_stats.csv          one row per test case
    data/category_summary.csv   per-category aggregates
    data/summary.txt            human-readable summary
    data/README.md              columns documentation

Log sources (relative to the repository root):

    c_tests        regression/reports/logs/c_tests__*.log
    rv32ui         regression/reports/logs/rv32ui__*.log
    csr            csr_test/logs/run_*.log
    dataset        regression/reports/dataset/run_core_diff_*.log
    rtthread        regression/reports/rtthread/rtthread_nano_*.log
"""

from __future__ import annotations

import argparse
import csv
import glob
import os
import re
import sys
from pathlib import Path
from typing import Dict, List, Optional, Tuple

ROOT = Path(__file__).resolve().parents[1]
DATA_DIR = ROOT / "data"

# --------------------------------------------------------------------------
# Log discovery: category -> glob pattern (relative to ROOT).  Only files that
# actually contain an [SIM-STATS] block are used; logs truncated before the
# stats block are reported in a "skipped" list so the totals stay accurate.
# --------------------------------------------------------------------------
LOG_SOURCES: Dict[str, List[str]] = {
    "c_tests": ["regression/reports/logs/c_tests__*.log"],
    "rv32ui": ["regression/reports/logs/rv32ui__*.log"],
    "csr": ["csr_test/logs/run_*.log"],
    "dataset": ["regression/reports/dataset/run_core_diff_*.log"],
    "rtthread": ["regression/reports/rtthread/rtthread_nano_*.log"],
    "coremark": ["coremark-test/out/coremark_rtl.log"],
}

# --------------------------------------------------------------------------
# Parsers: each returns a dict mapping <metric> -> <float-or-int value>.
# --------------------------------------------------------------------------

def _kv_block(block: str, metric_prefix: str) -> Dict[str, Tuple[int, float]]:
    """Extract 'key=value' pairs from a stats line whose tag starts with
    metric_prefix (e.g. '[SIM-STATS]'). Values may be integers or floats.
    Trailing '%' or ',' suffixes are tolerated. Returns {key: (order,value)}.
    """
    line = block
    # Remove the bracket tag itself, leave the key=value tail.
    if ']' in line:
        line = line.split(']', 1)[1].strip()
    out: Dict[str, Tuple[int, float]] = {}
    for token in line.split():
        token = token.strip()
        if '=' not in token:
            continue
        key, _, raw = token.partition('=')
        if not key:
            continue
        # strip trailing punctuation from the numeric literal
        number = re.sub(r'[%,].*$', '', raw)
        try:
            if '.' in number:
                out[key] = (len(out), float(number))
            else:
                out[key] = (len(out), float(int(number)))
        except ValueError:
            pass
    return out


def parse_sim_stats(log_text: str) -> Optional[Dict[str, float]]:
    """Return the stats of the *last* complete stats block in the log, or None
    if no block is present. Each metric key is given a unique prefix so the CSV
    columns are self-describing (e.g. 'ipc', 'bp_accuracy_pct', 'stall_raw')."""
    # Find the index of the last [SIM-STATS] line.
    indices = [m.start() for m in re.finditer(r'\[SIM-STATS\]', log_text)]
    if not indices:
        return None
    start = indices[-1]
    block = ""
    # Grab from that line up to the next blank line (which terminates the block
    # after [DCACHE-STATS] in print_sim_stats).
    tail = log_text[start:]
    lines = tail.splitlines()
    collected: List[str] = []
    for line in lines:
        if line.strip() == "":
            break
        collected.append(line)
    block = "\n".join(collected)
    if '[DCACHE-STATS]' not in block:
        # Defensive: still accept a partial block.
        pass

    result: Dict[str, float] = {}
    for prefix, marker in (
        ("", "[SIM-STATS]"),
        ("sim_", "[FREQ-STATS]"),
        ("custom_", "[CUSTOM-STATS]"),
        ("bp_", "[BP-STATS]"),
        ("bp_cond_", "[BP-STATS-COND]"),
        ("bp_jump_", "[BP-STATS-JUMP]"),
        ("stall_", "[STALL-STATS]"),
        ("raw_", "[RAW-STATS]"),
        ("load_pot_", "[LOAD-POT-STATS]"),
        ("dcache_", "[DCACHE-STATS]"),
    ):
        m = re.search(re.escape(marker) + r"\s*(.*?)(?:\n|$)", block)
        if not m:
            continue
        pairs = _kv_block(m.group(0), prefix)
        for key, (order, value) in pairs.items():
            result[f"{prefix}{key}"] = value
    if not result:
        return None
    return result


# --------------------------------------------------------------------------
# CoreMark-specific parsing
# --------------------------------------------------------------------------

COREMARK_PASS = re.compile(r"\[TEST PASSED\]\s+gp=1(?:,\s*a0=0x([0-9a-fA-F]+))?")


def parse_coremark_extras(log_text: str, iterations: float = 10.0,
                          reference_mhz: float = 350.0) -> Dict[str, float]:
    """Extract bare-metal CoreMark timing and score metrics from a log.

    The MyCPU bare-metal CoreMark port (coremark-test) validates CoreMark and
    then ECALL-exits with gp=1 and a0 == the number of CPU cycles (read from
    the mcycle CSR) spent inside the timed CoreMark section. Using that cycle
    count we compute the frequency-independent CoreMark/MHz score:

        CoreMark/MHz = 1e6 * iterations / elapsed_ticks

    and, at the caller's chosen reference frequency (default 350 MHz):

        CoreMark_score = iterations * f_cpu_hz / elapsed_ticks

    Returns an empty dict when the validation / timing line is missing.
    """
    match = COREMARK_PASS.search(log_text)
    if not match:
        return {}
    elapsed = 0.0
    if match.group(1):
        elapsed = float(int(match.group(1), 16))
    # Fallback: use the last [SIM-STATS] cycle count if a0 was not captured.
    if elapsed == 0.0:
        m = re.findall(r"\[SIM-STATS\][^\n]*\bcycles=(\d+)", log_text)
        if m:
            elapsed = float(int(m[-1]))
    if elapsed <= 0.0:
        return {}
    per_mhz = (1e6 * iterations) / elapsed
    score_at_reference = (reference_mhz * 1e6 * iterations) / elapsed
    return {
        "coremark_iterations": iterations,
        "coremark_elapsed_ticks": elapsed,
        "coremark_per_mhz": per_mhz,
        "coremark_reference_mhz": reference_mhz,
        "coremark_score_at_sim_freq": score_at_reference,
    }


# --------------------------------------------------------------------------
# Aggregation
# --------------------------------------------------------------------------

METRIC_GROUPS: List[Tuple[str, str, str]] = [
    ("performance", "ipc", "IPC (instructions / cycle)"),
    ("performance", "cpi", "CPI (cycles / instruction)"),
    ("performance", "commits", "Committed instructions"),
    ("performance", "cycles", "Total cycles"),
    ("branch predictor", "bp_accuracy", "Branch predictor accuracy (%)"),
    ("branch predictor", "bp_correct", "Branch predictions correct"),
    ("branch predictor", "bp_mispredict", "Branch mispredictions"),
    ("branch predictor", "bp_total", "Branch predictions total"),
    ("branch predictor", "bp_cond_accuracy", "Conditional branch accuracy (%)"),
    ("branch predictor", "bp_jump_accuracy", "Jump prediction accuracy (%)"),
    ("stall", "stall_raw", "RAW hazard stalls"),
    ("stall", "stall_load_wait", "Load-use stalls"),
    ("stall", "stall_branch_flush", "Branch mispredict flushes"),
    ("stall", "stall_trap_flush", "Trap flushes"),
    ("raw hazards", "raw_total", "RAW hazard detections"),
    ("raw hazards", "raw_forwardable", "Forwardable RAW hazards"),
    ("dcache", "dcache_load_hit_rate", "DCache load hit rate (%)"),
    ("dcache", "dcache_load_hit", "DCache load hits"),
    ("dcache", "dcache_load_miss", "DCache load misses"),
]


def format_value(value: float, key: str) -> str:
    if key in {"ipc", "cpi", "bp_accuracy", "bp_cond_accuracy", "bp_jump_accuracy",
               "dcache_load_hit_rate", "sim_cpu_mhz", "sim_elapsed_us", "sim_mips"}:
        return f"{value:.4f}"
    return f"{int(round(value))}"


def avg(values: List[float]) -> float:
    return sum(values) / len(values) if values else 0.0


def collect(allow_missing_logs: bool, log_sources: Optional[Dict[str, List[str]]],
            coremark_iterations: float = 10.0,
            sim_cpu_mhz: float = 350.0) -> List[Dict[str, str]]:
    sources = log_sources if log_sources is not None else LOG_SOURCES
    rows: List[Dict[str, str]] = []
    skipped: List[str] = []

    for category, patterns in sorted(sources.items()):
        seen: set[str] = set()
        for pattern in patterns:
            for path in sorted(glob.glob(str(ROOT / pattern))):
                seen.add(path)
        if not seen:
            msg = f"{category}: no matching logs for {', '.join(patterns)}"
            if allow_missing_logs:
                print(f"[WARN] {msg}")
                continue
            skipped.append(msg)
            continue
        for path_str in sorted(seen):
            path = Path(path_str)
            try:
                text = path.read_text(encoding="utf-8", errors="replace")
            except OSError:
                skipped.append(f"{category}/{path.name}: unreadable")
                continue
            stats = parse_sim_stats(text)
            if stats is None:
                skipped.append(f"{category}/{path.name}: no [SIM-STATS] block")
                continue
            cycles = stats.get("cycles", 0.0)
            committed = stats.get("commits", 0.0)
            stats["sim_cpu_mhz"] = sim_cpu_mhz
            stats["sim_elapsed_us"] = cycles / sim_cpu_mhz if sim_cpu_mhz > 0.0 else 0.0
            stats["sim_mips"] = (committed * sim_cpu_mhz / cycles) if cycles > 0.0 else 0.0
            row: Dict[str, str] = {
                "category": category,
                "test_name": path.stem,
                "log_path": path.relative_to(ROOT).as_posix(),
            }
            for key, value in stats.items():
                row[key] = format_value(value, key)
            # Bare-metal CoreMark carries its own extra timing/score metrics.
            if category == "coremark":
                for key, value in parse_coremark_extras(
                        text, coremark_iterations, sim_cpu_mhz).items():
                    row[key] = f"{value:.4f}" if "." in f"{value:.1f}" else str(int(value))
            rows.append(row)

    if skipped:
        print(f"[WARN] Skipped {len(skipped)} log(s):")
        for item in skipped:
            print(f"       {item}")
    return rows


def category_summary(rows: List[Dict[str, str]]) -> List[Dict[str, str]]:
    by_cat: Dict[str, List[Dict[str, str]]] = {}
    for row in rows:
        by_cat.setdefault(row["category"], []).append(row)

    summaries: List[Dict[str, str]] = []
    for category, group in sorted(by_cat.items()):
        record: Dict[str, str] = {"category": category, "test_count": str(len(group))}
        values: Dict[str, List[float]] = {}
        for row in group:
            for key, raw in row.items():
                if key in {"category", "test_name", "log_path"}:
                    continue
                try:
                    values.setdefault(key, []).append(float(raw))
                except ValueError:
                    pass
        for key, nums in values.items():
            if key in {"ipc", "bp_accuracy", "bp_cond_accuracy", "bp_jump_accuracy",
                       "dcache_load_hit_rate", "cpi", "sim_cpu_mhz",
                       "sim_elapsed_us", "sim_mips", "coremark_per_mhz",
                       "coremark_reference_mhz", "coremark_score_at_sim_freq"}:
                record[f"avg_{key}"] = f"{avg(nums):.4f}"
            else:
                record[f"sum_{key}"] = str(int(round(sum(nums))))
                record[f"avg_{key}"] = f"{avg(nums):.2f}"
        summaries.append(record)
    return summaries


# --------------------------------------------------------------------------
# Output
# --------------------------------------------------------------------------

def write_raw_csv(rows: List[Dict[str, str]], path: Path) -> None:
    # Order columns consistently: fixed first, then discovered metric columns.
    fixed = ["category", "test_name", "log_path"]
    metric_cols: List[str] = []
    for row in rows:
        for key in row:
            if key not in fixed and key not in metric_cols:
                metric_cols.append(key)
    metric_cols.sort()
    headers = fixed + metric_cols
    with path.open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=headers, lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)


def write_category_csv(summaries: List[Dict[str, str]], path: Path) -> None:
    fixed = ["category", "test_count"]
    metric_cols: List[str] = []
    for row in summaries:
        for key in row:
            if key not in fixed and key not in metric_cols:
                metric_cols.append(key)
    metric_cols.sort()
    with path.open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=fixed + metric_cols, lineterminator="\n")
        writer.writeheader()
        writer.writerows(summaries)


def render_markdown(rows: List[Dict[str, str]], summaries: List[Dict[str, str]],
                    sim_cpu_mhz: float) -> str:
    lines: List[str] = []
    lines.append("# MyCPU Test Performance Summary")
    lines.append("")
    lines.append(f"Generated: {__import__('datetime').datetime.now().isoformat(sep=' ')}")
    lines.append("")
    lines.append(f"Total test cases with stats: **{len(rows)}**")
    lines.append("")

    # Build a lookup of the most useful aggregate metrics per category.
    summary_by_cat = {s["category"]: s for s in summaries}
    categories_sorted = sorted(summary_by_cat.keys())

    lines.append("## Per-category aggregate")
    lines.append("")
    lines.append(f"| Category | Tests | Avg IPC | MIPS @ {sim_cpu_mhz:g} MHz | Avg CPI | BP acc (%) | Cond (%) | Jump (%) | DC hit (%) | CM/MHz | CM @ {sim_cpu_mhz:g} MHz | Mispr |")
    lines.append("|----------|-------|---------|----------|---------|------------|----------|----------|------------|--------|----------|-------|")
    for cat in categories_sorted:
        s = summary_by_cat.get(cat, {})
        cm_count = sum(1 for r in rows if r.get("category") == cat and "coremark_per_mhz" in r)
        cm_col = "—"
        if cm_count:
            vals = [float(r["coremark_per_mhz"]) for r in rows
                    if r.get("category") == cat and "coremark_per_mhz" in r]
            cm_col = f"{avg(vals):.3f}"
        lines.append(
            f"| {cat} | {s.get('test_count', '-')} "
            f"| {s.get('avg_ipc', '-')} | {s.get('avg_sim_mips', '-')} "
            f"| {s.get('avg_cpi', '-')} "
            f"| {s.get('avg_bp_accuracy', '-')} | {s.get('avg_bp_cond_accuracy', '-')} "
            f"| {s.get('avg_bp_jump_accuracy', '-')} | {s.get('avg_dcache_load_hit_rate', '-')} "
            f"| {cm_col} | {s.get('avg_coremark_score_at_sim_freq', '—')} "
            f"| {s.get('sum_bp_mispredict', '-')} |"
        )
    lines.append("")

    if rows:
        lines.append("## All test cases")
        lines.append("")
        lines.append(f"| Category | Test | IPC | MIPS @ {sim_cpu_mhz:g} MHz | CPI | Cycles | Time (us) | BP acc (%) | Mispr | DC hit (%) |")
        lines.append("|----------|------|-----|----------|-----|--------|-----------|------------|-------|------------|")
        for row in rows:
            lines.append(
                f"| {row.get('category', '')} | {row.get('test_name', '')} "
                f"| {row.get('ipc', '-')} | {row.get('sim_mips', '-')} "
                f"| {row.get('cpi', '-')} | {row.get('cycles', '-')} "
                f"| {row.get('sim_elapsed_us', '-')} | {row.get('bp_accuracy', '-')} "
                f"| {row.get('bp_mispredict', '-')} | {row.get('dcache_load_hit_rate', '-')} |"
            )
        lines.append("")
    return "\n".join(lines)


def write_readme(sim_cpu_mhz: float) -> None:
    text = f"""# data/ — MyCPU performance statistics

This directory is produced by `make collect_stats` (script:
`tools/collect_stats.py`). It aggregates the performance counters reported by
the simulator at the end of each run.

## Files

| file | contents |
|------|----------|
| `raw_stats.csv` | one row per test case, one column per metric |
| `category_summary.csv` | per-suite aggregated metrics (avg / sum) |
| `summary.md` | human-readable Markdown overview |
| `summary.txt` | plain-text overview |

## Metric prefixes (raw_stats.csv columns)

| prefix | description |
|--------|-------------|
| `ipc`, `cpi` | instructions per cycle, cycles per instruction |
| `commits`, `cycles` | committed instructions, clock cycles |
| `bp_*` | branch predictor (overall) |
| `bp_cond_*` | conditional-branch predictor |
| `bp_jump_*` | jump predictor |
| `stall_*` | pipeline stall counters (load-use, branch flush, trap flush, raw) |
| `raw_*` | data-hazard / forwarding counters |
| `load_pot_*` | load potential / cache-prefetch counters |
| `dcache_*` | data-cache hit / miss / hit-rate counters |
| `sim_cpu_mhz`, `sim_elapsed_us`, `sim_mips` | frequency-derived data at {sim_cpu_mhz:g} MHz |

The `category` column groups results by test suite:
`c_tests`, `rv32ui`, `csr`, `dataset`, `rtthread`, `coremark`.

The bare-metal `coremark` entry additionally exposes `coremark_per_mhz`
(CoreMark/MHz, frequency-independent), `coremark_score_at_sim_freq` (CoreMark
score at the configured {sim_cpu_mhz:g} MHz clock), `coremark_elapsed_ticks` (mcycle cycles spent in
the timed CoreMark section) and `coremark_iterations`.

Example: `python3 tools/collect_stats.py --coremark-iterations 10 --sim-cpu-mhz {sim_cpu_mhz:g}`
"""
    (DATA_DIR / "README.md").write_text(text, encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser(description="Aggregate MyCPU performance stats into data/")
    parser.add_argument(
        "--allow-missing-logs", action="store_true",
        help="do not fail if a category has no logs",
    )
    parser.add_argument(
        "--categories", default="",
        help="comma-separated list of categories to collect (default: all configured)",
    )
    parser.add_argument(
        "--coremark-iterations", type=float, default=10.0,
        help="number of CoreMark iterations used to build the bare-metal CoreMark image (default: 10)",
    )
    parser.add_argument(
        "--sim-cpu-mhz", type=float, default=350.0,
        help="CPU clock used to convert cycles into time/throughput (default: 350 MHz)",
    )
    args = parser.parse_args()

    sources: Optional[Dict[str, List[str]]] = None
    if args.categories:
        selected = {name.strip() for name in args.categories.split(",") if name.strip()}
        unknown = selected.difference(LOG_SOURCES)
        if unknown:
            print(f"unknown category(ies): {', '.join(sorted(unknown))}", file=sys.stderr)
            return 2
        sources = {name: LOG_SOURCES[name] for name in selected}

    DATA_DIR.mkdir(parents=True, exist_ok=True)
    if not (args.sim_cpu_mhz > 0.0):
        print("--sim-cpu-mhz must be greater than zero", file=sys.stderr)
        return 2
    rows = collect(args.allow_missing_logs, sources, args.coremark_iterations,
                   args.sim_cpu_mhz)
    if not rows:
        print("[ERROR] No log files with stats found.", file=sys.stderr)
        return 1

    summaries = category_summary(rows)

    raw_csv = DATA_DIR / "raw_stats.csv"
    cat_csv = DATA_DIR / "category_summary.csv"
    md_path = DATA_DIR / "summary.md"
    txt_path = DATA_DIR / "summary.txt"

    write_raw_csv(rows, raw_csv)
    write_category_csv(summaries, cat_csv)
    markdown = render_markdown(rows, summaries, args.sim_cpu_mhz)
    md_path.write_text(markdown, encoding="utf-8")
    txt_path.write_text(markdown, encoding="utf-8")
    write_readme(args.sim_cpu_mhz)

    print(f"[STATS] Categories : {', '.join(sorted({r['category'] for r in rows}))}")
    print(f"[STATS] Test cases : {len(rows)}")
    for summary in summaries:
        print(f"  {summary.get('category','?'):<10} tests={summary.get('test_count','?'):>4} "
              f"avg_ipc={summary.get('avg_ipc','-'):>8} bp={summary.get('avg_bp_accuracy','-'):>8}%")
    print(f"[STATS] Files: {raw_csv.relative_to(ROOT)}, {cat_csv.relative_to(ROOT)}, "
          f"{md_path.relative_to(ROOT)}, {txt_path.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
