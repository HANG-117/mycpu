#!/usr/bin/env python3
"""Build and run the standalone CoreMark correctness adapter."""

from __future__ import annotations

import argparse
import json
import os
import re
import shlex
import subprocess
import sys
import threading
import time
from pathlib import Path

from verdict import classify_log, verdict_patterns


ROOT = Path(__file__).resolve().parents[2]
REPORT_DIR = ROOT / "regression" / "reports"
DEFAULT_REPORT_JSON = REPORT_DIR / "coremark_latest.json"
DEFAULT_REPORT_LOG = REPORT_DIR / "coremark_latest.log"
DIFFTEST_REPORT_JSON = REPORT_DIR / "coremark_difftest_latest.json"
DIFFTEST_REPORT_LOG = REPORT_DIR / "coremark_difftest_latest.log"
SIM_STATS = re.compile(r"\[SIM-STATS\]\s+cycles=(\d+)\s+commits=(\d+)")
PASS_TICKS = re.compile(r"\[TEST PASSED\] gp=1(?:, a0=0x([0-9a-fA-F]+))?")
LOG_TAIL_BYTES = 1024 * 1024
SCAN_CHUNK_BYTES = 64 * 1024


def git_commit() -> str:
    try:
        result = subprocess.run(["git", "rev-parse", "HEAD"], cwd=ROOT, capture_output=True, text=True)
    except OSError:
        return "UNKNOWN"
    return result.stdout.strip() if result.returncode == 0 else "UNKNOWN"


def command_v(tool: str, environment: dict[str, str]) -> str:
    """Use the shell's command -v when available, and log failures verbatim."""
    try:
        result = subprocess.run(
            ["sh", "-lc", f"command -v {shlex.quote(tool)}"],
            cwd=ROOT, env=environment, capture_output=True, timeout=10,
        )
    except OSError as exc:
        return f"unavailable ({exc})"
    found = (result.stdout or b"").decode("utf-8", errors="replace").strip()
    return found if result.returncode == 0 and found else "not found"


class StreamingLogMonitor:
    """Persist all output while retaining only bounded verdict context in memory."""

    def __init__(self) -> None:
        self.tail = bytearray()
        self.overlap = b""
        self.found: set[str] = set()
        self.patterns = tuple(pattern.lower().encode("utf-8") for pattern in verdict_patterns())

    def feed(self, data: bytes) -> None:
        for offset in range(0, len(data), SCAN_CHUNK_BYTES):
            self._feed_chunk(data[offset:offset + SCAN_CHUNK_BYTES])

    def _feed_chunk(self, data: bytes) -> None:
        scan = self.overlap + data
        lowered = scan.lower()
        for pattern in self.patterns:
            if pattern in lowered:
                self.found.add(pattern.decode("utf-8"))
        self.overlap = scan[-256:]
        self.tail.extend(data)
        if len(self.tail) > LOG_TAIL_BYTES:
            del self.tail[:-LOG_TAIL_BYTES]

    def verdict_text(self) -> str:
        markers = "\n".join(f"[STREAM-MARKER] {marker}" for marker in sorted(self.found))
        tail = self.tail.decode("utf-8", errors="replace")
        return markers + "\n" + tail


def run_to_log(command: list[str], environment: dict[str, str], log_file) -> tuple[int | None, bool, float, str]:
    """Run a process without buffering its complete stdout/stderr in memory."""
    monitor = StreamingLogMonitor()
    started = time.monotonic()
    try:
        process = subprocess.Popen(
            command, cwd=ROOT, env=environment, stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT, bufsize=0,
        )
    except OSError as exc:
        message = f"INFRA_ERROR: {exc}\n".encode("utf-8", errors="replace")
        log_file.write(message)
        monitor.feed(message)
        return None, False, time.monotonic() - started, monitor.verdict_text()

    assert process.stdout is not None

    def copy_output() -> None:
        while True:
            chunk = process.stdout.read(SCAN_CHUNK_BYTES)
            if not chunk:
                break
            log_file.write(chunk)
            log_file.flush()
            monitor.feed(chunk)

    reader = threading.Thread(target=copy_output, daemon=True)
    reader.start()
    timed_out = False
    deadline = started + 900
    while process.poll() is None:
        if time.monotonic() >= deadline:
            timed_out = True
            process.terminate()
            try:
                process.wait(timeout=10)
            except subprocess.TimeoutExpired:
                process.kill()
            break
        time.sleep(0.1)
    exit_code = process.wait()
    reader.join(timeout=10)
    return exit_code, timed_out, time.monotonic() - started, monitor.verdict_text()


def first_difftest_mismatch(text: str) -> dict[str, str] | None:
    """Extract the terminal's first-failure context from the bounded log tail."""
    marker = "[Difftest Error]"
    start = text.find(marker)
    if start < 0:
        return None

    failure_text = text[start:]
    reason = failure_text.splitlines()[0]
    commits = re.findall(r"^#\d+\s+cycle=.*RTL_PC=.*$", failure_text, re.MULTILINE)
    # sim_main.cpp pushes the failing commit immediately before printing history,
    # so the final history record is the first and only mismatching instruction.
    current = commits[-1] if commits else "<commit record unavailable>"
    return {"reason": reason, "commit": current}


def main() -> int:
    parser = argparse.ArgumentParser(description="Run the CoreMark bare-metal adapter")
    parser.add_argument(
        "--difftest",
        action="store_true",
        help="debug mode: enable Spike difftest and stop at the first mismatch",
    )
    args = parser.parse_args()

    REPORT_DIR.mkdir(parents=True, exist_ok=True)
    command = ["make", "-C", "regression/suites/coremark_port", "run"]
    if args.difftest:
        command.append("COREMARK_DIFFTEST=1")
    report_json = DIFFTEST_REPORT_JSON if args.difftest else DEFAULT_REPORT_JSON
    report_log = DIFFTEST_REPORT_LOG if args.difftest else DEFAULT_REPORT_LOG
    environment = os.environ.copy()
    environment.setdefault("PYTHONIOENCODING", "utf-8")
    environment.setdefault("PYTHONUTF8", "1")
    cc = environment.get("CC", "riscv64-unknown-elf-gcc")
    objcopy = environment.get("OBJCOPY", "riscv64-unknown-elf-objcopy")
    objdump = environment.get("OBJDUMP", "riscv64-unknown-elf-objdump")
    diagnostics = [
        f"[COREMARK-INFRA] sys.executable={sys.executable}",
        f"[COREMARK-INFRA] os.getcwd()={os.getcwd()}",
        f"[COREMARK-INFRA] PATH={environment.get('PATH', '')}",
        f"[COREMARK-INFRA] command={' '.join(command)}",
        f"[COREMARK] difftest={'enabled' if args.difftest else 'disabled'}",
        f"[COREMARK-INFRA] CC={cc}; command -v={command_v(cc, environment)}",
        f"[COREMARK-INFRA] OBJCOPY={objcopy}; command -v={command_v(objcopy, environment)}",
        f"[COREMARK-INFRA] OBJDUMP={objdump}; command -v={command_v(objdump, environment)}",
        f"[COREMARK-INFRA] PYTHON={environment.get('PYTHON', 'python3')}; command -v={command_v(environment.get('PYTHON', 'python3'), environment)}",
        f"[COREMARK-INFRA] MAKE={environment.get('MAKE', 'make')}; command -v={command_v(environment.get('MAKE', 'make'), environment)}",
    ]
    with report_log.open("wb") as log_file:
        diagnostic_bytes = ("\n".join(diagnostics) + "\n").encode("utf-8", errors="replace")
        log_file.write(diagnostic_bytes)
        log_file.flush()
        exit_code, timed_out, elapsed_wall, output = run_to_log(command, environment, log_file)

    # The streaming monitor returns retained markers plus at most the final 1 MiB.
    output = "\n".join(diagnostics) + "\n" + output

    verdict = classify_log(output, exit_code, timed_out, "test_pass_marker")
    stats = SIM_STATS.findall(output)
    cycles = int(stats[-1][0]) if stats else None
    commits = int(stats[-1][1]) if stats else None
    ticks = PASS_TICKS.search(output)
    timer_ticks = int(ticks.group(1), 16) if ticks and ticks.group(1) else None
    if verdict.status == "PASS" and timer_ticks is None:
        verdict = type(verdict)("FAIL", "missing CoreMark timer value in PASS ECALL")
    mismatch = first_difftest_mismatch(output) if args.difftest else None

    report = {
        "suite": "CoreMark",
        "mode": "difftest_debug" if args.difftest else "correctness_only",
        "difftest_enabled": args.difftest,
        "status": verdict.status,
        "reason": verdict.reason,
        "exit_code": exit_code,
        "wall_elapsed_seconds": round(elapsed_wall, 3),
        "simulation_cycles": cycles,
        "retired_instructions": commits,
        "iterations": 10,
        "coremark_timer_ticks": timer_ticks,
        "timer_source": "mcycle CSR (logical simulation ticks)",
        "score_valid": False,
        "score_note": "Correctness-only fixed-iteration run; no real-time calibration or CoreMark score.",
        "compile": {
            "march": "rv32im_zicsr",
            "mabi": "ilp32",
            "memory_method": "MEM_STATIC",
            "data_size": 2000,
            "validation_run": True,
        },
        "git_commit": git_commit(),
        "log_path": report_log.relative_to(ROOT).as_posix(),
    }
    if mismatch is not None:
        report["first_mismatch"] = mismatch
    report_json.write_text(json.dumps(report, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"[COREMARK] {verdict.status}: {verdict.reason}")
    if mismatch is not None:
        print(f"[COREMARK-DIFFTEST] FIRST_MISMATCH {mismatch['reason']}")
        print(f"[COREMARK-DIFFTEST] CURRENT_COMMIT {mismatch['commit']}")
    print(f"[COREMARK] report: {report_json.relative_to(ROOT).as_posix()}")
    return 0 if verdict.status == "PASS" else 1


if __name__ == "__main__":
    raise SystemExit(main())
