#!/usr/bin/env python3
"""Strict log classification for the MyCPU regression wrapper."""

from __future__ import annotations

from dataclasses import dataclass


# Verdict parsing must never duplicate an unbounded simulator log in memory.
MAX_VERDICT_CHARS = 1024 * 1024

@dataclass(frozen=True)
class Verdict:
    status: str
    reason: str


INFRA_PATTERNS = (
    "command not found",
    "no such file or directory",
    "not recognized as an internal or external command",
    "cannot find",
    "missing spike",
    "spike_cpu is null",
    "missing tests/elf",
    "missing elf",
    "missing hex",
    "cannot open hex file",
    "cannot build",
    "build failed",
    "error: command failed",
    "unicodeencodeerror",
    "filenotfounderror",
    "[winerror 2]",
    "command -v=not found",
    "error 127",
)

DIFFTEST_FAILURE_PATTERNS = (
    "[difftest error]",
    "pc mismatch",
    "instruction mismatch",
    "register data mismatch",
    "spike/memory inst",
)

FAILURE_PATTERNS = (
    "[test failed]",
    "[rtl-only] trap failure",
    "[signature failed]",
    "some csr tests failed",
)


def verdict_patterns() -> tuple[str, ...]:
    """Markers a streaming runner should retain even if they leave the tail."""
    return INFRA_PATTERNS + DIFFTEST_FAILURE_PATTERNS + FAILURE_PATTERNS + (
        "[test passed]", "[signature passed]", "reached final idle loop",
    )


def _bounded_lower(text: str) -> str:
    """Normalize only the tail of a log; never call lower() on huge content."""
    if len(text) > MAX_VERDICT_CHARS:
        text = text[-MAX_VERDICT_CHARS:]
    return text.lower()


def classify_log(text: str, exit_code: int | None, timed_out: bool, rule: str) -> Verdict:
    """Classify one existing-command invocation without weakening its PASS rule."""
    lowered = _bounded_lower(text)

    if timed_out:
        return Verdict("TIMEOUT", "wall-clock timeout")

    if exit_code is None:
        return Verdict("INFRA_ERROR", "command could not be started")

    if any(pattern in lowered for pattern in INFRA_PATTERNS):
        return Verdict("INFRA_ERROR", "missing tool, image, simulator, or dependency")

    if any(pattern in lowered for pattern in DIFFTEST_FAILURE_PATTERNS):
        return Verdict("FAIL", "difftest mismatch")

    if any(pattern in lowered for pattern in FAILURE_PATTERNS):
        return Verdict("FAIL", "test reported failure")

    if rule == "test_pass_marker":
        if exit_code == 0 and "[test passed]" in lowered:
            return Verdict("PASS", "[TEST PASSED] observed")
        if exit_code != 0:
            return Verdict("FAIL", f"command exited with {exit_code}")
        return Verdict("FAIL", "missing [TEST PASSED] marker")

    if rule == "dataset_final_idle":
        if exit_code == 0 and "reached final idle loop" in lowered:
            return Verdict("PASS", "final idle-loop marker observed")
        if exit_code != 0:
            return Verdict("FAIL", f"command exited with {exit_code}")
        return Verdict("FAIL", "missing final idle-loop marker")

    if rule == "signature_marker":
        if exit_code == 0 and "[signature passed]" in lowered:
            return Verdict("PASS", "architectural signature matched")
        if exit_code != 0:
            return Verdict("FAIL", f"signature command exited with {exit_code}")
        return Verdict("FAIL", "missing [SIGNATURE PASSED] marker")

    if exit_code == 0:
        return Verdict("PASS", "command completed")
    return Verdict("FAIL", f"command exited with {exit_code}")
