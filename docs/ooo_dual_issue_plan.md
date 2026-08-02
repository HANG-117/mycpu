# MyCPU 乱序双发射历史路线（已停止扩展）

> 2026-08-02 决策：后端主线改为
> [乱序单发射](ooo_single_issue_plan.md)。本文保留此前双取指、双槽观察和退休
> 协议的历史依据，不再实施双 rename、双 dispatch 或双 issue。当前 RTL 仍是
> 顺序单发射，不能因保留双取指和 ROB 双退休接口而称为乱序核。

## 1. 目标和边界

目标是把当前 RV32IM_Zicsr 六级顺序核逐步改造成：

- 前端每周期最多取出、译码两条指令；
- 寄存器重命名消除 WAR/WAW；
- 指令可乱序发射、乱序执行、乱序完成；
- ROB 严格按程序顺序每周期最多退休两条；
- store、CSR、异常、中断和 MMIO 只在可精确恢复的架构边界产生副作用；
- Verilator + Spike 按退休顺序逐条差分；
- 最终仍能运行官方 irom-v2，并在真实板级 MMIO 模式验证 LED/SEG/CNT。

本项目不采用“一次性重写”。每个阶段都必须能构建、有独立测试，并通过上一阶段的差分回归。
每轮结构修改还必须执行 [高性能 CPU 持续设计流程](HIGH_PERFORMANCE_CPU_PROCESS.md)，
并把取舍写入 [架构决策](CPU_DESIGN_DECISIONS.md)、把 A/B 结果写入
[性能优化记录](PERFORMANCE_OPTIMIZATION_LOG.md)。

## 2. 最重要的验证原则

乱序核不能把执行单元的完成顺序直接交给 Spike。验证平台只观察 ROB 的架构退休事件：

```text
执行完成（可乱序）
        |
        v
  ROB 记录结果/异常
        |
        v
退休 lane0（最老） -> 退休 lane1（次老） -> Spike 顺序执行两步
```

双退休协议固定如下：

- `lane0` 比 `lane1` 老；
- `lane1.valid=1` 时，`lane0.valid` 必须为 1；
- lane0 若发生异常、mret 或需要重定向，lane1 必须无效；
- 两条退休指令的寄存器写回按 lane0 再 lane1 生效；
- 同周期两条都写同一架构寄存器时，lane1 的值是周期结束后的架构值；
- x0 永远保持 0；
- load 可提前执行，但 MMIO load、store、CSR 写和外部可见副作用必须受提交顺序约束；
- 分支误预测只清除更年轻的 ROB/IQ/LSQ 项，不能撤销已退休状态。

## 3. 验证平台重构

### 3.1 已完成的第一步

- 新增 `cpu_retire_pkg.sv`，CPU 内部使用统一 `retire_bundle_t` 表示两槽退休。
- 新增 `retire_protocol.hpp`，C++ 侧验证退休包结构。
- DPI 从“每退休一条调用一次”改成“每周期提交一个双槽退休包”。
- 当前顺序核接入 lane0，lane1 保持无效，作为兼容基线。
- Spike 按 lane0、lane1 的架构年龄顺序执行。
- 新增退休宽度统计：空退休周期、单退休周期、双退休周期。
- 新增协议单测和 `make ooo_smoke`。
- 删除仅用于观察旧固定流水级的未使用 PC/valid 别名。
- 删除 RTL 中重复的逐条 TRAP/Retirement/Commit 打印；需要逐条记录时统一使用 C++ 的 `+trace`，避免一条退休产生多份日志。
- 完整 rv32ui 基线发现非对齐访存缺少精确异常，已在 EX2 地址形成处补上 load/store address-misaligned trap，并新增 `t09_misaligned_mem` 定向测试检查 mcause、mtval 和 mret 返回。
- `rv32ui-p-fence_i` 仍暴露自修改代码与取指存储体系不一致；它和
  `rv32ui-p-ma_data` 已从当前启用回归集排除。它们仍分别归入阶段 B 的
  ICache/FENCE.I 一致性和异常运行环境工作，在修复前不得宣称对应能力受支持。

### 3.2 应保留的功能

- Spike 的 PC、指令和 GPR 写回差分；
- 最近 N 条退休历史；
- 失败即停和明确的非零退出码；
- `+no_difftest` 板级 MMIO trace；
- `+no_wave` 默认无波形、按需开波形；
- 普通 C 测试、rv32ui、CSR 专项测试；
- 官方程序的 core-diff 与 board-trace 两种模式。

### 3.3 应删除或隔离的旧功能

以下内容不能继续作为乱序核正确性的核心判断，应在对应新模块接入后删除或移到可选性能监视器：

- 依赖 ID/EX、EX1/EX2 固定级名的 RAW stall 统计；
- 依赖单流水线 MEM/WB 信号的提交计数；
- 直接从执行阶段判断“提交”的调试打印；
- 用流水级 PC 推断程序顺序；
- 默认逐条打印和默认 VCD；
- 与某个测试镜像地址硬编码耦合的退出逻辑，应逐步改为签名/测试协议；
- 重复的旧数据集参数别名，在迁移脚本完成后统一命名。

分支预测、Cache、IQ、ROB、LSQ 性能统计可以保留，但必须成为旁路观察器，不能参与 PASS/FAIL。

## 4. CPU 修改阶段

### 阶段 A：冻结顺序核基线

完成条件：

- `make test_retire_protocol`
- `make ooo_smoke`
- C 测试代表集、rv32ui 代表集和 CSR 全集通过；
- 保存提交数、周期数和首个失败上下文格式。

禁止在本阶段改变 ISA 行为。

当前进度：

- 已有固定五项 `make perf_baseline`；
- 已保存 direct-JAL 修改前/后数据；
- 双取指/双译码观察基线为 87880 cycles / 79206 commits / weighted IPC
  0.901297；terminal retirement 后当前值为 87885 / 79206 / 0.901246；
- L0 load probe 已能消费EX2/EXMEM/WB最新已就绪基址，未就绪生产者保持阻塞；
- Yosys/sv2v 综合入口已建立，最终早期地址结构为EX2独立、EXMEM/WB共享
  加法器；全核Xilinx-7 estimated LCs为7685，真实Fmax仍待Vivado；
- rv32ui 当前启用 40 项且 40/40 通过；另有 2 项因功能/环境未实现而排除；
- 16 项 ROB、模块定向测试和全构建活动接入已完成；
- 当前 token 已携带 tag，ID 分配、普通 WB completion、分支恢复、年龄退休
  对照及 GPR/CSR/trap/MRET/IRQ/外部双槽提交已打通；
- 统一验证平台 full profile 当前78/78（新增dual_fetch与pair_decode定向门禁）。

### 阶段 B：双宽前端，但仍单发射、顺序退休

修改：

- ICache/取指接口一次返回 64 bit，并处理跨行、重定向和第二槽无效；
- IF queue 保存 PC、指令、预测信息和有效位；
- 双译码，先做同包依赖检测；
- 后端仍只接受一条，用于先验证前端取指顺序。

测试：

- 顺序 PC、taken branch 位于 lane0/lane1、跨 Cache line；
- slot0 跳转时 slot1 必须被杀死；
- 自修改代码不在当前支持范围内，先明确禁用。

当前进度（2026-08-01）：

- 已实现 `PC/PC+4` 两个IROM读口、slot0/slot1 direct-JAL与BTB L0/L1查询；
- 已实现固定两项main/skid IF queue，一次入队1/2条、每拍向活动后端出队1条；
- slot0 taken杀slot1，slot1仅在slot0顺序时控制下一组PC；L1可以修正
  main/skid并只清除更年轻项；
- IF queue已同时暴露两项；`cpu_pair_decode`对lane1并行译码，并输出同包
  RAW/WAW、lane0控制屏障、串行化和独立双ALU候选；lane1仍不dispatch；
- `make test_dual_fetch`、`make test_pair_decode`与full 78/78通过，FETCH-STATS证明五项slot1/group为
  92.601006%；五项周期88221→87880；
- 五项观察42251个相邻对，当前极保守双ALU候选仅64（0.151476%），证明只靠
  相邻无依赖双发射利用率不足，后续仍需要rename/IQ窗口；
- 阶段B的当前IROM功能边界已完成，但真正ICache的64-bit/跨行取指仍未实现；
  尚无第二组寄存器读取、双ROB分配或双dispatch，不能写成双发射。

### 阶段 C：ROB 与精确退休骨架（进行中）

建议先实现 16 项 ROB，字段至少包括：

- valid、sequence/ROB index、PC、instruction；
- rd、old physical rd、new physical rd；
- ready、result；
- branch metadata；
- exception valid/cause/tval；
- store/CSR/MMIO 标记。

此阶段仍可顺序执行，但所有 GPR 写回、异常和重定向必须从 ROB 退休端发生。先打通真正的 lane0/lane1，再做乱序调度。

已完成的独立模块：

- `cpu_rob_pkg.sv` 使用本项目命名定义分配、完成和退休 bundle；
- `rob.sv` 实现 16 项、双分配、双完成、双退休；
- 选择性恢复保留 recovery tag 及更老项；
- exception/MRET terminal retirement 清除更年轻项；
- 每槽 8 位 generation 与 4 位 slot 组成 tag，迟到完成失配即拒绝；
- 满队列支持同周期退二进二；
- `make test_rob` 覆盖环形跨界和上述协议。

已完成的整核接入：

- 当前 ID/EX、EX1/EX2、EX/MEM、MEM/WB token 已携带 `rob_tag`；
- 所有构建中 ID 实际发射时单条分配，普通 WB 按 tag 写 completion；
- branch mispredict 按 resolving branch tag 做 selective recovery；
- ROB 年龄退休结果与旧 WB 保存的期望逐字段比较，支持恢复积压后的 lane1；
- 修复了 head=15、recover=1 的环形距离扩位错误，并增加精确回归；
- ROB accepted retirement 驱动 GPR lane0/lane1、CSR、`minstret`、
  trap/MRET/IRQ 和对外 DPI/Spike；pipeline 已观察到11个真实双退休周期；
- IRQ pending 只接受最老 head 后清窗；旧第三 GPR 写口恒无效；lane0 CSR
  独占单口 CSR commit，年轻项延后一拍；
- capacity/offer/fire、flush 保留老 ready、重复完成和 x0 归一均有模块测试。

尚未完成：

- store/MMIO 仍由旧 MEM 顺序边界产生副作用，尚无 commit buffer/SQ；
- 活动双 allocation、第二组操作数、rename/PRF 和双执行尚未接入；
- CSR/IRQ 相邻边界在双dispatch后还需扩大压力覆盖。

完成条件：

- ROB 可同周期分配两项、退休两项；
- wrap-around、满/空、只剩一个空位测试通过；
- lane hole 和 older-trap/younger-retire 会被验证平台立即报错；
- Spike 双退休差分通过（terminal 迁移已满足；双dispatch后需再次扩大覆盖）。

### 阶段 D：重命名

建议：

- 32 个架构寄存器；
- 48 或 64 个物理寄存器；
- RAT + retirement map table；
- free list 每周期最多分配/回收两个物理寄存器；
- x0 不分配物理寄存器；
- 分支恢复先采用 ROB walk，正确后再优化 checkpoint。

关键测试：

- 同包 RAW、WAW；
- 多级 WAW 后误预测恢复；
- free-list wrap-around；
- 两条同周期退休并回收两个旧物理寄存器。

### 阶段 E：保守乱序整数后端

先只开放无副作用整数指令乱序：

- 1 个整数 IQ；
- 两个 ALU 发射端口；
- MUL/DIV 先限制为单在途或独立保留站；
- CDB/结果回写允许同周期两个结果；
- 唤醒使用物理寄存器 ready bit。

暂时串行化：

- load/store；
- CSR、ecall、mret；
- fence；
- MMIO；
- 会触发异常的复杂操作。

验证重点是：完成可以乱序，但退休和 Spike 观察顺序始终正确。

### 阶段 F：LSQ 和内存乱序

建议按风险递增：

1. store 全部在 ROB 头提交；
2. load 仅越过已知地址且无冲突的旧 store；
3. 实现 store-to-load forwarding；
4. 再考虑 load replay。

MMIO 必须强序：到 ROB 头才允许发起，且一次只允许一个外设事务。异常 load/store 不能产生部分副作用。

### 阶段 G：CSR、异常、中断和恢复

- CSR 指令在 ROB 头执行或提交；
- 同周期双退休遇到 lane0 trap 时禁止 lane1；
- lane1 trap 时允许 lane0 正常退休，然后从 lane1 精确陷入；
- 中断只在退休边界采样；
- `mepc` 是最老未退休指令 PC；
- 清空 ROB/IQ/LSQ、恢复 RAT/free list 后再取 trap target。

### 阶段 H：性能与 FPGA

- 提升真实双发射覆盖率；
- 分析 `RETIRE-STATS` 中 dual cycle rate；
- 恢复/新增 ROB full、IQ full、LSQ full、rename stall、分支恢复代价统计；
- 跑完整 C/rv32ui/CSR/CoreMark；
- 跑官方 v2 core diff；
- 跑官方 v2 real-MMIO trace；
- 综合、时序、板上 LED/SEG/CNT 验证。

## 5. 推荐目录演进

```text
rtl/
  frontend/        双宽取指、预测、IF queue
  rename/          RAT、free list、物理寄存器堆
  ooo/             ROB、IQ、wake-up/select、恢复控制
  execute/         ALU0、ALU1、MUL、DIV
  lsu/             LSQ、DCache、MMIO 排序
  commit/          双退休、CSR、异常和中断
sim/
  retire_protocol.hpp
  reference/       Spike 适配器
  monitors/        可选性能统计
tests/
  protocol/        退休包与 ROB 单元测试
  directed/        同包依赖、恢复、LSQ、异常测试
```

目录不要求一次搬完。只有当模块边界稳定并且回归通过时才移动文件。

## 6. 每次提交的最小验证矩阵

| 修改范围 | 必跑 |
|---|---|
| 验证协议/C++ | `make test_retire_protocol`、`make ooo_smoke` |
| 前端/预测 | branch、pipeline、rv32ui 分支类 |
| ROB/重命名/IQ | `ooo_smoke`、C 代表集、rv32ui 全集 |
| CSR/异常/恢复 | 上述项目 + `make run_csr` |
| LSU/Cache/MMIO | memstress、memcpy、DCache 单测、core diff、board trace |
| 发布/上板前 | 完整 regression、CoreMark、官方 v2 两模式、综合与时序 |

## 7. 当前下一步

本路线已由用户在2026-08-02停止，只保留双取指、lane1译码观察和两槽年龄退休
这些已经实现且仍有用的基础；不得继续增加双ROB allocation、双rename、双
dispatch或双issue。活动主线见 `ooo_single_issue_plan.md`。

单发射当前稳定点为94300 cycles / 79206 commits / IPC 0.839936；DCache load
返回已携带发起ROB generation tag。两种IQ原型因性能回退和load数据错误已
删除，不能借旧双发射路线重新接回。下一步见单发射路线的tagged load
  completion/replay、LSQ与单宽RAT/PRF/IQ；当前v2为472692801 cycles /
  380344568 commits / IPC 0.804634。全部功能闭环后再统一做
Yosys/Vivado时序和面积优化。2026-08-02单项pending-load完成槽只属于新的
乱序单发射主线；随后加入的ROB live-tag查询与被杀响应tombstone也只服务单发射
主线。miss detach收益门禁同样没有增加双发射结构，本文件无新的双发射架构变化。
