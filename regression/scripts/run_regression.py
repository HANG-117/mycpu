#!/usr/bin/env python3
"""Unified wrapper around existing MyCPU regression commands.

This script owns only orchestration, logs, verdicts, and reports. Existing Makefile
targets remain the sole implementation of compilation, image generation, Verilator,
and Spike execution.
"""

from __future__ import annotations

import argparse
import csv
import json
import os
import subprocess
import sys
import time
from pathlib import Path
from typing import Any

from generate_report import render
from verdict import Verdict, classify_log


ROOT = Path(__file__).resolve().parents[2]
REGRESSION_DIR = ROOT / "regression"
CONFIG_PATH = REGRESSION_DIR / "config" / "suites.json"
REPORT_DIR = REGRESSION_DIR / "reports"
LOG_DIR = REPORT_DIR / "logs"
CSV_PATH = REPORT_DIR / "latest.csv"
HTML_PATH = REPORT_DIR / "latest.html"
CSV_FIELDS = [
    "suite", "test_name", "status", "elapsed_seconds", "exit_code",
    "log_path", "git_commit", "reason",
]


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Run the MyCPU unified regression wrapper.")
    parser.add_argument(
        "--suites", default="", help="comma-separated suite names; default selects every configured suite"
    )
    parser.add_argument(
        "--limit", type=int, default=0,
        help="limit generated-ELF cases per suite (representative smoke only)",
    )
    return parser.parse_args()


def git_commit() -> str:
    try:
        result = subprocess.run(
            ["git", "rev-parse", "HEAD"], cwd=ROOT, capture_output=True, text=True, check=False
        )
    except OSError:
        return "UNKNOWN"
    return result.stdout.strip() if result.returncode == 0 else "UNKNOWN"


def write_log(suite: str, test_name: str, text: str) -> str:
    safe_name = "".join(character if character.isalnum() or character in "._-" else "_" for character in test_name)
    path = LOG_DIR / f"{suite}__{safe_name}.log"
    path.write_text(text, encoding="utf-8", errors="replace")
    return path.relative_to(ROOT).as_posix()


def execute(command: list[str], timeout_seconds: int) -> tuple[int | None, bool, float, str]:
    started = time.monotonic()
    environment = os.environ.copy()
    # Existing scripts print Unicode text.  Force a portable encoding without
    # changing their source or their pass/fail semantics.
    environment.setdefault("PYTHONIOENCODING", "utf-8")
    environment.setdefault("PYTHONUTF8", "1")
    try:
        result = subprocess.run(
            command, cwd=ROOT, env=environment, capture_output=True, timeout=timeout_seconds, check=False
        )
        stdout = (result.stdout or b"").decode("utf-8", errors="replace")
        stderr = (result.stderr or b"").decode("utf-8", errors="replace")
        output = stdout + ("\n" if stdout and stderr else "") + stderr
        return result.returncode, False, time.monotonic() - started, output
    except subprocess.TimeoutExpired as exc:
        stdout = exc.stdout or ""
        stderr = exc.stderr or ""
        if isinstance(stdout, bytes):
            stdout = stdout.decode(errors="replace")
        if isinstance(stderr, bytes):
            stderr = stderr.decode(errors="replace")
        return None, True, time.monotonic() - started, stdout + "\n" + stderr
    except OSError as exc:
        return None, False, time.monotonic() - started, f"INFRA_ERROR: {exc}\n"


def result_row(
    suite: str, test_name: str, verdict: Verdict, elapsed: float, exit_code: int | None,
    log_path: str, commit: str,
) -> dict[str, str]:
    return {
        "suite": suite,
        "test_name": test_name,
        "status": verdict.status,
        "elapsed_seconds": f"{elapsed:.3f}",
        "exit_code": (
            "TIMEOUT" if verdict.status == "TIMEOUT" else "N/A"
        ) if exit_code is None else str(exit_code),
        "log_path": log_path,
        "git_commit": commit,
        "reason": verdict.reason,
    }


def discover_generated_tests(suite: dict[str, Any], limit: int) -> list[str]:
    elf_dir = ROOT / suite["elf_dir"]
    if not elf_dir.is_dir():
        return []
    source_dir = suite.get("source_dir")
    if source_dir:
        suffix = suite.get("source_suffix", "")
        source_path = ROOT / source_dir
        if not source_path.is_dir():
            return []
        tests = [
            source_file.stem for source_file in source_path.iterdir()
            if source_file.is_file() and source_file.name.endswith(suffix)
            and (elf_dir / source_file.stem).is_file()
        ]
        tests.sort()
        return tests[:limit] if limit else tests
    include_prefix = suite.get("include_prefix", "")
    exclude_prefix = suite.get("exclude_prefix", "")
    tests = [
        path.name for path in elf_dir.iterdir()
        if path.is_file() and not path.name.startswith(".")
        and path.name.startswith(include_prefix) and not path.name.startswith(exclude_prefix)
    ]
    tests.sort()
    return tests[:limit] if limit else tests


def run_generated_suite(
    suite_name: str, suite: dict[str, Any], commit: str, limit: int
) -> list[dict[str, str]]:
    tests = discover_generated_tests(suite, limit)
    if not tests:
        message = f"INFRA_ERROR: no matching ELF files under {suite['elf_dir']}"
        log_path = write_log(suite_name, "__discovery__", message)
        return [result_row(
            suite_name, "__discovery__", Verdict("INFRA_ERROR", "generated test images unavailable"),
            0.0, None, log_path, commit,
        )]

    rows: list[dict[str, str]] = []
    for test_name in tests:
        command = [part.format(test_name=test_name) for part in suite["command"]]
        exit_code, timed_out, elapsed, output = execute(command, int(suite["timeout_seconds"]))
        log_path = write_log(suite_name, test_name, output)
        verdict = classify_log(output, exit_code, timed_out, suite["verdict"])
        rows.append(result_row(suite_name, test_name, verdict, elapsed, exit_code, log_path, commit))
        print(f"[{verdict.status:<13}] {suite_name}/{test_name} ({elapsed:.1f}s)")
    return rows


def parse_csr_summary(summary_path: Path) -> list[tuple[str, str, str]]:
    if not summary_path.is_file():
        return []
    parsed: list[tuple[str, str, str]] = []
    for line in summary_path.read_text(encoding="utf-8", errors="replace").splitlines():
        fields = line.split(",", 4)
        if len(fields) == 5 and fields[0] in {"PASS", "FAIL"}:
            parsed.append((fields[1], fields[0], fields[4]))
    return parsed


def run_csr_suite(suite_name: str, suite: dict[str, Any], commit: str) -> list[dict[str, str]]:
    exit_code, timed_out, elapsed, output = execute(suite["command"], int(suite["timeout_seconds"]))
    batch_log = write_log(suite_name, "run_all", output)
    batch_verdict = classify_log(output, exit_code, timed_out, "csr_batch")
    if batch_verdict.status != "PASS":
        print(f"[{batch_verdict.status:<13}] {suite_name}/run_all ({elapsed:.1f}s)")
        return [result_row(suite_name, "run_all", batch_verdict, elapsed, exit_code, batch_log, commit)]
    parsed = parse_csr_summary(ROOT / suite["summary"])
    if not parsed:
        print(f"[{batch_verdict.status:<13}] {suite_name}/run_all ({elapsed:.1f}s)")
        return [result_row(suite_name, "run_all", batch_verdict, elapsed, exit_code, batch_log, commit)]

    rows: list[dict[str, str]] = []
    for test_name, status, native_log in parsed:
        verdict = Verdict("PASS", "legacy CSR summary PASS") if status == "PASS" else Verdict("FAIL", "legacy CSR summary FAIL")
        rows.append(result_row(suite_name, test_name, verdict, elapsed, exit_code, native_log, commit))
        print(f"[{verdict.status:<13}] {suite_name}/{test_name} (batch {elapsed:.1f}s)")
    return rows


def run_coremark_suite(suite_name: str, suite: dict[str, Any], commit: str) -> list[dict[str, str]]:
    """Delegate CoreMark to its adapter and mirror its strict JSON verdict."""
    exit_code, timed_out, elapsed, output = execute(suite["command"], int(suite["timeout_seconds"]))
    log_path = write_log(suite_name, "run", output)
    report_path = ROOT / suite["report"]
    try:
        report = json.loads(report_path.read_text(encoding="utf-8"))
        status = report["status"]
        reason = report.get("reason", "CoreMark adapter result")
    except (OSError, KeyError, json.JSONDecodeError):
        verdict = classify_log(output, exit_code, timed_out, "test_pass_marker")
    else:
        if timed_out:
            verdict = Verdict("TIMEOUT", "wall-clock timeout")
        elif status not in {"PASS", "FAIL", "TIMEOUT", "INFRA_ERROR"}:
            verdict = Verdict("INFRA_ERROR", "invalid CoreMark adapter report")
        else:
            verdict = Verdict(status, reason)
    print(f"[{verdict.status:<13}] {suite_name}/coremark ({elapsed:.1f}s)")
    return [result_row(suite_name, "coremark", verdict, elapsed, exit_code, log_path, commit)]


def not_configured_row(suite_name: str, suite: dict[str, Any], config: dict[str, Any], commit: str) -> dict[str, str]:
    source = suite.get("source", "")
    source_path = config["third_party_sources"].get(source, {}).get("path", "unknown")
    return result_row(
        suite_name, "__not_configured__", Verdict("NOT_CONFIGURED", f"phase-1 adapter not implemented; source={source_path}"),
        0.0, 0, "", commit,
    )


def main() -> int:
    args = parse_args()
    config = json.loads(CONFIG_PATH.read_text(encoding="utf-8"))
    selected = {name.strip() for name in args.suites.split(",") if name.strip()}
    unknown = selected.difference(config["suites"])
    if unknown:
        print(f"unknown suite(s): {', '.join(sorted(unknown))}", file=sys.stderr)
        return 2

    REPORT_DIR.mkdir(parents=True, exist_ok=True)
    LOG_DIR.mkdir(parents=True, exist_ok=True)
    commit = git_commit()
    rows: list[dict[str, str]] = []

    print(f"[REGRESSION] commit={commit}")
    for suite_name, suite in config["suites"].items():
        if selected and suite_name not in selected:
            continue
        if not selected and not suite.get("include_in_default", True):
            print(f"[SKIPPED] {suite_name}: disabled for default regression by configuration")
            continue
        if not suite.get("enabled", False):
            row = not_configured_row(suite_name, suite, config, commit)
            rows.append(row)
            print(f"[NOT_CONFIGURED] {suite_name}: {row['reason']}")
            continue
        if suite["kind"] == "generated_elf":
            rows.extend(run_generated_suite(suite_name, suite, commit, args.limit))
        elif suite["kind"] == "legacy_batch":
            rows.extend(run_csr_suite(suite_name, suite, commit))
        elif suite["kind"] == "coremark":
            rows.extend(run_coremark_suite(suite_name, suite, commit))
        else:
            rows.append(result_row(
                suite_name, "__unsupported__", Verdict("INFRA_ERROR", "unknown enabled suite type"),
                0.0, None, "", commit,
            ))

    with CSV_PATH.open("w", newline="", encoding="utf-8") as csv_file:
        writer = csv.DictWriter(csv_file, fieldnames=CSV_FIELDS)
        writer.writeheader()
        writer.writerows(rows)
    render(CSV_PATH, HTML_PATH)
    print(f"[REGRESSION] CSV:  {CSV_PATH.relative_to(ROOT).as_posix()}")
    print(f"[REGRESSION] HTML: {HTML_PATH.relative_to(ROOT).as_posix()}")

    failing = [row for row in rows if row["status"] in {"FAIL", "TIMEOUT", "INFRA_ERROR"}]
    return 1 if failing else 0


if __name__ == "__main__":
    raise SystemExit(main())
