# MyCPU 高性能处理器持续设计流程

## 1. 目的

本流程用于把 myCPU 从当前 RV32IM_Zicsr 六级顺序核，持续演进为可验证、
可综合、可上板的乱序单发射 CPU。它约束每轮工作的顺序：

```text
需求/约束
  -> 正确性与性能基线
  -> 事件测量和瓶颈归因
  -> 单一微架构假设
  -> 小步 RTL 实现
  -> 分层验证
  -> 同工作负载 A/B
  -> 综合/时序/PPA
  -> 接受或回退
  -> 文档和下一轮
```

禁止只凭“更复杂应该更快”加入结构，也禁止用错误程序、更少退休指令或改变
测试镜像换取更高 IPC。

## 2. 一手资料依据

以下资料只用于提炼规范要求、通用工程流程和必须处理的问题。myCPU 不复制
任何外部 CPU 的 RTL、接口、模块拆分、命名或具体实现；每个结构都必须从
本项目现有流水线、SoC 边界和验证证据独立推导，并沿用 myCPU 命名体系。

- [XiangShan MICRO 2022 敏捷开发论文](https://talks-pubs.xiangshan.cc/publications/micro2022-xiangshan.pdf)：
  把逻辑设计、功能验证、性能建模、RTL/FPGA 验证和调试组成闭环；用
  DiffTest、检查点/采样和按需调试缩短迭代。
- [BOOM pipeline](https://docs.boom-core.org/en/latest/sections/intro-overview/boom-pipeline.html)：
  Fetch、Decode、Rename、Dispatch、Issue、Register Read、Execute、Memory、
  Writeback、Commit 的成熟乱序边界。
- [BOOM rename](https://docs.boom-core.org/en/latest/sections/rename-stage.html)：
  RAT、PRF、busy table、free list、stale destination 和恢复状态。
- [BOOM issue unit](https://docs.boom-core.org/en/latest/sections/issue-units.html)：
  ready operand、issue request、端口能力和选择逻辑。
- [BOOM ROB](https://docs.boom-core.org/en/latest/sections/reorder-buffer.html)：
  圆形 ROB、busy/exception、按序提交、精确异常和 superscalar commit。
- [BOOM LSU](https://docs.boom-core.org/en/latest/sections/load-store-unit.html)：
  LQ/SQ、store commit、store-to-load forwarding、memory-order violation/replay。
- [BOOM microarchitectural counters](https://docs.boom-core.org/en/latest/sections/uarch-counters.html)：
  用事件计数器做分支、cache 和阻塞归因。
- [riscv-formal procedure](https://yosyshq.readthedocs.io/projects/riscv-formal/en/latest/procedure.html)：
  用 RVFI、bounded/unbounded checks 和 complete checks 验证 ISA 行为。
- [RISC-V RV32I ratified specification](https://docs.riscv.org/reference/isa/v20260120/unpriv/rv32.html)
  与 [Machine ISA](https://docs.riscv.org/reference/isa/priv/machine.html)：
  架构行为、trap、CSR 和控制转移的规范来源。
- [Spike](https://github.com/riscv-software-src/riscv-isa-sim)：
  当前 RV32IM_Zicsr 架构参考模型。

## 3. 设计目标与约束

### 3.1 功能目标

- RV32IM_Zicsr；
- machine-mode trap、mret、timer/software interrupt；
- 每拍最多单rename/dispatch/issue、乱序执行/完成、最多双退休；
- 精确异常和中断；
- DRAM、LED、SEG、SW、KEY、CNT、CLINT 地址语义保持；
- 官方 v2 core diff 与真实 MMIO board trace；
- FPGA 可综合、可收敛时序。

### 3.2 第一代乱序目标参数

这些是可调起点，不是无条件性能承诺：

| 项目 | 初始目标 |
|---|---:|
| Fetch | 2 / cycle，作为前端缓冲供给 |
| Decode/rename/dispatch | 1 / cycle |
| ROB | 16 entries，参数化 |
| 物理整数寄存器 | 48 |
| Integer IQ | 12 entries |
| 统一 issue/select | 最多 1 / cycle |
| LQ/SQ | 8 / 8 |
| Completion/writeback | 单仲裁口；冲突进入结果等待 |
| Commit | 最多 2 / cycle |

结构扩容必须同时满足：对应 full/occupancy 事件证明它是瓶颈，且 FPGA 资源、
Fmax 与验证复杂度可接受。

## 4. 每轮迭代的十个阶段

### P0：写清问题和验收标准

- 指定功能范围、性能指标、FPGA/PPA 预算；
- 明确不会改变的 ISA、地址、MMIO 和退休协议；
- 给出可量化接受条件及回退条件。

输出：一条任务日志和必要的 ADR。

### P1：冻结可执行基线

- 保存 RTL 版本、工具版本、测试镜像；
- 跑 Spike、CSR、模块协议和已知失败集合；
- 保存 cycles、commits、IPC、mispredict、stall、cache 事件；
- 已知失败必须固定，不能在优化后悄悄扩大。

输出：基线 CSV/任务日志。

### P2：建立性能事件树

周期只能归入可解释类别：

- 有效退休；
- 前端空泡/重定向；
- ROB/IQ/LSQ/free-list full；
- operand not-ready；
- 执行端口冲突；
- MUL/DIV 等长延迟；
- load miss/refill/replay；
- store/MMIO/CSR 串行化；
- trap/interrupt。

事件统计是观察器，不得反馈到功能控制。

### P3：选择最高价值瓶颈

按“损失周期 × 可改善比例 × 覆盖工作负载”排序。先解决：

- 占比高；
- 多个程序复现；
- 能用单变量修改验证；
- 不破坏精确状态边界的问题。

不得同时修改多个独立策略后只报告一个总 IPC。

### P4：写微架构假设和不变量

设计说明至少包含：

- 数据/控制流；
- 队列 entry 字段、宽度、指针和 wrap 规则；
- 分配、唤醒、完成、提交条件；
- backpressure；
- flush/recovery；
- exception/MMIO/CSR/store 处理；
- 同周期冲突优先级；
- assertion 和定向测试列表；
- 预计性能收益与时序/面积风险。

### P5：先做最小可验证结构

乱序演进固定顺序：

1. 双槽退休协议；
2. ROB 骨架，执行仍顺序；
3. 显式重命名和 PRF；
4. 整数 IQ 与双 ALU；
5. 分支 checkpoint/recovery；
6. 保守 LSQ；
7. forwarding/replay；
8. 前端、cache 和 predictor 扩容。

每一步必须能独立构建并回归，不能一次性替换整个 CPU。

### P6：分层正确性验证

从快到慢：

1. 纯软件/协议单测；
2. 模块 testbench + assertions；
3. directed assembly；
4. Spike 退休差分；
5. rv32ui/C/CSR 回归；
6. 随机/长时间压力；
7. riscv-formal/RVFI；
8. 官方 v2 两模式；
9. FPGA 板级验证。

失败时保留有限退休历史；默认不开全量 trace/VCD，只对失败窗口重放。

### P7：相同条件 A/B

- 相同 ELF/hex、输入和仿真参数；
- commits 和 PASS 状态必须相同；
- 报告逐测试 cycles/IPC 和事件变化；
- 同时给出加权总计，不能只展示最佳案例；
- 明确性能变化来自哪个事件减少。

### P8：综合、时序与 PPA

高性能不是单看 IPC：

```text
有效性能 ≈ IPC × Fmax
```

每个可能进入 PC、rename、wakeup/select、bypass、cache tag/data 或 commit
关键路径的修改，都必须检查：

- WNS/Fmax；
- LUT/FF/BRAM/DSP；
- 高扇出网络；
- RAM 推断是否保持；
- reset/flush 是否阻止 RAM 推断；
- 跨时钟域和板级 IO。

没有综合数据时必须标注“PPA 尚未验证”。

本项目当前采用两级实现门禁：

- Yosys + sv2v：每轮快速检查 Xilinx-7 逻辑规模、RAM/DSP/carry 推断和同脚本
  A/B；报告固定覆盖，不把映射后失真的 `ltp` 当作真实时序；
- Vivado：以目标器件、XDC 和实现策略完成 post-route WNS/Fmax、LUT/FF/BRAM/
  DSP 及功耗签核。Yosys 通过不能替代这一层。

### P9：接受、回退和记录

接受要求：

- 功能门禁无新增失败；
- 主要工作负载有可解释收益，或为后续结构建立必要边界；
- PPA 风险已验证或明确登记；
- 所有架构和验证文档同步。

若收益不足、回归失败或关键路径恶化，应回退方案并在 ADR 中记录原因。

## 5. 乱序核关键不变量

### ROB/退休

- head 指向最老有效指令，tail 指向下一分配位置；
- lane1 有效必有 lane0；
- lane0 trap/mret 时 lane1 无效；
- 异常只有到 ROB head 才改变架构状态；
- store 只有 committed 后才离开 SQ；
- stale physical destination 只有退休后释放。

### Rename/free list

- x0 永远映射 p0，不分配、不 busy；
- 同包 lane1 必须看到 lane0 的新映射；
- 分配和回收可同周期发生但不能重复分配；
- flush 后 RAT/free list 必须恢复到精确点；
- 任何已分配物理寄存器最终只能处于映射、ROB stale 或 free 中的一类。

### IQ/wakeup/select

- 只有全部真实源操作数 ready 才请求发射；
- 一个 uop 只能被一个兼容端口接受；
- 发射与取消同周期时 flush 优先；
- 结果 tag 必须匹配物理目的寄存器，不能用架构 rd 唤醒。

### LSQ/MMIO

- load 必须检查所有更老未提交 store；
- byte enable 参与地址重叠判断；
- forwarding 选择同地址最年轻的 older store；
- memory-order violation 必须 replay/flush younger；
- MMIO 在 ROB head 独占执行，不进入 speculative DCache；
- flush 后的返回响应不得写 PRF/ROB。

## 6. 当前阶段

已完成：

- 两槽退休协议和顺序核 lane0 接入；
- Spike 按年龄顺序消费退休事件；
- CSR/非对齐异常基线；
- 数据集日志保留；
- 固定性能统计；
- 第一项 A/B 优化：IF direct-JAL prediction。
- 自主实现 16 项 ROB 独立模块：双分配/双完成/双退休、选择性恢复、
  异常/MRET 精确清空、每槽 8 位 generation 防迟到完成污染；
- `make test_rob` 定向测试和内部协议断言通过；
- 当前顺序流水 token 已传播 ROB tag；所有构建接入活动 ROB，完成了
  ID 单分配、普通 WB 按 tag completion、分支选择性恢复和退休逐字段对照；
- 接入过程暴露并修复了 15→1 环形恢复距离位宽错误，也明确了分支恢复积压
  后 ROB 即使单发射也可能同拍接受两项；
- ROB accepted retirement 已接管 GPR lane0/lane1、CSR、`minstret`、
  trap/MRET/IRQ 与外部 DPI/Spike；IRQ 只接受最老head后清窗，旧第三GPR写口
  恒无效，CSR lane0 按单口规则独占退休；
- 验证平台已统一 manifest、prepare、runner、verdict、stats 和 current
  result，精确store修复后full profile 79/79（含dual_fetch、pair_decode与
  dcache/MEM定向）；
- LSU早期L0 probe已接入EX2/EXMEM/WB的已就绪基址前递，五项基线更新为
  88221 cycles / 79206 commits / weighted IPC 0.897813；相对旧基线周期减少
  7.056%，真实IPS仍取决于Vivado Fmax；
- 已配置Yosys 0.67 + sv2v 0.0.13。早期地址加法采用EX2独立、EXMEM/WB共享
  的两级结构，全核Xilinx-7 estimated LCs 7937→7685；Vivado时序待签核。
- 双取指阶段已接入两个相邻IROM读口、slot0/slot1预测和固定两项有序IF队列；
  新增dual_fetch门禁与FETCH-STATS；IF队列现已暴露lane1，第二decoder输出
  metadata和同包RAW/WAW/控制/串行化分类，新增pair_decode门禁及
  PAIR-DECODE-STATS，full profile为79/79；
- 双取指/双译码观察基线为87880 cycles / 79206 commits / weighted IPC
  0.901297；terminal retirement 后为87885 / 79206 / 0.901246，只在五个程序
  退出边界各增加1周期。当前后端仍单dispatch/单发射；
- 五项42251个observed pair中，当前“相邻、独立、双simple ALU”候选仅64
  （0.151476%）。因此直接增加窄相邻双发射不足以支撑长期IPC目标，后续必须
  用rename消除假WAW并用IQ在更宽窗口选择ready指令；
- 按用户决定，先连续完成功能阶段，再统一进行Yosys/Vivado时序面积优化。
  因此双宽功能开发期间保留Fmax风险记录，但不以反复综合中断功能迭代。
- checkpoint 02A已新增未接活动路径的48项PRF、RAT/RRAT、free-list和ready位图，
  shadow定向与相邻ROB/blocked门禁通过；尚无活动rename、性能A/B或PPA结论。

下一结构里程碑：

用户在2026-08-02停止乱序双发射后端，主线改为乱序单发射。下一阶段按以下
顺序执行：

1. 阶段0已完成：consumer携带精确ROB producer tag/ready并在EX1等待结果，
   删除全局ID pending阻塞；五项295464→126393 cycles，performance 5/5、
   CSR 13/13、full 79/79。L0 producer值受older-store和epoch门禁；
2. 阶段0.5已完成：ROB年龄/地址/byte-enable消歧、完整覆盖store forwarding、
   DCache握手修复、主hit快路、store元数据提前可见和commit-store并行load
   probe，五项126393→94290 cycles、IPC 0.840025；
3. 阶段0.6已完成tagged DCache response接口；两个直接接入的IQ原型因load
   归属错误和IPC回退被删除；阶段0.7已实现单项pending-load按tag完成，
   full 79/79但五项94314/0.839812，未形成性能收益；
4. 阶段0.8已增加恢复/终止退休后的live-tag丢弃：被杀pending load以tombstone
   消费匹配迟到响应，定向、性能5/5和full 79/79通过，性能保持0.839812；
5. 阶段0.9用注册EX2年轻非Load作为miss detach收益门禁，v2由474670719改善到
   472692801 cycles，但仍比阶段0.6慢0.778%；refill按line放宽L0因linkedlist
   错误否决，所有长期性能工作必须把v2列为A/B门禁；
6. blocked-token独立门禁和shadow RAT/RRAT/free-list/PRF已完成。恢复Spike并
   重跑full/固定五项/v2后，才接通单宽rename和ROB new/old physical字段；随后
   将单项槽扩为oldest-ready IQ，保留普通direct path，再建设最小LSQ/部分覆盖
   合并并解耦整数/分支、LSU、MDU和完成仲裁；
7. 全部功能与完整回归稳定后，再集中运行Yosys筛查并用Vivado post-route
   签核Fmax/PPA。
8. checkpoint 02B已恢复官方Spike门禁：full 81/81、固定性能5/5和官方v2全量
   差分均PASS。当前短集为94275/79067/0.838685，v2为472694835/380344568/
   0.804630；它们是新构建链下活动rename前基线，不是性能优化结论。下一临界点
   是把ROB的new/old physical字段与单宽RAT/PRF真正接线，并在同一工具链复测。
9. checkpoint 03A补齐活动切换前的恢复不变量：ROB按年龄扫描分支恢复后的存活
   physical集合，rename支持双退休和同拍WAW次序。接口已送到顶层但未消费，
   因此没有cycles/IPC/PPA变化；03B才切换PRF读写并触发完整A/B门禁。
10. checkpoint 03B已把RAT/RRAT/free-list/48项PRF接入活动路径；同工具链full、
    五项和v2均PASS，且五项94275/79067/0.838685、v2
    472694835/380344568/0.804630与02B逐项相同。该结果证明切换性能中性，不是
    乱序收益；下一阶段以深度4参数化oldest-ready IQ替换单项blocked槽，先完成
    physical-source wakeup、flush和单端口选择，再用相同门禁评估实际IPC变化。
11. checkpoint 04A已完成未接线深度4 IQ和physical token字段：模块定向、相邻
    4/4、全核lint及pipeline烟测通过。首轮宽度告警已清零；活动cycles仍为2278，
    因此没有性能结论。04B接线继续限制年轻越过为simple-ALU，LSQ之前不放宽load。
12. checkpoint 04B已把深度4 IQ接入活动路径。单宽dispatch/issue和顺序retire不变；
    EX2/MEM/accepted-WB按physical tag唤醒，只有年轻simple-ALU可越过blocked head。
    固定五项从94275增至100087 cycles（+5812，+6.17%），weighted IPC从0.838685降至
    0.789983。深度8只追回5 cycles而回退；当前结论是功能扩窗成功、性能尚未收支平衡。
13. 性能诊断证明只依赖ROB最终写回会把pipeline推到3636 cycles；快速唤醒恢复为2318。
    后续优化优先分析IQ spill/wait、EX1 backpressure及受限越过命中率，而不是盲目增大深度。
    在LSQ接入和同镜像PPA完成前，不把RTL IPC等同于FPGA IPS。
14. 04B官方v2全量为492872745 cycles / 380344568 commits / IPC 0.771689，相对03B
    增加20177910 cycles（4.27%）。与五项的6.17%回退方向一致，说明下一阶段应先减少
    scheduler等待/队列驻留成本，再评估LSQ带来的可隐藏延迟；功能扩展不能冒充IPC收益。
15. checkpoint 05A完成未接线深度8 LSQ：独立门禁覆盖年龄、别名、字节forward、MMIO、
    retirement和recovery；smoke 13/13、full 80/80。pipeline仍为2318 cycles，证明当前
    没有性能变化。05B活动接线先保持部分覆盖保守阻塞，再用同镜像五项/v2评估LSQ收益与开销。
16. checkpoint 05B把16项LSQ作为影子状态接入全部生命周期边界，并逐拍比较ROB旧查询。
    固定五项仍为100087 cycles，说明状态维护在当前RTL仿真周期指标中性能中性；这不是LSQ收益，
    因为MEM控制仍使用ROB结果、年轻load仍不能越过。只有05C切换权威查询并完成A/B后，才能归因
    LSQ带来的隐藏延迟能力或代价。全量v2最终为492872745 cycles / 380344568
    commits / IPC 0.771689，与04B完全相同，因此本检查点结论是“影子接入性能中性”。
17. checkpoint 05C已把MEM load、head-store metadata与EX2 early-load阻塞查询切到LSQ，
    ROB保留为反向comparator。固定五项仍为100087/79067/0.789983，说明权威切换
    本身性能中性；全量v2为492872745/380344568/0.771689，与05B完全一致。
    这仍没有开放年轻memory越过或replay，因此结论是“权威切换性能中性”，
    而非已获得LSQ乱序收益。
