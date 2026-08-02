# MyCPU AI 接手说明

本文件面向后续接手仓库的 AI。开始工作前必须同时阅读根目录
`AGENTS.md`、本文件以及 `docs/` 下的长期维护文档。`AGENTS.md`
保存平台和板级约束，本文件保存当前任务方向、协作纪律和交接状态。

## 1. 项目目标

这是一个面向 FPGA 的 RISC-V CPU/SoC 项目。当前可验证基线为：

- ISA：RV32IM_Zicsr；
- `FENCE`/`FENCE.I` 当前作为合法 no-op 兼容；
- 六级、双取指、双槽译码观察/单dispatch/单发射、顺序执行；GPR、CSR、
  trap、MRET、interrupt、`minstret`、store/MMIO 和对外 DPI/Spike 都受
  accepted ROB head 年龄边界控制；
- Verilator + Spike 做架构级差分；
- RTL-only CSR/cache/trap 定向测试；
- 真实 MMIO trace 验证 LED、SEG、CNT、SW、KEY；
- 最终需要在 FPGA 上验证官方 irom-v2 程序。

当前主线任务是把基线逐步改造成乱序单发射 CPU，并同步维护验证平台。
不得把路线图中的 RAT、物理寄存器、IQ、LSQ 或乱序执行写成已经实现的功能；
16项ROB与双退休接口已经实现，但活动dispatch/issue仍单宽顺序。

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
- 当前对外 DPI/Spike 退休包直接来自 ROB accepted retirement；即使活动后端
  单dispatch，恢复积压后也已观察到真实 lane1 双退休；
- Spike 每周期接收退休 bundle，并严格按 lane0、lane1 年龄顺序执行；
- 已有退休协议单测与 `make ooo_smoke`；
- 当前乱序单发射路线见 `docs/ooo_single_issue_plan.md`；旧
  `docs/ooo_dual_issue_plan.md` 只保留历史，不再扩展双dispatch/双issue；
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
- 已完成阶段B的双取指/IF队列半段：CPU同时输出`PC/PC+4`并读取两个IROM
  bank，slot0/slot1各自做direct-JAL与BTB L0/L1查询；固定两项main/skid
  队列一次接收1/2条、每拍向单译码后端送1条，slot0 taken杀slot1，L1可
  修正非队首项并只清年轻项；`make test_dual_fetch`已加入smoke/full；
- 双取指、双译码观察基线为87880 cycles / 79206 commits / IPC 0.901297，
  相对88221单取指基线周期减少0.386529%；terminal retirement 迁移后为
  87885 / 79206 / 0.901246，只在五个程序退出边界合计增加5周期；
  FETCH-STATS五项slot1/group为92.601006%；
- IF队列现已同时导出lane0/lane1，`cpu_pair_decode.sv`复用项目decoder形成
  lane1 metadata及同包RAW/WAW、lane0控制屏障、串行化和保守双ALU候选；
  `make test_pair_decode`已加入smoke/full；新增DCache/MEM门禁后当前full为79/79；
- lane1目前不分配ROB、不读第二组操作数、不进入ID/EX、不执行。双取指只作为
  前端缓冲保留；后续按单宽 RAT/free-list/PRF、单dispatch、IQ单选择口、LSQ
  的顺序推进，不增加第二执行发射口；
- 用户要求先完成双宽/乱序功能，再统一做Yosys/Vivado时序优化。本阶段不要
  因反复综合打断功能推进，但每轮仍需记录Fmax/面积风险；当前双取指收益只
  能容忍约0.386529%的Fmax下降，不能宣称板级IPS已经提高；
- 已实现独立的 16 项 `rob.sv` 骨架与 `cpu_rob_pkg.sv`，支持双分配、
  双完成、双退休、选择性恢复、异常/MRET 精确清空和每槽代际标签；
  `make test_rob` 已通过；
- 当前顺序流水 token 已携带 `rob_tag`，`myCPU.sv` 在所有构建中例化 ROB：
  ID 实际发射时单条分配、WB 仅按 tag 报告完成、分支误预测按 resolving tag
  选择性恢复；ROB accepted retirement 已接管 GPR、CSR、trap/MRET/IRQ、
  `minstret` 和对外双槽退休包；
- `myCPU.sv` 已完成第一轮结构封装，顶层保留流水级和相邻握手；重定向、
  CSR/trap/interrupt、ROB退休/GPR提交、DPI/统计/断言分别由
  `cpu_redirect_ctrl.sv`、`cpu_privileged_ctrl.sv`、`cpu_retire_ctrl.sv`、
  `cpu_verification_monitor.sv` 承担；早期DCache探测与store覆盖状态由
  `cpu_early_dcache_ctrl.sv`承担。后续不要把这些逻辑重新散回顶层；
- IRQ 只在接受最老 ROB head 后清窗；旧寄存器堆第三写口兼容接口已恒置无效。
  CSR 单口写要求 lane0 CSR 独占该拍退休；同步异常不计 `minstret`，MRET 和
  IRQ 前的普通指令直接由 accepted retirement 正常计数；
- store 流水阶段只生成地址/数据/byte-enable metadata；无异常 ROB head 通过
  tag 向 MEM sink 发出一次 DCache/MMIO 副作用，异常 store 无需 memory ack
  即可终止退休。连续 store 用 done tag 区分，不能复用上一条确认；
- 独立LSQ尚未实现，但ROB load query已按年龄/地址/byte-enable放行已知非别名
  cacheable store，并对完整覆盖做oldest→youngest字节合并转发；unknown地址、
  MMIO/uncached和partial overlap仍等待。early L0数据与store epoch在EX1同拍
  锁存，跨store commit的旧快照在MEM重放；
- ROB GPR operand query 返回最年轻 live writer 的generation tag/ready/value；
  pending不再阻塞ID dispatch，consumer携带精确tag到EX1等待。CSR另有按当前
  CSR tag和12位地址限定的年龄查询，只接受更老、已完成、确实写同地址的项，
  防止写已离开MEM/WB但尚未退休时年轻CSR读取旧架构值；
- 已完成验证平台首轮统一：
  - `regression/config/suites.json` 是唯一 profile/suite 清单；
  - `run_regression.py` 是唯一编排器，prepare 每轮去重；
  - `executor.py` 全流扫描、有界 tail、进程组 timeout；
  - 结果统一覆盖写入 `regression/reports/current/`；
  - CSR 使用退休签名立即结束，当前 11/11；
  - full regression 当前 79/79，RV32UI 40/40，CSR 13/13，性能 5/5；
- 用户决定放弃乱序双发射，改做乱序单发射；仍以IPS为第一目标，一次验证一个
  主要假设，不能跳步照搬外部CPU结构。
- 乱序单发射阶段0已完成：ID/EX源携带youngest ROB producer generation
  tag/ready，EX1按精确tag读取EX2、EX/MEM或ROB结果；阻塞token会保存已返回
  值，全局ID pending stall已删除。L0 load值在唤醒consumer前必须通过
  older-store和store-epoch门禁，MEM正式replay响应优先于旧early bypass；
- 阶段0.6稳定五项为94290 cycles / 79206 commits / IPC 0.840025；阶段0.9
  当前活动RTL为94300 / 79206 / 0.839936，performance 5/5、full 79/79。
  miss只在注册EX2已有年轻非Load token时detach。相对126393/0.626664基线仍减少25.39%。该结果包含更老
  store 元数据提前写 ROB、store 提交拍并行主阵列 load probe、消歧与完整字节
  转发；仍未达到 IPC 0.9；
- 本阶段修复了DCache `S_RESP`假ready：该状态以前会让ROB-head store在没有
  `store_fire`时错误退休。已接受load response现在优先完成，store在idle重试；
  main DCache异步阵列hit改为请求拍返回，miss/refill仍注册返回。该组合快路
  有Fmax风险，功能完成后必须综合评估；
- DCache 请求/响应现携带12位 ROB generation tag；miss 会锁存发起tag，返回
  在背压和输入切换期间保持原tag。MEM已有一个pending-load完成槽：接受冷miss
  后保存原token metadata/tag并释放EX/MEM，年轻非访存token可先通过，旧Load
  随后按tag进入MEM/WB。当前仍没有IQ、通用完成队列或独立LSQ；第二个Load在
  pending/refill期间保守等待。pending tag持续查询ROB，分支恢复、flush或终止
  退休杀死该tag后，槽保留tombstone并吞掉匹配迟到响应，不产生MEM/WB结果；
- 已否决同周期 store sink ack：五项只能从94290改善到94169（IPC 0.841105），
  却在完整回归暴露重复WB完成/退休窗口；现恢复请求fire后下一拍寄存done tag，
  lane0 store退休拍不顺带退休lane1；
- 已试验并删除两个IQ原型：16项全指令IQ即使加入MEM精确唤醒也只有
  IPC 0.769122且divtest错误；零延迟旁路窗口只有0.572656且linkedlist错误。
  根因是旧load返回/L0路径隐含“MEM中只有当前年龄token”。在tagged response
  基础上已建立单项按tag完成与恢复后失效响应丢弃；下一步接只缓存blocked
  token且保留direct path的最小等待窗口；
- 已否决无独立LSQ的committed-store buffer：store提前离开ROB后，现有年龄查询
  和L0 store forwarding失去该元数据，导致性能退化及divtest/linkedlist错误；
  原型已回退，活动store仍在sink fire后下一拍用done tag确认退休；
- 已否决“pending producer tag仍在ID/EX、EX2或EX/MEM就放行”的近似方案：
  performance仅pipeline通过，其余4项失败并已回退；现已改成consumer携带
  精确源tag/ready且在EX1查询，不能重新退回流水级存在性近似。
- 2026-08-02 `make run_core_diff` 的 CSR 失配已修复：完整长测在
  560390643 cycles / 380344568 commits 到达 `0x80000014/0x0000006f`，
  CSR 13/13、full 79/79。修复细节见
  `CPU_DESIGN_DECISIONS.md` ADR-022；不要改成所有CSR等待退休的全局串行。
- 阶段0.6 tagged response基线为469043184 / 380344568 / IPC 0.810895；阶段0.8
  无条件detach为474670719 / 0.801281；当前阶段0.9收益门禁版本为472692801 /
  380344568 / 0.804634并Spike PASS。虽追回1977918 cycles，仍落后基线0.778%；
- 阶段0.8已完成pending Load exact-generation live-tag查询和tombstone迟到响应
  丢弃；阶段0.9增加有年轻非Load才detach。`test_rob`、`test_dcache`、性能5/5、
  full 79/79和v2 Spike均通过。下一步是仅缓存blocked token、保留direct path
  的最小等待窗口，目标IPC 0.9尚未达到。
- 已否决refill期间只按相同16B line阻塞L0：该方案使linkedlist在1943 commits
  失败。活动RTL仍在整个refill busy期间禁止年轻L0快照，后续须用显式epoch或
  L0索引一致性协议解决，不能再次只做line地址比较。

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
- `docs/ooo_single_issue_plan.md`：当前乱序单发射实施顺序；
- `docs/ooo_dual_issue_plan.md`：已停止扩展的历史路线。

其中流程或阶段变化时更新流程文档；出现架构取舍时新增 ADR；任何声称有
性能收益的 RTL 修改都必须更新性能日志。

## 4. 乱序单发射修改纪律

- 验证平台只观察架构退休，不把执行完成当成退休；
- 每拍最多rename/dispatch/issue一条；保留的退休lane0永远比lane1老，禁止lane hole；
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

- 当前 CPU 已双取指并具有lane1组合译码/同包分类，但仍是单dispatch/单发射
  顺序执行；ROB可能同拍接受两项退休，但这不代表dispatch或执行已经乱序；
- store/MMIO 已由 ROB-head tagged sink 精确发出，但没有LSQ、地址消歧和
  store-to-load forwarding，因此尚不能开放投机 LSU；
- 寄存器堆兼容第三写口已恒置无效但端口尚未物理删除；后续改成单宽rename的
  PRF，并为多周期单元返回设计完成仲裁；按用户要求暂不做FPGA Fmax/PPA门禁；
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
- 两个IROM实例当前通过复制镜像提供两个读口；器件原生双读/宽读、真正ICache
  以及跨行取指尚未实现，留到双宽功能稳定后统一优化；
- `sim_main.cpp` 已拆出 `SimConfig` 和纯 signature helper，但仍承担 driver、
  Spike、checker、stats 和大部分 verdict；后续如拆分必须保持 6 个 DPI ABI
  和 marker 文本稳定。

## 7. 修改前后的基本检查

- 先查看工作区状态，保留用户已有修改；
- 搜索新增/删除功能的全部 RTL、仿真、测试、Makefile 和文档引用；
- 构建失败时先区分代码错误和工具链/环境错误；
- 测试结果必须写入 `docs/TASK_CHANGELOG.md`，不得只在对话中报告；
- 交付前检查残留引用、编译告警、diff whitespace 和三份文档同步情况。
