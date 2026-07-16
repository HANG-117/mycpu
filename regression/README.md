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

Supported first-phase suites are existing C tests, generated `rv32ui-p-*` tests,
and the existing CSR batch regression. `riscv-arch-test`, CoreMark, and Embench are
discovered from `config/suites.json`, then reported as `NOT_CONFIGURED`; they are
not built or run in this phase.

Useful runner options:

```bash
python3 regression/scripts/run_regression.py --suites c_tests,rv32ui
python3 regression/scripts/run_regression.py --suites c_tests --limit 1
python3 regression/scripts/generate_report.py regression/reports/latest.csv regression/reports/latest.html
```

`--limit` is intended only for a representative smoke run. A normal `make regression`
runs every discovered C and `rv32ui-p-*` ELF, plus the unchanged CSR regression.

## CoreMark correctness adapter

Run it explicitly with:

```bash
make regression_coremark
```

It builds CoreMark from `cpu_tests/03_coremark/coremark-main` with an independent
bare-metal port under `regression/suites/coremark_port`. The adapter uses fixed
iterations, static memory, `rv32im_zicsr/ilp32`, the existing `tests/bin2hex.py`,
and the existing Verilator simulator. It emits `coremark_latest.json` and
`coremark_latest.log` under `regression/reports/`.

CoreMark is configured but skipped by default in `make regression` through
`CoreMark.include_in_default: false` in `config/suites.json`. Set it to `true`
only when the configured fixed-iteration simulation budget is acceptable. The
run is checksum-based correctness validation, not a reportable CoreMark score:
its `mcycle` value is retained only as logical simulation ticks.

Verdicts are intentionally strict. A normal test needs both exit code zero and
`[TEST PASSED]`; a difftest mismatch is always `FAIL`; command/tool/simulator
problems are `INFRA_ERROR`; and a wall-clock timeout is `TIMEOUT`.

The legacy CSR target is an atomic batch command. Its native summary is parsed into
one row per CSR test; the recorded elapsed time is the batch wall-clock duration,
repeated for those rows because the legacy target does not emit per-case timings.
