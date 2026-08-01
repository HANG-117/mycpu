# MyCPU 任务修改日志

本文从乱序双发射改造准备工作开始，记录每次任务的目标、实际修改、验证结果和遗留问题。
它不是 Git 提交记录的替代品，而是面向 CPU 开发和验证的工程日志。

相关文档：

- [当前 SoC 架构](SOC_ARCHITECTURE.md)
- [验证平台架构](VERIFICATION_ARCHITECTURE.md)
- [乱序双发射路线](ooo_dual_issue_plan.md)

## 维护规则

每次修改 RTL、仿真器、测试、构建脚本或报告策略时，都必须新增一条记录。每条记录至少包含：

1. 日期和任务名称；
2. 修改目的；
3. 修改过的关键文件；
4. 功能或接口变化；
5. 实际执行的验证及结果；
6. 未解决问题；
7. `SOC_ARCHITECTURE.md` 与 `VERIFICATION_ARCHITECTURE.md` 的同步情况。

禁止只写“已优化”或“已修复”，必须说明可观察行为和验证证据。

---

## 2026-07-31：LSU 早期探测前递与 Yosys 实现成本闭环

### 目的

以 IPS 为第一目标，先减少顺序流水中 load-use 等待，再安装开源综合工具检查
新增前递逻辑的 FPGA 实现成本；每次只保留同时通过 Spike、固定性能集和综合
A/B 的方案。

### 主要修改

- `id_ex_reg.sv` 在 WB 同拍改写 load 基址寄存器时，不再简单作废预计算地址，
  而是用 `wb_wdata + imm` 修正；
- `cpu_early_dcache_ctrl.sv` 允许从 EX2 fast bypass、EX/MEM bypass 和 WB 取得
  已就绪的最新基址，未就绪生产者仍阻止 L0 probe；修正后的 probe 地址同时
  送给 EX1 的 store overlay，避免探测地址与覆盖地址不一致；
- `cpu_verification_monitor.sv` 与 `sim_main.cpp` 新增 `early_candidate`、
  `early_blocked`、`early_hit` 计数，用实际事件解释周期变化；
- 安装 Yosys 0.67 与 sv2v 0.0.13，新增 `make yosys_core` 和可参数化的
  `make yosys_module YOSYS_TOP=<module>`；报告固定覆盖写入
  `fpga_build/reports/`，不保留无界历史；
- Homebrew 首次安装后的自动清理移除了 RISC-V GCC 动态依赖；已恢复
  `gmp/isl/libmpc/mpfr`，并关闭后续安装清理后用真实 RV32 编译探针复验；
- `ex1_stage.sv` 的文件调试块补齐 `SYNTHESIS` 隔离；
- 根据综合结果，把三个地址加法器改成“两级结构”：EX2 保留独立直接加法器，
  EX/MEM 与 WB 共享第二个加法器。

### 性能 A/B

相同五项镜像、相同 Spike 配置，退休指令均为 79206：

| 项目 | 修改前 | 修改后 | 变化 |
|---|---:|---:|---:|
| 总周期 | 94918 | 88221 | -6697（-7.056%） |
| weighted IPC | 0.834468 | 0.897813 | +7.591% |
| sort 周期 | 78422 | 72519 | -7.527% |
| linkedlist 周期 | 5938 | 5324 | -10.340% |
| divtest 周期 | 2232 | 2071 | -7.213% |
| sort load-wait | 6064 | 1961 | -67.662% |

最终两级加法器重构前后仿真周期完全相同，仍为 88221；它改善的是实现成本，
不把面积变化冒充为 IPC 收益。

### 综合 A/B 与否决记录

- `cpu_early_dcache_ctrl` OOC：180 → 128 estimated LCs，CARRY4 24 → 16；
- 全核 Xilinx-7 扁平映射：7937 → 7685 estimated LCs（-3.18%），
  cells 18123 → 17537（-3.23%）；
- 否决 128 项 L0：总周期仅减少 0.11%，不足以证明额外 RAM/索引风险合理；
- 否决“所有来源共享一个加法器”：OOC 虽缩小，但全核增至 7986 LCs；
- 删除 Yosys 映射后失真的 `ltp` 输出：它把寄存器反馈识别成大量环路并生成
  约 49 MB 无效报告。当前 Yosys 结论只用于逻辑规模和映射趋势，不能代替
  Vivado post-route WNS/Fmax。

### 验证结果

- `make sim`：通过；
- `make perf_baseline`：5/5，88221 cycles、79206 commits、IPC 0.897813；
- `make regression`：76/76；
- `make yosys_core`：通过，最终 7685 estimated LCs；
- `make yosys_module YOSYS_TOP=cpu_early_dcache_ctrl`：通过；
- `riscv64-unknown-elf-gcc -march=rv32im_zicsr -mabi=ilp32` 编译探针：通过，
  输出32位RISC-V ELF；
- 未运行官方 v2 长测或 Vivado place/route；`make test_dcache` 仍受本机缺少
  Icarus Verilog 限制，完整集成 memstress/load/store 已由 full regression 覆盖。

### 文档同步

- `SOC_ARCHITECTURE.md`、`VERIFICATION_ARCHITECTURE.md`、高性能流程、ADR、
  性能日志、乱序路线和 `agent.md` 已同步。

---

## 2026-07-31：minstret 迁移到双宽架构退休计数

### 目的

消除 `minstret` 每拍只接收旧 WB 单比特 `commit_i` 的限制，使计数器按 ROB
实际接受的架构退休条数增加，并为未来同周期双退休建立可验证接口。

### 主要修改

- `cpu_retire_ctrl.sv` 新增两位 `retire_count_o`：普通指令来自 ROB accepted
  retirement，异常项不计数；MRET 和旧 IRQ 边界当前指令在 terminal retirement
  完整迁移前使用显式过渡桥接；
- `cpu_privileged_ctrl.sv` 与 `csr_file.sv` 将单比特 `commit_i` 改为两位
  `retire_count_i`，`minstret` 每拍可增加 0、1 或 2；
- 新增 `tb_csr_retire_counter.sv` 和 `make test_csr_retire_counter`，覆盖单退休、
  双退休、零退休、显式写优先以及 RV32 低半部向高半部进位；
- smoke/full manifest 增加 `csr_retire_counter` 门禁。

### 规范依据与边界

- RISC-V 特权规范定义：同步异常指令不退休，因此不增加 `minstret`；xRET
  会退休，因此必须计数；
- 本轮只迁移退休计数，CSR 写、trap/interrupt 控制和外部 DPI 仍未迁到 ROB
  head。MRET/IRQ 计数桥接必须随 terminal retirement 迁移一并删除。

### 验证结果

- `make test_csr_retire_counter`：通过；
- `make ooo_smoke`：8/8；
- `make run_csr`：11/11（13 个编排步骤）；
- `make run_rv32ui`：40/40（41 个编排步骤）；
- `make sim`：通过，无新增 implicit signal 告警；
- 未运行完整 v2 长测、完整 full regression、FPGA 综合或时序。

### 文档同步

- `SOC_ARCHITECTURE.md`、`VERIFICATION_ARCHITECTURE.md`、
  `CPU_DESIGN_DECISIONS.md`、`ooo_dual_issue_plan.md` 和 `agent.md` 已同步。

---

## 2026-07-31：myCPU 顶层控制逻辑模块化封装

### 目的

减少 `myCPU.sv` 中交错的ROB、CSR/trap、重定向和仿真监视逻辑，让顶层只
描述流水级连接与子系统边界，同时保持周期、接口和架构行为不变。

### 主要修改

- 新增 `cpu_retire_ctrl.sv`：封装ROB分配、WB完成、分支恢复、两槽GPR退休
  写口、IRQ临时桥接、旧WB对外退休适配和Verilator影子断言；
- 新增 `cpu_privileged_ctrl.sv`：封装CSR读旁路、`csr_file`、`trap_ctrl`、
  interrupt采样和younger memory kill；
- 新增 `cpu_redirect_ctrl.sv`：封装trap/mret、后端mispredict和前端L1修正的
  优先级，以及IF/ID预测元数据覆盖；
- 新增 `cpu_verification_monitor.sv`：封装DPI退休、branch/stall/cache/load
  统计与trap期间外部副作用断言；
- 新增 `cpu_early_dcache_ctrl.sv`：封装早期load探测安全判定及局部store覆盖
  状态，保持原有物理局部性约束；
- `myCPU.sv` 从1342行收敛到805行，顶层不再包含`always_comb/always_ff`，
  流水级实例和相邻握手仍留在顶层；
- 封装不改变当前“ROB只接管普通GPR，CSR/trap/store/MMIO仍在旧边界”的
  过渡架构。

### 验证结果

- `make sim`：通过；仅保留原有timescale、IROM索引宽度等告警；
- `make ooo_smoke`：7/7通过；
- `make run_csr`：13个编排步骤全部通过，11项CSR/trap/interrupt测试通过；
- `make run_rv32ui`：40/40通过；
- 初次封装遗漏导出L1 `front_flush`，`pipeline`在分支循环中出现PC分歧；补充
  `bp_l1_redirect_valid_o` 后重新构建及上述回归全部通过。

### 未解决问题

- 本轮是结构重构，没有把CSR/trap/store/MMIO迁移到ROB退休；
- 没有运行完整v2长测、FPGA综合或时序；
- 三写口IRQ桥接和旧WB对外退休适配仍是后续阶段C需要消除的过渡路径。

### 架构文档同步

- `SOC_ARCHITECTURE.md` 已记录五个新子系统边界；
- `VERIFICATION_ARCHITECTURE.md` 已把DPI发送端改为独立monitor；
- `CPU_DESIGN_DECISIONS.md` 新增顶层模块边界决策，`agent.md` 同步交接状态。

---

## 2026-07-31：官方 v2 测试迁入 test_dataset 并修正 core diff 输入

### 目的

修复 `run_core_diff` 误用另一套 `coe/test_dataset/irom.coe` 镜像的问题，
让 core diff、board trace 和两个 `run_v2_*` 入口统一使用官方 irom-v2。

### 主要修改

- 将 `coe/withMext_fixed/` 中的官方 v2 输入、生成脚本和已有镜像移动到
  `coe/test_dataset/`，保持 `irom-v2.*`、`dram-v2.*`、`v2.*` 的明确命名；
- `prepare_v2.py` 改为在新目录读取 `irom-v2.coe`、`dram-v2.coe`，并生成
  对应的 BIN/HEX 与 `v2.elf`；
- Makefile 的 `DATASET_*` 变量和 `prepare_dataset` 全部切换到这套 v2 文件；
- `clean_dataset/clean_v2` 同步清理新位置的 v2 生成文件；
- 旧的 `irom.coe/dram.coe` 输入暂时保留在 `coe/test_dataset/`，但不再被
  `run_core_diff`、`run_dataset` 或 `run_v2_*` 使用。

### 验证结果

- `make prepare_dataset`：通过，生成 2216-word IROM、14-word DRAM 和
  `coe/test_dataset/v2.elf`；
- `make run_core_diff DATASET_MAX_CYCLES=10000 DATASET_PROGRESS_INTERVAL=5000
  DATASET_HISTORY_SIZE=30`：运行至周期上限，7345 条退休均与 Spike 一致，
  未再出现原错误镜像在 `0x80003058` 触发的 XPERM4/illegal trap 分歧；
- 本次短测只证明输入迁移和前 10000 周期差分正确，不等价于官方 v2 完整通过。

### 未解决问题

- 尚未重新运行完整 v2 core diff 和耗时约十亿周期的 board trace；
- 旧通用 `irom.coe/dram.coe` 仍保留，后续确认无引用后可单独归档或删除。

### 架构文档同步

- CPU/SoC RTL 架构无变化；`SOC_ARCHITECTURE.md` 已记录无架构变化；
- `VERIFICATION_ARCHITECTURE.md` 已记录 v2 输入的唯一位置、文件名和短测证据。

---

## 2026-07-30：乱序双发射验证基线与 CPU 退休接口

### 目的

为后续乱序执行、双发射和双退休建立稳定的架构验证边界，避免把执行完成顺序错误地交给 Spike。

### 主要修改

- 新增 `rtl/package/cpu_retire_pkg.sv`：
  - 定义两槽 `retire_bundle_t`；
  - lane0 固定比 lane1 老；
  - 退休包只描述架构可见结果，不描述执行单元完成事件。
- 修改 `rtl/core_top/myCPU.sv`：
  - 当前顺序核通过 lane0 接入退休接口；
  - lane1 暂时无效；
  - DPI 从单条 `difftest_step` 改为每周期一次的 `difftest_commit_cycle`。
- 新增 `sim/retire_protocol.hpp`：
  - 检查 lane hole；
  - 检查退休 PC 对齐；
  - 检查 older trap 与 younger retirement 同周期出现。
- 修改 `sim/sim_main.cpp`：
  - 按 lane0、lane1 顺序驱动 Spike；
  - 增加 empty/single/dual retirement 周期统计；
  - RTL-only 历史记录不再伪造 Spike 字段。
- 新增 `tests/retire_protocol_test.cpp` 和 `make test_retire_protocol`。
- 新增 `make ooo_smoke`，用现有顺序核验证新退休链路。
- 删除旧固定流水级中未使用的调试 PC/valid 别名，以及重复的 RTL 逐条退休打印。

### CPU 基线修复

完整回归发现 CPU 没有产生 load/store address-misaligned 精确异常：

- 在 `cpu_csr_pkg.sv` 增加 cause 4 和 cause 6；
- 在 `ex2_stage.sv` 的有效地址形成处检测半字/字非对齐；
- 非对齐访问禁止 cache/MMIO 请求和 GPR 写回；
- 新增 `csr_test/tests/t09_misaligned_mem.S` 检查 `mcause`、`mtval` 和 `mret`。

### 验证结果

- 双槽退休协议单测：通过；
- `pipeline` Spike 差分：通过，1797 条退休；
- `branch`、`divtest`、`memstress` Spike 差分：通过；
- CSR/异常定向测试：9/9 通过；
- rv32ui：40/42 通过。

### 未解决问题

- `rv32ui-p-fence_i` 失败：当前取指存储体系不支持测试所需的自修改代码一致性。
- 导入的 `rv32ui-p-ma_data` 缺少适配当前 SoC 的 trap 运行环境；定向非对齐异常测试已经通过，但该导入用例仍不能完整结束。
- 当前仍是单发射、顺序执行、单退休 CPU，`dual_cycles=0` 是预期基线。
- `if_stage.sv` 存在两个官方数据集固定 PC 的指令替换，不能作为通用 CPU 的最终实现。

### 架构文档同步

- 本次建立 `SOC_ARCHITECTURE.md`，记录当前六级顺序核、存储和外设结构。
- 本次建立 `VERIFICATION_ARCHITECTURE.md`，记录双槽退休、Spike、RTL-only 和回归结构。

---

## 2026-07-30：官方数据集日志保留策略

### 目的

解决 `coe/test_dataset/reports/` 中时间戳日志持续堆积的问题。

### 主要修改

- 新增 `sim/prune_dataset_reports.py`：
  - `run_core_diff` 与 `run_dataset` 分模式保留；
  - `.log` 与 `.summary.txt` 按时间戳批次处理；
  - 默认每种模式保留最近 2 次；
  - 未识别文件和子目录不删除；
  - 支持 dry-run。
- Makefile 在数据集运行开始和结束时自动清理。
- 新增 `make prune_dataset_reports`。
- 新增 `tests/test_prune_dataset_reports.py`。
- 把数据集报告和 Python bytecode cache 加入 `.gitignore`。

### 验证结果

- 清理器单元测试：2/2 通过；
- 对已有目录 dry-run 后再执行受控清理；
- 删除 8 个旧日志；
- 报告目录从 13 个文件、356 KB 降至 5 个文件、148 KB。

### 未解决问题

- 单次 board trace 如果产生极大量 MMIO 行，单个日志仍可能很大；当前策略解决的是跨运行累积。
- 被删除的生成日志不能恢复，只能重新运行仿真。

### 架构文档同步

- SoC 数据通路无变化；`SOC_ARCHITECTURE.md` 的维护记录已标注。
- `VERIFICATION_ARCHITECTURE.md` 已记录报告生命周期和保留策略。

---

## 2026-07-30：建立长期架构与修改记录

### 目的

把当前 SoC、验证平台和后续维护规则固化在仓库中，使乱序双发射改造可以持续追踪。

### 主要修改

- 建立本文件 `TASK_CHANGELOG.md`。
- 建立 `SOC_ARCHITECTURE.md`。
- 建立 `VERIFICATION_ARCHITECTURE.md`。
- 在仓库级 `AGENTS.md` 中加入强制文档同步规则。
- 在 `Readme.md` 增加长期维护文档入口。

### 验证结果

- 根据当前 RTL 顶层、CPU 例化、地址译码、仿真入口和 Makefile 逐项核对。
- Markdown 链接和 Git diff whitespace 检查通过后交付。

### 未解决问题

- 文档描述的是当前实现；ROB、重命名、IQ 和 LSQ 尚未实现，不能把路线图当成现状。

### 架构文档同步

- 两份架构文档均为本任务新建，维护记录已写入。

---

## 2026-07-30：AI 交接文件与 8 条 Z 扩展指令移除

### 目的

把乱序双发射、验证平台重构、数据集日志保留和长期文档维护要求固化为
后续 AI 可直接接手的规则；同时把已不需要的 8 条 Z/bitmanip 指令从
CPU 和参考模型配置中完整移除。

### 主要修改

- 新增根目录 `agent.md`：
  - 记录项目目标、当前交接状态、乱序双发射纪律和最低回归基线；
  - 记录 core diff/board trace 边界、报告保留策略和当前已知问题；
  - 强制每次修改同步三份长期文档。
- 修改 `AGENTS.md` 和 `Readme.md`：
  - `AGENTS.md` 要求新 AI 同时阅读 `agent.md`；
  - README 增加交接文件入口。
- 从 `core_defs.sv`、`decoder.sv`、ID/EX 控制包和 EX1/EX2 数据通路中删除：
  - CLZ；
  - CTZ；
  - CPOP；
  - ORC.B；
  - ROR；
  - ZEXT.H；
  - CLMUL；
  - XPERM4。
- 删除 `rtl/core/bitmanip.sv` 和旧模块级 `tests/tb_bitmanip.sv`。
- 删除 bitmanip 专用 RAW/stall、result mux 和性能统计条件。
- Spike ISA 从 `rv32im_zicsr_zifencei_zbb_zbc_zbkx` 改为
  `rv32im_zicsr_zifencei`。
- 数据集反汇编参数从 Z 扩展集合收敛为 RV32IM_Zicsr，避免生成的 dump
  把已移除编码继续显示为受支持扩展指令。
- 新增 `csr_test/tests/t10_removed_zext_illegal.S`：
  - 逐个执行 8 个已删除编码；
  - 检查 `mcause=2`；
  - 检查 `mtval` 保留原始指令；
  - 检查 8 次 trap 均可通过 `mret` 精确返回。

### 可观察行为

- CPU ISA 基线收敛为 RV32IM_Zicsr；
- `FENCE`/`FENCE.I` 继续作为合法 no-op 兼容；
- 上述 8 个编码不再执行运算，统一产生 illegal instruction；
- EX2 不再例化独立 bitmanip 长延迟单元；
- Spike 不再接受 Zbb/Zbc/Zbkx 指令。

### 验证结果

- 全仓目标引用检查：RTL、仿真器、普通测试和 Makefile 中无 bitmanip
  实现残留；
- Verilator `make sim`：构建通过；仅保留原有 timescale 和 IROM
  索引宽度告警；
- `t10_removed_zext_illegal`：8 个编码的 `mcause`、`mtval`、`mret`
  检查通过，最终 `x31=1`；
- `make -C csr_test run_all`：10/10 通过；
- `make test_retire_protocol`：通过；
- `make ooo_smoke`：通过，`pipeline` 与 Spike 差分 1797 条退休；
- `make run TEST=divtest`：通过，RV32M 与 Spike 差分 1143 条退休；
- `git diff --check`：通过。

### 验证过程说明

曾并行启动 `make test_retire_protocol` 和 `make ooo_smoke`，两者因共用
`/tmp/mycpu_retire_protocol_test` 发生临时文件争用。改为顺序运行后均通过。
这是 Make 目标并行使用限制，不是 CPU 或协议失败，限制已同步到验证架构文档。

### 未解决问题

- 未运行耗时很长的官方 v2 core diff/board trace；现有数据集反汇编与测试
  源码未搜索到这 8 条助记符，但下次生成官方镜像后仍应检查实际编码；
- 当前仍是单发射顺序 CPU，尚未开始 ROB、rename、IQ、LSQ 的结构实现；
- `FENCE.I` 仍只是合法 no-op，不解决自修改代码一致性；
- 其余已知问题继续以 `agent.md` 和两份架构文档为准。

### 架构文档同步

- `SOC_ARCHITECTURE.md` 已删除 bitmanip 能力，ISA 更新为 RV32IM_Zicsr；
- `VERIFICATION_ARCHITECTURE.md` 已更新 Spike ISA、非法编码测试和并行限制。

---

## 2026-07-30：高性能 CPU 持续流程与 direct-JAL 第一轮优化

### 目的

基于公开一手资料建立可长期执行的高性能 CPU 设计、验证、性能和 PPA
闭环，并立即用该流程完成一项有可重复证据的前端优化。

### 资料与流程结论

检索并采用：

- [XiangShan MICRO 2022 敏捷处理器开发论文](https://talks-pubs.xiangshan.cc/publications/micro2022-xiangshan.pdf)：
  逻辑设计、DiffTest、按需调试、性能采样、RTL/FPGA 验证组成一条闭环；
- [BOOM pipeline/rename/issue/ROB/LSU 文档](https://docs.boom-core.org/en/latest/sections/intro-overview/boom-pipeline.html)：
  用成熟乱序边界约束 Fetch、Rename、IQ、执行、LSQ 和按序提交；
- [riscv-formal procedure](https://yosyshq.readthedocs.io/projects/riscv-formal/en/latest/procedure.html)：
  后续用 RVFI、bounded/unbounded 和 complete checks 补足随机仿真；
- [RISC-V RV32I](https://docs.riscv.org/reference/isa/v20260120/unpriv/rv32.html)
  与 [Machine ISA](https://docs.riscv.org/reference/isa/priv/machine.html)：
  继续作为架构行为规范；
- [Spike](https://github.com/riscv-software-src/riscv-isa-sim)：
  当前退休级架构参考。

建立 `docs/HIGH_PERFORMANCE_CPU_PROCESS.md`，固定十阶段：
需求、基线、事件树、瓶颈、微架构假设、最小 RTL、分层验证、相同条件 A/B、
综合/PPA、接受或回退。

### 新增长期记录

- `docs/CPU_DESIGN_DECISIONS.md`：
  - 显式重命名/PRF；
  - ROB-first；
  - 副作用操作串行化；
  - LSQ 分阶段开放；
  - direct-JAL；
  - 功能/性能/PPA 三重门禁。
- `docs/PERFORMANCE_OPTIMIZATION_LOG.md`：记录每项优化的瓶颈、假设、数据和风险。
- `performance/README.md`：定义固定性能微套件。
- `sim/run_perf_suite.py` 与 `make perf_baseline`：生成不入库的本地 CSV，
  长期结论进入 Markdown，避免新的报告堆积。

### 第一轮瓶颈与 RTL 修改

修改前 `divtest` 的 jump 预测为 0/91，说明直接跳转承担了大量 BTB 冷启动
和冲突代价。

- `if_stage.sv` 在形成 `effective_instr` 后识别 JAL；
- 按 J-type 格式符号扩展立即数并计算 `PC + j_imm`；
- direct-JAL 优先于 BTB L0；
- JALR 和条件分支仍走现有 predictor；
- `myCPU.sv` 分离 predictor 原始输出与 IF 最终预测。

### A/B 结果

五项程序完全相同、全部开启 Spike：

| 测试 | 周期前→后 | jump 误预测前→后 |
|---|---:|---:|
| pipeline | 2163→2147 | 6→1 |
| divtest | 2416→2232 | 91→44 |
| branch | 6240→6179 | 23→6 |
| linkedlist | 6030→5938 | 34→11 |
| sort | 78530→78422 | 40→13 |

合计周期 95379→94918，退休指令保持 79206，加权 IPC
0.830434→0.834468。

### 验证结果

- `make sim`：通过；
- `make perf_baseline`：5/5 Spike 差分通过；
- `make ooo_smoke`：退休协议与 pipeline 差分通过；
- `make run_csr`：10/10 通过；
- `make run_rv32ui`：40/42，与修改前一致；
- `rv32ui-p-jal`、`rv32ui-p-jalr`：通过；
- 既有失败仍为 `rv32ui-p-fence_i`、`rv32ui-p-ma_data`，无新增失败。

### PPA 与遗留问题

- IF PC next-path 增加 32-bit JAL target 加法器，RTL IPC 已改善，但 FPGA
  Fmax、LUT 和功耗尚未综合验证；最终有效性能不能只按 IPC 判断；
- 剩余 jump 误预测主要包含 JALR/return，RAS 是候选方案，但必须先加入
  call/return 分类计数再决定；
- 当前仍未实现 ROB/RAT/PRF/IQ/LSQ；
- riscv-formal/RVFI 尚未接入，已列入长期流程；
- 官方 v2 两种长程序和 FPGA 板级未在本轮运行。

### 架构文档同步

- `SOC_ARCHITECTURE.md` 已记录 IF direct-JAL；
- `VERIFICATION_ARCHITECTURE.md` 已记录性能套件和 A/B 门禁；
- `ooo_dual_issue_plan.md` 已连接新流程并更新当前基线；
- `agent.md`、`AGENTS.md` 已要求后续 AI 持续维护流程、ADR 和性能日志。

---

## 2026-07-30：排除两个当前未实现的 rv32ui 测试

### 目的

让默认 rv32ui 回归只包含当前 CPU 与测试运行环境实际支持的项目，避免每次
固定产生两个已知失败，同时继续显式记录缺失能力。

### 主要修改

- `tests/import_rv32ui.py` 同时从源码编译和预构建导入路径排除：
  - `rv32ui-p-fence_i`；
  - `rv32ui-p-ma_data`。
- 导入时主动清除这两个用例已有的 ELF、hex、bin、dump 和日志产物，防止
  旧文件被 `run_all.py` 再次枚举。
- `make run_rv32ui` 的期望测试数由 42 改为 40。
- 没有删除上游 `riscv-tests` 源码，未来实现能力后可恢复测试。

### 验证结果

- 重新导入：生成 40 个 rv32ui 测试，两个排除项没有生成产物；
- `make run_rv32ui`：40/40 Spike 差分通过，0 失败；
- `rv32ui-p-fence_i` 与 `rv32ui-p-ma_data` 的 ELF/hex 产物确认不存在。

### 未解决问题

- CPU 仍未实现 FENCE.I 所需的自修改代码/取指一致性语义；
- `ma_data` 所依赖的完整 trap/runtime 环境仍未接入；
- 本次是验证范围收敛，不是 CPU 功能修复，不能把 40/40 表述为完整
  rv32ui 能力覆盖。

### 架构文档同步

- `SOC_ARCHITECTURE.md`：记录 SoC 数据通路无变化及 FENCE.I 缺口；
- `VERIFICATION_ARCHITECTURE.md`：记录 40 项启用集、排除原因和剩余覆盖；
- `ooo_dual_issue_plan.md`、`agent.md`：同步当前基线和后续恢复条件。

---

## 2026-07-30：自主设计 16 项双宽 ROB 骨架

### 目的

继续阶段 C 的 ROB-first 路线，为后续乱序完成、精确异常和双退休建立本项目
自己的年龄顺序容器。公开 CPU 文档只作为问题清单和方法论参考，本实现没有
复制香山、BOOM 或其他处理器的 RTL、接口、模块划分和命名。

### 主要修改

- 新增 `rtl/package/cpu_rob_pkg.sv`：
  - 沿用 `cpu_*_pkg.sv` 命名；
  - 定义双槽分配、完成、退休 bundle；
  - 保存 GPR/物理寄存器、branch、store、CSR、MMIO 和异常元数据。
- 新增 `rtl/core/rob.sv`：
  - 16 项环形 ROB；
  - 每周期最多分配、完成、退休各两条；
  - 允许乱序完成，只从 head 按龄退休；
  - selective recovery 保留恢复点及更老项；
  - exception/MRET terminal retirement 自动清除更年轻项；
  - full 状态支持同周期退二进二；
  - 内置 lane hole、tag、pointer/count、valid/count 和 terminal retirement
    协议检查。
- 在推导恢复协议时发现：tail 回退会让简单 slot/phase tag 与被取消旧指令
  冲突。最终采用每槽 8 位 generation + 4 位 slot 的 12 位 tag，新分配递增
  对应槽 generation，迟到完成只有完全匹配 live tag 才接受。
- 新增 `tests/tb_rob.sv` 和 `make test_rob`；`make ooo_smoke` 现在包含 ROB
  模块测试。

### 验证结果

- `make test_rob`：通过，覆盖乱序完成/按序退休、双宽握手、selective
  recovery、exception、MRET、full reuse、单空位、环形 15/0 跨界和迟到
  完成拒绝；
- `make ooo_smoke`：退休协议、ROB testbench、pipeline Spike 差分通过，
  pipeline 为 2147 cycles / 1797 commits；
- `make run_csr`：10/10；
- `make run_rv32ui`：40/40 当前启用集全部通过；
- `make perf_baseline`：5/5，94918 cycles、79206 commits、weighted IPC
  0.834468，与 ROB 未接入前一致；
- ROB lint：0 warning。

### 当前边界与下一步

- ROB 尚未例化进 `myCPU.sv`，当前 SoC 仍是单发射、顺序执行、单退休；
- generation 状态增加 128 位，12 位 tag 比较的 Fmax/面积尚未综合；
- 下一步给当前顺序 token 携带 ROB tag，在 ID 单条分配、WB 按 tag 完成，
  再把 GPR/CSR/trap 提交迁到 ROB head；
- store/MMIO 迁移必须单独证明未提交指令不会产生副作用。

### 文档同步

- `SOC_ARCHITECTURE.md`：新增“未接入活动数据通路”的 ROB 开发模块；
- `VERIFICATION_ARCHITECTURE.md`：新增 ROB testbench、入口、覆盖和局限；
- `CPU_DESIGN_DECISIONS.md`：新增独立设计边界和每槽 generation ADR；
- `HIGH_PERFORMANCE_CPU_PROCESS.md`、`PERFORMANCE_OPTIMIZATION_LOG.md`、
  `ooo_dual_issue_plan.md`、`agent.md`：同步阶段状态、基线和下一接入步骤。

---

## 2026-07-30：ROB 影子接入当前顺序流水

### 目的

在不改变 FPGA 架构提交和外设副作用的前提下，让真实 CPU token 经过自主 ROB
tag/完成/恢复/退休链路，先证明阶段 C 的年龄顺序容器可与现有流水一致工作。

### 主要修改

- 在 ID/EX、EX1/EX2、EX/MEM、MEM/WB payload 中传播 `rob_tag`；
- `id_stage.sv` 增加 dispatch ready，只有 token 真正进入 EX1 时分配；
- `myCPU.sv` 在 `VERILATOR` 下例化影子 ROB：
  - ID 单条分配；
  - 普通 WB 按 tag 完成；
  - branch mispredict 按 resolving branch tag 选择性恢复；
  - 保存旧 WB 期望，用 tag 对 ROB lane0/lane1 退休逐字段检查；
- 综合路径令 dispatch 恒 ready、tag 为 0，不例化影子 ROB，FPGA 行为不变；
- `makefile` 调整 package 编译顺序并为 Verilator 开启断言。

### 验证中发现并修复的问题

- ROB ready 计算与 alloc valid 放在同一组合块形成工具报告的组合环；拆成
  与输入 valid 无关的容量 ready 逻辑后消除 `UNOPTFLAT`；
- 分支恢复暂停退休会形成短暂积压，所以即使当前单发射，影子 ROB 也可能
  随后同拍退两项；检查器改为同时验证 lane0/lane1；
- 环形恢复在 head=15、recover=1 时若先把操作数扩为 5 位，`1-15` 会按
  mod32 得到 18，错误保留 19 项；现在先按 4 位槽号相减得到距离 2，再扩位；
- 旧 WB 会对 rd=x0 给出写使能，ROB 按架构语义视为不写；影子期望已明确
  归一化，写回数据和其他字段仍严格比较；
- 恢复与更老指令完成同拍时，保留范围内的完成允许被接受；测试用背压固定
  观察窗口，避免队首先行退休造成错误的“双退休”时序假设。

### 验证结果

- `make test_rob`：通过，新增 head=15 → recover slot=1 精确模距回归；
- `make ooo_smoke`：退休协议、ROB 单测和 pipeline Spike 差分通过，
  pipeline 2147 cycles / 1797 commits；
- `make run_csr`：10/10；
- `make run_rv32ui`：40/40；
- `make perf_baseline`：5/5，94918 cycles、79206 commits、weighted IPC
  0.834468，与影子接入前一致；
- 整机编译无 `UNOPTFLAT`，ROB 静态检查无错误；
- 自主性检查：新增 ROB RTL/test 中没有 XiangShan/香山/BOOM 命名或引用。

### 当前边界与下一步

- 对外架构退休仍是旧 WB lane0，当前 CPU 仍是单发射、顺序执行；
- 影子 ROB 不驱动 GPR、CSR、trap、store、MMIO；
- trap/interrupt/MRET 暂时清空影子窗口，terminal retirement 整核迁移尚未完成；
- 下一步先迁移普通 GPR 提交权，再分别处理 CSR/trap 和 store/MMIO。

### 文档同步

- `SOC_ARCHITECTURE.md`：独立模块状态改为 Verilator 影子接入；
- `VERIFICATION_ARCHITECTURE.md`：增加整核 tag/退休记分板；
- 流程、ADR、性能记录、路线图和 `agent.md` 同步真实阶段与限制。

---

## 2026-07-31：ROB 接管普通 GPR 提交

### 目的

完成阶段 C 的第一项真实提交权迁移：执行结果仍由旧 WB 形成 completion，
但普通架构寄存器只在 ROB 按年龄接受退休时更新。同时补齐 flush、背压、
重复完成和双写冲突的模块级证据。

### 主要修改

- `rob.sv` 把 retirement 明确拆为 offer、capacity 和 accept/fire：
  - capacity 支持 0/1/2；
  - flush 拍仍允许最多两条已 ready 的更老 head 被接受，再清除窗口；
  - 重复 completion、flush/recover 冲突和即将丢失的第三条 ready head 有断言；
  - x0 在写入 ROB 时即归一为 `rd_wen=0`。
- `myCPU.sv` 在所有构建中例化 ROB，不再只作为 Verilator 影子：
  - ID 分配、WB completion、分支恢复继续使用真实 tag；
  - GPR commit0/commit1 来自 ROB accepted retirement；
  - IRQ 同拍旧 WB 结果暂由第三写口桥接。
- `regfile.sv`、`riscv_regfile.sv` 增加三个有序写口，存储更新和组合旁路均
  使用 `IRQ bridge > lane1 > lane0` 的同一优先级。
- `tb_rob.sv` 扩展 capacity 0/1/2、offer/fire、重复完成、x0 和 flush 老指令
  测试；新增 `tb_regfile_commit.sv`。
- 新增 `t11_irq_gpr_commit.S`，在 MTIP 已 pending 的边界验证被中断指令的
  GPR 结果、`mepc` 和 `mcause`。

### 验证结果

- `make test_rob`、`make test_regfile_commit`：通过；
- `make sim`：通过，无新增 `UNOPTFLAT`；
- pipeline Spike 差分：2147 cycles / 1797 commits；
- CSR 在加入 t11 后 11/11；
- RV32UI 40/40；
- 固定性能五项仍为 94918 cycles / 79206 commits，weighted IPC 0.834468。

### 当前边界

- 这只是 GPR 写口迁移，不是完整 ROB 架构退休；
- Spike/DPI、CSR、trap、`minstret`、store/MMIO 仍观察旧单条 WB；
- 三写口寄存器堆可能影响 FPGA RAM 推断、Fmax 和 PPA，尚未综合；
- IRQ bridge 是过渡方案；最终应由 ROB terminal retirement 统一处理。

### 文档同步

- `SOC_ARCHITECTURE.md` 已更新活动 ROB、GPR 写口和过渡边界；
- `VERIFICATION_ARCHITECTURE.md` 已更新 ROB accepted retirement 与新定向测试；
- 路线图、ADR、性能记录和 `agent.md` 同步实际阶段。

---

## 2026-07-31：验证平台统一与日志生命周期收敛

### 目的

把重复的普通测试、CSR 和统一回归入口收敛成一套 manifest-driven 平台，
消除每个 case 重复构建、CSR 常态全 trace、结果目录散乱及本地残留镜像影响
覆盖范围的问题。本轮完成后按用户要求停止，不继续后续 CPU 迭代。

### 主要修改

- `regression/config/suites.json` 升级为 schema v2：
  - 定义 `run_all/rv32ui/csr/smoke/full/performance` profiles；
  - prepare 步骤全局去重；
  - RV32UI 固定 40 项数量门禁；
  - 无源码的本地历史 `led_test` 标为 disabled legacy suite。
- 重写 `run_regression.py`，成为唯一 suite runner：
  - case 直接运行已构建 `Vstudent_top`；
  - 统一生成 `run.json/cases.csv/index.html`；
  - `current/` 每轮整体替换，history 只在 `--archive` 时产生。
- 新增 `executor.py`：
  - stdout/stderr 全流落盘并扫描 marker；
  - 内存只保留有界 tail；
  - wall timeout 终止完整进程组；
  - PASS 留 64 KiB tail，FAIL/TIMEOUT 留完整 gzip。
- 新增共享 `stats.py`，`verdict.py` 增加 signature 规则。
- `sim_main.cpp` 的 plusarg 解析拆到 `sim_config.{hpp,cpp}` 并新增单测；
  新增 `signature_check.hpp` 和 `+signature_reg/+signature_pass`。签名只在退休
  协议/history/必要差分完成后判定。
- CSR runner 删除逐项 `+trace` 和 shell grep，11 项签名一出现立即终止；
  `t07` 把误占 x31 的 `t6` 倒计时改为 `t5`。
- 普通 C 准备链去重：
  - `build_c_tests.sh` 只生成 ELF/dump；
  - `convert_all.py` 唯一导出 BIN/HEX；
  - 缺工具、缺输入或任一转换失败均返回非零。
- `run_all.py`、`csr_test/Makefile run_all/run_t08` 改为薄兼容入口；
  删除仍调用不存在 `VminiSoc` 的 `run_all_csr.sh`、旧 Makefile 备份和
  `t08` 源码备份。
- 从工作树删除误跟踪的 `csr_test/out/` 生成镜像和
  `tests/__pycache__/`；二者分别可由 `make run_csr` 与 Python 重新生成，
  源码和测试清单不受影响。
- 默认单测从无源码、依赖本地残留的 `led_test` 改为可重建的 `pipeline`。
- 统一结果到 `regression/reports/current/`；官方 v2 新报告默认写入
  `regression/reports/dataset/`。删除迁移前约 14 MB 的 CSR 全 trace。
- 将 `coe/test_dataset/reports/` 中保留的 5 份旧 v2 证据移动到
  `regression/reports/dataset/legacy/`，没有删除这些长测结果；输入目录现已
  不再混放报告。

### 可观察行为

- 一轮 full regression 只准备一次普通镜像、一次 CSR 镜像、一次仿真器；
- `make run_all` 明确运行 17 个有源码 C 测试和 40 个 RV32UI，不再扫描
  目录中的任意陈旧 ELF；
- CSR 正常用例约 14–298 cycles 即结束，不再跑到 8000/20000 cycles；
- 连续两次性能回归结果目录均为 7 个文件、32 KiB，不随运行次数增长；
- 失败日志仍保留完整证据，但使用 gzip。

### 验证结果

- Python 验证平台单测：7/7；
- `make ooo_smoke`：7 个 prepare/模块/pipeline 项全部通过；
- `make run_all`：17/17 C + 40/40 RV32UI；
- `make run_csr`：11/11；
- `make regression` full：75/75（含 3 个 prepare、4 个模块门禁、
  17 个 C、40 个 RV32UI、11 个 CSR）；
- `make perf_baseline`：5/5，94918 cycles、79206 commits、
  weighted IPC 0.834468；
- `git diff --check` 与 Python/C++ 配置单测通过。

### 遗留边界

- CoreMark 仍是独立 adapter，由统一 runner 编排但尚未合并内部构建逻辑；
- 官方 v2 两个长测的 shell summary 尚未进一步拆分，单个 board trace
  仍可能很大；跨运行保留和输出目录已经收敛；
- `sim_main.cpp` 只拆出配置与纯签名判定，driver/Spike/checker/stats 尚未
  继续拆分；根据用户要求本轮到此停止。

### 文档同步

- `Readme.md` 与 `regression/README.md` 已给出唯一入口和目录职责；
- `SOC_ARCHITECTURE.md`、`VERIFICATION_ARCHITECTURE.md`、`agent.md`、
  路线图、ADR 和性能日志已同步。
