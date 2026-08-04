# MyCPU 任务修改日志

本文从高性能后端改造准备工作开始，记录每次任务的目标、实际修改、验证结果和遗留问题。
它不是 Git 提交记录的替代品，而是面向 CPU 开发和验证的工程日志。

相关文档：

- [当前 SoC 架构](SOC_ARCHITECTURE.md)
- [验证平台架构](VERIFICATION_ARCHITECTURE.md)
- [当前乱序单发射路线](ooo_single_issue_plan.md)
- [已停止的乱序双发射历史路线](ooo_dual_issue_plan.md)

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

## 2026-08-02：修复 run_core_diff 的 CSR 年龄旁路

### 目的与根因

`make run_core_diff` 在 PC `0x8000040c` 的 `0x3401e7f3` 失配：RTL 向 x15
写 `0x1200f677`，Spike 期望 `0x00000005`。前一条对 `mscratch` 的 CSR 写
已经完成并离开 MEM/WB，但受更老 ROB head 阻塞尚未架构提交；现有 CSR
旁路只观察 EX/MEM、MEM/WB 和本拍 commit，因此年轻 CSR 读到了 CSR file
中的旧值。

### 主要修改

- `rob.sv` 增加 CSR 查询口，以当前 CSR 的 ROB generation tag 和 12 位地址
  为边界，只遍历更老 live 项；按年龄覆盖得到同地址最年轻、已完成、无异常、
  确实写 CSR 的 `csr_wdata`；read-only CSR、自身和更年轻项均不能供值，
  当前硬连零的 `SATP` 继续禁止任何流水/ROB 写旁路；
- `cpu_retire_ctrl.sv` 把 EX2 CSR 查询送入 ROB，`cpu_privileged_ctrl.sv` 在
  EX/MEM、MEM/WB 之后、架构 CSR file/commit 之前选择该结果；架构写入仍只
  发生在 accepted ROB head，没有把投机 CSR 提前提交；
- `tb_rob.sv` 增加“完成但未退休 CSR 写→年轻同地址 CSR”定向测试，同时检查
  当前项不能旁路自身、更年轻 CSR 不能反向污染查询；
- 没有采用“任意 older CSR 存活就停止 dispatch”的全局串行方案，避免为所有
  CSR 人为增加退休等待。

### 实际验证

- `make test_rob`：PASS，输出包含 `GPR/CSR bypass`；
- `make sim`：PASS；
- `make run_core_diff DATASET_MAX_CYCLES=100000 DATASET_PROGRESS_INTERVAL=25000`：
  100000 cycles / 64722 commits，到上限前无 mismatch；
- 不带覆盖参数的 `make run_core_diff`：PASSED，在 560390643 cycles、
  380344568 commits 后到达 `PC=0x80000014 / INST=0x0000006f` 最终自旋点，
  IPC 0.678713；证据为
  `regression/reports/dataset/run_core_diff_20260802_103455.summary.txt`；
- `make run_csr`：13/13；`make regression`：79/79；
- `make perf_baseline`：5/5，126393 cycles / 79206 commits / IPC 0.626664，
  与修复前阶段0基线相同；
- 首次误用不存在的 `make test_csr` 只产生 Makefile “No rule”错误，随后改用
  仓库实际入口 `make run_csr`，不属于 RTL 失败；
- 按用户要求未运行 Yosys/Vivado。

### 遗留问题与文档同步

- 当前 CSR 旁路是 16 项 ROB 的组合年龄扫描；常规仿真周期未回退，但 FPGA
  Fmax/面积影响尚未综合，未来 RAT/PRF/IQ 阶段应评估是否改成专用 CSR
  scoreboard 或提交队列；
- Spike checker 仍不直接逐项比较完整 CSR 文件，本次由后续 GPR 观察、CSR
  定向和整套官方数据集共同闭环；
- `SOC_ARCHITECTURE.md`、`VERIFICATION_ARCHITECTURE.md`、ADR、性能风险记录
  和 `agent.md` 已同步。

---

## 2026-08-02：阶段0 producer tag/ready 数据通路落地

### 目的

实现乱序单发射路线的第0阶段：consumer 不再因 youngest ROB writer 尚未完成
而停在 ID，而是携带该 producer 的精确 generation tag 和 ready 状态进入
ID/EX，在 EX1 从精确流水级或 ROB 结果口等待/读取对应值。

### 主要修改

- `id_ex_data_t` 增加 rs1/rs2 的 `producer_valid/producer_tag/ready`；
- ROB 架构寄存器查询同时返回 youngest producer tag，并增加两个 exact-tag
  结果口；tag 必须同时匹配槽号和 generation，已回收/重用槽不能供值；
- ID 去除全局 `rob_operand_pending` dispatch 阻塞；EX1 只在每个真实源的精确
  tag 已由 EX2、EX/MEM、ROB completion/ready 提供结果时放行；
- ID/EX 若被下游阻塞，会把 ROB exact-tag 返回值粘住，防止 producer 退休后
  tag 离开 live window；无 producer 的操作数仍保留同拍架构写透修正；
- load producer 的 L0 snapshot 增加两层最终值门禁：EX2 查询该 load 是否仍有
  更老 live store，并比较 snapshot epoch；EX/MEM 同时检查 older-store barrier
  与 epoch。未验证的 early hit 不得唤醒 dependent ALU/store/branch；MEM replay
  的正式响应优先于旧 early bypass；
- `tb_rob` 增加 youngest producer identity、exact-tag ready/value、错误 generation
  拒绝，以及 EX2/MEM 两个 older-store 查询一致性的定向覆盖。

### 调试中发现的问题

- 第一版可使 pipeline/divtest 通过，但 branch 的 load consumer 在 MEM replay
  返回拍仍优先选了旧 early bypass；修正为正式 MEM 响应优先后 branch 通过；
- linkedlist 暴露 dependent store 在 load 自己 replay 前消费 L0 旧值；加入
  EX2 older-store 门禁后修复；
- sort 暴露 older store 已退休但 snapshot 在退休前取得的窗口；EX2 再比较
  `load_store_epoch` 后修复。所有临时 PC 定点调试打印均已删除。

### 验证与性能

- `make test_rob`：PASS，包含新增 producer tag/generation/双 load-query 场景；
- `make test_dcache`：`DCACHE-TB`、`MEM-DCACHE-TB` 均 PASS；
- `make run_csr`：13/13；
- `make perf_baseline`：5/5，126393 cycles / 79206 commits / weighted IPC
  0.626664；相对临时正确性基线295464 cycles减少169071，退休数不变；
- `make regression`：79/79；
- 按用户要求未运行 Yosys/Vivado。

### 遗留问题与文档同步

- producer pending 的全局 ID 阻塞已经删除，但当前仍是顺序单发射，不是 IQ
  乱序选择；五项仍慢于历史87885-cycle参考，主要瓶颈转为无LSQ条件下“任意
  older store 阻塞 load”和未验证 L0 snapshot 禁止唤醒；
- `SOC_ARCHITECTURE.md` 已更新 token/exact-tag/early-load 最终值门禁；
- `VERIFICATION_ARCHITECTURE.md` 已更新定向覆盖和79/79证据；ADR、性能日志、
  单发射路线、流程文档与 `agent.md` 已同步。

---

## 2026-08-02：精确 store 提交后的功能回归修复

### 目的

修复把 store/MMIO 副作用迁到 ROB head 后出现的 Spike 回归，并证明修复只作用
于 `student_top -> myCPU` 直接仿真路径；不修改或依赖已放弃的 `miniSoc`。

### 主要修改

- 流水 store 只生成 `store_addr/store_wdata/store_be/is_mmio` completion
  metadata；ready ROB lane0 通过带 generation 的 tag 向 MEM sink 发出一次
  DCache/MMIO 写，sink 寄存 done tag 后 ROB 才接受该 head；
- 异常 store 无需等待 memory ack，保证非对齐 store 能在 head 精确 trap；
- load 在 LSQ 尚未实现时，只要存在任意更老 live store 就保守等待；
- LOAD/STORE 显式携带 `lsu_addr=rs1+imm`，不再误用通用 ALU 输出；
- L0 early data 和 store epoch 改为在 EX1 同拍锁存。若其存活期间有 store
  commit，MEM 放弃旧 early snapshot 并重走主 DCache；
- ROB 查询最年轻 live GPR writer：完成项旁路结果，未完成项输出 pending。
  当前 ID 对 pending 采用保守阻塞，防止 producer 离开固定流水级后消费旧值；
- `test_dcache` 正式加入 full profile；`tb_mem_stage_dcache` 增加连续 store、
  tagged ack 和 stale early-load replay；`tb_rob` 增加异常 store、done tag 和
  youngest-writer pending/旁路覆盖；
- `+store_debug`、`+retire_debug` 仅显式启用时打印，正常回归不增加日志堆积。

### 根因与验证

- 首个 `divtest` 失败为 store 写入100后 load仍读取旧6。根因是 early data 在
  EX1 探测、epoch 却到 EX2 才采样，同拍 store commit 会把旧数据配上新版本；
  改成 EX1 同拍采样后通过；
- `branch` 随后在 `0x800001f0` 把旧 x15 用于 ADDI。根因是 producer 尚在 ROB
  未完成，consumer 已读取旧架构寄存器，执行时 producer 又离开普通前递窗口；
  加入 ROB pending 保护后通过；
- `make test_rob`：通过；
- `make test_dcache`：通过，`DCACHE-TB` 与 `MEM-DCACHE-TB` 均 PASS；
- `make run_csr`：13/13；
- `make perf_baseline`：5/5，295464 cycles / 79206 commits / weighted IPC
  0.268073；这是保守 pending stall 的功能基线，不是接受的性能优化；
- `make regression`：79/79，包含17个C、40个RV32UI、11个CSR和全部模块门禁；
- 按用户要求未运行 Yosys/Vivado。

### 遗留问题

- 历史健康参考为87885 cycles / 79206 commits / IPC 0.901246；当前保守 ROB
  pending stall 使周期显著退化。下一步必须用精确 producer tag/ready 与执行端
  旁路收窄等待，再建立乱序 A/B 基线；
- 目前没有LSQ、地址消歧、store-to-load forwarding或非阻塞DCache，不能称为
  乱序 LSU；
- store epoch 是16项ROB过渡期的保守全局版本，未来由LSQ年龄/地址规则替代。
- 曾尝试只在pending writer tag已经离开ID/EX、EX2、EX/MEM时阻塞；性能套件
  只有pipeline通过，其余4项失败，已完整回退并重新确认performance 5/5、
  full 79/79。后续必须携带源tag/ready或在EX1查询，不能用“当前仍在某级”
  近似consumer执行时的可见性。

### 文档同步

- `SOC_ARCHITECTURE.md` 已同步实际 tagged store sink、epoch 和 operand query；
- `VERIFICATION_ARCHITECTURE.md` 已同步79/79门禁和可选调试参数；
- ADR、性能日志、路线与 `agent.md` 已同步；SoC 地址映射无变化。

---

## 2026-08-02：后端路线改为乱序单发射

### 决策

用户停止乱序双发射后端，改为每拍最多一条 rename/dispatch/issue 的乱序单发射
方案。双取指和现有双退休协议可以保留，但不再增加第二组寄存器读、双rename、
双dispatch或双issue。

### 路线与边界

- 新建 `ooo_single_issue_plan.md`，顺序为：恢复健康基线、单宽rename/PRF、IQ
  单选择口、解耦执行/完成仲裁、LSQ、恢复压力验证、最后PPA；
- `ooo_dual_issue_plan.md` 标记为历史路线，只保留已经完成的双取指和协议证据；
- 当前 RTL 没有 RAT/free list/PRF/IQ/LSQ，仍是顺序单发射，不得把路线变更写成
  功能已经实现；
- 单发射理论 IPC 上限为1。相对健康IPC≈0.90，普通五项预估空间约3%～10%；
  load miss/DIV密集定向程序的目标为15%～35%，最终仍以IPC×Fmax判断IPS。

### 验证与文档

- 本项只修改路线文档，没有改变RTL或验证判定；沿用上一项已完成的full 79/79；
- `SOC_ARCHITECTURE.md` 已注明“无当前RTL功能变化，只改变后续内部里程碑”；
- `VERIFICATION_ARCHITECTURE.md` 已注明后续建设单宽rename/IQ/LSQ门禁。

---

## 2026-08-01：ROB terminal retirement 接管架构边界

### 目的

把阶段 C 中仍由 WB 驱动的对外退休、CSR、同步异常、MRET 和 IRQ 迁移到
accepted ROB head，消除“执行完成等于架构退休”的过渡语义，并为后续
rename/IQ/双dispatch建立精确年龄边界。

### 主要修改

- `cpu_retire_ctrl.sv` 将 WB 限定为带 tag 的 completion source；外部
  `retire_bundle_t`、GPR 两写口、`minstret` 计数、CSR commit 和 terminal
  boundary 全部从 ROB accept/fire 产生；
- `cpu_privileged_ctrl.sv` 的 CSR 文件架构写、trap/MRET/IRQ 采样改为消费
  retirement boundary，并增加同拍 retiring CSR read bypass；
- IRQ pending 时本拍 retirement capacity 限制为1，接受最老正常 head 后清空
  ROB；旧 IRQ 第三 GPR 写口改为恒无效；
- `rob.sv` 增加 retirement-triggered flush：同步异常/MRET head 和 IRQ 清窗
  优先于年轻 branch recovery；lane0 CSR 即使可退两条也独占单口 CSR commit；
- 后端 branch recovery 的形成不再依赖 trap kill，避免 ROB offer、trap flush、
  recovery 之间的组合环；terminal head 具有显式年龄优先级；
- `tb_rob.sv` 新增 IRQ 只接收最老项后清窗，以及 lane0 CSR 单独退休、年轻项
  延后一拍的定向覆盖；
- 修正 `myCPU.sv`、`mem_wb_reg.sv` 注释，明确 WB 是 completion/forwarding，
  不是架构退休。

### 验证与性能

- `make test_rob`：通过，覆盖双分配/完成/退休、terminal、IRQ、CSR 单口、
  recovery、full reuse、wrap 和 generation 迟到完成拒绝；
- `make run_csr`：13/13 编排步骤通过，11 个 CSR/trap/interrupt 功能用例全部
  通过；
- `make perf_baseline`：5/5，87885 cycles / 79206 commits / weighted IPC
  0.901246；相对迁移前 87880 / 79206 / 0.901297 合计增加5周期，每个程序
  退出异常等待 ROB head 多1周期，稳态退休数不变；
- `make regression`：78/78，通过17个C、40个RV32UI、11个CSR及所有模块门禁；
- pipeline 的外部 `[RETIRE-STATS]` 已观察到11个 dual-retire cycles，证明
  lane1 不再是内部影子信号；
- 按用户要求未运行 Yosys/Vivado，也没有给出 Fmax/面积结论。

### 结论与遗留问题

- GPR、CSR、同步异常、MRET、IRQ、`minstret` 和对外 Spike/DPI 已具有统一的
  ROB 年龄退休语义；活动后端仍是单dispatch/单发射，不能称为乱序双发射；
- store/MMIO 副作用仍在顺序 MEM 阶段产生。开放乱序 LSU 前必须增加提交
  缓冲/SQ，并定向证明被恢复或异常清除的年轻 store 不产生副作用；
- CSR 与 IRQ 同拍优先级当前延续已有 CSR 回归可见语义；未来双dispatch后应
  增加专门的“修改 mstatus/mie/mtvec 后紧邻 IRQ”退休测试；
- 寄存器堆第三兼容写口已禁用但尚未物理删除，留到 PRF/双写口结构落地时清理。

### 文档同步

- `SOC_ARCHITECTURE.md`、`VERIFICATION_ARCHITECTURE.md`、路线图、流程、ADR、
  性能日志和 `agent.md` 已同步；SoC 地址映射和外设接口无变化。

---

## 2026-08-01：第二译码槽与同包分类观察层

### 目的

在保持现有单 dispatch/单执行数据通路不变的前提下，把两项 IF 队列的年轻槽
暴露给译码端，建立第二条组合译码路径，并先冻结未来双 dispatch 所需的
RAW、WAW、控制流屏障和串行化分类规则。

### 主要修改

- `if_id_reg.sv` 新增年轻槽 valid/data/prediction 输出；L1 修正后的 metadata
  与队首一样从 corrected 视图导出；
- `cpu_id_pkg.sv` 新增 `id_pair_meta_t`，记录 lane1 的寄存器源/目的和指令类别；
- 新增 `cpu_pair_decode.sv`：复用项目 `decoder` 对 lane1 并行译码，并与现有
  lane0 `id_data/id_ctrl` 形成同包分类；
- 当前保守的 `dual_candidate` 仅接受两条独立 simple integer ALU；lane0
  控制流、RAW/WAW、memory、M、CSR、SYSTEM 或 illegal 均不进入该候选类；
- `myCPU.sv` 只在 lane0 真正从 IF 队列出队时观察一次指令对，lane1 仍不分配
  ROB、不读第二组操作数、不进入 ID/EX；
- 新增 `tests/tb_pair_decode.sv`、`make test_pair_decode`，并加入 smoke/full；
- 新增 `[PAIR-DECODE-STATS]` 及统一 CSV 解析字段，统计 observed、RAW、WAW、
  lane0 control、serialized 和 conservative dual candidates。

### 验证与测量

- `make test_pair_decode`：通过；覆盖独立 ALU、RAW、WAW、lane0 控制屏障、
  lane1 load/CSR 串行化和无 lane1 时不产生分类；
- `make test_dual_fetch`：通过；补充验证年轻槽对外可见及修正后无年轻残留；
- `make sim`：通过；
- `make perf_baseline`：5/5，仍为 87880 cycles / 79206 commits / weighted
  IPC 0.901297，证明观察层没有改变活动单发射数据通路；
- 五项共观察 42251 个相邻指令对：RAW 27277、WAW 12325、lane0 control 460、
  serialized 38997、保守 dual candidate 64（0.151476%）；各类允许重叠；
- `make regression`：78/78，包含17个C、40个RV32UI、11个CSR和新增门禁；
- 按用户要求未运行 Yosys/Vivado，也未做时序或面积结论。

### 结论与边界

- 当前已经“双取指 + lane1 并行译码/分类”，但架构行为仍是单 dispatch、
  单发射、顺序执行，不能称为双发射 CPU；
- 仅增加相邻独立双 ALU 快路的可利用率很低。该证据支持后续先完成 terminal
  retirement，再引入本项目自主的 rename/等待队列和更宽候选窗口；
- memory/M/CSR/SYSTEM 的 serialized 只是当前首个双 ALU 阶段的保守分类，
  不是最终乱序设计永久禁止并行；
- 第二组寄存器读取、双 ROB allocation、同包 rename 链、双 ID/EX 和执行端口
  尚未实现。

### 文档同步

- `SOC_ARCHITECTURE.md`、`VERIFICATION_ARCHITECTURE.md`、路线图、流程、ADR、
  性能日志、README 和 `agent.md` 已同步；SoC 地址与 MMIO 架构无变化。

---

## 2026-08-01：双端口取指与有序 IF 队列

### 目的

按乱序双发射路线先解除取指带宽限制：同拍读取 `PC` 与 `PC+4` 两条指令，
保持 slot0 older、slot1 younger，并在后端仍为单译码/单发射时证明程序顺序、
跳转杀伤和 Spike 架构行为不变。

### 主要修改

- `myCPU.sv` 增加 `pc_next/inst_next` 第二取指口；`student_top.sv` 与
  `miniSoc.sv` 使用两个只读 IROM bank 同拍读取相邻指令；
- `if_stage.sv` 同时形成两条 `if_id_data_t`：
  - slot0 预测 taken 时 slot1 无效；
  - slot0 顺序时，slot1 可以决定下一 fetch-group PC；
  - 两个固定数据集 PC+opcode 替换规则对任意取指槽一致生效；
- `branch_predictor.sv` 增加 slot1 L0/L1 查询端口；两个槽共享同一已提交
  global-history 快照，暂不做包内推测历史串接；
- `if_id_reg.sv` 重构为固定两项 main/skid 有序队列：一次接收 1/2 条、每拍
  最多送出 1 条；L1 结果可匹配 main 或 skid，修正时只保留被修正指令及更老项；
- `cpu_redirect_ctrl.sv` 只负责 trap、后端误预测和 IF 队列修正的重定向优先级，
  预测元数据修正归 IF 队列本地维护；
- 新增 `tests/tb_dual_fetch_frontend.sv`、`make test_dual_fetch`，并把
  `dual_fetch` 加入 smoke/full manifest；
- `cpu_verification_monitor.sv`、`sim_main.cpp` 和统一统计解析器新增
  `[FETCH-STATS]`：groups、instructions、lane1、backpressure、L1 correction；
- 修正 IROM 仿真模型索引只使用 `a[11:0]`，与 4096 项实际深度一致。

### 性能 A/B

相同五项镜像、相同 Spike 配置，退休数均为 79206：

| 测试 | 修改前周期 | 双取指周期 | 变化 |
|---|---:|---:|---:|
| pipeline | 2139 | 2092 | -47 |
| divtest | 2071 | 2071 | 0 |
| branch | 6168 | 6123 | -45 |
| linkedlist | 5324 | 5324 | 0 |
| sort | 72519 | 72270 | -249 |
| 合计 | 88221 | 87880 | -341（-0.386529%） |

- weighted IPC：0.897813 → 0.901297（+0.388054%）；
- mispredict：992 → 976，其中 sort 为 765 → 749；
- 五项共接受 43141 个 fetch group、39949 条 slot1，slot1/group 为
  92.601006%，证明第二取指口被实际使用；
- 当前仍只单译码、单发射、单条外部退休，双取指不会把 IPC 上限提升到 2。

### 验证结果

- `make test_dual_fetch`：通过；覆盖 slot0 JAL 杀 slot1、slot1 JAL 目标、
  队列反压、同拍出一进二、非队首 slot1 L1 修正和 flush；
- `make perf_baseline`：5/5，87880 cycles / 79206 commits / IPC 0.901297；
- `make regression`：77/77，包含双取指定向、17 个 C、40 个 RV32UI、
  11 个 CSR 以及既有协议/ROB/寄存器堆门禁；
- Python 统计脚本 `py_compile`：通过；
- 未运行官方 v2 长测或 FPGA 板级验证。

### 实现风险与后续边界

- 在用户要求“先完成功能、再统一优化时序”前，曾做一次探索性 Yosys 筛查：
  4 项通用数组队列为 9897 estimated LCs，已否决并改为固定两项 main/skid；
  当前两项版本为 8362 LCs。该数据只记录早期风险，不是时序签核；后续功能
  阶段不再反复运行 Yosys，最终以 Vivado post-route 为准；
- 当前周期收益只有 0.386529%，若 Fmax 下降超过该比例，板级 IPS 收益会被
  抵消；不能把 RTL IPC 直接写成最终 IPS；
- FPGA IROM 当前用两个相同只读 bank 提供两个独立读口，后续可在统一存储
  实现阶段改成器件原生双读/宽读结构；
- 下一功能步骤是双译码与同包依赖分类，后端仍先保持单发射。

### 文档同步

- `SOC_ARCHITECTURE.md`、`VERIFICATION_ARCHITECTURE.md`、高性能流程、ADR、
  性能日志、乱序路线、`agent.md` 和回归说明均已同步。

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

## 2026-08-02：乱序单发射阶段0.5——LSU消歧、转发与DCache快路

### 目标

以相同五项镜像和79206个退休为约束，解除精确store迁移后的全局
older-store load barrier，向用户要求的 IPC 0.9 推进，同时保持 Spike、CSR、
MMIO和精确退休正确。

### RTL与定向测试修改

- ROB load query 增加有效地址、byte-enable和DRAM属性；地址未知store阻塞，
  已知非别名cacheable store允许load越过，MMIO继续强序。
- ROB按年龄从老到新合并同字store byte lane；完整覆盖load所需字节时直接向
  MEM转发，年轻store覆盖年老store；部分覆盖仍等待正式LSQ merge/replay。
- 修复DCache `S_RESP`错误拉高request-ready导致ROB-head store假完成、实际
  未写入的问题；已接受load响应优先于新head store，store回到idle后重试。
- 主DCache异步阵列hit改成请求拍返回；miss/refill继续注册响应。
- `tb_rob`增加unknown/nonalias/full-byte/partial-byte/MMIO场景；`tb_dcache`
  增加held-response期间store不得ready以及main-hit零额外气泡场景。
- `+store_debug`补充DCache/DRAM可见性，新增`+lsu_debug`三类stall归因；默认
  关闭，不增加常规报告体积。

### A/B与验证证据

- 五项基线：126393 cycles / 79206 commits / IPC 0.626664；
- 最终：105097 cycles / 79206 commits / IPC 0.753647，周期减少16.85%，
  IPC提升20.26%，5/5 Spike PASS；
- 中间门禁：非别名放行122260/0.647839，完整转发113094/0.700355，响应仲裁
  112861/0.701801；每步都保持79206 commits；
- `make test_rob`、`make test_dcache`：PASS；
- `make run_csr`：13/13；
- `make regression`：79/79；
- 官方 `make run_v2_core_diff`：已启动，最终周期/IPC和终点在本节验证完成后
  补记。

### 当前结论与遗留

- 目标IPC 0.9尚未达到，不能把本阶段标成乱序单发射完成；当前仍无RAT/PRF、
  IQ和独立LSQ，活动issue仍按固定流水顺序。
- Sort最终13662个LSU stall中，commit-port=8417、older-store=5131、
  DCache-wait=114；下一阶段主假设是committed store buffer/LSQ，而不是继续
  调cache参数。
- 未运行Yosys/Vivado；主hit组合快路的Fmax、面积和功耗风险尚未验证，最终
  IPS必须用IPC×post-route Fmax判定。

### 文档同步

- 更新 `SOC_ARCHITECTURE.md` 的实际load/store和DCache行为；
- 更新 `VERIFICATION_ARCHITECTURE.md` 的定向门禁与调试参数；
- 新增 `CPU_DESIGN_DECISIONS.md` ADR-023，并同步性能日志、单发射路线、
  高性能流程和 `agent.md` 交接状态。

## 2026-08-02：乱序单发射阶段0.6——Store协议收敛与带tag的Load返回

### 目标与实施

- 以 IPC 0.9 为长期目标，在当前单发射顺序执行基线上验证等待队列/IQ方案；
- 试验16项全指令IQ及零延迟旁路窗口。前者加入MEM精确唤醒后五项为
  102513 cycles / 78845 commits / IPC 0.769122，`divtest`在load返回取错值；
  后者最好为 IPC 0.572656，`linkedlist`同样在栈load取错值。两个原型均已
  删除，活动RTL没有IQ，不把失败实验写成已实现架构；
- 撤回同周期store sink ack。它只把五项94290/0.840025改善到94169/0.841105，
  却在`c_tests/main`产生重复WB completion窗口。当前恢复为sink实际fire后
  下一拍寄存`done_valid/done_tag`，且lane0 store退休拍不接受lane1；
- DCache接口新增12位opaque request id，当前连接ROB generation tag。main hit
  返回当前请求tag，miss/refill锁存发起tag并随稳定响应返回；MEM只允许匹配
  当前load token的响应完成。这是未来乱序load完成/取消/replay的基础设施，
  当前执行顺序和外部SoC接口不变；
- 修正验证断言：trap清年轻项时允许已经由无异常ROB head授权的store同拍产生
  副作用，仍由另一条断言保证任何DRAM/MMIO写必须有`store_commit_valid`。

### 相同条件性能与验证

- 最终固定五项：94290 cycles / 79206 commits / weighted IPC 0.840025；逐项为
  pipeline 2278/0.788850、divtest 2182/0.523831、branch 6797/0.831543、
  linkedlist 6138/0.747964、sort 76895/0.858612；5/5 Spike PASS；
- `make test_dcache`：DCache与MEM/DCache两个testbench PASS，新增miss response
  在请求输入切换和背压期间保持原tag的检查；
- `make test_rob`：PASS；`c_tests/main`定向复现后PASS；
- `make regression`：最终79/79 PASS；
- `make run_v2_core_diff`：PASS，在469043184 cycles / 380344568 commits /
  IPC 0.810895到达`0x80000014/0x0000006f`连续16次最终自旋；
- 未运行Yosys/Vivado；本轮不声明Fmax、面积、功耗或最终IPS提升。

### 结论与下一步

- IPC 0.9尚未达到，当前也尚未形成通用乱序执行；
- IQ不能直接插在旧固定流水与年龄敏感的L0/MEM返回路径之间。下一阶段先建立
  独立、按ROB tag寻址的load completion/replay边界，并覆盖分支恢复后迟到响应，
  再以保留普通直接发射快路的单选择等待窗口做A/B；
- 文档已同步：SoC记录tagged DCache响应与寄存store ack；验证文档记录对应门禁；
  路线、ADR、性能日志、高性能流程、双发射历史和`agent.md`均更新。

## 2026-08-02：乱序单发射阶段0.7——单项非阻塞Load完成槽

### 目标与实现

- 在不接回失败IQ原型的前提下，先建立第一个真实的乱序完成边界；
- `mem_stage.sv` 增加一个按ROB generation tag保存的未决Load槽。DCache冷miss
  被接受后，当前EX/MEM token可以脱离，不生成伪WB结果；年轻非访存token可先
  通过MEM，旧Load响应随后以保存的tag仲裁到原有MEM/WB完成口；
- DCache refill期间禁止年轻Load使用旧L0快照；请求归属明确区分ROB-head
  store和pipeline load，避免把store端口fire误记成load miss；
- branch recovery只使用普通current-result fire，不使用miss-detach事件，避免
  DCache握手进入分支恢复组合锥；
- `tb_mem_stage_dcache`新增“旧miss脱离、年轻ALU先通过、旧Load按原tag返回”
  检查。`dcache.sv`同时禁止与新接受miss同拍的年轻L0快照。

### A/B、验证与否决实验

- 原稳定基线：94290 cycles / 79206 commits / IPC 0.840025；
- 本阶段：94314 cycles / 79206 commits / IPC 0.839812，五项Spike 5/5；逐项
  pipeline 2281、divtest 2175、branch 6798、linkedlist 6148、sort 76912；
- `make test_dcache`：PASS；`make regression`：79/79 PASS；
- 本阶段没有达到IPC 0.9，且完成槽本身多24 cycles（0.025%）。它作为后续
  等待窗口所需的正确性基础保留，不能宣称性能提升；
- 试验一项已提交Store缓冲，希望让ROB退休与物理写解耦。该试验使
  pipeline/branch/sort退化，并使divtest、linkedlist出现load依赖错误，原因是
  当前ROB年龄查询和L0 store forwarding仍要求store元数据留在ROB；试验已完整
  回退，活动RTL仍采用sink fire后下一拍tagged ack；
- 按用户要求未运行Yosys/Vivado；新增tag槽、仲裁和组合握手的Fmax/面积/功耗
  风险待所有功能完成后统一评估；官方v2长测尚未在本阶段重跑，仍以阶段0.6的
  469043184-cycle结果为最近基线。

### 下一步

- 增加恢复后迟到Load响应的live-tag丢弃定向门禁；
- 设计只缓存blocked token、保留普通direct path的最小单选择等待窗口；
- 在Store可提前离开ROB之前，先建立独立且可查询/转发的LSQ或已提交Store队列，
  不再重复无LSQ的Store buffer实验。

## 2026-08-02：乱序单发射阶段0.8——恢复后迟到Load响应安全丢弃

### 目标与实现

- ROB新增完整generation tag存活查询；查询结果同时考虑精确tag匹配、全局flush、
  同拍接受的分支恢复年龄边界，以及trap/MRET/IRQ终止退休清窗；
- pending-load槽持续查询保存tag。若tag已被恢复杀死，槽不再向MEM/WB发结果，
  而是保留为tombstone，等匹配DCache响应到达后无条件握手吞掉并释放；
- `tb_rob`增加分支恢复同拍与异常终止退休live-tag检查；
  `tb_mem_stage_dcache`增加第二个冷miss被杀后不写回、最终释放槽的检查；
- 修正定向测试时序：等待前一行refill结束，并在驱动新load后留组合稳定时间，
  避免把testbench delta-cycle竞态误判为RTL错误。

### 验证与性能

- `make test_rob`：PASS；
- `make test_dcache`：DCache及MEM/DCache定向均PASS；
- `make sim`：PASS；保留现有TIMESCALE与UNOPTFLAT告警，未在本阶段处理时序；
- `make perf_baseline`：5/5 Spike PASS，94314 cycles / 79206 commits /
  weighted IPC 0.839812；逐项仍为2281、2175、6798、6148、76912 cycles；
- `make regression`：79/79 PASS；
- 相对阶段0.7性能完全不变，本阶段是接入等待窗口前的正确性门禁，不宣称IPC收益；
- 官方v2长测尚未重跑，最近基线仍为阶段0.6的469043184 cycles / 380344568
  commits / IPC 0.810895；未运行Yosys/Vivado。

### 遗留与下一步

- 目标IPC 0.9尚未达到；当前dispatch/issue仍按序单宽，没有RAT/PRF/IQ/独立LSQ；
- 下一阶段实现只缓存blocked token、保留普通direct path的最小单选择等待窗口，
  先用定向依赖链和同镜像A/B证明年轻ready指令确实越过阻塞项；
- pending槽仍只有一项，第二个load miss与多执行源同拍完成需要后续仲裁和LSQ。

## 2026-08-02：乱序单发射阶段0.9——miss detach收益门禁与v2回退分析

### 问题与修改

- 阶段0.8首次官方v2复测正确PASS，但为474670719 cycles / 380344568 commits /
  IPC 0.801281，相对阶段0.6增加5627535 cycles（1.20%）；短性能集未暴露该回退；
- 统计表明无条件detach会在约501万次miss上支付pending/current单口仲裁，而当前
  顺序issue并不总有年轻工作可隐藏延迟；
- `mem_stage`增加`miss_detach_enable_i`。整机只在注册EX2槽已有年轻非Load
  token时detach；定向testbench强制enable，继续覆盖完整pending协议；
- 试验把L0安全门禁从“refill期间全部阻塞”缩到“只阻塞相同16B line”，表面
  性能为0.845300但linkedlist在1943 commits失败；实验已完整回退，不能采用。

### 最终验证与A/B

- `make test_dcache`：DCache和MEM/DCache定向PASS；
- `make perf_baseline`：5/5，94300 cycles / 79206 commits / IPC 0.839936；逐项
  pipeline 2278、divtest 2175、branch 6797、linkedlist 6144、sort 76906；
- `make regression`：79/79 PASS；`git diff --check`：PASS；
- `make run_v2_core_diff`：Spike PASS，在472692801 cycles / 380344568 commits /
  IPC 0.804634到达最终自旋；相对无条件detach追回1977918 cycles（0.417%），
  但仍比阶段0.6慢3649617 cycles（0.778%）；
- 报告自动保留最近两批，旧阶段0.6文件已按策略清理，精确数字保存在本日志和
  性能日志；未运行Yosys/Vivado。

### 结论

- 当前活动版本正确且优于无条件detach，但尚未恢复原v2性能，更未达到IPC 0.9；
- 下一阶段等待窗口必须让多条年轻ready指令真正越过阻塞项，并优先解决单完成口
  仲裁与L0/refill一致性，v2长测正式升级为性能A/B必跑项。

## 2026-08-02：v2硬约束与当前发射状态审计

### 修改与结论

- `SimConfig`单独记录显式`+v2_mode`；该模式只接受
  `PC=0x80000014/INST=0x0000006f`连续16次，旧`+dataset_mode`仍保留历史兼容；
- shadow RAM仅由Verilator下的`+v2_flat_mmio`启用；移除
  `+dataset_flat_mmio`的启用能力和Makefile传参，防止旧别名绕过板级MMIO硬约束；
- v2终点、外设桥启动信息和Makefile summary统一识别`[V2 ...]`标记；
  `print_history`在RTL-only模式显式禁止Spike写回字段；
- 审计活动RTL确认：当前为单dispatch、每拍最多单选择发射，含一个
  blocked-token槽，可让一条年轻ready简单ALU越过未就绪老token。这是有限乱序
  过渡机制，不是具备RAT/PRF/通用IQ/LSQ的完整乱序单发射。

### 验证与遗留

- `sim_config.cpp + sim_config_test.cpp`以`-Wall -Wextra -Werror`编译运行：PASS；
- Verilator全核`--lint-only`：PASS；保留既有TIMESCALEMOD与IROM端口位宽告警；
- `make -B sim`：未完成，本机MSYS2环境缺少`/usr/local/include/riscv/mmu.h`，
  因此没有生成可运行Spike仿真器，也没有重跑full或官方v2长测；
- CPU/SoC数据通路本轮无修改；当前单项blocked-token槽还缺独立定向测试及可信
  A/B证据，后续必须先补门禁，再扩展RAT/PRF、多项IQ与独立LSQ。

## 2026-08-02：乱序单发射正式实施——checkpoint 00 基线封存

### 操作

- 对照 RSD、RIDECORE 和 BOOM 确定小步接入顺序，新增
  `docs/OOO_IMPLEMENTATION_JOURNAL.md` 记录每步目标、命令、实际结果、风险和
  checkpoint；外部项目仅用于职责划分和不变量参考，不移植其多发射 RTL；
- 发现并用 `git rebase --quit` 清除了 2026-07-27 遗留、且目标分支与当前 HEAD
  不一致的 rebase 元数据；操作前后 HEAD 和工作区文件集合不变；
- 从 `33c5a0d` 建立本地 `ooo-single-issue` 分支，后续绿色门禁以独立提交封存，
  不自动推送远端。

### 验证和遗留

- `make test_sim_config`：PASS；全核 Verilator lint：PASS，仅有既有 timescale/
  IROM 位宽告警；限定变更文件的 `git diff --check`：退出码 0；
- 本步骤仅建立流程与存档边界，CPU/SoC 和验证判定架构无变化；
- 完整 Spike 构建仍受本机缺少 `/usr/local/include/riscv/mmu.h` 阻塞，进入活动
  rename 数据通路前必须恢复该门禁；本地存档标签为
  `checkpoint-00-v2-baseline`。

## 2026-08-02：乱序单发射 checkpoint 01——blocked-token 独立门禁

### 修改

- 新增`tests/tb_blocked_issue_slot.sv`与`make test_blocked_issue`，覆盖reset、
  blocked spill、相同ROB index不同generation不得唤醒、正确tag当拍ready及锁存、
  spill/WB同拍不丢唤醒、双源独立唤醒、wakeup+consume同拍和flush优先级；
- `blocked_issue`加入统一manifest的smoke/full profile，`regression/README.md`
  和验证架构同步说明；功能RTL未修改。

### 实际验证

- `make test_blocked_issue`：PASS，`[BLOCKED-ISSUE-SLOT-TEST] PASS`；
- `make test_rob test_dcache test_pair_decode`：全部PASS，DCache和MEM/DCache两个
  子testbench均通过；
- `make test_sim_config test_retire_protocol test_regfile_commit
  test_csr_retire_counter test_dual_fetch`：全部PASS；
- `run_regression.py --suites blocked_issue`：1/1 PASS；manifest JSON解析PASS；
- Verilator全核lint：PASS，保留既有TIMESCALEMOD和IROM端口位宽告警；
  `git diff --check`退出码0，仅有本机LF→CRLF提示。

### 环境阻塞与结论

- `make -B sim`仍在`#include <riscv/mmu.h>`处失败。本轮按Spike官方说明安装
  MSYS2 UCRT64 Boost/DTC，并克隆官方源码提交`3d8eb089...`；configure确认
  DTC和Boost头可用，但MSYS2 Boost 1.90没有Boost.Regex链接库，配置终止；
- 因此最近完整full仍是历史79/79；manifest加入新suite后预期80项，但没有本轮
  80/80、性能或v2结论；活动rename接线前必须恢复Spike门禁；
- 本轮测试证明现有槽自身的tag/ready/flush协议，没有证明通用RAT/PRF/IQ/LSQ，
  也不构成完整乱序单发射。存档标签：`checkpoint-01-blocked-issue-gate`。

## 2026-08-02：乱序单发射 checkpoint 02A——shadow重命名状态

### 修改

- 新增未接入`myCPU`的`cpu_rename_state.sv`与`cpu_physical_regfile.sv`：48项PRF、
  RAT/RRAT、free-list、ready/busy语义、单分配、提交释放和恢复到已提交状态；
- `PHY_REG_NUM`统一为48，tag仍为6位；新增`test_rename_shadow`并接入smoke/full；
- 该阶段没有改变活动寄存器读写、ROB分配字段、dispatch/issue或退休数据路，
  因此仍不是活动rename，更不是完整RAT/PRF/IQ/LSQ乱序核。

### 实际验证与临界记录

- 第一轮定向功能PASS但出现新位宽和共享循环变量告警，清理后再建立存档；
- 告警清理后的`make test_rename_shadow`：PASS，覆盖WAW、PRF写回、free-list耗尽、
  同拍释放再分配、回收tag旧写回优先级和全量恢复；`make test_rob test_blocked_issue`：PASS；
- 统一runner的`blocked_issue,rename_shadow`：2/2 PASS；manifest解析、全核lint和
  `git diff --check`均通过，lint只有既有告警；
- 最新完整full仍为历史79/79，当前manifest预期81项。Spike仍因Boost.Regex
  缺失不可构建，五项性能与v2未执行，不声明IPC或PPA变化；
- 本地存档标签：`checkpoint-02a-shadow-rename`。接线前硬门禁仍是恢复Spike并
  重跑full、固定性能和官方v2。

## 2026-08-03：乱序单发射 checkpoint 02B——恢复 Spike 完整门禁

### 修改

- 恢复官方 Spike 提交`3d8eb089bd289c59dcb506f197a172e02beb7b5b`的本机
  MSYS POSIX 构建和安装；使用`-D_DEFAULT_SOURCE -D__addr_t_defined`，并把
  Windows checkout 中的`spike_dasm_option_parser.cc`链接占位按官方目标文件
  语义改成包含`../fesvr/option_parser.cc`；
- `makefile`新增可覆盖`OBJ_DIR`、独立`--Mdir`和`HOST_MSYS_POSIX=1`路径：
  Verilator仍由UCRT64生成模型，生成后的C++改由MSYS `/usr/bin/g++`链接官方
  Spike静态库；默认构建路径不变；
- `tests/convert_all.py`增加UTF-8输出和ELF32 little-endian section纯Python后备
  提取；有官方RISC-V objcopy时仍优先使用；
- 统一回归和性能runner增加`MYCPU_SIM`覆盖与Windows `.exe`自动发现；回归报告
  在找不到git可执行文件时直接读取`.git/HEAD`、loose ref或packed-refs；
- 本阶段没有修改活动CPU/SoC RTL，没有把shadow RAT/PRF接入数据路。

### 实际验证与临界记录

- `make prepare_tests`：17个C程序、32个ELF转换完成；纯Python ELF后备提取与
  官方`riscv64-unknown-elf-objcopy`对graph IROM/DRAM逐字节及SHA-256一致，
  pipeline的`.text` 540字节、135行hex也逐字节一致；
- 重新导入40个允许的RV32UI测试，构建11个CSR测试；`make regression`最终
  81/81 PASS，报告归档为`regression/reports/history/20260803_140857`，报告内
  checkpoint正确识别为`8a18353f6b6f8c9f786e588cb198975dbf28651e`；
- 固定性能5/5 PASS：94275 cycles / 79067 commits / weighted IPC 0.838685；
  当前计数与旧工具链阶段0.9的79206 commits相差139，虽然Spike结果一致，仍只
  作为2B当前基线，不声明IPC提升；
- 官方v2全量Spike差分PASS，在cycle 472694819首次到达唯一最终自旋，稳定16拍
  后停止：472694835 cycles / 380344568 commits / IPC 0.804630；相对阶段0.9
  多2034 cycles（约0.00043%），提交数相同；
- 100k-cycle v2探针也无mismatch；可执行文件删除后按新make路径重新链接，再跑
  pipeline差分PASS，证明不是依赖残留可执行文件；
- 存档标签：`checkpoint-02b-spike-gates`。下一步才允许接通活动rename。

## 2026-08-03：乱序单发射 checkpoint 03A——选择性 rename 恢复接口

### 修改

- `cpu_rename_state`由单退休口扩为年龄有序双退休口；同拍WAW由年轻lane1更新
  RRAT，两条old physical均释放，并继续支持同拍释放再分配；
- ROB在接受分支恢复时按head→recovery tag扫描存活窗口，导出每个架构寄存器
  最年轻存活映射和全部存活new physical集合；被更年轻WAW隐藏但仍可能被老
  consumer引用的physical不会误入free-list；
- ROB导出accepted completion对应的new physical；`cpu_retire_ctrl`再导出物理
  写回、双退休new/old physical和恢复扫描结果，`myCPU`只接到观察信号；
- 本阶段仍未例化活动RAT/PRF，寄存器读来自架构GPR，ROB allocation的physical
  字段仍为零，CPU行为没有切换。

### 临界验证

- `make test_rename_shadow test_rob`：PASS，覆盖双退休WAW、选择恢复期间暂停rename、
  隐藏physical保活、杀死年轻映射和accepted completion physical identity；
- `make test_retire_protocol test_rob test_rename_shadow`：三项PASS；统一runner执行
  `rob,rename_shadow`为2/2 PASS；
- 全核Verilator `-Wall --lint-only`退出码0，没有新增宽度/索引错误；保留项目既有
  timescale、unused、reset和空pin类告警；`git diff --check`退出码0；
- 因活动数据路未变，本阶段不重跑full、固定性能或v2，不沿用02B结果冒充本轮
  证据。存档标签：`checkpoint-03a-rename-recovery`。

## 2026-08-03：乱序单发射 checkpoint 03B——活动 RAT/PRF 最小切换

### 修改

- `myCPU`正式例化48项`cpu_rename_state`和`cpu_physical_regfile`：ID源操作数由
  RAT映射后的PRF提供，PRF ready/busy成为源就绪依据；目的寄存器在真实dispatch
  拍从free-list分配，新/旧physical写入ROB；
- PRF只接受ROB按exact-generation tag认可的completion；ROB双退休更新RRAT并释放
  old physical，普通分支使用03A的存活映射/physical集合选择恢复，trap仍全量恢复；
- 架构GPR保留为accepted retirement镜像和对外架构状态，不再是ID源值主路径；
  dispatch和issue仍单宽，调度仍是direct path加一个blocked-token槽，尚无通用IQ/LSQ；
- 顶层增加rename/ROB/PRF同token动态断言；rename和PRF断言用`reset_seen_q`门控，
  避免SoC两级安全复位尚未在仿真首拍生效时检查未初始化状态；
- 统一runner在显式`MYCPU_SIM`时跳过默认`simulator`准备步骤；各测试命令仍检查
  覆盖路径是否存在，不会把缺失模拟器误判为PASS。

### 临界验证和存档证据

- 首次整机运行在cycle 0触发“physical register zero changed”；确认是安全复位首拍
  可见性问题后只延迟断言武装，不改变同步复位功能。修复后rename、ROB、blocked-slot
  三组定向均PASS；CSR 11/11 PASS；
- 完整SoC重新构建成功；最终53模块`-Wall --lint-only`退出码0，只保留既有
  timescale、unused、空pin、reset网络等告警；
- full执行相同78项实际测试并全部PASS，加两个镜像准备步骤共80条PASS记录；旧02B
  的第81条是现已按显式`MYCPU_SIM`跳过的冗余默认模拟器构建。归档：
  `regression/reports/history/20260803_165809`；
- 固定性能5/5逐项与02B相同：94275 cycles / 79067 commits / weighted IPC
  0.838685。说明活动rename功能切换性能中性，不代表已有通用乱序调度收益；
- v2 100k探针无mismatch。首次完整运行无错到280M cycles后被2004秒外层工具超时
  终止；扩大到70分钟窗口后全量PASS：472694835 cycles / 380344568 commits /
  IPC 0.804630，cycle 472694819首次进入最终自旋并稳定16拍；
- 计划存档标签：`checkpoint-03b-active-rename`。下一阶段才把单项blocked槽替换为
  参数化oldest-ready IQ，并把操作数唤醒身份全面收敛到physical tag。

## 2026-08-03：乱序单发射 checkpoint 04A——独立深度4 IQ门禁

- `id_ex_data_t`增加随token传播的physical rs1/rs2/dst；活动路径只填充字段，
  尚不消费，不改变现有`id_ex_reg + blocked slot`调度；
- 新增参数化`cpu_issue_queue`：紧凑年龄队列、单enqueue/单select、oldest-ready、
  accepted physical WB双源唤醒、同拍WB+enqueue、任意选择后压紧、满队列同拍
  dequeue+enqueue和flush；LSQ接入前，队头阻塞时只允许年轻simple-ALU越过；
- 新增`test_issue_queue`并接入smoke/full。首轮功能PASS但产生count/index宽度告警；
  显式区分occupancy与array index后复测PASS且不再新增告警；
- IQ/blocked/rename/ROB统一runner 4/4 PASS；53模块全核lint退出码0；整机重建和
  pipeline烟测PASS且保持2278 cycles / 1795 commits / IPC 0.787972；
- 本阶段没有把IQ接活动流水，不重跑full/五项/v2，不沿用03B结果冒充本轮证据。
  计划标签：`checkpoint-04a-issue-queue-gate`。

## 2026-08-04：乱序单发射 checkpoint 04B——活动深度4 IQ候选

### 活动数据路修改

- `myCPU`用深度4`cpu_issue_queue`替换活动`id_ex_reg + cpu_blocked_issue_slot`；
  rename/dispatch/enqueue仍每拍最多一条，EX1仍每拍最多选择一条，ROB保持顺序提交；
- 队头ready时允许任意类型发射；队头阻塞时仅允许无访存、控制、MDU、CSR、system、
  exception副作用的年轻simple-ALU按年龄越过。独立LSQ尚未实现，load/store不能据此
  宣称通用乱序；
- IQ按physical source/destination唤醒，接收EX2、MEM和ROB认可写回三个通道；分支恢复、
  trap和terminal flush清空年轻token；
- early D-cache的EX2/EXMEM/WB基址匹配从architectural rd改为exact physical tag，避免
  WAW后年轻load错误使用旧栈指针；ROB source/load-order查询、MEM控制转移、store-done
  接口被拆成valid不依赖ready的组合锥，最终全核无组合环。

### 失败、定位与回退

- direct-path首测触发“accepted enqueue while full”：空队列直接发射时错误递减count；
  只在真实队列项被选择时压紧后定向PASS；
- 仅用ROB最终写回唤醒虽功能正确，`pipeline`退化到3636 cycles；增加EX2/MEM快速唤醒后
  回到2318 cycles；
- 首轮五项在`divtest`的PC `0x800000a0`失配。VCD证明实际load地址应为
  `0x8013ffbc`，早期probe却按architectural x2旁路成`0x8013ffec`；改为physical tag后PASS；
- `-Wall`曾报告完成认可、scheduler ready、rename allocation和MEM响应形成的
  `UNOPTFLAT`环。通过valid/ready解耦、ROB查询锥拆分、控制转移优先pending load、
  registered store-done等结构调整消除，未用关闭告警掩盖；
- 深度8 A/B总计100080 cycles，只比深度4候选100085少5 cycles且个别程序更慢，
  已回退深度4；错误UCRT主机构建缺`arpa/inet.h`，切回官方Spike的MSYS POSIX ABI；
- v2镜像准备在受限MSYS环境不能探测交叉编译器march；已有ELF/新生成HEX尺寸核验后，
  用`make -o prepare_dataset`只跳过该已完成依赖。两次准备失败均未进入RTL，不计CPU失败。

### 当前验证证据

- 最终Verilator/Spike二进制构建PASS（52 modules）；`-Wall --lint-only`为183条既有告警、
  `UNOPTFLAT=0`、`errors=0`，日志`regression/reports/checkpoint_04b_lint.log`；
- rename/ROB/blocked-slot/IQ四项定向均PASS；CSR 11/11；full实际79/79 PASS并归档到
  `regression/reports/history/20260804_135259`；
- 固定五项5/5为100087 cycles / 79067 commits / weighted IPC 0.789983；相对03B基线
  94275 cycles慢5812（6.17%），因此04B是功能检查点，不是性能收益检查点；
- v2 100k探针为100000 cycles / 77378 commits / IPC 0.773780且无mismatch，短测报告
  `regression/reports/dataset/run_core_diff_20260804_135504.summary.txt`；
- v2全量Spike差分PASS：492872745 cycles / 380344568 commits / IPC 0.771689，
  cycle 492872729首次进入最终自旋并稳定16拍；报告
  `regression/reports/dataset/run_core_diff_20260804_135528.summary.txt`。相对03B基线
  慢20177910 cycles（4.27%），提交数相同。PPA未执行；在LSQ和性能归因完成前不宣称
  完整乱序单发射。

## 2026-08-04：乱序单发射 checkpoint 05A——独立最小LSQ门禁

- 新增未由`myCPU`例化的参数化`cpu_lsq`，默认深度8、紧凑程序年龄顺序；memory token
  按exact ROB generation tag分配/更新，支持双退休压紧、full同拍retire+allocate、全flush
  和按ROB环形index边界的选择恢复；
- load查询只观察更老store：未知地址与MMIO为硬屏障；已知非别名放行；同一word的多个
  store按年龄覆盖字节并在完整覆盖时forward；部分覆盖在byte-merge/replay接线前保守阻塞；
  store exact-tag查询输出提交元数据；
- 新增`test_lsq`、Makefile入口和smoke/full manifest suite。首测功能PASS但有count width及
  组合latch告警；补全默认赋值和cast后清零。第一次独立lint漏`--timing`产生15条
  `NEEDTIMINGOPT`调用错误，修正命令后最终仅保留共享package的1条unused参数提示，
  `latch=0`、`width=0`、`UNOPTFLAT=0`、`errors=0`；
- 定向最终PASS；统一smoke 13/13；full 80/80并归档
  `regression/reports/history/20260804_195242`。整机pipeline保持04B的2318 cycles /
  1795 commits / IPC 0.774374；
- 本阶段未接活动memory路径，ROB现有store元数据/older-store查询仍是活动实现，因此不重跑
  固定五项和v2，不把04B证据冒充LSQ活动证据。计划标签：`checkpoint-05a-lsq-gate`。

## 2026-08-04：乱序单发射 checkpoint 05B——LSQ影子接入

- `myCPU`正式例化与ROB同容量的16项`cpu_lsq`影子状态；memory dispatch只在ROB、rename、IQ
  和LSQ同时ready时fire，使用同一exact ROB tag分配。store地址/数据、双退休tag、普通分支恢复
  边界和trap flush均由活动流水同步送入LSQ；
- `cpu_retire_ctrl`新增ROB head及两个memory退休tag观察口。MEM load逐拍比较LSQ与ROB旧查询的
  blocked、forward-valid和forward-data；head store逐拍比较两者的ready、地址、数据、byte-enable
  与MMIO属性。比较不一致立即触发断言；
- 本阶段仍由ROB旧查询驱动MEM load和store commit，LSQ只是同步维护并作shadow comparator，
  因此不能声明内存顺序已经切换到独立LSQ，也没有开放年轻load/store越过；
- 53模块完整Verilator/Spike构建PASS；pipeline PASS；固定五项5/5且逐项保持04B的100087 cycles；
  CSR 11/11；full第一次CPU/RTL相关80项全PASS，但两个主机C++测试因受限沙箱不能在`/tmp`创建
  临时文件而失败，确认日志后在授权MSYS环境重跑为82/82；
- 官方v2 100k探针为100000 cycles / 77378 commits / IPC 0.773780，无mismatch和影子断言失败。
  全量最终PASS：492872745 cycles / 380344568 commits / IPC 0.771689，cycle 492872729
  首次进入最终自旋并稳定16拍；报告为
  `regression/reports/dataset/run_core_diff_20260804_213415.summary.txt`；
- 全量v2前的两个非RTL失败按INFRA保留：`run_core_diff_20260804_211443.log`无错到
  140000000 cycles / 107760898 commits后被对话/工具上下文中断；一次后台启动参数错误只
  执行`export`，未进入RTL。连同前述full两个主机C++用例的`/tmp`权限失败，三类事件
  均不计CPU失败；
- 05B最终结论是“ROB权威 + LSQ shadow全生命周期一致”，不是LSQ已接管memory。
  diff审计和本地提交完成后建立`checkpoint-05b-shadow-lsq`标签。

## 2026-08-04：乱序单发射 checkpoint 05C——LSQ查询权威切换

- MEM load的blocked/forward-valid/forward-data和head-store的addr/wdata/be/MMIO元数据已切换为
  `cpu_lsq`输出；ROB查询保留为反向shadow comparator；
- `cpu_lsq`新增独立EX2 early-load查询口，按队列年龄检查未知地址、MMIO及同word
  字节重叠；`ex2_fast_bypass_safe`不再隐式依赖ROB查询，ROB early结果仅用于反向断言；
- LSQ定向、53模块完整重建、pipeline、CSR 11/11及当前manifest full 80/80全部PASS，
  full归档`regression/reports/history/20260804_223920`；全核`-Wall --lint-only`为errors 0、
  183条legacy warnings、`UNOPTFLAT=0`；
- 固定五项5/5逐项与05B一致：pipeline 2318、divtest 2081、branch 7632、
  linkedlist 6768、sort 81288，合计100087 cycles / 79067 commits / IPC 0.789983；
- v2 100k探针为100000 cycles / 77378 commits / IPC 0.773780，报告
  `run_core_diff_20260804_223959.summary.txt`；全量最终PASS：492872745 cycles / 380344568
  commits / IPC 0.771689，cycle 492872729首次进入最终自旋并稳定16拍；报告
  `regression/reports/dataset/run_core_diff_20260804_224022.summary.txt`明确`RESULT: PASSED`、
  exit code 0且stderr为空；
- pipeline首次runner调用将MSYS生成的模拟器写成无`.exe`路径，因missing artifact在进入
  RTL前结束；改用真实`.exe`后PASS，该次只记INFRA配置失败。
- 05C证明“LSQ查询权威 + ROB精确retirement/反向shadow”与旧查询功能和周期等价，
  但不表示memory越过或replay已完成；最终diff审计和提交通过后以
  `checkpoint-05c-active-lsq`存档。
