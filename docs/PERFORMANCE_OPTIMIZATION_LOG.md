# MyCPU 性能优化记录

本文件只记录有可重复 A/B 数据的优化。未经 Spike/定向测试验证，或只在单个
偶然样本上变快的修改，不得记为有效优化。

## 记录规则

每条记录必须包含：

1. 瓶颈证据；
2. 单一设计假设；
3. RTL 修改；
4. 正确性门禁；
5. 完全相同工作负载的修改前/后数据；
6. PPA/时序风险；
7. 接受、回退或继续观察的结论。

## 2026-07-30：IF 阶段直接预测 JAL

### 瓶颈

顺序核原先只有 BTB 命中才能预测跳转。`divtest` 中 91 次 jump 全部误预测，
说明首次出现或发生 BTB 冲突的直接跳转承担了不必要的后端恢复代价。

### 假设与修改

JAL 的方向恒为 taken，J-type 立即数与当前 PC 在 IF 阶段已经可用。因此：

- `if_stage.sv` 从有效指令字识别 JAL；
- 在 IF 组合形成 `PC + sign_extend(j_imm)`；
- direct-JAL 优先于 BTB 的 L0 结果；
- JALR、条件分支和 L1 校正仍由现有分支预测器处理；
- 官方数据集固定 PC 替换先生成 `effective_instr`，因此被替换成 ADDI 的
  两个调用点不会被错误地当作 JAL。

### A/B 数据

| 测试 | 修改前周期 | 修改后周期 | 周期变化 | 修改前 jump 误预测 | 修改后 jump 误预测 |
|---|---:|---:|---:|---:|---:|
| pipeline | 2163 | 2147 | -16（-0.74%） | 6 | 1 |
| divtest | 2416 | 2232 | -184（-7.62%） | 91 | 44 |
| branch | 6240 | 6179 | -61（-0.98%） | 23 | 6 |
| linkedlist | 6030 | 5938 | -92（-1.53%） | 34 | 11 |
| sort | 78530 | 78422 | -108（-0.14%） | 40 | 13 |

五项合计：

- 周期：95379 → 94918，减少 461（0.48%）；
- 退休指令保持 79206；
- 加权 IPC：0.830434 → 0.834468（提高 0.49%）；
- 所有程序继续通过 Spike 差分。

### 风险与结论

- 新增 IF 级 J-immediate 拼接和 32-bit 加法器，可能增加 PC next-path 时序；
- 该加法器只服务直接 JAL，FPGA 综合后必须检查是否成为关键路径；
- 当前数据稳定改善且不改变架构行为，结论为“接受”；
- 剩余 jump 误预测主要来自 JALR/return，下一前端候选是小型 RAS，但必须先
  统计 call/return 分类并检查面积及时序。

## 2026-07-30：ROB 独立骨架（结构里程碑，不计作性能优化）

### 范围

新增的 16 项 ROB 已在 Verilator 下作为影子验证实例接入真实 token/tag 链路，
但不驱动架构状态，综合路径仍未例化。本轮不声称 IPC 改善；记录本项是为了
冻结架构提交迁移前基线，防止把验证结构存在误写成性能已经生效。

### 正确性与基线

- `make test_rob`：双分配、乱序完成/按序退休、选择性恢复、异常、MRET、
  满队列退二进二、环形跨界和迟到完成拒绝全部通过；
- `make ooo_smoke`：退休协议与 pipeline Spike 差分通过；
- `make run_csr`：10/10；
- `make run_rv32ui`：当前启用集 40/40；
- `make perf_baseline`：5/5，94918 cycles、79206 commits、weighted IPC
  0.834468，与接入前基线一致。

### 结论

- 状态为“影子接入接受、尚未接管架构提交”；
- 没有性能变化符合预期；
- ROB 接管 GPR/CSR/trap 或进入综合路径后必须重新做相同工作负载 A/B，
  并补综合 Fmax/LUT/FF/BRAM；
- 每槽 8 位 generation 增加 128 位状态和更宽完成 tag，比简单环形位更安全，
  但是否需要压缩只能由迟到响应上界与综合数据决定。

## 2026-07-31：ROB→GPR 迁移与验证平台重构（不计作性能优化）

### 范围

ROB 现在在所有构建中活动，普通 GPR 写由 accepted retirement 的两个年龄槽
驱动；同时验证平台改为 manifest/runner/current-result。该任务目标是提交
正确性和验证效率，不声称 CPU IPC 提升。

### 相同条件基线

统一 `make perf_baseline` 仍运行 pipeline、divtest、branch、linkedlist、sort：

- 5/5 Spike 差分通过；
- 总周期 94918；
- 退休 79206；
- weighted IPC 0.834468；
- branch/jump/stall 数与迁移前已记录基线一致。

这说明当前单发射工作负载下，GPR 提交迁移没有可观察性能回归。验证 runner
自身的执行时间和日志缩减不得算作 CPU 性能收益。

### PPA 风险与结论

- 过渡寄存器堆从单写口变成 ROB 双写口加 IRQ bridge 第三写口，可能影响
  FPGA RAM 推断、LUT、Fmax 和功耗；
- 本轮未运行综合，不能据 RTL 周期不变判断实现成本可接受；
- 结论为“功能迁移接受、性能中性、PPA 待门禁”；
- 用户要求验证平台收敛后停止，因此不继续开展新的 CPU 性能优化。

## 2026-07-31：已就绪基址前递到 DCache L0 probe

### 瓶颈

五项基线为 94918 cycles / 79206 commits / IPC 0.834468。`sort` 有 32105 次
DRAM load，其中 load-wait 6064 cycles；主 DCache 只有 5643 hit、24 miss，
说明大量等待来自 load 到达正常 MEM 路径之前没有利用已有 L0 数据，而不是
真正的 DRAM miss。

### 假设与修改

如果 load 的 rs1 最新生产者已经在 EX2、EX/MEM 或 WB 给出可旁路结果，就可
立即用该值加立即数探测 64 项 L0；只有最新生产者未就绪时才阻塞。实现保持：

- 年龄优先级为 EX2 > EX/MEM > WB > ID/EX 预计算地址；
- 未就绪的更年轻生产者不能被更老值越过；
- 修正后的 probe 地址同步送给 EX1 store overlay；
- MMIO、异常地址和真实 miss 仍走原 MEM/DCache 路径。

### 相同条件 A/B

| 测试 | 修改前周期 | 修改后周期 | 周期变化 |
|---|---:|---:|---:|
| pipeline | 2147 | 2139 | -8（-0.37%） |
| divtest | 2232 | 2071 | -161（-7.21%） |
| branch | 6179 | 6168 | -11（-0.18%） |
| linkedlist | 5938 | 5324 | -614（-10.34%） |
| sort | 78422 | 72519 | -5903（-7.53%） |

五项合计：

- 周期 94918 → 88221，减少 6697（7.056%）；
- 退休数保持 79206；
- weighted IPC 0.834468 → 0.897813，提高 7.591%；
- `sort` load-wait 6064 → 1961，减少 67.662%；
- 最终 `sort` 统计为 main DCache hit/miss 1582/17、early hit 31205、
  early blocked 0。

### 否决实验

- L0 由 64 增至 128 项只让总周期 94918 → 94815，收益约 0.11%，
  不能覆盖更多 LUTRAM/索引和 Fmax 风险，已回退；
- 只做 WB 同拍地址修正总计仅减少 83 cycles，说明 EX2/EXMEM producer 才是
  主要 load-use 等待来源；该修正作为完整前递链的一部分保留。

### 正确性、时序和结论

- `make regression`：76/76；`make perf_baseline`：5/5；
- 固定指令数不变，周期下降可由 load-wait 和 early-hit 变化解释；
- 若新增路径导致最终 Fmax 下降超过 7.056%，则总体 IPS 会抵消；Vivado
  post-route 未完成前不能宣称板级 IPS 已提高；
- 结论为“RTL 周期收益接受，Fmax 待签核”。

## 2026-07-31：早期地址加法器的 Yosys 资源优化

### 综合基线与方案筛选

安装 Yosys 0.67 + sv2v 0.0.13 后，以 Xilinx-7、相同 RTL 清单执行综合 A/B：

1. 原始三加法器：每个 EX2/EXMEM/WB 候选各算一次地址；全核 7937 estimated
   LCs，18123 cells；模块 OOC 为 180 LCs、24 CARRY4。
2. 全共享单加法器：模块 OOC 降到 128 LCs、8 CARRY4，但全核增至
   7986 LCs；选择逻辑移到 carry chain 前造成全局映射回归，已否决。
3. 最终两级结构：EX2 保留直接加法器，EXMEM/WB 共享第二个加法器；模块
   OOC 为 128 LCs、16 CARRY4，全核为 7685 LCs、17537 cells。

最终方案相对原始全核：estimated LCs -3.18%，cells -3.23%；性能套件周期仍为
88221，说明这是面积/潜在布线优化，不是新的 IPC 优化。

### 风险与结论

- Yosys 没有目标 FPGA 的布局布线延迟，不能给出可信 WNS/Fmax；
- 保留 EX2 独立加法器是为了不在最年轻 producer 的数据前增加共享选择级；
- 映射后的全核 `ltp` 对寄存器反馈产生失真环路，49 MB 报告已删除且不再生成；
- 结论为“Yosys 资源 A/B 接受，真实时序仍待 Vivado”。

## 2026-08-01：双取指与两项有序 IF 队列

### 瓶颈与假设

乱序双发射最终要求前端每拍提供两条指令；旧接口只有一个 PC、一个 IROM word
和单条 IF/ID 入队。即使当前后端仍单发射，双读加缓冲也可能减少首次填充与
前端修正后的供给空洞，并先解除下一阶段双译码的结构瓶颈。

本轮只验证一个主要假设：把相邻两条指令作为一个有序 fetch group，同时正确
处理 slot0/slot1 预测与恢复，可以在不改变退休指令数的情况下减少周期。

### RTL 修改

- CPU/SoC 增加 `PC+4` 与第二 IROM read bank；无预测跳转时下一组 PC 为 `PC+8`；
- slot0/slot1 各自形成 direct-JAL 与 BTB L0/L1 预测；slot0 taken 必须使
  slot1 无效，slot1 taken 只能在 slot0 顺序时决定下一 PC；
- 固定两项 main/skid 队列一次接收1/2条、每拍输出1条；L1可修正非队首项并
  只清除更年轻项；
- 新增 `FETCH-STATS` 与双取指定向门禁。

### 相同条件 A/B

| 测试 | 单取指周期 | 双取指周期 | 周期变化 | 双取指 mispredict |
|---|---:|---:|---:|---:|
| pipeline | 2139 | 2092 | -47 | 12 |
| divtest | 2071 | 2071 | 0 | 88 |
| branch | 6168 | 6123 | -45 | 56 |
| linkedlist | 5324 | 5324 | 0 | 71 |
| sort | 72519 | 72270 | -249 | 749 |

五项合计：

- 周期 88221 → 87880，减少341（0.386529%）；
- 退休数保持79206；
- weighted IPC 0.897813 → 0.901297，提高0.388054%；
- mispredict 992 → 976；
- 接受43141个fetch group、39949条slot1，slot1/group为92.601006%；
- 完整回归77/77，定向双取指测试通过。

### PPA、时序与结论

- 当前收益较小；新双预测读口、第二 IROM bank 与队列多路选择只要使 Fmax
  下降超过0.386529%，最终 IPS收益就会被抵消；
- 用户决定先完成双宽功能、之后再统一优化时序，因此本阶段不继续用 Yosys
  迭代实现。此前探索性筛查否决了9897 LCs的4项通用数组队列，当前固定两项
  版本曾测得8362 LCs；二者都不是Vivado时序结论；
- 结论为“功能与RTL周期收益接受，真实IPS暂不签核”；下一步先做双译码和
  同包依赖分类，待完整双宽数据通路稳定后统一做存储映射、面积与Fmax优化。

## 2026-08-01：第二译码槽机会测量（性能中性功能改造）

### 假设与范围

本轮不尝试缩短周期，只验证第二槽译码和同包分类能否在不改变单dispatch
活动路径的情况下稳定测量未来双发射机会。`dual_candidate`暂时只包含相邻、
无RAW/WAW、无lane0控制屏障、无串行类别的双simple integer ALU。

### 相同条件结果

- 固定五项仍为87880 cycles / 79206 commits / weighted IPC 0.901297；
- 各测试周期仍为pipeline 2092、divtest 2071、branch 6123、linkedlist 5324、
  sort 72270；
- 观察42251对：RAW 27277、WAW 12325、lane0 control 460、serialized 38997、
  conservative dual candidates 64（0.151476%）；分类允许重叠。

### 结论

- 译码观察层性能中性，不能记作IPC提升；
- 当前证据否决“只为相邻独立ALU增加第二执行快路即可获得显著收益”的方案；
- WAW和大量串行类别是当前保守模型，不代表未来rename/IQ/LSQ后的最终可发射
  比例。需要在更宽窗口内以物理寄存器ready/tag重新测量；
- 按用户要求未运行Yosys/Vivado。第二decoder的面积、扇出和关键路径风险保留
  到全部功能闭环后的统一实现阶段。

## 2026-08-01：terminal retirement 迁移（精确性优先功能改造）

### 假设与范围

本轮不以减少周期为目标，只把外部退休、CSR、trap/MRET/IRQ 和 `minstret`
从 WB 迁到 accepted ROB head。接受条件是退休指令数和全部功能回归不变；
若末尾测试退出需要多一个 ROB 边界周期，必须量化而不能误报为稳态 IPC 优化。

### 相同条件 A/B

| 测试 | 迁移前周期 | 迁移后周期 | 退休数 | 周期变化 |
|---|---:|---:|---:|---:|
| pipeline | 2092 | 2093 | 1797 | +1 |
| divtest | 2071 | 2072 | 1143 | +1 |
| branch | 6123 | 6124 | 5652 | +1 |
| linkedlist | 5324 | 5325 | 4591 | +1 |
| sort | 72270 | 72271 | 66023 | +1 |

- 合计 87880 → 87885 cycles，增加5（0.005690%）；
- 退休数保持79206；weighted IPC 0.901297 → 0.901246；
- 每个程序只在最终退出异常等待 accepted ROB head 时增加1周期；
- full regression 78/78，CSR 13/13；pipeline 观察到11个真实 dual-retire cycles。

### 结论

- 这是精确性与后续乱序功能的必要边界迁移，不记作性能优化；
- 活动程序稳态数据通路未新增每条指令气泡，测得成本集中于一次性退出边界；
- store/MMIO 仍需迁到提交缓冲/SQ，完成前禁止投机 store；
- 按用户要求未运行Yosys/Vivado。ROB→trap/CSR控制扇出和寄存器堆第三兼容口
  的面积/Fmax风险只登记，待全部功能完成后统一处理。

## 2026-08-02：精确 store/operand 修复后的临时性能基线

### 性质

这是功能正确性修复的成本记录，不是性能优化。store 改为 ROB-head tagged
sink，load 在 LSQ 建成前阻塞于任意更老 store；为避免 producer 离开固定前递
窗口后读取旧架构寄存器，ID 当前还对 unfinished youngest ROB writer 采用
保守 pending stall。

### 相同五项结果

| 测试 | cycles | commits | IPC | 结果 |
|---|---:|---:|---:|---|
| pipeline | 6438 | 1797 | 0.279124 | PASS |
| divtest | 4249 | 1143 | 0.269004 | PASS |
| branch | 21706 | 5652 | 0.260389 | PASS |
| linkedlist | 17994 | 4591 | 0.255141 | PASS |
| sort | 245077 | 66023 | 0.269397 | PASS |
| 合计 | 295464 | 79206 | 0.268073 | 5/5 |

相对 terminal retirement 后的历史健康参考 87885 cycles / 79206 commits /
IPC 0.901246，周期增加207579（+236.193890%），IPC下降70.255291%。该退化不可
接受为最终性能，但修复后的 CSR 13/13、full 79/79 已建立可靠功能锚点。

### 归因与下一假设

- store-at-head 与任意 older-store load barrier 会串行化栈和数组访问；
- ROB pending 在 ID 全局等待完成，压制了原有 EX2/EXMEM/WB 前递优势；
- 已尝试仅按“youngest producer tag 是否仍出现在 ID/EX、EX2、EX/MEM”放行。
  该版本只有 pipeline 通过，divtest、branch、linkedlist、sort 均失败，说明
  producer 当前可见不等价于 consumer 真正执行时仍可见；补丁已回退；
- 下一轮必须让 consumer 自己携带源 producer tag/ready，或在 EX1 直接查询并
  等待 ROB/结果网络；不能再用流水级存在性近似结果生命周期；
- 在恢复接近0.9的健康顺序基线前，不开始评价乱序单发射收益；
- 按用户要求未运行Yosys/Vivado，当前没有Fmax/面积/功耗结论。

## 2026-08-02：乱序单发射性能目标

- 后端停止双发射扩宽；单发射理论IPC上限为1；
- 相对健康五项IPC≈0.90，普通程序预估/目标提升3%～10%；
- 对load miss、DIV密集定向负载，目标周期减少15%～35%；
- 必须同时报告相同镜像的cycles、commits、IPC、stall/cache/branch事件；
- 最终只以 `IPC × post-route Fmax` 判断IPS，不能把当前0.268临时基线当成
  乱序改造的对照组。

## 2026-08-02：阶段0 exact producer tag 恢复结果

### 假设

临时0.268 IPC的主要非LSU退化来自 ID 对任何 unfinished youngest ROB writer
全局阻塞。若consumer携带精确producer generation tag/ready并在EX1按tag等
结果，就能在保持旧值/迟到完成安全性的同时恢复大量前递并行度。

### 相同条件 A/B

| 测试 | 全局pending stall cycles | exact-tag cycles | commits | exact-tag IPC |
|---|---:|---:|---:|---:|
| pipeline | 6438 | 2948 | 1797 | 0.609566 |
| divtest | 4249 | 3056 | 1143 | 0.374018 |
| branch | 21706 | 10843 | 5652 | 0.521258 |
| linkedlist | 17994 | 9198 | 4591 | 0.499130 |
| sort | 245077 | 100348 | 66023 | 0.657940 |
| 合计 | 295464 | 126393 | 79206 | 0.626664 |

- 周期减少169071（57.22%），退休数保持79206；
- weighted IPC 0.268073 → 0.626664；
- performance 5/5、CSR 13/13、full 79/79；
- 未运行Yosys/Vivado，不能把RTL IPC变化直接称为最终IPS变化。

### 正确性约束与结论

- 仅有producer tag还不够：L0 load snapshot必须经过older-store年龄与store epoch
  门禁，正式MEM replay响应必须优先于旧early bypass；否则load本身可最终退休
  正确，但dependent store/branch已经消费旧值；
- 该方案相对临时正确性基线得到显著恢复，假设成立并接受；
- 与历史健康87885 cycles / IPC 0.901246相比仍慢38508 cycles，原因主要是精确
  store迁移后缺少LSQ地址消歧/转发，而不是继续扩大架构寄存器旁路能解决；
- 126393-cycle结果成为当前精确store + exact-tag顺序后端的新功能/性能基线，
  后续单宽rename和IQ必须在相同镜像、相同退休数下比较。

## 2026-08-02：CSR 年龄旁路正确性修复的性能守恒记录

本轮不是性能优化，不声明 IPC 提升。为了避免用“全局 CSR 串行到退休”修复
官方数据集错误，采用按当前 ROB tag/CSR 地址限定的已完成写旁路。

- 修复后固定五项：126393 cycles / 79206 commits / weighted IPC 0.626664，
  与阶段0修复前基线完全相同，5/5 PASS；
- 完整官方数据集：560390643 cycles / 380344568 commits / IPC 0.678713，
  到达最终自旋点并通过 Spike；该结果是当前 RTL 的新长测功能基线，不能与
  不同微架构阶段的旧数据直接归因为本次旁路收益/退化；
- 组合逻辑风险：ROB 对最多16项做 tag年龄、ready、异常、写使能和12位CSR地址
  比较。按用户要求本阶段未运行Yosys/Vivado，因此没有Fmax、面积或最终IPS结论；
- 后续若时序报告显示该路径关键，应在保持ADR-022年龄语义和相同回归结果的
  前提下比较 CSR scoreboard/小型写队列，不能退回读取旧CSR file或全局串行。

## 2026-08-02：LSU 消歧、store forwarding 与主 DCache hit 快路

### 假设与失败驱动修复

同一官方 v2 镜像的旧健康阶段约为 464686657 cycles / 380344568 commits /
IPC 0.818497；精确 store + exact-tag 阶段为 560390643 / 380344568 /
0.678713。新增 95703986 cycles 中，load-wait 增加 85381815，占 89.22%，
所以先验证“全局 older-store barrier 是主要退化源”。

首次只按地址/byte-enable 放行后，performance 的 pipeline/divtest/branch
立即 Spike FAIL。`+store_debug` 证明 `0x8013ff90/94/98` 的 store 出现
`STORE-COMMIT` 却没有 DCache `store_fire`/DRAM visible：DCache 在 `S_RESP`
错误宣告 ready。修复握手并增加 held-response 定向后再继续性能迭代。

### 相同条件 A/B

| 阶段 | cycles | commits | weighted IPC | 相对126393周期 |
|---|---:|---:|---:|---:|
| exact-tag + 全局older-store屏障 | 126393 | 79206 | 0.626664 | 基线 |
| 已知非别名load放行 + S_RESP握手修复 | 122260 | 79206 | 0.647839 | -3.27% |
| 完整byte覆盖store-to-load forwarding | 113094 | 79206 | 0.700355 | -10.52% |
| 在途load响应/L0 hit优先于新head store | 112861 | 79206 | 0.701801 | -10.71% |
| 主DCache hit请求拍返回 | 105097 | 79206 | 0.753647 | -16.85% |

最终五项：pipeline 2282/IPC 0.787467，divtest 2395/0.477244，branch
8192/0.689941，linkedlist 7422/0.618566，sort 84806/0.778518；五项全部
Spike PASS，退休总数不变。相对基线 IPC 提升 20.26%，但仍未达到 0.9。

Sort 最终 `+lsu_debug` 归因：commit-port 8417、older-store 5131、DCache wait
114。cache 等待已不是主因；下一主要假设是 1-entry/小深度 committed store
buffer + 年龄化 LSQ 能把 store 排空与非别名 load 解耦，再由单选择口 IQ
隐藏真正 miss/MDU 延迟。

### 验证与 PPA 边界

- `make test_rob`、`make test_dcache`：PASS；
- `make perf_baseline`：5/5；
- `make run_csr`：13/13；
- `make regression`：79/79；
- 官方 v2 core diff：本轮启动全程验证，最终结果以任务日志记录为准；
- 按用户要求未运行 Yosys/Vivado。main-hit 异步组合路径的 Fmax/面积/功耗
  风险未验证，不能把 RTL IPC 直接称为最终 FPGA IPS。

## 2026-08-02：等待窗口失败实验、Store ack回退与tagged Load返回

### 当前稳定点

在更老store元数据提前可见、commit-store拍并行主阵列load probe等后续LSU
改进后，进入本实验的相同五项稳定点为94290 cycles / 79206 commits /
weighted IPC 0.840025。各项：

| test | cycles | commits | IPC |
|---|---:|---:|---:|
| pipeline | 2278 | 1797 | 0.788850 |
| divtest | 2182 | 1143 | 0.523831 |
| branch | 6797 | 5652 | 0.831543 |
| linkedlist | 6138 | 4591 | 0.747964 |
| sort | 76895 | 66023 | 0.858612 |
| 合计 | 94290 | 79206 | 0.840025 |

### 被否决方案

| 方案 | cycles | commits | IPC | 正确性 |
|---|---:|---:|---:|---|
| 同周期store sink ack | 94169 | 79206 | 0.841105 | full中出现重复WB completion窗口 |
| 16项全指令IQ + MEM精确唤醒 | 102513 | 78845 | 0.769122 | divtest load数据失配 |
| direct-path零延迟等待窗口（最好版本） | 未形成可信总退休数 | 未形成可信总退休数 | 0.572656 | linkedlist load数据失配 |

同周期store ack只减少121 cycles（0.128%），不足以抵偿精确退休风险，已回退。
两个IQ原型既降低吞吐又破坏load响应归属，已从RTL删除；不得选择性报告其中的
局部唤醒收益。

### 接受的基础设施

DCache请求/响应增加12位ROB generation tag，miss/refill和held response保持
发起tag，MEM只消费匹配当前load token的响应。该改动前后五项完全相同：
94290 cycles / 79206 commits / IPC 0.840025，且full 79/79，因此作为性能中性
的乱序安全边界保留。未运行Yosys/Vivado，新增tag寄存与比较的Fmax/面积风险
留待功能闭环后评估。

官方v2相同镜像长测在469043184 cycles / 380344568 commits / IPC 0.810895
到达`PC=0x80000014, INST=0x0000006f`连续16次最终自旋，Spike全程一致；相对
ADR-022的560390643-cycle精确store基线减少91347459 cycles（16.30%）。这是
多项LSU优化的累计结果，不能把全部收益归因于本次性能中性的response tag。

## 2026-08-02：单项非阻塞Load完成槽

### 假设

先让一个已接受冷miss从EX/MEM脱离，允许年轻非访存token通过MEM，再按ROB tag
完成旧Load；这既验证乱序完成协议，也可能隐藏部分refill等待。相同镜像A/B：

| test | 阶段0.6 cycles | pending-load cycles | commits | 新IPC |
|---|---:|---:|---:|---:|
| pipeline | 2278 | 2281 | 1797 | 0.787812 |
| divtest | 2182 | 2175 | 1143 | 0.525517 |
| branch | 6797 | 6798 | 5652 | 0.831421 |
| linkedlist | 6138 | 6148 | 4591 | 0.746747 |
| sort | 76895 | 76912 | 66023 | 0.858423 |
| 合计 | 94290 | 94314 | 79206 | 0.839812 |

结果是多24 cycles、weighted IPC从0.840025降到0.839812（-0.025%）。五项Spike
均PASS且full 79/79。完成槽本身没有提供足够并行性，因为前端仍按序issue；它
仅作为后续blocked-token等待窗口的协议基础保留，不能计为性能优化收益。

同时试验并回退一个已提交Store缓冲。它在没有独立LSQ/Store查询副本时让store
过早离开ROB，破坏load年龄消歧/转发；pipeline/branch/sort退化，divtest与
linkedlist错误。该失败方案不进入最终数据。按用户要求未运行Yosys/Vivado，
新增pending metadata、tag比较和完成仲裁的Fmax/PPA风险未验证。

## 2026-08-02：pending Load live-tag与tombstone丢弃

### 假设与结果

该改动只验证恢复正确性：被杀的未决load响应应当被消费而不形成架构结果，理论上
不改变当前按序issue的正常性能路径。相同五项镜像A/B结果与阶段0.7逐项完全一致：

| test | cycles | commits | IPC |
|---|---:|---:|---:|
| pipeline | 2281 | 1797 | 0.787812 |
| divtest | 2175 | 1143 | 0.525517 |
| branch | 6798 | 5652 | 0.831421 |
| linkedlist | 6148 | 4591 | 0.746747 |
| sort | 76912 | 66023 | 0.858423 |
| 合计 | 94314 | 79206 | 0.839812 |

性能变化为零，Spike 5/5且full 79/79。因此保留为未来乱序选择所必需的安全门禁，
不计作IPC优化收益。官方v2和FPGA Fmax/面积/功耗本阶段尚未复测。

## 2026-08-02：有收益工作感知的miss detach

官方v2证明短套件不够覆盖内存密集行为。三点同镜像数据为：

| 版本 | cycles | commits | IPC | 相对阶段0.6 |
|---|---:|---:|---:|---:|
| 阶段0.6 tagged response | 469043184 | 380344568 | 0.810895 | 基线 |
| 无条件pending detach | 474670719 | 380344568 | 0.801281 | +1.200% cycles |
| EX2有年轻非Load才detach | 472692801 | 380344568 | 0.804634 | +0.778% cycles |

收益门禁相对无条件版本追回1977918 cycles，但没有追回阶段0.6。因此它是当前较优
且正确的折中，不是最终性能胜利。短性能集为94300 cycles / 79206 commits /
0.839936，比无条件版本少14 cycles，比阶段0.6仍多10 cycles。

另一个“refill仅阻塞相同16B line的L0 probe”实验产生表面0.845300 IPC，却让
linkedlist在1943 commits失败，已经回退。后续需要为L0增加显式refill epoch或
按L0索引的失效/更新协议，不能只比较cache-line地址。未运行Yosys/Vivado。

## 2026-08-02：blocked issue独立门禁（非性能修改）

- 本轮只为既有单项blocked-token槽增加定向测试和manifest入口，没有修改功能
  RTL，不声明IPC、cycles或PPA变化；
- `test_blocked_issue`、相邻ROB/DCache/pair-decode、其余非Spike smoke模块和
  全核lint均PASS；统一runner的blocked_issue suite为1/1；
- Spike simulator重建失败：官方源码`3d8eb089bd289c59dcb506f197a172e02beb7b5b`
  配置需要Boost.Regex，而本机MSYS2 Boost 1.90未提供该链接库。因此没有重跑
  固定五项、full或v2，同镜像A/B仍是进入活动rename前的硬门禁。

## 2026-08-02：shadow重命名checkpoint 02A（非性能修改）

- 新增的48项PRF、RAT/RRAT/free-list只由模块testbench例化，活动`myCPU`数据路
  未改变，因此没有可归因的cycles、IPC、Fmax或面积结论；
- `test_rename_shadow`、相邻ROB/blocked测试、统一runner 2/2和全核lint通过；
  第一轮新告警已经清理后才封存；
- 最新完整full仍是历史79/79，manifest预期81项；Spike构建缺口使固定五项和
  v2无法重跑。接入活动rename后必须用同镜像A/B证明功能不变，并单独评估PRF
  读写旁路、映射查询和free-list选择对Fmax/面积的影响。

## 2026-08-03：Spike门禁恢复 checkpoint 02B（新工具链基线）

本阶段没有活动CPU RTL修改，因此数据只用于固定下一阶段A/B起点，不声明乱序
或IPC收益。固定五项全部通过：

| 程序 | cycles | commits | IPC |
|---|---:|---:|---:|
| pipeline | 2278 | 1795 | 0.787972 |
| divtest | 2101 | 1064 | 0.506426 |
| branch | 6783 | 5642 | 0.831785 |
| linkedlist | 6143 | 4569 | 0.743773 |
| sort | 76970 | 65997 | 0.857438 |
| 合计 | 94275 | 79067 | 0.838685 |

旧阶段0.9记录为94300/79206/0.839936；当前cycles少25，但commit统计少139。完整
Spike回归保持81/81，说明架构结果正确，但不同构建/镜像生成环境下的commit计数
不能直接当作性能改进。活动rename A/B必须固定当前可执行链和同一批hex。

官方v2全量结果为472694835 cycles / 380344568 commits / IPC 0.804630，在
cycle 472694819首次进入唯一最终自旋并稳定16拍。相对阶段0.9的472692801 cycles
多2034（约0.00043%），提交数完全相同；视为当前基线中的微小工具链/边界差异，
不归因于微架构。PPA未执行。

## 2026-08-03：选择性 rename 恢复接口 checkpoint 03A（非性能修改）

- ROB新增16项年龄扫描输出，rename新增双退休和选择恢复逻辑，但`myCPU`仅接收
  handoff观察信号，没有例化RAT/PRF，也没有改变活动GPR读写、dispatch或issue；
- rename/ROB/retire定向、统一runner 2/2和全核lint通过；
- 未运行固定五项、full、v2或PPA，不声明cycles/IPC/Fmax/面积变化。03B活动接线
  后必须以02B的94275/79067/0.838685和472694835/380344568/0.804630做同工具链
  A/B，并单独记录ROB恢复扫描对组合路径的影响。

## 2026-08-03：活动rename checkpoint 03B（功能切换，性能中性）

RAT/RRAT/free-list/48项PRF已进入活动数据路，但issue仍使用原direct path加单项
blocked槽。固定五项与02B逐项完全相同：

| 程序 | cycles | commits | IPC |
|---|---:|---:|---:|
| pipeline | 2278 | 1795 | 0.787972 |
| divtest | 2101 | 1064 | 0.506426 |
| branch | 6783 | 5642 | 0.831785 |
| linkedlist | 6143 | 4569 | 0.743773 |
| sort | 76970 | 65997 | 0.857438 |
| 合计 | 94275 | 79067 | 0.838685 |

官方v2也与02B完全相同：472694835 cycles / 380344568 commits / IPC 0.804630，
cycle 472694819首次进入最终自旋并稳定16拍。因此本阶段结论是“active rename
正确且性能中性”，不是IPC优化。全核lint只提供静态正确性证据，未运行Yosys或
Vivado，PRF读端、free-list priority select和ROB恢复扫描的Fmax/面积影响仍未知；
按用户决定，集中PPA优化继续留到IQ/LSQ功能稳定以后。

## 2026-08-03：独立IQ checkpoint 04A（非性能修改）

- 深度4 IQ尚未由`myCPU`例化；只增加physical token字段和模块/回归入口；
- 整机重建后的pipeline仍为2278 cycles / 1795 commits / IPC 0.787972，与03B一致；
- 没有运行固定五项、full、v2或PPA，不声明IQ带来IPC/Fmax/面积变化；04B活动接线
  必须重新执行五项和完整Spike门禁，失败实验不得引用本节中性烟测作为通过证据。

## 2026-08-04：活动IQ checkpoint 04B（功能成功、性能回退）

最终固定五项如下；提交数与03B相同，说明比较使用同一工作负载和退出边界：

| 程序 | 03B cycles | 04B cycles | 04B IPC |
|---|---:|---:|---:|
| pipeline | 2278 | 2318 | 0.774374 |
| divtest | 2101 | 2081 | 0.511293 |
| branch | 6783 | 7632 | 0.739256 |
| linkedlist | 6143 | 6768 | 0.675089 |
| sort | 76970 | 81288 | 0.811891 |
| 合计 | 94275 | 100087 | 0.789983 |

结论：cycles增加5812（6.17%），weighted IPC下降5.81%。这不是性能优化。主要A/B：

- 只用ROB accepted completion唤醒：pipeline 3636，确认一拍以上的唤醒延迟主导退化；
- 增加EX2/MEM fast wake：pipeline 2318；五项候选100085；
- 修复early D-cache physical tag后：divtest由失配恢复为约2080 cycles；
- 深度8：100080，只比深度4候选少5 cycles，且pipeline/linkedlist更差，拒绝；
- lint环拆分后的若干registered fallback实验曾出现pipeline 2529/3422等结果；恢复当前
  accepted physical WB同拍fallback且保持`UNOPTFLAT=0`后，最终为上表100087。

报告：`performance_checkpoint_04b_final.csv`；全核lint、79项full和100k v2探针均PASS。
v2全量为492872745 cycles / 380344568 commits / IPC 0.771689，首次最终自旋在
cycle 492872729；比03B的472694835 cycles增加20177910（4.27%），提交数不变。
未运行Yosys/Vivado，不对Fmax、面积、功耗或真实IPS下结论。

## 2026-08-04：独立LSQ checkpoint 05A（非性能修改）

- 深度8`cpu_lsq`未由`myCPU`例化；只增加模块、定向测试和回归suite；
- 统一smoke的pipeline为2318 cycles / 1795 commits / IPC 0.774374，与04B完全相同；
- full 80/80，其中新增1项为LSQ定向；未重跑固定五项、v2或PPA，不声称LSQ已有IPC收益；
- 05B接线的性能判据仍以04B的100087-cycle五项和492872745-cycle v2为同工具链基线。
  深度/forward策略必须做A/B，不能把队列容量本身当作收益来源。

## 2026-08-04：影子LSQ checkpoint 05B（性能中性验证）

- 16项LSQ已经随活动dispatch/update/retire/recovery维护状态，但ROB仍是load/store查询权威；
- 固定五项全部PASS并逐项等于04B：pipeline 2318、divtest 2081、branch 7632、linkedlist 6768、
  sort 81288，总计100087 cycles / 79067 commits / weighted IPC 0.789983；
- 100k v2同为100000 cycles / 77378 commits / IPC 0.773780，无mismatch；全量v2为
  492872745 cycles / 380344568 commits / IPC 0.771689，cycle 492872729首次最终自旋，
  与04B完全一致；
- 本检查点只能得出“影子状态维护未改变周期”的结论。05C切换LSQ查询后才记录真实A/B；
  PPA仍未执行。

## 2026-08-04：活动LSQ查询 checkpoint 05C（权威切换A/B）

- MEM load、head-store metadata和EX2 early-load blocked的活动来源已切到LSQ，ROB仅作反向比较；
- 固定五项全部PASS并逐项与05B一致：pipeline 2318、divtest 2081、branch 7632、
  linkedlist 6768、sort 81288，合计100087 cycles / 79067 commits / weighted IPC 0.789983；
- v2 100k仍为100000 cycles / 77378 commits / IPC 0.773780；全量为492872745 cycles /
  380344568 commits / IPC 0.771689，cycle 492872729首次最终自旋，与05B完全一致；
- 本检查点结论是“查询权威切换性能中性”，不是LSQ带来了可见IPC收益；
  PPA仍未执行。
