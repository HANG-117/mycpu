# MyCPU

RV32IM_Zicsr 六级、双取指/双槽译码观察/单发射流水 CPU，使用 Verilator + Spike 做退休级差分，并用
RTL-only 定向测试和 MMIO trace 验证 CSR、异常、中断与板级外设。当前正在
沿本项目命名和接口逐步迁移到自主设计的乱序单发射结构。双取指继续作为前端
缓冲能力保留，但不再扩展双 dispatch/双 issue。

## 常用命令

```bash
make                     # 构建并运行默认 pipeline Spike 差分
make run TEST=branch     # 运行一个普通测试
make ooo_smoke           # 配置/退休协议/ROB/寄存器堆/双取指/pipeline 冒烟
make test_dual_fetch     # 双槽顺序、跳转杀伤、队列容量和L1修正
make test_pair_decode    # lane1译码、同包依赖和保守双ALU候选分类
make run_all             # 17 个 C 测试 + 40 个 RV32UI
make run_csr             # 11 个 CSR/trap/interrupt 签名测试
make perf_baseline       # 固定五项性能基线
make regression          # 统一 full profile
make yosys_core          # sv2v + Yosys 全核 Xilinx-7 资源 A/B
make yosys_module YOSYS_TOP=cpu_early_dcache_ctrl  # 模块 OOC A/B
```

所有统一验证结果写入 `regression/reports/current/`，新一轮会整体替换上一轮，
不会按时间戳无限累积。验证平台细节见
[regression/README.md](regression/README.md)。

## 项目结构

```text
mycpu/
├── rtl/
│   ├── package/          # CPU 接口、payload、ROB/退休类型
│   ├── core/             # 六级流水、执行、cache、ROB
│   ├── core_top/         # myCPU 集成
│   ├── soc/              # student_top、CLINT、MMIO/DRAM bridge
│   └── ram/              # 仿真/FPGA RAM
├── sim/                  # Verilator driver、Spike、DPI 协议和参数
├── tests/
│   ├── src/              # 普通 C 测试源
│   └── tb_*.sv           # 模块级 RTL 定向测试
├── csr_test/tests/       # CSR、trap、interrupt 汇编测试
├── regression/
│   ├── config/           # 唯一 suite/profile manifest
│   ├── scripts/          # runner、executor、verdict、stats、report
│   └── reports/current/  # 可重建、默认不入库的当前结果
├── coe/test_dataset/     # 官方 v2 输入（irom-v2/dram-v2）与镜像准备
├── fpga_build/           # Yosys/Vivado 综合脚本、IP 与约束
└── docs/                 # 架构、路线、决策、性能和修改记录
```

普通 C 镜像准备只有一条链：`tests/build_c_tests.sh` 负责编译
ELF/dump，`tests/convert_all.py` 统一导出 BIN/HEX。旧的 `run_all.py` 和
`csr_test/Makefile run_all` 仅为兼容入口，不再实现独立 runner。

## 长期维护文档

- [AI 接手说明](agent.md)
- [任务修改日志](docs/TASK_CHANGELOG.md)
- [当前 SoC 架构](docs/SOC_ARCHITECTURE.md)
- [验证平台架构](docs/VERIFICATION_ARCHITECTURE.md)
- [乱序单发射改造路线](docs/ooo_single_issue_plan.md)
- [已停止的乱序双发射历史路线](docs/ooo_dual_issue_plan.md)
- [高性能 CPU 持续设计流程](docs/HIGH_PERFORMANCE_CPU_PROCESS.md)
- [架构决策与关键问题](docs/CPU_DESIGN_DECISIONS.md)
- [性能优化记录](docs/PERFORMANCE_OPTIMIZATION_LOG.md)
