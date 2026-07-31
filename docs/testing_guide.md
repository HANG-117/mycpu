# myCPU 测试与回归指南

本页给出日常命令；验证协议、判定细节与已知缺口以
[VERIFICATION_ARCHITECTURE.md](VERIFICATION_ARCHITECTURE.md) 为准。

## 1. 统一入口

```bash
make ooo_smoke       # SimConfig、退休协议、ROB、寄存器堆、pipeline
make run_all         # 17 个有源码 C 测试 + 40 个 RV32UI
make run_rv32ui      # RV32UI 40 项数量与结果门禁
make run_csr         # 11 个 CSR/trap/interrupt 签名测试
make perf_baseline   # 固定五项 Spike 性能基线
make regression      # full profile
```

`make regression` 当前产生 75 个 PASS 行：

- 3 个去重后的 prepare 步骤；
- 4 个配置/协议/RTL 模块门禁；
- 17 个 C 测试；
- 40 个 RV32UI；
- 11 个 CSR/trap/interrupt。

## 2. 单项与自定义选择

普通测试：

```bash
make run TEST=pipeline
make run TEST=branch
make run TEST=branch DIFFTEST=0
```

manifest suite/case：

```bash
python3 regression/scripts/run_regression.py --list
python3 regression/scripts/run_regression.py --profile csr --case t11_irq_gpr_commit
python3 regression/scripts/run_regression.py --suites c_tests --case memstress
python3 regression/scripts/run_regression.py --profile full --no-prepare
```

`--no-prepare` 只适用于确认镜像和 `obj_dir/Vstudent_top` 已是最新时。

## 3. 构建与镜像

```bash
make prepare_tests
make import_rv32ui
make -C csr_test all
make sim
```

普通 C 测试只有一条生成链：

1. `tests/build_c_tests.sh`：C/start/link → ELF + dump；
2. `tests/convert_all.py`：ELF → IROM/DRAM BIN + HEX。

`make run_all` 只从有源码 C 清单和 `rv32ui-p-*` 规则发现用例，不再把
`tests/elf/` 中任意陈旧文件当成覆盖。无源码的历史 `led_test` 已在 manifest
标为 disabled legacy suite。

## 4. 判定规则

- C/RV32UI：退出码为 0 且完整输出流出现 `[TEST PASSED]`；
- difftest mismatch 始终优先判 FAIL；
- CSR：保留寄存器的退休写匹配 manifest 中的 PASS 值；
- module test：进程退出码与 Verilator assertion；
- performance：五项均功能 PASS 且必须解析到 cycles/commits。

CSR 正常运行不打开逐退休 `+trace`，签名出现后立即结束。签名寄存器不得
兼作临时寄存器。

## 5. 报告与日志

统一结果位于：

```text
regression/reports/current/
├── run.json
├── cases.csv
├── index.html
└── logs/
```

每次运行整体替换 `current/`。PASS 只保留固定上限 tail；FAIL/TIMEOUT 保留
完整 gzip。需要历史时显式使用：

```bash
python3 regression/scripts/run_regression.py --profile full --archive
```

## 6. 官方 v2

```bash
make run_v2_core_diff       # Spike + flat shadow MMIO
make run_v2_board_trace     # RTL-only + real board MMIO
```

新报告写入 `regression/reports/dataset/`，每种模式默认保留最近两批：

```bash
make prune_dataset_reports
make prune_dataset_reports DATASET_REPORT_KEEP=1
```

单个 board trace 仍可能较大；不要在普通回归中默认启用。

## 7. 波形与详细 trace

默认不生成 VCD，也不打印逐退休记录。手工调试时可向仿真器增加：

```text
+vcd 或 +wave     请求 VCD
+trace            打印逐退休记录
+no_wave          强制关闭 VCD
```

详细 trace 只用于失败定位，不作为正常批量验证的结果存储格式。

## 8. 当前范围边界

- RV32UI 的 `fence_i` 和 `ma_data` 当前被显式排除；40/40 不代表这两项已实现；
- CoreMark 用 `make regression_coremark` 单独运行；
- `riscv-arch-test` 与 Embench adapter 尚未完成；
- 发布/上板前仍需官方 v2 两模式、Vivado 综合/时序和真实 FPGA 外设验证。
