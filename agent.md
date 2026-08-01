# MyCPU AI 接手说明

本文件面向后续接手仓库的 AI。开始工作前必须同时阅读根目录
`AGENTS.md`、本文件以及 `docs/` 下的长期维护文档。`AGENTS.md`
保存平台和板级约束，本文件保存当前任务方向、协作纪律和交接状态。

## 1. 项目目标

这是一个面向 FPGA 的 RISC-V CPU/SoC 项目。当前可验证基线为：

- ISA：RV32IM_Zicsr；
- `FENCE`/`FENCE.I` 当前作为合法 no-op 兼容；
- 六级、单发射、顺序执行；普通 GPR 已从 ROB 年龄退休端提交，其余架构
  副作用仍在旧顺序边界；
- Verilator + Spike 做架构级差分；
- RTL-only CSR/cache/trap 定向测试；
- 真实 MMIO trace 验证 LED、SEG、CNT、SW、KEY；
- 最终需要在 FPGA 上验证官方 irom-v2 程序。

当前主线任务是把基线逐步改造成乱序双发射 CPU，并同步重构验证平台。
不得把路线图中的 ROB、RAT、物理寄存器、IQ、LSQ、双发射或双退休写成
已经实现的功能。

高性能演进必须执行 `docs/HIGH_PERFORMANCE_CPU_PROCESS.md` 的闭环：
基线、测量、瓶颈、假设、小步 RTL、分层验证、相同条件 A/B、PPA、记录。
不能用“理论上更快”代替数据，也不能只报告最有利的单项程序。

公开处理器资料只允许用于理解 ISA 规范、通用工程流程和需要解决的问题。
禁止复制香山、BOOM 或其他 CPU 的 RTL、接口、模块拆分、命名体系和实现细节。
新增结构必须从 myCPU 当前数据通路和不变量独立推导，继续使用本项目
`cpu_*_pkg.sv`、`*_i/*_o`、`data_i/data_o` 等命名规则，并在架构决策中记录
自主方案和取舍。

## 2. 当前交接状态

- 已建立两槽架构退休接口 `retire_bundle_t`；
- 当前对外 DPI/Spike 退休包仍只驱动 lane0，lane1 无效；内部 ROB accepted
  retirement 已可同拍给出两条 GPR commit；
- Spike 每周期接收退休 bundle，并严格按 lane0、lane1 年龄顺序执行；
- 已有退休协议单测与 `make ooo_smoke`；
- 乱序双发射分阶段路线见 `docs/ooo_dual_issue_plan.md`；
- 数据集新报告写入 `regression/reports/dataset/`，按运行模式自动保留
  最近 2 批，不再写入 `coe/test_dataset/` 输入目录；
- CLZ、CTZ、CPOP、ORC.B、ROR、ZEXT.H、CLMUL、XPERM4 已从 RTL 和
  Spike ISA 配置移除，对应编码必须触发 illegal instruction。
- 已建立固定五项性能微套件与 `make perf_baseline`；
- 已完成第一轮性能优化：IF 直接计算 JAL 目标，五项合计周期减少 0.48%，
  但新增 IF 加法器的 FPGA Fmax/PPA 仍待综合验证。
- 已完成LSU早期L0 probe基址前递：EX2/EXMEM/WB只在最新生产者已就绪时
  提供地址，五项由94918降至88221 cycles，退休数79206不变，weighted IPC
  由0.834468升至0.897813；真实IPS仍待Vivado Fmax签核；
- 已安装Yosys 0.67和sv2v 0.0.13，`make yosys_core`做全核扁平Xilinx-7资源
  A/B，`make yosys_module YOSYS_TOP=<module>`做OOC。最终早期地址结构为EX2
  独立、EXMEM/WB共享加法器，全核estimated LCs 7937→7685；
- 已实现独立的 16 项 `rob.sv` 骨架与 `cpu_rob_pkg.sv`，支持双分配、
  双完成、双退休、选择性恢复、异常/MRET 精确清空和每槽代际标签；
  `make test_rob` 已通过；
- 当前顺序流水 token 已携带 `rob_tag`，`myCPU.sv` 在所有构建中例化 ROB：
  ID 实际发射时单条分配、旧 WB 按 tag 完成、分支误预测按 resolving tag
  选择性恢复；ROB accepted retirement 已接管普通 GPR 两槽写口；
- `myCPU.sv` 已完成第一轮结构封装，顶层保留流水级和相邻握手；重定向、
  CSR/trap/interrupt、ROB退休/GPR提交、DPI/统计/断言分别由
  `cpu_redirect_ctrl.sv`、`cpu_privileged_ctrl.sv`、`cpu_retire_ctrl.sv`、
  `cpu_verification_monitor.sv` 承担；早期DCache探测与store覆盖状态由
  `cpu_early_dcache_ctrl.sv`承担。后续不要把这些逻辑重新散回顶层；
- IRQ 同拍旧 WB GPR 暂由寄存器堆第三写口桥接；CSR写/trap、
  store/MMIO 和对外 Spike/DPI 仍未完整迁移，因此尚不是完整 ROB retirement；
- `minstret` 普通路径已消费 ROB accepted retirement 的两位计数；同步异常不计，
  MRET和旧IRQ边界当前指令暂由terminal bridge补计，后续迁移trap时必须删除；
- 已完成验证平台首轮统一：
  - `regression/config/suites.json` 是唯一 profile/suite 清单；
  - `run_regression.py` 是唯一编排器，prepare 每轮去重；
  - `executor.py` 全流扫描、有界 tail、进程组 timeout；
  - 结果统一覆盖写入 `regression/reports/current/`；
  - CSR 使用退休签名立即结束，当前 11/11；
  - full regression 当前 76/76，RV32UI 40/40，性能 5/5；
- 用户已重新授权以IPS为第一目标继续CPU性能迭代；仍必须一次验证一个主要
  假设，并先完成当前terminal retirement迁移门禁，不能跳步照搬外部CPU结构。

## 3. 每次任务必须维护的文件

以下三个文件必须在每次修改后同步：

1. `docs/TASK_CHANGELOG.md`
   - 追加日期、目标、关键文件、可观察行为、实际测试结果和遗留问题。
2. `docs/SOC_ARCHITECTURE.md`
   - 只描述当前已实现的 CPU、存储、外设、地址和时钟结构。
3. `docs/VERIFICATION_ARCHITECTURE.md`
   - 只描述当前可用的验证接口、模式、判定、回归和报告策略。

即使某次修改没有改变某份架构，也必须在该文件末尾的“文档维护记录”
增加一行“无架构变化”。三份文档未同步，任务不得标记为完成。

高性能设计还必须维护：

- `docs/HIGH_PERFORMANCE_CPU_PROCESS.md`：流程、质量门禁和阶段状态；
- `docs/CPU_DESIGN_DECISIONS.md`：所有重要方案、原因、不变量和否决记录；
- `docs/PERFORMANCE_OPTIMIZATION_LOG.md`：每项优化的相同条件 A/B 数据；
- `docs/ooo_dual_issue_plan.md`：乱序双发射实施顺序。

其中流程或阶段变化时更新流程文档；出现架构取舍时新增 ADR；任何声称有
性能收益的 RTL 修改都必须更新性能日志。

## 4. 乱序双发射修改纪律

- 验证平台只观察架构退休，不把执行完成当成退休；
- lane0 永远比 lane1 老，禁止 lane hole；
- older 指令发生 trap/mret 时，同周期 younger 指令不得退休；
- GPR、CSR、store、MMIO、interrupt 必须在 ROB 年龄顺序上精确提交；
- 回卷/flush 后的迟到完成必须用本项目的 ROB tag/代际检查拒绝；
- speculative store/MMIO 不得提前产生外部副作用；
- 每个结构改造阶段都应保留一个可运行、可回归的 CPU；
- 先做协议和定向测试，再扩大到 rv32ui、C 测试、官方数据集和 FPGA。

最低回归基线：

```bash
make ooo_smoke
make run_csr
make run_rv32ui
make perf_baseline
```

阶段收敛或交付前使用 `make regression`；统一结果位于
`regression/reports/current/`。不要重新建立独立 runner 或把正常日志写回
`tests/`、`csr_test/`、`coe/test_dataset/`。

涉及译码/ISA 时还应验证非法指令、RV32I/M 和 CSR；涉及 LSU 时应验证
load/store、非对齐异常和 MMIO；涉及恢复时应验证 branch、trap 和 mret。

## 5. 官方数据集与 MMIO

- 官方 v2 活动输入已统一迁入 `coe/test_dataset/`：
  `irom-v2.coe`、`dram-v2.coe`、`prepare_v2.py`；生成物为
  `irom-v2.hex`、`dram-v2.hex`和 `v2.elf`。旧 `irom.coe/dram.coe` 不再
  被 v2/core-diff 目标使用；
- `make run_v2_core_diff`：Spike 差分，启用 `+v2_flat_mmio` shadow RAM；
- `make run_v2_board_trace`：关闭 Spike，使用真实板级 MMIO；
- board trace 必须显示 `RTL_ONLY`，不能打印伪造的 Spike PC；
- shadow 模式不得产生真实 LED/SEG/CNT 副作用；
- final idle loop 为 `PC=0x80000014`、`INST=0x0000006f`，连续 16 次视为
  正常结束；
- 地址和模式的完整约束以 `AGENTS.md` 为准。

数据集报告维护：

```bash
make prune_dataset_reports
make prune_dataset_reports DATASET_REPORT_KEEP=1
```

清理器只处理标准时间戳命名的报告批次，默认分模式保留最近 2 批。

## 6. 当前已知问题

- 当前 CPU 仍是单发射顺序执行；ROB 可能在恢复积压后同拍接受两项，但这
  不代表前端/执行端已经双发射；
- 对外 `retire_bundle_t`、Spike、CSR写、trap、store/MMIO 仍由旧 WB/MEM
  边界驱动；必须先迁完这些 terminal/side-effect 路径，才能宣称
  完整 ROB 架构退休；
- 三写口寄存器堆与 IRQ bridge 是过渡设计，尚未做 FPGA RAM/Fmax/PPA 门禁；
- Yosys只能提供资源和映射趋势，映射后的全核`ltp`会误报寄存反馈环路；当前
  尚无Vivado post-route WNS/Fmax。若早期前递使Fmax下降超过7.056%，本轮RTL
  周期收益将被抵消；
- rv32ui 当前启用集为 40 项并全部通过；`fence_i` 和导入的 `ma_data`
  已从导入/回归集排除，但对应功能缺口仍未解决，不能宣称支持；
- 指令侧没有真正的 ICache/fence.i invalidation，也没有完整地址有效性；
- `if_stage.sv` 仍有两个官方数据集固定 PC 的指令替换，不能当作通用实现；
- Spike checker 主要比较 PC、instruction 和 GPR，尚未直接比较完整 CSR、
  store commit、trap cause/tval；
- board trace 尚无独立外设参考模型；
- `sim_main.cpp` 已拆出 `SimConfig` 和纯 signature helper，但仍承担 driver、
  Spike、checker、stats 和大部分 verdict；后续如拆分必须保持 5 个 DPI ABI
  和 marker 文本稳定。

## 7. 修改前后的基本检查

- 先查看工作区状态，保留用户已有修改；
- 搜索新增/删除功能的全部 RTL、仿真、测试、Makefile 和文档引用；
- 构建失败时先区分代码错误和工具链/环境错误；
- 测试结果必须写入 `docs/TASK_CHANGELOG.md`，不得只在对话中报告；
- 交付前检查残留引用、编译告警、diff whitespace 和三份文档同步情况。
