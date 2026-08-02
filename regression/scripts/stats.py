#!/usr/bin/env python3
"""Stable parsers for the text statistics emitted by ``sim_main.cpp``.

The simulator's marker lines are a verification ABI.  Keep every regular
expression in this module so functional, performance, and full-regression
runners cannot silently disagree about the same run.
"""

from __future__ import annotations

import re


STAT_FIELDS = (
    "cycles",
    "commits",
    "ipc",
    "cpi",
    "bp_total",
    "bp_correct",
    "bp_mispredict",
    "bp_accuracy",
    "bp_taken",
    "cond_total",
    "cond_mispredict",
    "cond_accuracy",
    "jump_total",
    "jump_mispredict",
    "jump_accuracy",
    "fetch_groups",
    "fetch_instructions",
    "fetch_lane1",
    "fetch_lane1_rate",
    "fetch_backpressure",
    "fetch_l1_corrections",
    "pair_observed",
    "pair_raw",
    "pair_waw",
    "pair_control",
    "pair_serialized",
    "pair_dual_candidates",
    "pair_candidate_rate",
    "issue_window_spills",
    "issue_window_bypass_issues",
    "issue_window_blocked_issues",
    "issue_window_wait_cycles",
    "stall_raw",
    "stall_load_wait",
    "stall_mul",
    "stall_div",
    "stall_branch_flush",
    "stall_trap_flush",
    "stall_committed",
    "raw_id_ex",
    "raw_id_ex_load",
    "raw_id_ex_mul",
    "raw_id_ex_div",
    "raw_id_ex_csr",
    "raw_id_ex_forwardable",
    "raw_ex1_ex2_load",
    "load_pot_total",
    "load_pot_dram",
    "load_pot_mmio",
    "load_pot_consecutive",
    "load_pot_repeat_addr",
    "load_pot_stride4",
    "load_pot_stride8",
    "load_pot_stride16",
    "load_pot_same_stride",
    "load_pot_store_same_prev_load_word",
)

_SIM_STATS = re.compile(
    r"\[SIM-STATS\]\s+cycles=(?P<cycles>\d+)\s+commits=(?P<commits>\d+)\s+"
    r"ipc=(?P<ipc>[0-9.]+)\s+cpi=(?P<cpi>[0-9.]+)"
)
_BP_STATS = re.compile(
    r"\[BP-STATS\]\s+total=(?P<bp_total>\d+)\s+"
    r"correct=(?P<bp_correct>\d+)\s+"
    r"mispredict=(?P<bp_mispredict>\d+)\s+"
    r"accuracy=(?P<bp_accuracy>[0-9.]+)%\s+"
    r"taken=(?P<bp_taken>\d+)"
)
_BP_COND = re.compile(
    r"\[BP-STATS-COND\]\s+total=(?P<cond_total>\d+)\s+"
    r"correct=\d+\s+mispredict=(?P<cond_mispredict>\d+)\s+"
    r"accuracy=(?P<cond_accuracy>[0-9.]+)%"
)
_BP_JUMP = re.compile(
    r"\[BP-STATS-JUMP\]\s+total=(?P<jump_total>\d+)\s+"
    r"correct=\d+\s+mispredict=(?P<jump_mispredict>\d+)\s+"
    r"accuracy=(?P<jump_accuracy>[0-9.]+)%"
)
_FETCH = re.compile(
    r"\[FETCH-STATS\]\s+groups=(?P<fetch_groups>\d+)\s+"
    r"instructions=(?P<fetch_instructions>\d+)\s+"
    r"lane1=(?P<fetch_lane1>\d+)\s+"
    r"lane1_rate=(?P<fetch_lane1_rate>[0-9.]+)%\s+"
    r"backpressure=(?P<fetch_backpressure>\d+)\s+"
    r"l1_corrections=(?P<fetch_l1_corrections>\d+)"
)
_PAIR_DECODE = re.compile(
    r"\[PAIR-DECODE-STATS\]\s+observed=(?P<pair_observed>\d+)\s+"
    r"raw=(?P<pair_raw>\d+)\s+waw=(?P<pair_waw>\d+)\s+"
    r"control=(?P<pair_control>\d+)\s+"
    r"serialized=(?P<pair_serialized>\d+)\s+"
    r"dual_candidates=(?P<pair_dual_candidates>\d+)\s+"
    r"candidate_rate=(?P<pair_candidate_rate>[0-9.]+)%"
)
_ISSUE_WINDOW = re.compile(
    r"\[ISSUE-WINDOW-STATS\]\s+spills=(?P<issue_window_spills>\d+)\s+"
    r"bypass_issues=(?P<issue_window_bypass_issues>\d+)\s+"
    r"blocked_issues=(?P<issue_window_blocked_issues>\d+)\s+"
    r"wait_cycles=(?P<issue_window_wait_cycles>\d+)"
)
_STALL = re.compile(
    r"\[STALL-STATS\]\s+raw=(?P<stall_raw>\d+)\s+"
    r"load_wait=(?P<stall_load_wait>\d+)\s+"
    r"mul=(?P<stall_mul>\d+)\s+div=(?P<stall_div>\d+)\s+"
    r"branch_flush=(?P<stall_branch_flush>\d+)\s+"
    r"trap_flush=(?P<stall_trap_flush>\d+)\s+"
    r"committed=(?P<stall_committed>\d+)"
)
_RAW = re.compile(
    r"\[RAW-STATS\]\s+id_ex=(?P<raw_id_ex>\d+)\s+"
    r"id_ex_load=(?P<raw_id_ex_load>\d+)\s+"
    r"id_ex_mul=(?P<raw_id_ex_mul>\d+)\s+"
    r"id_ex_div=(?P<raw_id_ex_div>\d+)\s+"
    r"id_ex_csr=(?P<raw_id_ex_csr>\d+)\s+"
    r"id_ex_forwardable=(?P<raw_id_ex_forwardable>\d+)\s+"
    r"ex1_ex2_load=(?P<raw_ex1_ex2_load>\d+)"
)
_LOAD_POTENTIAL = re.compile(
    r"\[LOAD-POT-STATS\]\s+total=(?P<load_pot_total>\d+)\s+"
    r"dram=(?P<load_pot_dram>\d+)\s+"
    r"mmio=(?P<load_pot_mmio>\d+)\s+"
    r"consecutive=(?P<load_pot_consecutive>\d+)\s+"
    r"repeat_addr=(?P<load_pot_repeat_addr>\d+)\s+"
    r"stride4=(?P<load_pot_stride4>\d+)\s+"
    r"stride8=(?P<load_pot_stride8>\d+)\s+"
    r"stride16=(?P<load_pot_stride16>\d+)\s+"
    r"same_stride=(?P<load_pot_same_stride>\d+)\s+"
    r"store_same_prev_load_word="
    r"(?P<load_pot_store_same_prev_load_word>\d+)"
)

_PATTERNS = (
    _SIM_STATS,
    _BP_STATS,
    _BP_COND,
    _BP_JUMP,
    _FETCH,
    _PAIR_DECODE,
    _ISSUE_WINDOW,
    _STALL,
    _RAW,
    _LOAD_POTENTIAL,
)


def parse_stats(text: str) -> dict[str, str]:
    """Return every known field, using an empty string when not emitted."""

    values = {field: "" for field in STAT_FIELDS}
    for pattern in _PATTERNS:
        matches = tuple(pattern.finditer(text))
        if matches:
            values.update(matches[-1].groupdict())
    return values
