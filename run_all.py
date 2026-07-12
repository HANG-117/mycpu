#!/usr/bin/env python3
import argparse
import csv
import re
import subprocess
from pathlib import Path


SIM_STATS_RE = re.compile(
    r"\[SIM-STATS\]\s+cycles=(?P<cycles>\d+)\s+commits=(?P<commits>\d+)\s+"
    r"ipc=(?P<ipc>[0-9.]+)\s+cpi=(?P<cpi>[0-9.]+)"
)
BP_STATS_RE = re.compile(
    r"\[BP-STATS\]\s+total=(?P<total>\d+)\s+correct=(?P<correct>\d+)\s+"
    r"mispredict=(?P<mispredict>\d+)\s+accuracy=(?P<accuracy>[0-9.]+)%\s+taken=(?P<taken>\d+)"
)
BP_COND_RE = re.compile(
    r"\[BP-STATS-COND\]\s+total=(?P<total>\d+)\s+correct=(?P<correct>\d+)\s+"
    r"mispredict=(?P<mispredict>\d+)\s+accuracy=(?P<accuracy>[0-9.]+)%"
)
BP_JUMP_RE = re.compile(
    r"\[BP-STATS-JUMP\]\s+total=(?P<total>\d+)\s+correct=(?P<correct>\d+)\s+"
    r"mispredict=(?P<mispredict>\d+)\s+accuracy=(?P<accuracy>[0-9.]+)%"
)
STALL_STATS_RE = re.compile(
    r"\[STALL-STATS\]\s+raw=(?P<stall_raw>\d+)\s+"
    r"load_wait=(?P<stall_load_wait>\d+)\s+"
    r"mul=(?P<stall_mul>\d+)\s+"
    r"div=(?P<stall_div>\d+)\s+"
    r"branch_flush=(?P<stall_branch_flush>\d+)\s+"
    r"trap_flush=(?P<stall_trap_flush>\d+)\s+"
    r"committed=(?P<stall_committed>\d+)"
)
RAW_STATS_RE = re.compile(
    r"\[RAW-STATS\]\s+id_ex=(?P<raw_id_ex>\d+)\s+"
    r"id_ex_load=(?P<raw_id_ex_load>\d+)\s+"
    r"id_ex_mul=(?P<raw_id_ex_mul>\d+)\s+"
    r"id_ex_div=(?P<raw_id_ex_div>\d+)\s+"
    r"id_ex_csr=(?P<raw_id_ex_csr>\d+)\s+"
    r"id_ex_forwardable=(?P<raw_id_ex_forwardable>\d+)\s+"
    r"ex1_ex2_load=(?P<raw_ex1_ex2_load>\d+)"
)
LOAD_POT_STATS_RE = re.compile(
    r"\[LOAD-POT-STATS\]\s+total=(?P<load_pot_total>\d+)\s+"
    r"dram=(?P<load_pot_dram>\d+)\s+"
    r"mmio=(?P<load_pot_mmio>\d+)\s+"
    r"consecutive=(?P<load_pot_consecutive>\d+)\s+"
    r"repeat_addr=(?P<load_pot_repeat_addr>\d+)\s+"
    r"stride4=(?P<load_pot_stride4>\d+)\s+"
    r"stride8=(?P<load_pot_stride8>\d+)\s+"
    r"stride16=(?P<load_pot_stride16>\d+)\s+"
    r"same_stride=(?P<load_pot_same_stride>\d+)\s+"
    r"store_same_prev_load_word=(?P<load_pot_store_same_prev_load_word>\d+)"
)


def parse_stats(text):
    row = {
        "cycles": "",
        "commits": "",
        "ipc": "",
        "cpi": "",
        "bp_total": "",
        "bp_correct": "",
        "bp_mispredict": "",
        "bp_accuracy": "",
        "bp_taken": "",
        "cond_total": "",
        "cond_mispredict": "",
        "cond_accuracy": "",
        "jump_total": "",
        "jump_mispredict": "",
        "jump_accuracy": "",
        "stall_raw": "",
        "stall_load_wait": "",
        "stall_mul": "",
        "stall_div": "",
        "stall_branch_flush": "",
        "stall_trap_flush": "",
        "stall_committed": "",
        "raw_id_ex": "",
        "raw_id_ex_load": "",
        "raw_id_ex_mul": "",
        "raw_id_ex_div": "",
        "raw_id_ex_csr": "",
        "raw_id_ex_forwardable": "",
        "raw_ex1_ex2_load": "",
        "load_pot_total": "",
        "load_pot_dram": "",
        "load_pot_mmio": "",
        "load_pot_consecutive": "",
        "load_pot_repeat_addr": "",
        "load_pot_stride4": "",
        "load_pot_stride8": "",
        "load_pot_stride16": "",
        "load_pot_same_stride": "",
        "load_pot_store_same_prev_load_word": "",
    }

    if match := SIM_STATS_RE.search(text):
        row.update(match.groupdict())

    if match := BP_STATS_RE.search(text):
        row.update({
            "bp_total": match.group("total"),
            "bp_correct": match.group("correct"),
            "bp_mispredict": match.group("mispredict"),
            "bp_accuracy": match.group("accuracy"),
            "bp_taken": match.group("taken"),
        })

    if match := BP_COND_RE.search(text):
        row.update({
            "cond_total": match.group("total"),
            "cond_mispredict": match.group("mispredict"),
            "cond_accuracy": match.group("accuracy"),
        })

    if match := BP_JUMP_RE.search(text):
        row.update({
            "jump_total": match.group("total"),
            "jump_mispredict": match.group("mispredict"),
            "jump_accuracy": match.group("accuracy"),
        })

    if match := STALL_STATS_RE.search(text):
        row.update(match.groupdict())

    if match := RAW_STATS_RE.search(text):
        row.update(match.groupdict())

    if match := LOAD_POT_STATS_RE.search(text):
        row.update(match.groupdict())

    return row


def parse_args():
    parser = argparse.ArgumentParser(description="Run MyCPU difftest cases and collect stats.")
    parser.add_argument("--prefix", default="", help="only run tests whose ELF name starts with this prefix")
    parser.add_argument("--expected-count", type=int, default=0, help="fail before running if the selected test count differs")
    parser.add_argument("--stats", default="run_all_stats.csv", help="CSV filename under tests/logs")
    parser.add_argument("--save-logs", action="store_true", help="save one log file for every selected test")
    return parser.parse_args()


def main():
    args = parse_args()
    elf_dir = Path("tests/elf")
    log_dir = Path("tests/logs")
    log_dir.mkdir(parents=True, exist_ok=True)

    if not elf_dir.exists():
        print(f"ERROR: missing {elf_dir}. Run `make prepare_tests` first.")
        return 1

    all_tests = sorted(f.name for f in elf_dir.iterdir() if f.is_file() and not f.name.startswith("."))
    if args.prefix:
        tests = all_tests
        tests = [name for name in tests if name.startswith(args.prefix)]
    else:
        # Default to maintained test sources. The ELF directory may also contain
        # hand-built legacy images whose load addresses Spike cannot accept.
        maintained = {source.stem for source in Path("tests/src").glob("*.c")}
        maintained.add("led_test")
        tests = [name for name in all_tests if name in maintained]

    if not tests:
        suffix = f" with prefix {args.prefix!r}" if args.prefix else ""
        print(f"ERROR: no tests found under {elf_dir}{suffix}.")
        return 1

    if args.expected_count and len(tests) != args.expected_count:
        print(f"ERROR: expected {args.expected_count} tests, found {len(tests)}.")
        return 1

    if args.prefix:
        for old_log in log_dir.glob(f"log_{args.prefix}*.log"):
            old_log.unlink()
        for old_log in log_dir.glob(f"fail_{args.prefix}*.log"):
            old_log.unlink()

    print("=======================================================")
    print(" Step 1: build latest Verilator model")
    print("=======================================================")
    build_res = subprocess.run(["make", "build"])
    if build_res.returncode != 0:
        print("ERROR: build failed.")
        return build_res.returncode

    rows = []
    passed_tests = []
    failed_tests = []

    print("\n=======================================================")
    print(f" Step 2: run {len(tests)} difftest cases")
    print("=======================================================\n")

    for test in tests:
        print(f"Running {test:<20} ... ", end="", flush=True)
        result = subprocess.run(
            ["make", "run", f"TEST={test}"],
            capture_output=True,
            text=True,
        )

        combined_log = result.stdout + "\n--- STDERR ---\n" + result.stderr
        stats = parse_stats(combined_log)
        passed = result.returncode == 0 and "[TEST PASSED]" in result.stdout
        log_path = log_dir / f"log_{test}.log"
        if args.save_logs:
            log_path.write_text(combined_log, encoding="utf-8")

        row = {
            "test": test,
            "status": "PASS" if passed else "FAIL",
            "returncode": result.returncode,
            "log": str(log_path) if args.save_logs else "",
        }
        row.update(stats)
        rows.append(row)

        if passed:
            print(f"PASS ipc={row['ipc'] or 'n/a'} bp={row['bp_accuracy'] or 'n/a'}%")
            passed_tests.append(test)
        else:
            print("FAIL")
            failed_tests.append(test)
            fail_log_path = log_dir / f"fail_{test}.log"
            fail_log_path.write_text(combined_log, encoding="utf-8")

    csv_path = log_dir / args.stats
    fieldnames = [
        "test", "status", "returncode", "log",
        "cycles", "commits", "ipc", "cpi",
        "bp_total", "bp_correct", "bp_mispredict", "bp_accuracy", "bp_taken",
        "cond_total", "cond_mispredict", "cond_accuracy",
        "jump_total", "jump_mispredict", "jump_accuracy",
        "stall_raw", "stall_load_wait", "stall_mul", "stall_div",
        "stall_branch_flush", "stall_trap_flush", "stall_committed",
        "raw_id_ex", "raw_id_ex_load", "raw_id_ex_mul", "raw_id_ex_div",
        "raw_id_ex_csr", "raw_id_ex_forwardable", "raw_ex1_ex2_load",
        "load_pot_total", "load_pot_dram", "load_pot_mmio",
        "load_pot_consecutive", "load_pot_repeat_addr",
        "load_pot_stride4", "load_pot_stride8", "load_pot_stride16",
        "load_pot_same_stride", "load_pot_store_same_prev_load_word",
    ]
    with csv_path.open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(rows)

    print("\n=======================================================")
    print(" Test Summary")
    print("=======================================================")
    print(f"Total  : {len(tests)}")
    print(f"Passed : {len(passed_tests)}")
    print(f"Failed : {len(failed_tests)}")
    print(f"Stats  : {csv_path}")
    if args.save_logs:
        print(f"Logs   : {log_dir / 'log_<test>.log'}")

    if failed_tests:
        print("\nFailed cases:")
        for test in failed_tests:
            print(f"  - {test} ({log_dir / ('fail_' + test + '.log')})")
        return 1

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
