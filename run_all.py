#!/usr/bin/env python3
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

    return row


def main():
    elf_dir = Path("tests/elf")
    log_dir = Path("tests/logs")
    log_dir.mkdir(parents=True, exist_ok=True)

    if not elf_dir.exists():
        print(f"ERROR: missing {elf_dir}. Run `make prepare_tests` first.")
        return 1

    tests = sorted(f.name for f in elf_dir.iterdir() if f.is_file() and not f.name.startswith("."))
    if not tests:
        print(f"ERROR: no tests found under {elf_dir}.")
        return 1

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

        row = {
            "test": test,
            "status": "PASS" if passed else "FAIL",
            "returncode": result.returncode,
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

    csv_path = log_dir / "run_all_stats.csv"
    fieldnames = [
        "test", "status", "returncode",
        "cycles", "commits", "ipc", "cpi",
        "bp_total", "bp_correct", "bp_mispredict", "bp_accuracy", "bp_taken",
        "cond_total", "cond_mispredict", "cond_accuracy",
        "jump_total", "jump_mispredict", "jump_accuracy",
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

    if failed_tests:
        print("\nFailed cases:")
        for test in failed_tests:
            print(f"  - {test} ({log_dir / ('fail_' + test + '.log')})")
        return 1

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
