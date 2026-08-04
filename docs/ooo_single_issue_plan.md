# MyCPU 乱序单发射改造与验证路线

## 1. 目标定义

当前主线改为自主设计的乱序单发射后端：每周期最多重命名、dispatch 和 issue
一条指令，但允许多条指令驻留在 ROB/等待队列中，并允许较年轻的 ready 指令
越过等待 load、MUL 或 DIV 的较老指令执行。执行可以乱序完成，架构状态仍严格
按 ROB 年龄退休。

“单发射”不等于“只有一个执行单元”。计划保留整数/分支、LSU 和 MDU 的解耦
执行能力，由一个统一选择口每拍最多接受一条新指令；多周期单元返回与新发射
结果发生冲突时，必须经过完成仲裁。当前双取指和两项 IF 队列可以保留作为前端
供给缓冲，但 lane1 不再向双 dispatch 扩展。

当前 RTL 仍是顺序单发射。RAT、free list、PRF、IQ 和 LSQ 都尚未实现，本文
描述的是实施路线，不是现状。

## 2. 性能目标与停止条件

- 单发射 IPC 理论上限为 1；不得用当前临时低 IPC 基线夸大乱序收益。
- 首先恢复不带保守全局 ROB 依赖阻塞的健康顺序基线，历史参考为
  87885 cycles / 79206 commits / IPC 0.901246。
- 乱序改造第一阶段目标：相同五项镜像、相同退休数下，IPC 提升至少 3%，且
  Verilator 全量回归通过。
- 对 load miss、DIV 密集定向程序单独测量延迟隐藏能力，目标周期减少 15%以上。
- 最终 IPS 以 `IPC × FPGA Fmax` 判断；若 Fmax 下降抵消 IPC 收益，则暂停扩大
  窗口并优化结构。所有功能完成前按用户要求不运行 Yosys/Vivado。

## 3. 必须保持的不变量

- 一拍最多分配/重命名/dispatch/issue 一条，不允许 lane hole。
- 完成可乱序；GPR、CSR、store、MMIO、异常、MRET 和中断只从 accepted ROB
  head 改变架构状态。
- x0 永远映射到固定零值，不分配物理寄存器。
- 被 branch recovery、异常或 IRQ 清除的 tag，不得写 PRF、ROB、DCache 或 MMIO。
- store 只有成为无异常 ROB head 后才发出副作用；load 必须检查全部更老 store。
- Spike 只消费年龄有序退休事件，不能消费执行完成顺序。

## 4. 分阶段实施

### 阶段 0：恢复可信顺序性能基线

- 保留当前 79/79 功能基线和精确 store commit。
- 已完成：consumer携带精确producer generation tag/ready，EX1按tag读取
  EX2、EX/MEM或ROB结果；ID/EX阻塞时保存结果，全局ROB pending stall已删除。
- 已完成：L0 load snapshot在唤醒consumer前同时检查older live store和store
  epoch，MEM replay正式响应优先于旧early bypass。
- 已否决仅凭“producer tag 当前仍在固定流水级”放行；consumer 到达执行点前
  producer 仍可能离开，性能套件有4/5失败。
- 增加 ROB producer 离开固定流水级但尚未退休的定向测试。

完成门禁：`make test_rob`、`make test_dcache`、`make run_csr`、
`make perf_baseline`、`make regression`。

### 阶段 1：单宽重命名

- 建立本项目命名的单端口映射表、物理寄存器空闲表和 PRF。
- 每拍最多为一条写 rd 的指令分配新物理寄存器；ROB 保存新/旧物理目的。
- retirement 才释放 old physical destination；恢复时精确撤销年轻映射。
- 先保持顺序 issue，证明重命名本身性能中性且架构结果不变。
- checkpoint 02A已完成未接线shadow实现：48项PRF、RAT/RRAT、free-list、
  ready/busy语义、同拍释放再分配和恢复定向均通过；活动ROB和操作数路径尚未切换。

### 阶段 2：单选择口等待队列

- 前置门禁：load返回必须携带发起ROB generation tag；恢复后失效tag不得写
  ROB/PRF。单项pending completion、ROB live-tag查询和迟到响应丢弃已经完成，
  下一步扩展blocked-token等待窗口与多执行源完成仲裁。
- 建立紧凑等待队列，保存两个物理源 tag/ready/value 和执行类别。
- 每拍从全部 ready 项中按“最老优先、端口兼容”选择最多一条。
- ALU/branch、LSU、MDU 解耦；多周期结果通过统一完成仲裁写 PRF 与 ROB。
- branch 结果按 ROB tag 清除更年轻 IQ/执行请求，并恢复映射状态。

### 阶段 3：LSQ 与精确存储

- 把现有 ROB-head tagged store sink 演进为单入队的 load/store queue。
- load 对更老 store 做地址状态检查、byte-enable 重叠和最年轻匹配转发。
- 地址未知时先保守等待；之后再以 replay 方式逐步开放推测 load。
- MMIO load/store 保持 ROB-head 独占，不进入普通 speculative DCache 路径。

### 阶段 4：恢复、异常与压力验证

- 覆盖 branch recovery 与 load/MUL/DIV 同拍完成、迟到响应、ROB 回卷和 tag
  generation 复用。
- 覆盖异常 store、异常 load、CSR/MRET/IRQ 紧邻长延迟指令。
- 加入 directed random 指令流，比较 Spike 退休结果并限制失败日志体积。

### 阶段 5：PPA 与窗口调优

- 功能全闭环后才运行 Yosys/Vivado。
- A/B 比较 ROB/IQ/LSQ 深度、PRF 规模、完成仲裁和旁路层级。
- 只保留最终 IPS 提升且全回归不退化的方案。

## 5. 当前状态（2026-08-02）

- 已有双取指、lane1 译码观察、16 项 ROB、年龄退休和 generation tag。
- store 已改为 ROB-head tagged sink；异常 store 不发副作用。独立 LSQ 尚未
  建成，但 load 已按 ROB 年龄、地址和 byte-enable 放行已知非别名 store，并
  对完整覆盖执行 oldest→youngest 字节合并转发；unknown/MMIO/partial overlap
  仍保守等待。
- L0 early load 数据与 store epoch 在 EX1 同拍锁存，跨 store commit 的旧快照
  会在 MEM 重放。
- 阶段0已实现：ROB返回youngest producer identity和exact-tag结果；ID/EX保存
  两个源tag/ready，EX1等待精确结果。阶段0.5进一步修复DCache `S_RESP`
  假ready丢store，加入load/store消歧、完整覆盖转发和主hit同拍返回；后续
  更老store元数据提前可见及commit-store并行load probe把稳定点推进到
  94290 cycles / 79206 commits / IPC 0.840025。
- 阶段0.6已为DCache load request/response增加12位ROB generation tag，full
  79/79且性能完全不变；store sink使用fire后下一拍寄存done tag。
- 阶段0.7已增加一个tagged pending-load completion槽：冷miss可脱离EX/MEM，
  年轻非访存token能先通过MEM，旧Load随后按保存tag完成；DCache接受miss同拍和
  refill busy期间禁止年轻L0快照。该结构full 79/79，但五项为94314/79206/
  0.839812，比阶段0.6多24 cycles，因此是正确性基础而非性能收益。
- 两个等待窗口原型已否决并删除：全指令IQ为IPC 0.769122且divtest错误，
  零延迟窗口最好0.572656且linkedlist错误。下一步不是重新接回原型，而是先
  完成按tag收集/丢弃/replay的load completion边界，再只缓存blocked token。
- `make regression` 当前 79/79；`make run_csr` 13/13；固定性能程序 5/5。
- 阶段0.6官方v2 core diff基线为469043184 cycles / 380344568 commits /
  IPC 0.810895并到达最终自旋，后续load completion/replay改动应以此比较。
- 阶段0.8已完成恢复后迟到响应live-tag丢弃门禁：分支恢复和终止退休都能让
  pending槽转成tombstone，匹配响应只被消费不写回；性能仍为94314/79206/
  0.839812，full 79/79。
- 阶段0.9把miss detach限制为“EX2已有年轻非Load工作”：短性能为94300/
  79206/0.839936，v2为472692801/380344568/0.804634，正确通过但仍落后阶段0.6
  v2基线0.778%。按line放宽L0门禁的实验使linkedlist失败并已回退。
- 当前活动 RTL 已接入一个只缓存blocked token且保留direct path的单项槽：
  老 token 未就绪时可让一条年轻ready简单ALU先发射，WB按generation tag唤醒
  老 token。`test_blocked_issue`现已覆盖精确generation、spill/WB同拍、双源
  唤醒、当拍consume和flush；统一runner单suite 1/1通过。整机同镜像A/B、full、
  性能和v2仍未重跑，因此仍只视为有限乱序原型，不能标记阶段2或完整乱序完成。
- shadow RAT/RRAT/free-list/PRF及守恒断言已在checkpoint 02A实现并通过独立
  与相邻门禁，但仍未接活动数据路。接通活动rename前必须恢复Spike构建门禁并重跑full、性能和v2。之后才把
  单项槽扩展为多项oldest-ready IQ。无独立LSQ时的committed-store buffer已经
  试验失败并回退；store提前离开ROB前必须先复制地址/byte-enable/转发查询状态。
  126393-cycle结果保留为精确store起点，94290作为阶段0.6参考基线；历史
  87885-cycle结果只作为修复前健康参考。

旧的 [乱序双发射路线](ooo_dual_issue_plan.md) 仅保留历史决策和已经完成的双取指
证据，不再作为后端扩宽计划。

## checkpoint 02B后状态

- 官方Spike提交`3d8eb089...`已在MSYS POSIX ABI路径恢复，full 81/81、固定性能
  5/5与官方v2全量差分全部PASS；活动切换前的工具硬门禁已解除；
- 当前固定基线为94275 cycles / 79067 commits / 0.838685，v2基线为
  472694835 / 380344568 / 0.804630。由于本阶段没有CPU RTL变化且commit统计与
  旧环境有差异，这些数字不构成性能优化；
- 下一步骤是活动rename最小切换：ROB携带架构目的、新/旧physical tag，源操作数
  从RAT映射并由PRF/完成旁路提供，retirement更新RRAT并释放旧physical；先保持
  顺序dispatch和现有direct path。该步骤通过定向、81项full、五项和v2后才建立
  下一个绿色checkpoint，再扩展为多项oldest-ready IQ。

## checkpoint 03A后状态

- 活动切换前的分支恢复边界已具备：ROB按年龄扫描到recovery tag，分别导出最终
  arch映射和全部存活physical writer；rename恢复拍暂停分配；
- rename已支持双退休，保证lane1年轻WAW覆盖RRAT并释放两条stale physical；
- accepted completion physical、双退休new/old physical及恢复结果已穿过
  `cpu_retire_ctrl`到`myCPU`观察线，但活动ROB allocation仍填零physical，RAT/PRF
  仍未例化。下一步03B才把这些接口变成真实数据路并执行完整Spike A/B。

## checkpoint 03B后状态

- RAT/RRAT/free-list/48项PRF已正式进入活动数据路；ID读取RAT映射PRF，ROB保存
  new/old physical，accepted completion写PRF，双退休和分支恢复维护精确映射；
- 架构GPR仍在accepted retirement更新，作为架构状态镜像；dispatch/issue仍每拍
  最多一条，现有调度只有direct path和一个blocked-token槽。当前因此是“活动
  重命名 + 有限一项越过”，不是带通用IQ/LSQ的完整乱序单发射；
- 模块定向、CSR、相同78项full测试、固定五项和官方v2全量均PASS。五项与v2
  数值和02B完全相同，证明功能切换性能中性；
- 下一步骤是参数化深度4 IQ：dispatch保存physical src/dst和ready，按ROB年龄
  选择最老ready且端口兼容的一项，每拍最多单发；所有WB/flush/wakeup必须按
  physical/ROB generation身份，不再扩大架构rd旁路。IQ绿色后再建设最小LSQ。

## checkpoint 04A后状态

- 深度4紧凑IQ、physical双源唤醒、受限oldest-ready和完整同拍/flush定向已完成；
- `id_ex_data_t`已携带physical rs1/rs2/dst，但活动`myCPU`仍未例化IQ，仍使用
  `id_ex_reg + cpu_blocked_issue_slot`；
- 下一步04B移除活动单项槽并将dispatch送入IQ，EX1只从IQ单选择口取token。
  内存/控制/MDU/CSR仅在队头发射；只有年轻simple-ALU可以越过阻塞队头。

## checkpoint 04B候选状态

- 深度4 IQ已经替换活动`id_ex_reg + blocked slot`；rename/dispatch/select/issue保持单宽，
  ROB顺序retire，EX2/MEM/accepted-WB按physical tag唤醒；
- 队头blocked时只允许年轻simple-ALU越过。load/store仍无独立LSQ、violation detect或
  replay，不能称作通用内存乱序；
- 定向、lint、CSR、固定五项和full 79/79均PASS；v2 100k及全量均无mismatch；全量为
  492872745 cycles / 380344568 commits / IPC 0.771689，首次最终自旋在cycle 492872729；
- 五项从94275退化到100087 cycles（+6.17%）。04B绿色后下一步不是盲目扩到深度8，
  而是先建立最小LSQ的年龄/地址/forward/replay边界，并用计数器定位有效越过率；
- 只有完整v2结果、八份文档同步、diff审计和tag完成后，才建立
  `checkpoint-04b-active-issue-queue`。

## checkpoint 05A后状态

- 已新增未接线深度8 LSQ，支持exact-tag分配/更新、older-store查询、非别名放行、完整
  byte覆盖forward、MMIO/部分覆盖阻塞、双退休压紧及环绕branch recovery；
- LSQ定向、独立lint、smoke 13/13和full 80/80通过；活动pipeline与04B完全相同；
- 下一步05B在活动路径同时接入memory dispatch、EX/MEM metadata update、load查询、head-store
  retire和recovery。切换初期保留ROB旧查询作shadow comparator；结果不一致立即停止而不进入v2；
- 05B通过定向、full、五项和v2后，才评估部分覆盖byte merge/replay以及允许年轻安全load
  越过blocked IQ head；05A不能标记为活动LSQ。

## checkpoint 05B完成状态

- 16项LSQ已在`myCPU`例化；memory dispatch、store metadata、双退休、branch恢复和trap flush
  与ROB使用相同fire/tag同步；
- MEM load和head-store查询均逐拍比较ROB/LSQ，但活动控制仍使用ROB结果。当前属于shadow接入，
  还不是LSQ接管，更没有load violation/replay或年轻memory越过；
- 完整构建、pipeline、固定五项、CSR和full 82/82均已通过；100k v2无mismatch。第一次full的
  两个主机测试因沙箱`/tmp`权限失败，授权复跑后通过，已按INFRA记录；
- 官方v2全量为492872745 cycles / 380344568 commits / IPC 0.771689，cycle 492872729
  首次最终自旋；05B以`checkpoint-05b-shadow-lsq`存档；
- 05C交换MEM load/head-store查询权威并保留反向comparator。EX2 early-load bypass尚使用
  ROB的`ex2_load_blocked_by_older_store`，因此05C必须增加LSQ第二e查询口，或保守禁用该fast
  bypass；不能留下名义LSQ权威、early path仍隐式依赖ROB的状态。完成后再讨论允许
  已证明安全的年轻load越过blocked IQ head。

## checkpoint 05C完成状态

- MEM load、head-store metadata和EX2 early-load blocked已改用LSQ；ROB三类查询保留为反向
  comparator，其结果不再驱动对应消费者；
- LSQ新增第early query口后，fast bypass不再有ROB hidden dependency；年轻memory越过、
  violation/replay和部分覆盖merge仍未实现；
- 定向、完整构建、lint、pipeline、固定五项、CSR和当前manifest full 80/80已通过；
  100k v2无mismatch；全量为492872745 cycles / 380344568 commits / IPC 0.771689，
  cycle 492872729首次最终自旋。八文档完结、diff审计和提交完成后以
  `checkpoint-05c-active-lsq`存档。
