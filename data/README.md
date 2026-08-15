# data/ — MyCPU performance statistics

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
| `sim_cpu_mhz`, `sim_elapsed_us`, `sim_mips` | frequency-derived data at 350 MHz |

The `category` column groups results by test suite:
`c_tests`, `rv32ui`, `csr`, `dataset`, `rtthread`, `coremark`.

The bare-metal `coremark` entry additionally exposes `coremark_per_mhz`
(CoreMark/MHz, frequency-independent), `coremark_score_at_sim_freq` (CoreMark
score at the configured 350 MHz clock), `coremark_elapsed_ticks` (mcycle cycles spent in
the timed CoreMark section) and `coremark_iterations`.

Example: `python3 tools/collect_stats.py --coremark-iterations 10 --sim-cpu-mhz 350`
