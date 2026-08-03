# MyCPU 验证平台

`regression/` 是项目唯一的验证编排中心。根目录 Makefile 只保留稳定入口，
所有套件选择、准备步骤、判定规则和结果保留策略都由
`config/suites.json` 与 `scripts/run_regression.py` 管理。

## 目录职责

```text
regression/
├── config/suites.json          # 套件、profile、准备步骤和保留策略
├── scripts/
│   ├── run_regression.py       # 唯一 suite runner
│   ├── executor.py             # 有界内存、全流 marker 扫描、进程组超时
│   ├── verdict.py              # PASS/FAIL/TIMEOUT/INFRA_ERROR 规则
│   ├── stats.py                # 仿真统计文本的唯一解析器
│   ├── generate_report.py      # CSV → HTML
│   └── run_coremark.py         # CoreMark 独立适配器
├── suites/coremark_port/       # CoreMark bare-metal 端口
└── reports/
    ├── current/                # 每次运行整体替换，不累积时间戳
    ├── history/                # 仅 --archive 时产生，数量受限
    └── dataset/                # 官方 v2 长测；按模式限制保留批次
```

测试源仍留在各自领域目录：

- `tests/src/`：普通 C 测试；
- `tests/elf/rv32ui-p-*`：导入的 RV32UI 镜像；
- `csr_test/tests/`：CSR/trap/interrupt 汇编测试；
- `tests/tb_*.sv`、`tests/*_test.cpp`：RTL/C++ 模块单测。

## 推荐入口

```bash
make ooo_smoke       # 配置、退休协议、ROB、rename、IQ、DCache、pipeline
make test_dual_fetch # 双槽顺序、跳转杀伤、队列容量和L1修正
make test_pair_decode # lane1译码、同包RAW/WAW/控制/串行化分类
make test_blocked_issue # blocked token的精确tag唤醒、consume和flush
make test_issue_queue # 深度4、physical wakeup、受限oldest-ready、flush
make test_rename_shadow # RAT/RRAT/free-list/PRF守恒与恢复
make run_all         # 17 个有源码 C 测试 + 40 个 RV32UI
make run_rv32ui      # 强制 40 项覆盖门禁
make run_csr         # 11 个 CSR/trap/interrupt 签名测试
make perf_baseline   # 固定五项性能基线
make regression      # 上述模块/功能/CSR 的 full profile
```

仿真统一输出 `[FETCH-STATS]` 与 `[PAIR-DECODE-STATS]`，`cases.csv` 与性能
CSV 保存 fetch groups、有效slot1、队列反压、L1 correction以及同包RAW/WAW、
控制、串行化和保守双ALU候选。它们用于覆盖率/性能归因，不参与PASS/FAIL。
checkpoint 03B已恢复官方Spike并执行相同78个实际full测试，全部PASS；显式
`MYCPU_SIM`时跳过冗余默认simulator构建，因此报告加2个prepare共80条PASS记录。
checkpoint 04A新增`issue_queue` suite并接入smoke/full；IQ、blocked、rename、ROB
自定义runner 4/4 PASS，但IQ尚未接活动流水，因此没有沿用full/v2结果声称IQ已完成。
DCache/MEM门禁继续覆盖ROB-head store sink、连续store tag、异常store和跨store
commit的旧early-load重放。

也可直接选择 profile 或单项：

```bash
python3 regression/scripts/run_regression.py --list
python3 regression/scripts/run_regression.py --profile smoke
python3 regression/scripts/run_regression.py --profile csr --case t11_irq_gpr_commit
python3 regression/scripts/run_regression.py --profile full --no-prepare
python3 regression/scripts/run_regression.py --profile full --archive
```

## 运行协议

一轮验证分为三层：

1. `prepare`：同名步骤全局去重。普通镜像、CSR 镜像和仿真器每轮最多各准备一次；
2. `case`：直接运行已构建的 `Vstudent_top`，不再让每个 case 递归调用
   `make build`；
3. `verdict/report`：执行器扫描完整输出流，但内存只保存有界尾部。

普通 C/RV32UI 必须同时满足进程退出码为 0 和 `[TEST PASSED]`。
任何 difftest mismatch 都优先判失败。CSR 使用保留寄存器签名：

- 常规用例：`x31 == 1` 为 PASS，其他终止签名为 FAIL；
- `t08_forward_mux`：`x10 == 0` 为 PASS；
- 签名只在退休并完成必要检查后触发，因此不需要常态 `+trace`，也不再等待
  最终自循环跑满 `max_cycles`。

## 结果与日志策略

`regression/reports/current/` 每轮先整体替换，包含：

- `run.json`：本轮 profile、套件、commit 和状态计数；
- `cases.csv`：逐 case 结果与统一性能统计；
- `index.html`：可浏览报告；
- `logs/*.tail.log`：PASS 的固定上限尾迹；
- `logs/*.log.gz`：FAIL/TIMEOUT 的完整压缩日志。

默认不会建立历史目录。只有显式 `--archive` 才保存一份 history，并按
manifest 中的 `keep_archives` 删除最旧批次。官方 v2 长测也统一输出到
`regression/reports/dataset/`，不再把日志写进 `coe/test_dataset/` 输入目录。

## 兼容与边界

- `run_all.py` 仍存在，但只作为旧命令的薄包装；
- `csr_test/Makefile run_all/run_t08` 也只转发到统一 runner；
- 无源码、仅由本机历史产物留下的 `led_test` 不属于可复现回归，manifest 中
  以 disabled legacy suite 明确记录；
- CoreMark 仍使用独立适配器，但执行结果可由统一 runner 编排；
- 官方 v2 的两种模式暂保留 Make 兼容目标和专用长测报告生成逻辑。
