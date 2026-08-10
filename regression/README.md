# MyCPU unified regression

Run the first-phase unified regression from the repository root:

```bash
make regression
```

The runner deliberately delegates build, image conversion, Verilator execution, and
Spike difftest to the existing Makefile targets. It does not modify or copy any
third-party source. Generated artifacts are written to `regression/reports/`:

- `latest.csv`: machine-readable per-test results.
- `latest.html`: browser-readable summary.
- `logs/`: complete stdout/stderr logs for every invoked command.

Supported suites are existing C tests, generated `rv32ui-p-*` tests, and the
existing CSR batch regression. `riscv-arch-test` and Embench are recorded as
`NOT_CONFIGURED`; they are not built or run.

Useful runner options:

```bash
python3 regression/scripts/run_regression.py --suites c_tests,rv32ui
python3 regression/scripts/run_regression.py --suites c_tests --limit 1
python3 regression/scripts/generate_report.py regression/reports/latest.csv regression/reports/latest.html
```

`--limit` is intended only for a representative smoke run. A normal `make regression`
runs every discovered C and `rv32ui-p-*` ELF, plus the unchanged CSR regression.

The old bare-metal CoreMark adapter is not part of the maintained regression
because its external CoreMark source tree is no longer present. CoreMark is now
run through the RT-Thread targets in the repository root Makefile.

Verdicts are intentionally strict. A normal test needs both exit code zero and
`[TEST PASSED]`; a difftest mismatch is always `FAIL`; command/tool/simulator
problems are `INFRA_ERROR`; and a wall-clock timeout is `TIMEOUT`.

The legacy CSR target is an atomic batch command. Its native summary is parsed into
one row per CSR test; the recorded elapsed time is the batch wall-clock duration,
repeated for those rows because the legacy target does not emit per-case timings.
