# MyCPU 架构决策与关键问题

本文记录“为什么这样设计”。当前结构事实仍以 `SOC_ARCHITECTURE.md` 为准，
性能数据以 `PERFORMANCE_OPTIMIZATION_LOG.md` 为准。

## 决策状态

- `已采用`：已经进入当前 RTL；
- `已确定`：后续实现必须遵循，但模块尚未接入；
- `待实验`：必须用模型、RTL A/B 或综合结果决定；
- `已否决`：不得重复引入，除非出现新的证据。

## ADR-001：验证只观察架构退休

- 状态：已采用。
- 决策：执行完成允许乱序，但 Spike 只接收 ROB 年龄顺序的 lane0/lane1。
- 原因：参考模型描述架构顺序，不描述执行单元完成顺序。
- 不变量：禁止 lane hole；older trap/mret 时 younger 不得退休。

## ADR-002：采用显式重命名与物理寄存器堆

- 状态：已确定。
- 决策：RAT + committed map table + free list + busy table + PRF。
- 原因：消除 WAR/WAW，结果不必存入 ROB，适合后续双发射与多执行端口。
- 初始参数：32 架构整数寄存器、48 物理寄存器，参数化后再用性能/PPA调整。
- 恢复：第一版异常可用 committed map table；分支先 ROB walk，正确后再评估
  branch snapshot。
- 关键陷阱：旧物理目的寄存器只能在对应指令退休时释放；x0 永不分配。

## ADR-003：先接 ROB，再开放乱序执行

- 状态：已采用（活动 ROB 已接管普通 GPR，完整架构提交尚未完成）。
- 决策：第一版 16-entry、2-allocate、2-retire ROB，但执行仍可保持顺序。
- 原因：先统一 GPR/CSR/trap/store 的精确提交边界，降低同时引入 rename、IQ、
  LSQ 时的调试维度。
- 扩容条件：ROB full 明确成为可测瓶颈，且综合资源允许。
- 当前实现：`cpu_rob_pkg.sv` 集中配置 16 项，`rob.sv` 支持双分配、双完成、
  双退休、选择性恢复以及异常/MRET 终止退休；顺序流水已携带 tag，
  活动实例已接收 ID 分配、普通 WB completion 和分支恢复，accepted
  retirement 已驱动普通 GPR 写口。
- 迁移纪律：先用影子对照证明 tag/年龄链，再逐类迁移 GPR、CSR/trap、
  store/MMIO；任何时刻都保留可差分基线。

## ADR-004：副作用操作保守串行化

- 状态：已确定。
- 决策：CSR、MMIO、fence、异常操作第一版只允许在 ROB 头执行/提交。
- 原因：这些操作可能读写隐含状态或产生不可撤销的外部副作用。
- 放宽条件：必须有独立规则检查器、精确回滚证明和性能收益数据。

## ADR-005：LSQ 分阶段开放推测

- 状态：已确定。
- 顺序：
  1. store 在 ROB 头标记 committed 后才能下发；
  2. load 只能越过地址已知且确认不冲突的旧 store；
  3. 加 store-to-load forwarding；
  4. 最后才考虑未知地址推测和 replay。
- 关键问题：部分字节重叠、同地址 load 顺序、异常 load/store 无副作用、MMIO
  强序、flush 时取消在途响应。

## ADR-006：JAL 在 IF 直接预测

- 状态：已采用。
- 决策：从取指指令字计算 JAL 目标，不等待 BTB 学习。
- 证据：五项微套件总周期减少 0.48%，`divtest` 减少 7.62%。
- 风险：IF PC next-path 新增加法器，综合后复查 Fmax。

## ADR-007：性能优化必须通过三重门禁

- 状态：已采用。
- 功能门禁：Spike 差分、CSR/异常、模块协议测试；
- 性能门禁：固定套件、相同镜像、修改前/后周期与事件归因；
- 实现门禁：FPGA/综合的 Fmax、LUT、FF、BRAM，不能只看仿真 IPC。

## ADR-008：外部 CPU 资料只作方法论参考

- 状态：已采用。
- 决策：香山、BOOM 等公开资料只用于识别通用问题、验证方法和设计风险；
  不复制其 RTL、接口、模块划分、命名或具体实现。
- 原因：myCPU 的 FPGA 目标、现有六级流水、SoC 地址、退休协议和教学工具链
  都不同，照搬会破坏本项目边界，也不满足设计独立性要求。
- 执行规则：新增结构必须沿用本项目 `cpu_*_pkg.sv` 与 `*_i/*_o` 命名，
  从当前接口和本项目测试推导；重要取舍在本文件留下证据。

## ADR-009：ROB 使用每槽独立代际标签

- 状态：已采用（独立 ROB 模块）。
- 问题：选择性恢复后若把 tail 退回，仅用槽号或单一环形位会让被取消的迟到
  完成与新分配指令拥有相同 tag，可能错误写入新指令。
- 决策：16 个槽各自保存 8 位 generation，分配时递增，并与 4 位槽号组成
  12 位 `rob_tag_t`；完成端只有 tag 完全匹配 live entry 才接受。
- 代价：增加 128 位代际状态以及 tag 比较位宽；在尚未综合前不能声称 PPA
  可忽略。
- 验证：定向覆盖 recover 后同槽复用、full 状态退二进二复用，以及旧完成
  被拒绝；整核影子运行另外暴露并修复 head=15、recover=1 时先扩位再相减
  会把正确距离 2 算成 18 的问题，因此环形差值必须在 4 位槽宽上运算后再扩位。

## ADR-010：先用影子对照迁移 ROB 提交边界

- 状态：已采用并完成第一阶段。
- 决策：先让真实流水 token 携带 ROB tag，以旧 WB 生成 completion/期望并
  检查年龄退休；证明后在所有构建中启用 ROB，并逐类迁移架构副作用。
- 原因：在改变 GPR、CSR、trap 和外设副作用之前，先独立验证分配、tag
  传播、分支恢复与退休年龄，可以显著缩小出错面。
- 边界：当前执行仍单发射顺序；ROB accepted retirement 已接管普通 GPR，
  但 trap/interrupt/MRET、CSR、store/MMIO 和外部 DPI 尚未迁移。
- x0 规则：旧 WB 可能给 rd=x0 产生写使能，但影子比较按 RISC-V 架构效果
  归一为不写，避免把内部控制编码误当成架构状态。

## ADR-011：GPR 使用 ROB accept/fire，WB 只表示 completion

- 状态：已采用（过渡实现）。
- 决策：普通 GPR 的两个写口只消费 ROB lane0/lane1 的 accepted retirement；
  `retire_o` 只是 offer，不能直接产生架构写。旧 WB 的 `rd/wdata/wen` 继续
  服务 completion、前递和同拍修正。
- 原因：把“执行/流水完成”和“年龄顺序提交”分开，才能在未来允许乱序完成
  而不破坏架构寄存器顺序。
- IRQ 边界：旧 trap 控制器可能在当前 WB 指令尚未走到 ROB accept 时接收中断，
  因此暂用优先级最高的第三写口桥接该 GPR 结果。
- 风险：三写口可能破坏 FPGA LUT-RAM/BRAM 推断或关键路径；它不是最终 PRF
  端口方案，必须在 terminal retirement 迁移和综合后消除或重构。
- 验证：ROB capacity 0/1/2、offer/fire、flush、重复完成、x0 和寄存器堆
  同地址年龄优先级均有定向测试；t11 验证 IRQ 边界 GPR/mepc/mcause。

## ADR-012：验证平台以 manifest 和 current result 为唯一事实源

- 状态：已采用。
- 决策：`regression/config/suites.json` 是唯一 suite/profile 清单，
  `run_regression.py` 是唯一编排器；Make/旧脚本只能做薄别名。
- 原因：目录枚举会把陈旧 ELF 当成测试，逐 case `make run` 会重复准备，
  多套 verdict/stats 会让覆盖和 PASS 规则分裂。
- 结果策略：每轮整体替换 `regression/reports/current/`；PASS 留有界 tail，
  FAIL/TIMEOUT 留完整 gzip；只有显式 archive 才产生受限 history。
- CSR 策略：使用已退休保留寄存器签名立即结束，常态不打开全 trace；签名
  寄存器不得兼作临时寄存器。
- 证据：full profile 75/75；连续两轮 performance 结果均为 7 文件、32 KiB，
  不随运行次数增长；执行器的早期 marker、跨 chunk、孙进程 timeout 有单测。

## 关键问题处理索引

| 问题 | 当前方法 | 后续方法 |
|---|---|---|
| 精确异常 | 顺序 WB 提交 | ROB 只在 head 触发，保存 oldest exception |
| 分支误预测 | 后端 flush + predictor | branch mask/checkpoint，恢复 RAT/free list/GHR |
| WAW/WAR | 顺序流水避免 | 显式重命名消除 |
| RAW | 固定流水级前递 | PRF busy/tag + IQ wakeup/select |
| 双写回冲突 | ROB 两口 + IRQ bridge 年龄优先 | 双 CDB 仲裁或分 bank PRF 写口 |
| store 副作用 | 顺序 MEM | SQ 等待 ROB commit |
| MMIO | uncached 顺序访问 | ROB head 独占发起 |
| CSR | EX2 运算、WB 提交 | ROB head 串行化 |
| interrupt | 退休边界采样 | 最老未退休 PC + ROB 全清恢复 |
| 取消后的迟到完成 | generation + slot 精确匹配拒绝 | 对 LSU/长延迟单元保持同一规则 |
| 日志开销 | current 覆盖、PASS tail、FAIL gzip | v2 单文件字节上限与结构化 MMIO trace |
| 性能归因 | DPI 事件统计 | ROB/IQ/LSQ/full/replay/端口占用事件 |
