#!/usr/bin/env python3
"""Manifest-driven verification entry point for MyCPU.

This is the only suite orchestrator.  Make targets and legacy scripts are thin
aliases; compilation, execution, verdicts, statistics, and result retention are
defined here and in ``regression/config/suites.json``.
"""

from __future__ import annotations

import argparse
import csv
import gzip
import json
import os
import shutil
import subprocess
import sys
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Iterable

from executor import ExecutionResult, execute_streaming
from generate_report import render
from stats import STAT_FIELDS, parse_stats
from verdict import Verdict, classify_log, verdict_patterns


ROOT = Path(__file__).resolve().parents[2]
CONFIG_PATH = ROOT / "regression" / "config" / "suites.json"
BASE_FIELDS = (
    "suite",
    "test_name",
    "status",
    "elapsed_seconds",
    "exit_code",
    "log_path",
    "git_commit",
    "reason",
)
CSV_FIELDS = BASE_FIELDS + STAT_FIELDS
STREAM_MARKERS = tuple(dict.fromkeys(
    verdict_patterns() + (
        "[SIGNATURE PASSED]",
        "[SIGNATURE FAILED]",
    )
))


class ConfigurationError(RuntimeError):
    """A manifest or CLI selection cannot describe a meaningful run."""


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Run MyCPU verification suites from the canonical manifest."
    )
    selection = parser.add_mutually_exclusive_group()
    selection.add_argument(
        "--profile",
        default="",
        help="named profile from suites.json (default: full)",
    )
    selection.add_argument(
        "--suites",
        default="",
        help="comma-separated suite names",
    )
    parser.add_argument(
        "--case",
        default="",
        help="run one exact case name from the selected generated suites",
    )
    parser.add_argument(
        "--limit",
        type=int,
        default=0,
        help="limit cases per generated suite after discovery (smoke only)",
    )
    parser.add_argument(
        "--no-prepare",
        action="store_true",
        help="reuse existing images and simulator",
    )
    parser.add_argument(
        "--save-pass-logs",
        action="store_true",
        help="keep complete PASS logs instead of bounded tails",
    )
    parser.add_argument(
        "--archive",
        action="store_true",
        help="copy the completed current result into bounded history",
    )
    parser.add_argument(
        "--list",
        action="store_true",
        help="list profiles and suites without running",
    )
    return parser.parse_args()


def load_config() -> dict[str, Any]:
    try:
        config = json.loads(CONFIG_PATH.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        raise ConfigurationError(f"cannot load {CONFIG_PATH}: {exc}") from exc
    if config.get("schema_version") != 2:
        raise ConfigurationError("suites.json schema_version must be 2")
    for required in ("artifact_policy", "prepare_steps", "profiles", "suites"):
        if not isinstance(config.get(required), dict):
            raise ConfigurationError(f"suites.json field {required!r} must be an object")
    return config


def git_commit_from_metadata() -> str:
    git_entry = ROOT / ".git"
    try:
        if git_entry.is_file():
            marker = git_entry.read_text(encoding="utf-8").strip()
            if not marker.startswith("gitdir: "):
                return "UNKNOWN"
            git_dir = (ROOT / marker.removeprefix("gitdir: ")).resolve()
        else:
            git_dir = git_entry

        head = (git_dir / "HEAD").read_text(encoding="ascii").strip()
        if not head.startswith("ref: "):
            return head
        ref_name = head.removeprefix("ref: ")
        loose_ref = git_dir / ref_name
        if loose_ref.is_file():
            return loose_ref.read_text(encoding="ascii").strip()
        packed_refs = git_dir / "packed-refs"
        if packed_refs.is_file():
            for line in packed_refs.read_text(encoding="ascii").splitlines():
                if line and not line.startswith(("#", "^")):
                    commit, name = line.split(" ", 1)
                    if name == ref_name:
                        return commit
    except (OSError, UnicodeError, ValueError):
        pass
    return "UNKNOWN"


def git_commit() -> str:
    try:
        result = subprocess.run(
            ["git", "rev-parse", "HEAD"],
            cwd=ROOT,
            capture_output=True,
            text=True,
            check=False,
        )
        if result.returncode == 0 and result.stdout.strip():
            return result.stdout.strip()
    except OSError:
        pass
    return git_commit_from_metadata()


def safe_name(value: str) -> str:
    return "".join(
        character if character.isalnum() or character in "._-" else "_"
        for character in value
    )


def resolve_result_dirs(config: dict[str, Any]) -> tuple[Path, Path, int]:
    policy = config["artifact_policy"]
    current = (ROOT / policy["current_dir"]).resolve()
    history = (ROOT / policy["history_dir"]).resolve()
    reports = (ROOT / "regression" / "reports").resolve()
    for path in (current, history):
        try:
            path.relative_to(reports)
        except ValueError as exc:
            raise ConfigurationError(
                f"result path must stay under {reports}: {path}"
            ) from exc
    return current, history, int(policy.get("keep_archives", 3))


def reset_current(current: Path) -> tuple[Path, Path]:
    """Replace the previous current run; timestamp accumulation is opt-in."""

    if current.exists():
        shutil.rmtree(current)
    logs = current / "logs"
    raw = current / ".raw"
    logs.mkdir(parents=True)
    raw.mkdir(parents=True)
    return logs, raw


def verdict_text(result: ExecutionResult) -> str:
    marker_lines = "\n".join(
        f"[STREAM-MARKER] {marker}"
        for marker in sorted(result.markers_seen)
    )
    return marker_lines + "\n" + result.tail_text()


def retain_log(
    result: ExecutionResult,
    *,
    verdict: Verdict,
    logs_dir: Path,
    stem: str,
    save_pass_logs: bool,
    pass_tail_bytes: int,
) -> str:
    """Keep bounded PASS evidence and compressed complete failure evidence."""

    if verdict.status == "PASS" and not save_pass_logs:
        retained = logs_dir / f"{stem}.tail.log"
        tail = result.tail[-pass_tail_bytes:] if pass_tail_bytes else b""
        retained.write_bytes(tail)
    elif verdict.status == "PASS":
        retained = logs_dir / f"{stem}.log"
        shutil.copyfile(result.raw_log_path, retained)
    else:
        retained = logs_dir / f"{stem}.log.gz"
        with result.raw_log_path.open("rb") as source:
            with gzip.open(retained, "wb", compresslevel=6) as destination:
                shutil.copyfileobj(source, destination)
    result.raw_log_path.unlink(missing_ok=True)
    return retained.relative_to(ROOT).as_posix()


def result_row(
    *,
    suite: str,
    test_name: str,
    verdict: Verdict,
    elapsed_seconds: float,
    exit_code: int | None,
    log_path: str,
    commit: str,
    stats: dict[str, str] | None = None,
) -> dict[str, str]:
    row = {
        "suite": suite,
        "test_name": test_name,
        "status": verdict.status,
        "elapsed_seconds": f"{elapsed_seconds:.3f}",
        "exit_code": (
            "TIMEOUT" if verdict.status == "TIMEOUT" else "N/A"
        ) if exit_code is None else str(exit_code),
        "log_path": log_path,
        "git_commit": commit,
        "reason": verdict.reason,
    }
    row.update({field: "" for field in STAT_FIELDS})
    if stats:
        row.update(stats)
    return row


def execute_case(
    *,
    suite_name: str,
    test_name: str,
    command: list[str],
    timeout_seconds: float,
    verdict_rule: str,
    logs_dir: Path,
    raw_dir: Path,
    commit: str,
    save_pass_logs: bool,
    pass_tail_bytes: int,
) -> dict[str, str]:
    stem = f"{safe_name(suite_name)}__{safe_name(test_name)}"
    raw_path = raw_dir / f"{stem}.raw.log"
    result = execute_streaming(
        command,
        raw_log_path=raw_path,
        markers=STREAM_MARKERS,
        timeout_seconds=timeout_seconds,
        cwd=ROOT,
        env={
            **os.environ,
            "PYTHONIOENCODING": "utf-8",
            "PYTHONUTF8": "1",
        },
        tail_bytes=max(pass_tail_bytes, 1024 * 1024),
    )
    text = verdict_text(result)
    verdict = classify_log(
        text,
        result.exit_code,
        result.timed_out,
        verdict_rule,
    )
    log_path = retain_log(
        result,
        verdict=verdict,
        logs_dir=logs_dir,
        stem=stem,
        save_pass_logs=save_pass_logs,
        pass_tail_bytes=pass_tail_bytes,
    )
    row = result_row(
        suite=suite_name,
        test_name=test_name,
        verdict=verdict,
        elapsed_seconds=result.elapsed_seconds,
        exit_code=result.exit_code,
        log_path=log_path,
        commit=commit,
        stats=parse_stats(text),
    )
    print(
        f"[{row['status']:<11}] {suite_name}/{test_name} "
        f"({result.elapsed_seconds:.2f}s)"
    )
    return row


def infrastructure_row(
    suite: str,
    test_name: str,
    reason: str,
    commit: str,
) -> dict[str, str]:
    return result_row(
        suite=suite,
        test_name=test_name,
        verdict=Verdict("INFRA_ERROR", reason),
        elapsed_seconds=0.0,
        exit_code=None,
        log_path="",
        commit=commit,
    )


def select_suites(
    config: dict[str, Any],
    args: argparse.Namespace,
) -> tuple[str, list[str]]:
    profile = args.profile or ("custom" if args.suites else "full")
    if args.suites:
        selected = [name.strip() for name in args.suites.split(",") if name.strip()]
    else:
        if profile not in config["profiles"]:
            raise ConfigurationError(f"unknown profile: {profile}")
        selected = list(config["profiles"][profile])
    if not selected:
        raise ConfigurationError("no suites selected")
    unknown = [name for name in selected if name not in config["suites"]]
    if unknown:
        raise ConfigurationError(f"unknown suite(s): {', '.join(unknown)}")
    return profile, selected


def discover_cases(suite: dict[str, Any]) -> list[str]:
    discover = suite.get("discover", {})
    if "cases" in discover:
        cases = list(discover["cases"])
    elif "source_dir" in discover:
        source_dir = ROOT / discover["source_dir"]
        suffix = discover.get("source_suffix", "")
        if not source_dir.is_dir():
            raise ConfigurationError(f"missing source directory: {source_dir}")
        cases = sorted(
            path.name[:-len(suffix)] if suffix else path.name
            for path in source_dir.iterdir()
            if path.is_file() and (not suffix or path.name.endswith(suffix))
        )
    elif "glob" in discover:
        cases = sorted(path.name for path in ROOT.glob(discover["glob"]) if path.is_file())
    else:
        raise ConfigurationError("generated_elf suite has no discover rule")

    expected = int(discover.get("expected_count", 0))
    if expected and len(cases) != expected:
        raise ConfigurationError(
            f"expected {expected} cases, discovered {len(cases)}"
        )
    if not cases:
        raise ConfigurationError("case discovery returned zero cases")
    if len(cases) != len(set(cases)):
        raise ConfigurationError("case discovery returned duplicate names")
    return cases


def image_paths(name: str) -> tuple[Path, Path, Path]:
    return (
        ROOT / "tests" / "elf" / name,
        ROOT / "tests" / "hex" / f"{name}.irom.hex",
        ROOT / "tests" / "hex_ram" / f"{name}.dram.hex",
    )


def simulator_path() -> Path:
    override = os.environ.get("MYCPU_SIM", "").strip()
    if override:
        path = Path(override)
        return path if path.is_absolute() else ROOT / path

    default = ROOT / "obj_dir" / "Vstudent_top"
    windows_executable = default.with_suffix(".exe")
    return windows_executable if windows_executable.is_file() else default


def generated_command(suite: dict[str, Any], name: str) -> tuple[list[str], list[Path]]:
    elf, irom, dram = image_paths(name)
    simulator = simulator_path()
    command = [
        str(simulator),
        str(elf),
        f"+hex_file={irom}",
        f"+dram_file={dram}",
        "+no_wave",
        "+difftest_context=32",
    ]
    if suite.get("ecall_exit", False):
        command.append("+ecall_exit")
    if not suite.get("difftest", True):
        command.append("+no_difftest")
    return command, [elf, irom, dram, simulator]


def csr_command(
    suite: dict[str, Any],
    case: dict[str, Any],
) -> tuple[list[str], list[Path]]:
    name = case["name"]
    elf = ROOT / "csr_test" / "out" / f"{name}.elf"
    image = ROOT / "csr_test" / "out" / f"{name}.hex"
    simulator = simulator_path()
    signature_reg = int(case["reg"])
    if not 1 <= signature_reg <= 31:
        raise ConfigurationError(f"{name}: signature register must be x1..x31")
    signature_pass = int(case["pass"]) & 0xFFFFFFFF
    max_cycles = int(case.get("max_cycles", suite.get("max_cycles", 20000)))
    command = [
        str(simulator),
        str(elf),
        f"+hex_file={image}",
        "+no_difftest",
        "+no_wave",
        f"+signature_reg={signature_reg}",
        f"+signature_pass=0x{signature_pass:08x}",
        f"+max_cycles={max_cycles}",
    ]
    return command, [elf, image, simulator]


def filter_cases(
    cases: Iterable[str],
    args: argparse.Namespace,
) -> list[str]:
    selected = list(cases)
    if args.case:
        selected = [name for name in selected if name == args.case]
    if args.limit:
        selected = selected[:args.limit]
    return selected


def collect_prepare_steps(
    config: dict[str, Any],
    suite_names: list[str],
) -> list[str]:
    steps: list[str] = []
    simulator_overridden = bool(os.environ.get("MYCPU_SIM", "").strip())
    for suite_name in suite_names:
        for step in config["suites"][suite_name].get("prepare", []):
            if step not in config["prepare_steps"]:
                raise ConfigurationError(
                    f"suite {suite_name} references unknown prepare step {step}"
                )
            # An explicitly selected simulator is an input artifact.  The test
            # commands validate that it exists, so rebuilding the default
            # obj_dir simulator here would be both redundant and surprising.
            if step == "simulator" and simulator_overridden:
                continue
            if step not in steps:
                steps.append(step)
    return steps


def write_results(
    *,
    current: Path,
    rows: list[dict[str, str]],
    profile: str,
    suites: list[str],
    commit: str,
) -> None:
    csv_path = current / "cases.csv"
    with csv_path.open("w", newline="", encoding="utf-8") as csv_file:
        writer = csv.DictWriter(csv_file, fieldnames=CSV_FIELDS)
        writer.writeheader()
        writer.writerows(rows)
    render(csv_path, current / "index.html")
    counts = Counter(row["status"] for row in rows)
    metadata = {
        "schema_version": 1,
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "profile": profile,
        "suites": suites,
        "git_commit": commit,
        "counts": dict(sorted(counts.items())),
        "total": len(rows),
    }
    (current / "run.json").write_text(
        json.dumps(metadata, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    raw_dir = current / ".raw"
    if raw_dir.exists():
        raw_dir.rmdir()


def archive_current(current: Path, history: Path, keep: int) -> Path:
    history.mkdir(parents=True, exist_ok=True)
    run_id = datetime.now().strftime("%Y%m%d_%H%M%S")
    destination = history / run_id
    suffix = 1
    while destination.exists():
        destination = history / f"{run_id}_{suffix}"
        suffix += 1
    shutil.copytree(current, destination)
    archives = sorted(path for path in history.iterdir() if path.is_dir())
    for old in archives[:-max(keep, 0)] if keep else archives:
        shutil.rmtree(old)
    return destination


def list_configuration(config: dict[str, Any]) -> None:
    print("Profiles:")
    for name, suites in config["profiles"].items():
        print(f"  {name:<12} {', '.join(suites)}")
    print("Suites:")
    for name, suite in config["suites"].items():
        state = "enabled" if suite.get("enabled", False) else "disabled"
        print(f"  {name:<20} {state:<8} {suite.get('kind', '<missing>')}")


def main() -> int:
    args = parse_args()
    if args.limit < 0:
        print("--limit must be zero or greater", file=sys.stderr)
        return 2

    try:
        config = load_config()
        if args.list:
            list_configuration(config)
            return 0
        profile, selected_suites = select_suites(config, args)
        current, history, keep_archives = resolve_result_dirs(config)
        pass_tail_bytes = int(
            config["artifact_policy"].get("pass_tail_bytes", 65536)
        )
        logs_dir, raw_dir = reset_current(current)
        commit = git_commit()
        rows: list[dict[str, str]] = []

        print(
            f"[VERIFY] profile={profile} suites={','.join(selected_suites)} "
            f"commit={commit}"
        )

        if not args.no_prepare:
            for step_name in collect_prepare_steps(config, selected_suites):
                step = config["prepare_steps"][step_name]
                row = execute_case(
                    suite_name="_prepare",
                    test_name=step_name,
                    command=list(step["command"]),
                    timeout_seconds=float(step["timeout_seconds"]),
                    verdict_rule="exit_zero",
                    logs_dir=logs_dir,
                    raw_dir=raw_dir,
                    commit=commit,
                    save_pass_logs=args.save_pass_logs,
                    pass_tail_bytes=pass_tail_bytes,
                )
                rows.append(row)
                if row["status"] != "PASS":
                    write_results(
                        current=current,
                        rows=rows,
                        profile=profile,
                        suites=selected_suites,
                        commit=commit,
                    )
                    print("[VERIFY] preparation failed; test execution stopped")
                    return 1

        matched_requested_case = not bool(args.case)
        for suite_name in selected_suites:
            suite = config["suites"][suite_name]
            if not suite.get("enabled", False):
                reason = suite.get("disabled_reason", "suite is not configured")
                rows.append(result_row(
                    suite=suite_name,
                    test_name="__not_configured__",
                    verdict=Verdict("NOT_CONFIGURED", reason),
                    elapsed_seconds=0.0,
                    exit_code=0,
                    log_path="",
                    commit=commit,
                ))
                print(f"[NOT_CONFIGURED] {suite_name}: {reason}")
                continue

            kind = suite["kind"]
            if kind == "generated_elf":
                discovered = discover_cases(suite)
                cases = filter_cases(discovered, args)
                matched_requested_case |= bool(cases)
                for name in cases:
                    command, required = generated_command(suite, name)
                    missing = [path for path in required if not path.is_file()]
                    if missing:
                        reason = "missing artifact(s): " + ", ".join(
                            path.relative_to(ROOT).as_posix() for path in missing
                        )
                        row = infrastructure_row(suite_name, name, reason, commit)
                        rows.append(row)
                        print(f"[INFRA_ERROR] {suite_name}/{name}: {reason}")
                        continue
                    rows.append(execute_case(
                        suite_name=suite_name,
                        test_name=name,
                        command=command,
                        timeout_seconds=float(suite["timeout_seconds"]),
                        verdict_rule=suite["verdict"],
                        logs_dir=logs_dir,
                        raw_dir=raw_dir,
                        commit=commit,
                        save_pass_logs=args.save_pass_logs,
                        pass_tail_bytes=pass_tail_bytes,
                    ))
            elif kind == "csr_signatures":
                cases = [
                    case for case in suite["cases"]
                    if not args.case or case["name"] == args.case
                ]
                if args.limit:
                    cases = cases[:args.limit]
                matched_requested_case |= bool(cases)
                for case in cases:
                    command, required = csr_command(suite, case)
                    missing = [path for path in required if not path.is_file()]
                    if missing:
                        reason = "missing artifact(s): " + ", ".join(
                            path.relative_to(ROOT).as_posix() for path in missing
                        )
                        row = infrastructure_row(
                            suite_name, case["name"], reason, commit
                        )
                        rows.append(row)
                        print(
                            f"[INFRA_ERROR] {suite_name}/{case['name']}: {reason}"
                        )
                        continue
                    rows.append(execute_case(
                        suite_name=suite_name,
                        test_name=case["name"],
                        command=command,
                        timeout_seconds=float(suite["timeout_seconds"]),
                        verdict_rule=suite["verdict"],
                        logs_dir=logs_dir,
                        raw_dir=raw_dir,
                        commit=commit,
                        save_pass_logs=args.save_pass_logs,
                        pass_tail_bytes=pass_tail_bytes,
                    ))
            elif kind in {"command", "adapter", "coremark"}:
                if args.case:
                    continue
                rows.append(execute_case(
                    suite_name=suite_name,
                    test_name="run",
                    command=list(suite["command"]),
                    timeout_seconds=float(suite["timeout_seconds"]),
                    verdict_rule=suite["verdict"],
                    logs_dir=logs_dir,
                    raw_dir=raw_dir,
                    commit=commit,
                    save_pass_logs=args.save_pass_logs,
                    pass_tail_bytes=pass_tail_bytes,
                ))
            elif kind == "reserved":
                reason = "adapter is reserved but not configured"
                rows.append(result_row(
                    suite=suite_name,
                    test_name="__not_configured__",
                    verdict=Verdict("NOT_CONFIGURED", reason),
                    elapsed_seconds=0.0,
                    exit_code=0,
                    log_path="",
                    commit=commit,
                ))
            else:
                raise ConfigurationError(
                    f"suite {suite_name} has unsupported kind {kind!r}"
                )

        if not matched_requested_case:
            raise ConfigurationError(
                f"case {args.case!r} was not found in the selected suites"
            )

        write_results(
            current=current,
            rows=rows,
            profile=profile,
            suites=selected_suites,
            commit=commit,
        )
        if args.archive:
            archived = archive_current(current, history, keep_archives)
            print(f"[VERIFY] archived={archived.relative_to(ROOT)}")

        counts = Counter(row["status"] for row in rows)
        print(
            "[VERIFY] "
            + " ".join(f"{status}={count}" for status, count in sorted(counts.items()))
        )
        print(f"[VERIFY] results={current.relative_to(ROOT)}")
        failing = [
            row for row in rows
            if row["status"] in {"FAIL", "TIMEOUT", "INFRA_ERROR"}
        ]
        return 1 if failing else 0
    except ConfigurationError as exc:
        print(f"[VERIFY-CONFIG-ERROR] {exc}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
