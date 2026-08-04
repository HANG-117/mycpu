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
- 原因：消除 WAR/WAW，结果不必存入 ROB，适合后续单宽乱序选择与解耦执行单元。
- 初始参数：32 架构整数寄存器、48 物理寄存器，参数化后再用性能/PPA调整。
- 恢复：第一版异常可用 committed map table；分支先 ROB walk，正确后再评估
  branch snapshot。
- 关键陷阱：旧物理目的寄存器只能在对应指令退休时释放；x0 永不分配。

## ADR-003：先接 ROB，再开放乱序执行

- 状态：已采用；terminal 与 store/MMIO 精确边界均已接管。
- 决策：第一版 16-entry ROB 保留双接口能力；当前活动分配单宽，执行仍为顺序。
- 原因：先统一 GPR/CSR/trap/store 的精确提交边界，降低同时引入 rename、IQ、
  LSQ 时的调试维度。
- 扩容条件：ROB full 明确成为可测瓶颈，且综合资源允许。
- 当前实现：`cpu_rob_pkg.sv` 集中配置 16 项，`rob.sv` 支持双分配、双完成、
  双退休、选择性恢复以及异常/MRET 终止退休；顺序流水已携带 tag，
  活动实例已接收 ID 分配、普通 WB completion 和分支恢复；accepted
  retirement 已驱动 GPR、CSR、trap/MRET/IRQ、`minstret`、store/MMIO 和
  外部退休。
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
- 边界：当前执行仍单发射顺序；terminal 状态和外部 DPI 已迁移，store/MMIO
  后续也已按 ADR-019 迁到 ROB-head tagged sink。
- x0 规则：旧 WB 可能给 rd=x0 产生写使能，但影子比较按 RISC-V 架构效果
  归一为不写，避免把内部控制编码误当成架构状态。

## ADR-011：GPR 使用 ROB accept/fire，WB 只表示 completion

- 状态：已采用；IRQ 过渡桥接已由 ADR-018 消除。
- 决策：普通 GPR 的两个写口只消费 ROB lane0/lane1 的 accepted retirement；
  `retire_o` 只是 offer，不能直接产生架构写。旧 WB 的 `rd/wdata/wen` 继续
  服务 completion、前递和同拍修正。
- 原因：把“执行/流水完成”和“年龄顺序提交”分开，才能在未来允许乱序完成
  而不破坏架构寄存器顺序。
- IRQ 边界：现由 accepted 最老 head 后清窗；第三兼容写口已经恒置无效，但
  物理端口将在 PRF/双写口结构落地时删除。
- 风险：当前双写组合寄存器堆不是最终 PRF 端口方案；全部功能完成后统一做
  FPGA 推断、面积与关键路径签核。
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

## ADR-013：顶层只编排，跨级控制按职责封装

- 状态：已采用。
- 决策：`myCPU.sv` 保留流水级实例、相邻级握手和 SoC 顶层连线；把跨多个
  流水级的重定向、特权控制、ROB 退休以及 Verilator 验证监控分别封装为
  `cpu_redirect_ctrl.sv`、`cpu_privileged_ctrl.sv`、`cpu_retire_ctrl.sv` 和
  `cpu_verification_monitor.sv`；早期 DCache 探测和 store 覆盖状态封装为
  `cpu_early_dcache_ctrl.sv`。
- 原因：这些逻辑各自维护独立的不变量。将其散落在顶层会使一次退休边界
  迁移同时触碰预测、trap、DPI 和统计代码，增加双发射改造的耦合与审查成本。
- 边界：该结构重构本身不表示 CPU 已实现乱序执行；后续 ADR-018/ADR-019
  已在这些模块边界内迁移外部 DPI/Spike、CSR/trap/`minstret` 和
  store/MMIO 精确副作用。
- 约束：后续 GPR/CSR/trap/store 提交迁移优先收敛在退休/特权模块接口内；
  不得重新把 ROB 记分板、DPI 或重定向优先级复制回顶层。
- 证据：`myCPU.sv` 从 1342 行缩减到 805 行且不再包含过程块；`make sim`、
  `make ooo_smoke`、
  11 项 CSR 和 40 项 RV32UI 回归通过。重构中遗漏 L1 前端 flush 导出曾被
  pipeline 冒烟捕获，补齐端口后恢复通过，证明该控制必须是显式模块接口。

## ADR-014：minstret 消费架构退休数量而不是 WB 周期

- 状态：已采用；terminal 过渡桥接已删除。
- 决策：`csr_file` 接收两位 `retire_count_i`，普通指令数量只能来自 ROB
  accepted retirement；同步异常不计数，MRET 必须计数。
- 规范依据：RISC-V 特权架构明确规定同步异常指令不退休，而 xRET 会退休；
  因此以“WB valid 且不是 MRET”的旧条件计数既不能表达双退休，也不符合
  xRET 语义。
- terminal 边界：MRET 和 IRQ 前的普通指令均直接由 accepted ROB retirement
  计数；同步异常项不计数，不再存在显式补计路径。
- 不变量：单拍退休数量不得超过2；CSR显式写 `minstret/minstreth` 保持现有
  写优先级；RV32低32位溢出必须正确进位到高32位。
- 验证：新增独立计数器测试，并通过8项smoke、11项CSR和40项RV32UI。

## ADR-015：L0 probe 只消费最新已就绪生产者，并采用两级地址加法

- 状态：已采用，Vivado 时序待签核。
- 问题：ID/EX 预计算 load 地址在 rs1 被后级同拍改写时会失效，原逻辑让可被
  EX2/EXMEM/WB 前递解决的 load-use 仍等待主 DCache 路径。
- 正确性决策：基址选择严格按 EX2、EX/MEM、WB、预计算值的年龄优先级；
  最近生产者未 ready 时必须阻塞，不能越过它使用更老值；probe 与 EX1 store
  overlay 共用同一修正地址。
- 实现决策：EX2 fast bypass 保留独立地址加法器；EX/MEM 与 WB 先选择基址，
  再共享第二个加法器。这样不在最敏感的 EX2 数据前增加共享 mux，同时少一条
  32-bit carry chain。
- 否决方案：64→128 项 L0 仅约 0.11% 周期收益；三个来源全共享一个加法器虽
  缩小 OOC 模块，但全核 Yosys 从7937增至7986 LCs，均已回退。
- 证据：性能总周期94918→88221、IPC 0.834468→0.897813；最终加法结构周期
  不变。Yosys 全核 estimated LCs 7937→7685，cells 18123→17537；full
  regression 76/76。
- 风险：Yosys 不含目标器件布局布线延迟。只有 Vivado 同器件、同XDC的
  post-route WNS/Fmax 能确认板级 IPS；Fmax 若下降超过7.056%，周期收益会被抵消。

## ADR-016：双取指组采用 slot0 优先与固定两项有序队列

- 状态：已采用（双译码/双发射尚未接入，最终时序待统一优化）。
- 决策：每个 fetch group 固定包含 `PC` 和 `PC+4`。slot0 年龄更老；slot0
  预测 taken 时 slot1 必须无效，只有 slot0 顺序时 slot1 才能有效并决定
  下一组 PC；两槽都顺序时 PC 增加8。
- 队列：使用本项目的固定 main/skid 两项结构，一次接收1/2条、每拍向当前
  单译码后端送1条。没有采用通用数组+动态索引，以保持控制含义明确并避免
  大规模移位多路选择器。
- L1修正：预测器为两个槽生成元数据；返回结果按PC匹配main/skid。最老发生
  变化的匹配项产生一次前端重定向，被修正指令和更老项保留，更年轻项清除。
  trap/MRET和后端误预测仍具有更高重定向优先级。
- 历史边界：slot0/slot1 当前共享同一已提交GHR快照，尚未做包内推测历史
  串接；这是准确率优化点，不影响架构正确性。
- 存储实现：当前以两个内容相同的只读IROM bank提供两个独立读口，先完成
  功能；器件原生双读/宽读和跨行ICache接口在双宽功能稳定后统一实现。
- 证据：五项周期88221→87880、退休79206不变、IPC提高0.388054%，
  slot1/group为92.601006%；`make test_dual_fetch`及full 77/77通过。
- 风险：周期收益只有0.386529%，Fmax轻微下降即可抵消。按用户要求当前先
  完成功能，Vivado post-route和集中时序优化后移，不能提前宣称最终IPS提高。

## ADR-017：第二槽先译码分类，保持单 dispatch 作为功能隔离点

- 状态：已采用（双dispatch与rename尚未接入）。
- 决策：两项IF队列同时导出older lane0和younger lane1；lane0继续走现有
  `id_stage`、寄存器读取、ROB allocation和ID/EX，lane1由独立
  `cpu_pair_decode`复用项目decoder产生紧凑metadata。只有lane0实际出队时
  才观察一次成对分类。
- 分类：检测lane0→lane1 RAW、同目的WAW、lane0控制/异常屏障，以及当前首个
  双ALU阶段需要保守串行化的memory、M、CSR、SYSTEM和illegal。首个
  `dual_candidate`仅表示两条独立simple integer ALU，不等价于已经发射。
- 原因：先冻结年龄顺序与依赖语义，可以在不增加第二寄存器读口、双ROB分配
  和执行副作用的情况下验证双宽输入；若直接同时改dispatch/执行/退休，失败
  难以定位在取指、依赖、执行还是精确提交。
- 测量：五项42251个observed pair中，RAW 27277、WAW 12325、control 460、
  serialized 38997、保守candidate 64（类别可重叠）。这否决了“仅增加相邻
  独立双ALU快路就能获得显著IPC”的假设，后续主线必须包含rename和IQ窗口。
- 边界：WAW会被未来重命名消除；memory/M并非永久串行，后续由LSQ和兼容
  执行端口管理。当前lane1不分配ROB、不读操作数、不执行、不退休。
- 验证：`make test_pair_decode`、`make test_dual_fetch`、固定性能5/5和full
  regression 78/78通过；周期/退休保持87880/79206。按用户要求未运行Yosys。
- 风险：新增组合译码会影响未来前端/dispatch关键路径和面积，但在所有功能
  闭环前只登记风险，不做时序结论。

## ADR-018：terminal 状态只由 accepted ROB head 推进

- 状态：已采用；store/MMIO 后续已按 ADR-019 迁到 ROB-head tagged sink。
- 决策：WB 只按 tag 写 ROB completion，不再直接形成 GPR/CSR、trap 或外部
  退休。只有 `retire_offer & retire_accept` 的 head 项可以更新 GPR、CSR、
  `minstret`、trap/MRET/IRQ 状态并送入 DPI/Spike。
- 中断边界：IRQ pending 时 retirement capacity 降为1；接受最老正常 head 后，
  用该项 `next_pc` 作为中断 PC 并清除所有更年轻项。旧第三 GPR 写口恒无效，
  被中断指令的结果走普通 ROB commit lane。
- CSR 单口：lane0 为 CSR 时，ROB 不接受 lane1，即便它已 ready 且总退休容量
  为2。这样 CSR 文件只需要一个年龄确定的架构写口；年轻 CSR/普通指令下一拍
  再退休。
- terminal/recovery 优先级：head 同步异常、MRET 或 IRQ retirement 比年轻
  branch recovery 更老，必须先触发全清；普通 retirement 在 recovery 拍仍被
  抑制。活动 ROB 不把自身产生的 trap flush 重新接回通用 flush 口，以避免
  retirement→trap→ROB 的组合环。
- younger side-effect kill：同步 terminal 在 WB completion 已知时先杀当前
  年轻 MEM token，下一拍才由 ROB head 更新特权状态。该早杀保持现有顺序 LSU
  正确，但不是未来乱序 store 的最终方案。
- 证据：`test_rob` 的 IRQ/CSR 新场景、CSR 13/13、full 78/78；固定五项退休数
  79206 不变，退出边界合计增加5周期；pipeline 出现11个真实双退休周期。
- 风险：本 ADR 本身不包含 LSQ；投机访存仍受 ADR-019 的保守 older-store
  barrier 限制。全部功能完成前按用户要求不运行 Yosys/Vivado。

## ADR-019：store 使用 ROB-head tagged sink，early load 版本在 EX1 采样

- 状态：已采用；LSQ 尚未实现。
- 决策：流水 store 只按 tag 写 ROB completion metadata；只有无异常 ready
  lane0 store 才向 MEM sink 提交 `{tag,addr,wdata,be,is_mmio}`。sink 接受后
  寄存 done tag，ROB 只退休匹配 tag 的 head；异常 store 直接在 head trap，
  不等待或产生内存副作用。
- 连续请求：不能只保存一个无 tag 的 done 位，否则下一条连续 store 会错误
  复用前一条确认。新 tag 即使 valid 连续为1也必须独立发出一次。
- load 过渡规则：LSQ 建成前，任何更老 live store 都阻塞 load。每次 store
  sink fire 递增 store epoch；early L0 data 与 epoch 必须在实际探测的 EX1
  同拍锁存，不能到 EX2 才采样。MEM 发现版本变化就重放主 DCache。
- 否决方案：仅在EX2采样epoch。`divtest`证明同拍store commit会把EX1旧数据
  配上EX2新epoch，在 `0x800002d4` 错读6而不是100。
- 证据：`test_dcache`、`test_rob`、CSR 13/13、performance 5/5、full 79/79。
- 风险：全局epoch和“任意older store”屏障都很保守；未来应由LSQ地址年龄、
  byte overlap、forwarding与replay替代。

## ADR-020：停止双发射后端，改为乱序单发射

- 状态：已决定，尚未实现乱序结构。
- 决策：每拍最多rename、dispatch和issue一条；保留当前双取指作为前端缓冲，
  保留两槽退休接口用于排空完成积压，但不建设第二组操作数、双rename、双
  dispatch或双issue。
- 执行含义：单发射仍允许整数/分支、LSU、MDU解耦，并允许等待队列中的一条
  ready younger 指令越过 blocked older 指令。多周期完成冲突用完成仲裁解决。
- 原因：当前单发射健康IPC已约0.9，双发射峰值收益受相邻依赖与FPGA多端口
  PRF/IQ成本限制；单宽rename/IQ能先验证乱序正确性和长延迟隐藏能力，显著
  降低恢复、写回和验证状态空间。
- 路线：先恢复被保守ROB pending stall破坏的顺序性能，再依次接入单宽
  RAT/free list/PRF、IQ单选择口、解耦执行与LSQ。
- 性能门禁：单发射理论IPC不超过1。普通五项目标相对健康基线提升3%～10%，
  load miss/DIV定向目标15%～35%；最终只用IPC×Fmax评价IPS。

## ADR-021：consumer携带精确ROB producer tag，L0值通过年龄/版本门禁

- 状态：已采用，作为乱序单发射阶段0的过渡依赖协议。
- 决策：ROB按架构rs查询youngest live writer，并返回generation tag、ready和
  value。ID/EX分别保存rs1/rs2的producer identity；pending不再阻塞dispatch，
  consumer在EX1只接受相同tag的EX2、EX/MEM或ROB结果。ID/EX被阻塞时粘住已
  返回值；tag槽号相同但generation不同必须拒绝。
- completion边界：ROB exact-tag口可观察本拍accepted completion，避免不必要
  的额外等待；异常producer不供值，其年轻consumer最终由precise trap清除。
- load边界：L0是snapshot而非已完成值。它只有在没有older live store且采样
  epoch仍匹配时才能唤醒consumer；MEM replay正式响应优先于EX/MEM保存的旧
  early bypass。
- 否决/修复证据：只加tag但不加L0最终值门禁时，branch、linkedlist、sort分别
  暴露replay优先级、dependent store早醒和epoch变化窗口；加入两项门禁后五项
  全过。临时PC调试打印未保留。
- 结果：五项295464→126393 cycles，commits保持79206，IPC 0.268073→0.626664；
  `test_rob`、`test_dcache`、CSR 13/13、full 79/79。
- 后续：该协议不是RAT/PRF/IQ。阶段1应把架构rs查询替换成单宽物理寄存器映射；
  LSU剩余主要阻塞由LSQ地址消歧、转发和replay解决。

## ADR-022：未退休 CSR 写通过 ROB 年龄/地址查询供执行旁路

- 状态：已采用；CSR 架构状态仍只在 ROB head 提交。
- 问题：CSR 写在 WB 完成后可能因更老 head 未 ready 而长时间留在 ROB。
  年轻同地址 CSR 此时已看不到 EX/MEM 或 MEM/WB，若直接读取 CSR file 会越过
  该写。官方数据集在 `0x8000040c` 因此把 x15 错写为旧 `mscratch` 值
  `0x1200f677`，而 Spike 期望前一条写入的 `5`。
- 决策：EX2 CSR 用自身 generation tag 和 CSR 地址查询 ROB。ROB 只扫描当前
  项之前的年龄区间，对同地址、ready、无异常、`csr_write=1` 的项按年龄覆盖，
  返回最年轻写值；read-only 项跳过，自身和更年轻项排除。
- 硬连零边界：当前 `SATP` 不实现可写状态，必须与既有EX/MEM、MEM/WB、
  commit旁路一致地拒绝ROB写旁路，不能让投机结果伪造CSR file状态。
- 优先级：最新的 EX/MEM 写 > MEM/WB 写 > ROB 中已完成未退休写 > 本拍
  accepted commit > CSR file。该顺序对应从年轻到年老/架构状态的可见性；
  实际 CSR file 写入没有改变，仍由 accepted head 独占单口。
- 否决方案：只要存在任意 older CSR 就阻塞当前 CSR dispatch。它正确但会把
  不同地址、已完成的 CSR 也串行到退休，违反当前以 IPC 为第一目标的约束。
- 证据：新增 `tb_rob` 自身/年龄方向检查；CSR 13/13、full 79/79；完整
  `make run_core_diff` 在 560390643 cycles / 380344568 commits 到最终自旋点；
  固定五项仍为126393 cycles / 79206 commits。
- 风险：16项组合扫描可能进入 CSR 执行时序；功能完成前按用户要求不运行
  Yosys/Vivado，未来综合后可用 CSR scoreboard/小型有序写队列替代。

## ADR-023：ROB 年龄消歧/字节转发与 DCache 已接受事务优先

- 状态：已采用，作为独立 LSQ 之前的可回归过渡结构。
- 问题：ADR-019 的“任意更老 live store 阻塞 load”在官方 v2 同镜像上把
  `load_wait` 从历史基线约 50.1M 放大到 135.5M，是当前 0.6787 IPC 的主要
  回退来源。直接按地址放行后，性能程序又暴露 DCache `S_RESP` 的协议漏洞：
  该状态对新 ROB-head store 错误拉高 ready，但 `store_fire` 只在 `S_IDLE`
  发生，导致 store 被 ROB 退休却没有写 cache/DRAM。
- 年龄规则：load 查询自身 generation tag 之前的 ROB 年龄区间；地址未知的
  store 阻塞，异常 store 跳过，MMIO/uncached 保持强序。cacheable store 地址
  已知后，只对同一对齐字且 byte-enable 重叠的 load 形成依赖。
- 转发规则：按 oldest→youngest 合并匹配 store 的 byte lane，年轻 store
  覆盖年老 store；累计 mask 完整覆盖 load 所需 byte-enable 时直接把合并字
  送入 MEM/WB。无重叠直接放行；部分覆盖暂时等待，留给正式 LSQ 的
  cache-base + overlay replay。
- 事务规则：`S_RESP` 不再接受新请求；已经到达的 load response 和安全 L0
  hit 优先完成，ROB-head store 在 DCache idle 后重试。`tb_dcache` 明确断言
  held load response 期间 store 不得看到 ready。
- 命中快路：主 DCache 数据阵列本来就是异步读，hit 改为请求拍直接返回，
  miss/refill 继续使用注册响应。这消除了固定 `S_RESP` 命中气泡，但增加了
  cache tag/data→MEM/WB 的组合路径。
- A/B：相同五项、固定 79206 commits，`126393/IPC 0.626664` → 非别名放行
  `122260/0.647839` → store forwarding `113094/0.700355` → 响应仲裁
  `112861/0.701801` → 主 hit 快路 `105097/0.753647`。最终周期减少 16.85%，
  IPC 提升 20.26%；Spike 性能 5/5、CSR 13/13、full 79/79。
- 剩余瓶颈：Sort 的 13662 个 LSU stall 中，8417 为 commit-port、5131 为
  older-store、114 为 DCache wait。下一阶段应实现自主命名的 store buffer/
  LSQ 和单选择口 IQ，不能继续用 DCache 小参数假装完成乱序。
- 风险：没有 Yosys/Vivado Fmax、面积和功耗证据；异步 main-hit 快路可能降低
  Fmax。按用户要求先完成功能，功能闭环后必须以 IPC×post-route Fmax 决定
  是否保留或改成小型一级数据值缓存。

## ADR-024：先建立tagged Load返回，再开放等待窗口

- 状态：已采用基础接口；通用乱序load完成队列尚未实现。
- 问题：把16项等待队列直接插入现有固定流水后，年轻load可能在旧load/store
  周围改变MEM可见token。原DCache返回只有`valid/data`，L0和MEM默认“返回值
  属于当前EX/MEM token”，因此`divtest`在`lw x1,44(sp)`取到3而非
  `0x8000085c`；零延迟窗口也使`linkedlist`栈load取到0而非`0x80140000`。
- 决策：DCache CPU侧增加参数化opaque request id，myCPU当前连接12位ROB
  generation tag；miss接收时锁存id，所有refill/held响应返回该id，main hit返回
  当拍id。MEM只消费与当前load token精确匹配的响应。后续独立load completion
  queue必须用同一tag写ROB/PRF或在generation失效时丢弃。
- 同时否决store同周期ack：94169 cycles / IPC 0.841105相对注册ack的
  94290/0.840025收益只有0.128%，却在完整回归出现已经越过ROB槽位的重复WB
  completion。保留sink fire后下一拍寄存done tag，并禁止store lane0同拍退休
  lane1，优先保证精确副作用边界。
- 否决的IQ证据：全指令IQ+MEM精确唤醒为102513 cycles / 78845 commits /
  IPC 0.769122且divtest FAIL；保留直接路径的窗口原型最好IPC 0.572656且
  linkedlist FAIL。原型均已删除，不能作为现有架构描述。
- 接受证据：tagged response和注册store ack下`test_dcache`、`test_rob`、
  `c_tests/main`与full 79/79通过；五项94290/79206/0.840025，性能中性。
- 后续状态：单项按tag收集、branch/terminal recovery迟到响应丢弃已由
  ADR-025/026完成；下一步设计保留普通顺序direct path、仅缓存blocked token
  的单选择等待窗口。

## ADR-025：一个tagged pending-load槽先于等待窗口

- 状态：已采用；这是单项非阻塞完成，不是通用IQ、LSQ或多miss cache。
- 问题：tagged DCache response已经能说明返回属于哪个ROB token，但冷miss仍把
  EX/MEM整体占住，年轻独立指令无法前进；直接加入IQ又会改变MEM可见token并
  复现旧L0/返回归属错误。
- 决策：MEM只增加一个pending-load槽。pipeline load请求确实拥有DCache端口且
  miss被接受时，保存完整MEM/WB metadata和ROB tag，释放当前token而不写WB；
  response按保存tag匹配后占用单一MEM/WB完成口。当前EX/MEM结果与pending返回
  同拍时pending优先，当前token保持并在下一拍重试。
- 请求所有权：ROB-head store与pipeline load分别形成request-valid；禁止用共享
  `dcache_req_valid/ready`推断load fire，否则store提交会伪造load detach。
- L0一致性：DCache接受miss的同拍以及整个refill busy期间，不允许年轻load保存
  L0快照；否则可能在requested word已经返回但整行尚未commit时消费旧数据。
- 控制恢复：miss detach不是branch completion。分支恢复和predictor update只看
  ordinary current-result fire，避免DCache请求ready进入恢复组合锥。
- 性能证据：相同79206 commits，94290/0.840025变为94314/0.839812，净退化24
  cycles；因此只把它作为乱序正确性基础保留，不声称IPC收益。`test_dcache`通过，
  fixed performance 5/5，full 79/79。
- 否决伴随实验：无独立LSQ时让store进入已提交缓冲并提前离开ROB，会使ROB年龄
  查询和L0 store forwarding失去该store。pipeline/branch/sort退化且divtest、
  linkedlist错误，已完全回退。以后必须先让LSQ/committed-store结构承担地址、
  byte-enable与转发查询，再考虑store退休解耦。
- 风险：pending槽暂不支持第二个load miss。恢复后的live-tag查询和失效响应
  丢弃已实现，但未来IQ仍需覆盖多执行单元同拍完成、第二个load阻塞和replay。

## 关键问题处理索引

| 问题 | 当前方法 | 后续方法 |
|---|---|---|
| 精确异常 | accepted ROB head 触发并清空年轻项 | 增加LSQ/长延迟取消后的系统级压力测试 |
| 分支误预测 | 后端 flush + predictor | branch mask/checkpoint，恢复 RAT/free list/GHR |
| 双取指顺序/恢复 | slot0优先、两项main/skid、L1按队列项修正 | 双译码后加入包内依赖和预测checkpoint |
| WAW/WAR | 顺序流水避免 | 单宽显式重命名消除 |
| RAW | ID/EX携带精确ROB producer tag/ready，EX1按tag等待结果 | PRF busy/tag + IQ wakeup/select |
| load-use/L0早探测 | 最新已就绪producer前递；未就绪阻塞；EX2独立+老两级共享加法 | LSQ地址/数据ready与replay |
| 完成写回冲突 | ROB 两口年龄优先；兼容第三口恒无效 | 单发射、多周期返回的完成仲裁/结果队列 |
| store 副作用 | ROB-head tagged MEM sink | LSQ 等待 ROB commit，沿用tagged sink出口 |
| MMIO | uncached 顺序访问 | ROB head 独占发起 |
| CSR | EX2运算；相邻流水+ROB年龄/地址旁路；ROB head单口提交 | rename后保持同地址顺序，评估CSR scoreboard/写队列 |
| interrupt | accepted最老head后采样并ROB全清 | 增加CSR/IRQ相邻与多完成源压力测试 |
| 取消后的迟到完成 | generation精确匹配；pending槽查询ROB live tag；被恢复/终止杀死的响应按tag吞掉 | 扩展到MDU、多槽LSQ和同拍多完成压力测试 |
| 日志开销 | current 覆盖、PASS tail、FAIL gzip | v2 单文件字节上限与结构化 MMIO trace |
| 性能归因 | DPI 事件统计 | ROB/IQ/LSQ/full/replay/端口占用事件 |

## ADR-026：被杀未决Load使用tombstone消费迟到响应

- 状态：已采用。
- 问题：冷miss离开EX/MEM后，分支恢复或精确异常可能先杀死其ROB项；DCache
  事务不能物理取消，迟到数据既不能写回，也不能因无人ready而永久堵塞cache。
- 决策：ROB提供完整generation tag存活查询。同拍接受的分支恢复只保留恢复
  指令及更老tag，trap/MRET/IRQ终止退休和全局flush判定全部tag失效。MEM中的
  被杀pending槽保留tag作为tombstone，匹配DCache响应到达时无条件握手并丢弃，
  随后释放槽；live响应仍通过单一MEM/WB完成仲裁。
- 不变量：失效tag不产生GPR/CSR/store/MMIO副作用；错误generation响应不能清
  tombstone；DCache已有请求最终必须被消费。
- 证据：ROB与MEM/DCache定向PASS，整机性能5/5和完整回归79/79；相同性能镜像
  保持94314 cycles / 79206 commits / IPC 0.839812，因此本决策是性能中性门禁。

## ADR-027：miss detach必须存在可隐藏的年轻工作

- 状态：已采用。
- 问题：无条件把每个冷miss转入单项pending槽，在官方v2上从469043184退化到
  474670719 cycles（+1.20%）。单完成口响应仲裁和保守L0门禁的代价超过当前
  顺序issue能够制造的并行收益。
- 决策：只有注册EX2槽已经存在年轻非Load token时才detach；没有可隐藏工作的
  miss保持原EX/MEM token并直接等待response。判断只使用注册valid/control，
  不把DCache ready拉进新的控制组合环。
- A/B：短性能从94314改善到94300 cycles；v2从474670719改善到472692801
  cycles，追回1977918 cycles，但仍比阶段0.6慢3649617 cycles（0.778%）。
- 否决：试图只阻塞“与refill相同16B line”的L0 probe时，linkedlist提前以
  1943 commits失败，证明L0哈希替换/同拍更新危险域尚未被该比较完整描述；已
  回退为refill期间全局禁止L0快照。

## ADR-028：乱序单发射采用影子重命名和分阶段激活

- 状态：shadow RTL与定向测试已实现，尚未接入活动数据通路。
- 参考：RSD 的 RenameLogic/ActiveList/Scheduler/LoadStoreUnit 用于划分职责；
  RIDECORE 用于交叉检查 Verilog/FPGA 边界；BOOM 用于核对 rename、ROB、IQ、
  LSU 和恢复不变量。MyCPU 不复制外部 RTL，也不继承其多发射宽度。
- 决策：先为现有 blocked-token 槽补定向测试；随后建立 48 项 PRF、单端口
  RAT/RRAT/free-list/busy table，并先以 shadow 模式检查映射守恒，不改变架构
  结果。shadow 通过后才接通顺序 issue，再将单项槽替换为参数化 IQ。
- IQ 起步深度为 4，选择规则为最老 ready 且端口兼容，每拍最多一项；深度保持
  参数化，只有 occupancy/full 事件和 FPGA PPA 证据支持时才向目标 12 项扩展。
- 恢复第一版不为每个分支复制整张 RAT/free-list；使用小 ROB 上的存活项扫描
  重建投机映射，恢复期间暂停 rename。待正确性和性能证明扫描成为瓶颈后，再
  比较分支 checkpoint。
- 接受门禁：每个活动切换点必须通过模块定向、全核 lint、Spike/CSR/full/v2
  同镜像回归；失败实验记录后不得进入绿色 checkpoint。
- 实施记录：checkpoint 02A已建立48项PRF、RAT/RRAT/free-list和ready位图，
  `test_rename_shadow`及相邻ROB/blocked门禁通过。ready位图的反值即busy语义；
  ROB的new/old physical字段和活动操作数路径尚未接线。由于本机Spike构建仍缺
  Boost.Regex，本决策要求的活动切换门禁尚未满足。

## ADR-029：本机 Spike 使用 MSYS POSIX ABI 独立链接路径

- 状态：已采用，checkpoint 02B门禁通过。
- 问题：UCRT64 Verilator可正常生成模型，但官方Spike直接用UCRT64构建会遇到
  POSIX系统调用和链接兼容问题；MSYS2 Boost 1.90又不再提供旧式Boost.Regex
  链接库，导致活动rename前的full/v2硬门禁长期不可运行。
- 决策：保留UCRT64 Verilator作为模型生成器；当`HOST_MSYS_POSIX=1`时，显式用
  MSYS `/usr/bin/g++`、`ar`和官方Spike静态库构建生成模型。官方Spike配置使用
  `--with-boost=no --with-boost-regex=no`与必要兼容宏；默认make路径保持原语义。
- 镜像兼容：`tests/convert_all.py`只在目标objcopy不可用时使用受限的ELF32
  little-endian section提取后备实现；graph和pipeline均已与官方objcopy做
  byte-for-byte核对，不把后备实现扩展成通用ELF链接器。
- 证据：可执行文件移走后能够从生成模型重新链接；full 81/81、性能5/5、v2
  全量Spike差分PASS。由此解除ADR-028的工具门禁，但shadow RAT/PRF仍未接入，
  下一步必须单独证明活动重命名正确性。

## ADR-030：分支恢复扫描必须保留全部存活物理目的

- 状态：恢复接口已实现并定向验证，活动RAT/PRF尚未切换。
- 问题：误预测时直接令RAT=RRAT会丢掉比分支更老但未退休的writer；只保存每个
  架构寄存器的最终存活映射又会错误释放被后续WAW覆盖的physical，而更老的存活
  consumer仍可能引用该physical。
- 决策：16项ROB在接受恢复的组合拍按年龄从head扫描到recovery tag（含恢复项），
  同时输出两类信息：每个arch的最年轻存活new physical用于重建RAT，以及所有
  存活writer的new physical位图用于重建free-list。恢复拍暂停rename。terminal
  trap/MRET/IRQ仍用RRAT全量恢复；普通分支不做错误的全量回滚。
- 双退休：rename按lane0后lane1应用RRAT更新，lane1为年轻项；两条old physical
  都释放，allocation最后清除其同拍复用项。
- 证据：rename/ROB/retire定向PASS，统一runner 2/2和全核lint PASS；测试包含
  x5的p32→p33存活WAW、p35年轻杀死和completion tag→p32 identity。03A不改变
  活动GPR/ROB physical字段，完整Spike门禁留给03B活动切换。

## ADR-031：活动rename先保持现有单项issue边界

- 状态：已采用，checkpoint 03B门禁通过。
- 决策：RAT/RRAT/free-list/48项PRF先独立进入真实数据路；ID从RAT映射PRF读取，
  ROB保存new/old physical，accepted completion写PRF，accepted retirement更新
  RRAT并释放旧映射。架构GPR暂作退休镜像，避免把rename、通用IQ和外部架构状态
  迁移混成一个不可定位的大改动；
- 调度边界：继续单rename、单dispatch、单issue和现有一个blocked-token槽。
  producer-valid只用于精确ROB身份唤醒当前被阻塞token；通用IQ接入时必须把所有
  源/目的和完成仲裁收敛到physical identity，不能把架构rd旁路扩成多项调度器；
- 复位断言：SoC安全复位有同步延迟，rename/PRF assertion只在实际观察到reset后
  武装；功能状态仍同步复位，不用assertion门控掩盖真实运行错误；
- 证据：模块定向、CSR、相同78项full测试、五项性能和官方v2全量均PASS；性能与
  02B逐项一致。由此允许进入深度4、oldest-ready、单选择口IQ阶段，但不宣称当前
  已有通用IQ、LSQ或完整乱序单发射。

## ADR-032：LSQ之前的IQ只允许年轻simple-ALU越过

- 状态：模块已实现并定向验证，活动接线待04B；
- 决策：深度4紧凑队列按年龄选择。队头ready时可发任何类；队头阻塞时，只把
  无load/store/control/MDU/CSR/system/exception副作用的年轻整数token纳入候选，
  并选择其中最老ready项；
- 原因：当前store虽在ROB head产生副作用、load也有older-store查询，但尚无独立
  LSQ、load replay和端口仲裁。先扩大整数等待窗口可隔离IQ正确性，避免用未完成
  内存顺序机制冒充通用oldest-ready；
- 唤醒身份：队列只接受ROB认可的physical WB；architectural rd和单项blocked槽的
  ROB producer tag不得成为多项IQ唤醒键；
- 证据：`test_issue_queue`覆盖精确/错误physical、双源、同拍事件、满队列、压紧、
  受限越过和flush；相邻4/4、全核lint、pipeline中性。04A不改变活动调度。

## ADR-033：04B启用深度4 IQ，但LSQ前只开放simple-ALU越过

- 状态：已采用并通过完整v2门禁，作为checkpoint 04B；
- 决策：用深度4紧凑IQ替换`id_ex_reg + blocked slot`，保持单rename/dispatch/select/issue
  和顺序retire。队头ready可发任意类；队头blocked时只允许年轻side-effect-free
  simple-ALU越过；load/store/control/MDU/CSR/system/exception不旁路队头；
- 身份：源、目的、EX2/MEM/accepted-WB唤醒和early D-cache基址前递统一使用physical tag。
  architectural rd只能用于提交镜像和对外架构状态，不能充当乱序相关性键；
- 理由：没有LSQ、memory violation detection和replay时，放开年轻load/store会把未知别名
  风险引入功能阶段。受限策略虽未获得性能收益，但把IQ正确性和内存顺序机制分开验证；
- 代价：五项100087 cycles，比03B慢6.17%；深度8只改善5 cycles，拒绝用容量掩盖调度
  瓶颈。v2为492872745 cycles，比03B慢4.27%。04B只作为功能checkpoint，下一阶段必须
  用最小LSQ或更精确的安全选择提升有效越过。

## ADR-034：调度器valid不得依赖下游ready，认可查询拆成独立组合锥

- 状态：已采用；最终lint `UNOPTFLAT=0`；
- 问题：IQ direct candidate、rename free-list、ROB completion认可、MEM pending response和
  store commit ready曾形成跨模块组合返回路径；关闭告警会把仿真收敛和综合时序风险留在设计中；
- 决策：rename ready只表达资源；IQ issue valid/data先于ready/fire确定；ROB source和load-order
  查询从主retire组合块拆出；pending load在控制转移拍让路；store-done为寄存valid，ROB按tag接受；
- 验证：52模块lint零环；最终构建、四项定向、CSR、full和性能均PASS。任何后续LSQ仲裁仍须
  遵守“offer valid不依赖consumer ready”的接口契约。

## ADR-035：LSQ先独立验证，再替换ROB内存顺序查询

- 状态：05A独立模块已采用，活动接线留给05B；
- 决策：深度8紧凑LSQ只分配load/store，按分配顺序表达程序年龄，并用exact ROB tag更新；
  未知旧store或MMIO阻塞，非别名放行，同word完整字节覆盖可forward，部分覆盖在replay/merge
  完成前阻塞。store仍只能随ROB head提交；
- 恢复：全flush清空；普通分支用当前ROB head index与recovery index的环形距离丢弃年轻项。
  sparse memory queue不能仅搜索branch tag，因为branch本身通常不占LSQ；
- 接线策略：05A不例化，避免同时改变IQ与memory ordering。05B必须让ROB和LSQ对memory token
  的allocate/update/retire/recover同fire，并先保留ROB查询作断言shadow，逐拍比较结果后再删除；
- 证据：独立定向PASS、功能类lint零告警、smoke 13/13、full 80/80、pipeline与04B相同。

## ADR-036：先以同容量影子LSQ证明全生命周期等价，再切换查询权威

- 状态：05B已通过全量门禁，以`checkpoint-05b-shadow-lsq`存档；
- 决策：整机例化16项LSQ，与ROB容量相同，避免影子阶段引入额外满队列背压；memory token使用
  同一dispatch fire与exact ROB tag分配，store metadata、双退休、branch recovery和trap flush
  同步广播；
- 比较：ROB继续驱动MEM load阻塞/转发和head-store commit。LSQ结果只进入逐拍断言，要求所有
  控制位和数据完全一致；先证明状态演进等价，再在05C交换权威/影子方向；
- 理由：同时改变状态保存、恢复、load顺序判定和store提交，会让第一个失配无法归因。影子阶段
  可在不改变架构行为和周期数的情况下覆盖长程序的稀疏memory年龄、环绕和恢复组合；
- 证据：全量v2以492872745 cycles / 380344568 commits / IPC 0.771689 PASS，首次最终自旋
  为cycle 492872729；结果与04B基线完全相同；
- 限制：影子LSQ不等于活动内存乱序，不允许据此开放年轻load/store，也不宣称IPC收益。

## ADR-037：LSQ权威切换必须覆盖MEM、head-store与EX2 early-load全部消费者

- 状态：05C已通过全量门禁，以`checkpoint-05c-active-lsq`存档；
- 决策：MEM load的阻塞/转发与head-store payload使用LSQ；ROB查询只保留作反向比较；
- early路径：不禁用已有fast bypass，而是给LSQ增加第二个只读年龄/别名查询口。该口
  遇到旧store未知地址、MMIO或同word字节重叠时阻塞，保留原性能同时消除ROB隐式依赖；
- 精确性：ROB仍决定head和retirement，只把store tag交给LSQ查询，不允许LSQ独立提交；
- 证据：全量v2以492872745 cycles / 380344568 commits / IPC 0.771689 PASS，首次最终自旋
  为cycle 492872729，与05B完全相同；
- 限制：当前没有memory越过、violation/replay或部分字节merge。
