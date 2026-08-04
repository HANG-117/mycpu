# MyCPU 验证平台架构

## 1. 验证目标

验证平台分开回答三个问题：

1. CPU 架构行为是否与 RISC-V 参考模型一致；
2. RTL-only 的 CSR、cache、trap 和内部协议是否满足定向测试；
3. 真实 SoC MMIO 是否产生预期的 LED/SEG/CNT 行为。

Spike 不建立板级外设模型，因此“核心差分”和“真实 MMIO”是两个不同模式，不能混为一次测试。

## 2. 平台组成

```mermaid
flowchart LR
    IMAGE["ELF + IROM hex + DRAM hex"] --> RTL["Verilated student_top"]
    ARGS["plusargs / Make target"] --> RTL

    RTL -->|"retire bundle lane0/lane1"| CHECK["retirement checker"]
    CHECK -->|"step in architectural age order"| SPIKE["Spike RV32 reference"]
    CHECK --> HIST["bounded failure history"]
    CHECK --> RESULT["PASS / FAIL / stats"]

    RTL --> MMIO["MMIO trace"]
    MMIO --> BOARD["RTL-only board verdict/report"]

    UNIT["protocol/cache/CSR unit tests"] --> RESULT
    RESULT --> REG["regression runner + reports"]
```

主要组件：

| 组件 | 文件/入口 | 职责 |
|---|---|---|
| 仿真主程序 | `sim/sim_main.cpp` | 时钟、Spike、退休检查、退出和统计 |
| 仿真参数 | `sim/sim_config.{hpp,cpp}` | 集中解析并测试 plusarg/路径配置 |
| 双退休协议 | `sim/retire_protocol.hpp` | 两槽结构与协议不变量 |
| 退休计数单测 | `tests/tb_csr_retire_counter.sv` | 检查 `minstret` 的0/1/2退休、写优先和64位进位 |
| 双取指定向 | `tests/tb_dual_fetch_frontend.sv` | 检查双槽顺序、slot0杀伤、slot1重定向、队列反压与L1修正 |
| 成对译码定向 | `tests/tb_pair_decode.sv` | 检查lane1译码以及RAW/WAW/控制/串行化/双ALU候选分类 |
| 阻塞发射槽定向 | `tests/tb_blocked_issue_slot.sv` | 检查精确generation tag唤醒、spill/WB同拍、双源ready、consume与flush |
| 影子重命名定向 | `tests/tb_rename_shadow.sv` | 检查RAT/RRAT/free-list/48项PRF、WAW、耗尽反压、同拍释放再分配、回收tag写回优先级和全量恢复 |
| 签名检查 | `sim/signature_check.hpp` | 对已退休 GPR 写进行结构化 PASS/FAIL 判定 |
| RTL DPI 发送端 | `rtl/core/cpu_verification_monitor.sv` | 每周期发送退休 bundle并采集性能事件 |
| 退休控制 | `rtl/core/cpu_retire_ctrl.sv` | ROB年龄退休、GPR/CSR/terminal边界、对外双槽退休与影子断言 |
| 套件清单 | `regression/config/suites.json` | profile、case、prepare、判定和保留策略 |
| 唯一回归入口 | `regression/scripts/run_regression.py` | suite 编排、去重准备、执行和报告 |
| 流式执行 | `regression/scripts/executor.py` | 全流 marker、有界 tail、进程组 timeout |
| 结果分类 | `regression/scripts/verdict.py` | PASS/FAIL/TIMEOUT/INFRA_ERROR |
| 统计解析 | `regression/scripts/stats.py` | 所有 runner 共用的 SIM/BP/fetch/stall 正则 |
| 数据集报告 | Makefile | core diff、board trace、summary |
| 日志保留 | `sim/prune_dataset_reports.py` | 限制时间戳数据集日志数量 |
| 开源综合门禁 | `make yosys_core` / `make yosys_module` | sv2v 展开 SystemVerilog，Yosys 做 Xilinx-7 资源与映射 A/B |

## 3. 仿真生命周期

`sim_main.cpp` 的主流程：

1. 由 `SimConfig` 解析 ELF、hex 和 plusargs；
2. 加载用于诊断的 IROM/DRAM word image；
3. 按需建立 VCD；
4. 差分模式下创建单核 RV32 Spike；
5. 建立 `Vstudent_top`；
6. 施加复位；
7. 每个循环分别评估低电平和高电平；
8. RTL 在 CPU 上升沿通过 DPI 发送退休 bundle；
9. 达到 PASS、FAIL、数据集终点、`$finish` 或 max cycles 后退出；
10. 输出退休、分支、双取指、成对译码、stall 和 DCache 统计并释放资源。

默认不开波形；只有 `+vcd` 或 `+wave` 且没有 `+no_wave` 时才生成 VCD。

当前 Spike ISA 配置为 `rv32im_zicsr_zifencei`。其中 `zifencei` 用于匹配
RTL 把 `FENCE.I` 作为合法 no-op 的兼容行为；不再启用 Zbb、Zbc 或 Zbkx。
数据集 ELF 与反汇编准备脚本同样按 RV32IM_Zicsr 生成/解释，不再为 dump
额外打开 bitmanip 扩展。

## 4. 双槽架构退休协议

验证平台只接受已经到达架构退休点的事件，不接受执行单元完成事件。

每周期一次 `difftest_commit_cycle`，包含 lane0 和 lane1：

- lane0 比 lane1 老；
- lane1 有效时 lane0 必须有效；
- lane0 trap/mret 时 lane1 必须无效；
- 两条按 lane0、lane1 顺序送入 Spike；
- PC 必须 4-byte 对齐；
- GPR 写回包含 `wen/rd/wdata`；
- 同周期双退休计入 `dual_cycles`。

当前活动后端仍单dispatch，但外部事件已经直接来自 ROB accepted retirement；
当恢复或长延迟造成 ready head 积压时，同拍 lane0/lane1 会真实送入 Spike。

协议单测：

```bash
make test_retire_protocol
```

## 5. Spike 差分内容

每个有效退休槽执行：

1. 比较 RTL retirement PC 与 Spike 当前 PC；
2. 如果加载的 memory image 可查询该 PC，比较 instruction word；
3. Spike 执行一条指令；
4. 如果 RTL 写非 x0 GPR，比较 Spike 对应 GPR；
5. 保存有界 retirement history；
6. 检查测试退出和数据集终点。

counter CSR 读取值与仿真时间模型不同，平台允许使用 RTL 值重新同步 Spike 的目标 GPR。

当前没有逐条直接比较：

- 全部 CSR 状态；
- 内存写集合；
- trap cause/tval；
- cache 内部状态；
- MMIO 外设状态。

这些依靠后续 PC/GPR 差分、CSR 定向测试和 MMIO trace 间接覆盖。乱序 LSU 接入时应增加 store commit/LSQ 观察点。

## 6. 运行模式

| 入口 | Spike | MMIO | 主要用途 |
|---|---:|---|---|
| `make run TEST=name` | 默认开 | 真实映射 | 单个 C/rv32ui 差分 |
| `make run TEST=name DIFFTEST=0` | 关 | 真实映射 | RTL-only 调试 |
| `make run_all` | 开 | 真实映射 | manifest 中 17 个 C + 40 个 RV32UI |
| `make run_csr` | 关 | 真实映射 | 11 个结构化签名 CSR/trap/interrupt 测试 |
| `make test_dcache` | 关 | 不适用 | DCache/MEM 握手、命中快路、refill、store side effect 独立 testbench |
| `make test_rob` | 关 | 不适用 | 16 项 ROB 协议、恢复、异常、环回和 load/store 年龄/字节转发定向测试 |
| `make test_dual_fetch` | 关 | 不适用 | slot0/slot1 顺序、跳转杀伤、队列容量和L1修正 |
| `make test_pair_decode` | 关 | 不适用 | lane1译码、同包RAW/WAW、控制屏障和保守双ALU候选 |
| `make test_blocked_issue` | 关 | 不适用 | 单项blocked token精确tag唤醒、同拍spill/consume和flush优先级 |
| `make test_rename_shadow` | 关 | 不适用 | 未接活动数据路的RAT/RRAT/free-list/PRF守恒与恢复 |
| `make ooo_smoke` | 开 | 真实映射 | 退休协议、ROB 模块和 pipeline 差分冒烟 |
| `make perf_baseline` | 开 | 真实映射 | 固定五项性能微套件与 CSV |
| `make yosys_core` | 不适用 | 不适用 | 扁平化 myCPU 的 Xilinx-7 资源趋势报告 |
| `make yosys_module YOSYS_TOP=name` | 不适用 | 不适用 | 指定模块 OOC 资源 A/B |
| `make run_core_diff` | 开 | flat shadow | `coe/test_dataset/irom-v2.coe` 官方 v2 核心差分 |
| `make run_dataset` | 关 | 真实板级 MMIO | 同一官方 v2 的 board trace |
| `make run_v2_core_diff` | 开 | flat shadow | `run_core_diff` 兼容名 |
| `make run_v2_board_trace` | 关 | 真实板级 MMIO | `run_dataset` 兼容名 |
| `make regression` | 按 suite | 按 suite | 统一 CSV/HTML 回归 |

## 7. 关键 plusargs

| 参数 | 作用 |
|---|---|
| `+no_difftest` | 不创建 Spike，输出 RTL_ONLY |
| `+ecall_exit` | 普通测试按 a7=93、gp/a0 判定退出 |
| `+v2_mode` | 启用官方 v2 长程序，并只接受 `0x80000014/0x0000006f` 连续16次作为终点 |
| `+dataset_mode` | 旧数据集兼容模式；保留历史终点候选和稀疏进度 |
| `+dataset_patch_jal` | 仅官方数据集目标启用固定 PC JAL 替换；普通镜像不传 |
| `+v2_flat_mmio` | 启用 0x80200000–0x80200fff shadow RAM |
| `+no_wave` | 禁止波形 |
| `+vcd` / `+wave` | 请求 VCD |
| `+trace` | 打印每条架构退休 |
| `+store_debug` | 打印 store metadata/commit、DCache store/write 与 DRAM 可见性 |
| `+lsu_debug` | 按周期标记 older-store、commit-port、DCache-wait 三类 LSU stall |
| `+quiet_commit` | 旧版 RTL 逐条打印控制；数据集目标仍传入，但当前退休输出已经统一由 C++ 的 `+trace` 控制 |
| `+max_cycles=N` | 仿真周期上限 |
| `+progress_interval=N` | 长程序进度周期 |
| `+history_size=N` | 失败历史最大条数 |
| `+difftest_context=N` | 首个 mismatch 前额外上下文 |
| `+signature_reg=N` | RTL-only 定向测试保留的签名寄存器 |
| `+signature_pass=N` | 签名 PASS 值；与上一参数同时出现才启用 |
| `+hex_file=...` | RTL IROM 初始化文件 |
| `+dram_file=...` | RTL DRAM 初始化文件 |

旧 `+dataset_flat_mmio` 不再启用 shadow RAM，避免历史脚本误把 board trace 或
综合语义切成平坦内存；核心差分必须显式传 `+v2_flat_mmio`。

## 8. PASS/FAIL 规则

### 普通程序

- a7=93 的 ecall；
- gp=1：PASS；
- gp=2 或 riscv-tests 编码的失败 gp：FAIL；
- 差分不一致立即 FAIL。

### RTL-only CSR

- 常规测试把 x31 保留为签名寄存器，退休写 1：PASS；
- `t08_forward_mux` 把 x10 保留为签名寄存器，退休写 0：PASS；
- 其他被观察到的终止签名立即 FAIL；
- 签名检查发生在该退休事件完成协议/history，以及差分模式下的 Spike 检查
  之后；正常 CSR 回归不启用 `+trace`，也不再等待自循环跑满周期上限；
- 测试代码不得把声明的签名寄存器当临时寄存器。`t07` 因此把原先的
  `t6/x31` 倒计时改为 `t5`。
- `t10_removed_zext_illegal` 逐条检查已删除的 8 个 Z 扩展编码产生
  `mcause=2`，且 `mtval` 等于原始指令。

### 官方数据集

- 唯一活动输入位于 `coe/test_dataset/`：`irom-v2.coe`、
  `dram-v2.coe`和 `prepare_v2.py`；
- 生成物为 `irom-v2.hex`、`dram-v2.hex`和 `v2.elf`；
- 同目录中的旧 `irom.coe/dram.coe` 不再被 v2/core-diff 目标引用；
- 连续 16 次退休到已登记的 final self-loop 后正常结束；
- core diff 在此之前出现 Spike mismatch：FAIL；
- board trace 到达 final loop：正常结束；
- max cycles 仅表示未得到明确 PASS，不应伪装成通过。

2026-08-02 当前完整 core diff 基线已经再次跑到最终自旋点：
560390643 cycles / 380344568 commits / IPC 0.678713，结果为 PASSED；报告为
`regression/reports/dataset/run_core_diff_20260802_103455.summary.txt`。100000
周期快速门禁也可通过覆盖 `DATASET_MAX_CYCLES` 使用，但其判定只能是“到上限前
无 mismatch”，不能替代上述完整 PASS。

### 统一回归

`suites.json` 是唯一用例与 profile 清单。runner 先把
`functional_images/csr_images/simulator` 准备步骤全局去重，再直接运行现成
仿真器。`executor.py` 把完整 stdout/stderr 流入临时文件并扫描所有 marker，
内存只留固定尾部；timeout 会终止整个进程组。

`verdict.py` 先识别基础设施错误和 difftest mismatch，再应用 suite 的 PASS
marker 规则。TIMEOUT、INFRA_ERROR、FAIL 必须和 PASS 区分。普通
`run_all.py` 和 `csr_test/Makefile run_all` 只保留为兼容转发层。

## 9. MMIO 验证

### Core diff

Spike 没有 LED/SEG/CNT 模型，因此：

- 使用 `+v2_flat_mmio`；
- 0x8020_0000–0x8020_0fff 成为 shadow RAM；
- 不允许触发真实 LED/SEG/CNT 副作用；
- 启动打印 `[V2-MMIO] Flat shadow enabled ...`；
- trace 使用 `[BRIDGE-WR-SHADOW]`。

### Board trace

- 使用 `+no_difftest`；
- 不启用 flat shadow；
- 启动打印 `[V2-MMIO] Flat shadow disabled, using real board MMIO`；
- 使用真实 LED/SEG/CNT/SW/KEY；
- trace 明确使用 `*-REAL`；
- 进度和历史显示 `RTL_ONLY`，不显示伪造 Spike PC。

两个官方 v2 模式都只在 `PC=0x80000014`、`INST=0x0000006f` 连续出现16次后
输出 `[V2 REACHED FINAL IDLE LOOP]` 并正常退出；summary 同时兼容旧
`[DATASET REACHED FINAL IDLE LOOP]` 日志。

该模式验证真实外设行为，但没有参考模型自动证明每个 MMIO 值正确；summary 和最终板级结果仍需检查。

## 10. 测试层次

建议从小到大运行：

1. C++ 协议单测；
2. 模块级 Icarus/RTL testbench；
3. 单个 Spike 差分程序；
4. CSR/trap 定向测试；
5. rv32ui 和 C 批量回归；
6. CoreMark correctness；
7. 官方数据集 core diff；
8. 官方数据集 board trace；
9. FPGA 综合、时序和板上验证。

任何 ROB、rename、IQ、LSQ 或双退休修改，最低要求是：

```bash
make test_retire_protocol
make test_rob
make ooo_smoke
make run_csr
```

涉及 ISA、访存或恢复时还必须跑对应 rv32ui/C 测试；阶段完成前跑完整 regression。
`make ooo_smoke` 本身会先执行退休协议单测，因此不要把它和
`make test_retire_protocol` 并行运行：两个目标当前共用
`/tmp/mycpu_retire_protocol_test`。

### ROB 模块验证

`tests/tb_rob.sv` 通过 Verilator timing testbench 检查当前自主 ROB：

- lane1 可先完成，但 head 未 ready 时不得越龄退休；
- 同周期双分配、双完成、双退休保持 lane0 older；
- lane0 exception/MRET 独占，lane1 exception 可跟随一条更老正常退休；
- terminal retirement 清除全部更年轻项；
- IRQ pending 时只接受最老一项后清空窗口；
- lane0 CSR 即使容量为2也必须单独接受，年轻项下一拍退休；
- selective recovery 跨 15/0 环界仍只保留 recovery tag 及其更老项；
- 只剩一个空位时只接受 lane0；
- full 状态允许同周期退二进二；
- recover/full-reuse 后的旧 generation completion 必须被拒绝。

模块内部同时检查 allocation/retirement lane hole、重复完成 tag、无效恢复 tag、
pointer/count、valid/count 和 older terminal/younger retirement 等不变量。
此外，`myCPU.sv` 在所有构建中通过 `cpu_retire_ctrl.sv` 例化同一个 ROB：

- 实际 ID→EX1 token 分配 lane0 并携带 tag 穿过流水线；
- WB 只作为带 tag 的完成事件；
- 分支误预测按 resolving branch tag 恢复；
- 用 tag 索引保存旧 WB 期望值，逐字段比较 ROB lane0/lane1 年龄退休；
- 分配、完成、恢复 tag 丢失都会立即触发断言。

ROB 的 accepted retirement 已接管 GPR、CSR、`minstret`、trap/MRET/IRQ、
store/MMIO 和对外 Spike/DPI。外部退休统计已在单dispatch程序中观察到真实
dual cycles；旧 IRQ 第三写口恒为无效。同步异常、MRET、IRQ清窗和 CSR 单口
串行由 `tb_rob` 与 11 个 CSR/trap/interrupt 签名测试共同覆盖。

`tb_rob` 还覆盖 store head 必须等待匹配 done tag、异常 store 不等待 memory
ack、最年轻 completed GPR writer 旁路、unfinished writer pending，以及完成但
未退休的 CSR 写按当前 tag/地址向年轻 CSR 供值。CSR 场景还明确检查查询不能
读取自身或更年轻写；
`tb_mem_stage_dcache` 覆盖连续两条 store 在 valid 不落低时仍各发一次、MMIO
store的请求fire/下一拍tagged ack、older-store load barrier 和跨 store epoch
的旧 early-load replay。`tb_dcache`还为每个load提供opaque request id，检查
miss响应即使在背压期间把输入切换为另一条store，也必须保持原请求id。
这些门禁证明当前精确 sink、地址/byte-enable消歧和完整覆盖转发，但不等价于
已经有独立LSQ；部分覆盖合并、投机load violation检测和按tag异步完成尚未实现。

当前 rv32ui 启用集为 40 项，`make run_rv32ui` 对数量和结果同时检查。
导入脚本明确排除：

- `rv32ui-p-fence_i`：CPU 尚无自修改代码所需的 FENCE.I/取指一致性实现；
- `rv32ui-p-ma_data`：上游测试所需的 trap/runtime 环境尚未接入。

排除测试只改变当前回归范围，不代表功能已经实现。非对齐访存异常仍由
`csr_test/tests/t09_misaligned_mem.S` 定向覆盖。

### 性能 A/B 门禁

`sim/run_perf_suite.py` 作为统一 runner 的性能 adapter，复用已构建的
Verilator + Spike，固定运行
pipeline、divtest、branch、linkedlist、sort：

```bash
make perf_baseline
```

通过 `make perf_baseline` 运行时，本地 CSV 写入
`regression/reports/current/performance.csv`；长期结论写入
`docs/PERFORMANCE_OPTIMIZATION_LOG.md`。只有测试 PASS、退休指令数
不变，并且能够用 mispredict/stall/cache 等事件解释周期变化时，才能接受
性能结论。RTL IPC 改善不等于最终性能改善，FPGA Fmax/PPA 仍需独立门禁。

当前 DCache 统计还输出 `early_candidate`、`early_blocked`、`early_hit`：计数
只在 EX1 token 实际推进时采样，避免把停顿期间同一候选重复累计。它们用于
判断 L0 未命中究竟来自容量、数据未就绪还是正常 miss，不参与功能 PASS。

双取指前端输出稳定的 `[FETCH-STATS]`：

- `groups`：IF 队列接受的取指组数；
- `instructions`：组内 slot0+有效 slot1 总数；
- `lane1/lane1_rate`：第二槽实际接受次数和相对 group 比例；
- `backpressure`：两项队列因空间不足拒绝当前组的周期；
- `l1_corrections`：队列内 L1 预测发生方向/目标修正的次数。

`[PAIR-DECODE-STATS]` 只在当前 lane0 真正出队时对 resident lane1 采样一次：

- `observed`：实际观察的相邻指令对；
- `raw/waw`：lane0目的寄存器对lane1真实源、两槽目的寄存器冲突；
- `control`：lane0分支/跳转/异常年龄屏障；
- `serialized`：当前首个双ALU阶段保守排除的memory/M/CSR/SYSTEM/illegal；
- `dual_candidates/candidate_rate`：两条独立simple integer ALU的数量和比例。

以上字段由同一个 `stats.py` 写入 full regression 的 `cases.csv` 和性能 CSV，
用于证明 slot1 覆盖、解释前端周期变化并保留历史双槽机会测量，不参与功能
PASS/FAIL。`dual_fetch`、`pair_decode`、`blocked_issue`、`rename_shadow`和
`dcache`已加入smoke/full profile；最近一次已执行full仍为79/79，加入两个新
suite后的预期总数为81。本轮完整full因Spike构建环境缺少可链接的Boost.Regex
而未执行，不能标记81/81。`blocked_issue,rename_shadow`自定义runner已实际
执行为2/2 PASS。

`rob` 门禁还覆盖阶段0 dependency token：youngest producer identity、pending到
ready的exact-tag读取、错误generation拒绝供值，以及EX2/MEM两个load年龄查询
对同一older store给出一致阻塞。五项Spike性能套件同时充当端到端依赖链门禁，
曾分别定位正式MEM响应与旧L0 bypass优先级、dependent store过早唤醒和epoch
变化后三类错误。

`tb_mem_stage_dcache`现额外覆盖单项非阻塞Load完成协议：冷miss请求接受时必须
释放当前token但不得生成WB结果；独立年轻ALU必须能先通过普通MEM路径；refill
返回必须携带原Load ROB tag和数据，且不得误报为当前EX/MEM token fire。整机
性能5项和full 79项继续验证退休顺序。`tb_rob`现检查分支恢复同拍及异常终止
退休时的exact-generation live-tag结果；`tb_mem_stage_dcache`检查被杀pending
Load保持tombstone、匹配迟到响应被吞掉且不产生MEM/WB结果。

需要逐拍定位 store/retirement 时，可以显式加 `+store_debug` 或
`+retire_debug`。两者默认关闭，不会在正常回归中产生逐条日志，也不会改变
`regression/reports/current/` 的覆盖式生命周期。

### 开源综合 A/B

`make yosys_core` 先用 sv2v 处理 package/packed struct，再以 `myCPU` 为顶层
执行 Xilinx-7 扁平映射；`make yosys_module YOSYS_TOP=<module>` 用于模块级
OOC 对比。生成的 SV 和统计报告固定覆盖 `fpga_build/reports/`，不建立历史
日志。Yosys 的资源/逻辑映射适合快速筛选方案，但没有目标器件布局布线延迟；
最终 WNS、Fmax、面积和功耗仍以相同器件/XDC/实现策略的 Vivado 报告为准。

## 11. 日志和产物生命周期

统一回归只使用 `regression/reports/current/`：

- `run.json`：本轮元数据和状态计数；
- `cases.csv`、`index.html`：逐项结构化结果；
- PASS 默认只保留最多 64 KiB tail；
- FAIL/TIMEOUT 保留完整 gzip；
- 新一轮整体替换 `current/`，只有显式 `--archive` 才建立受限 history。

旧的 `tests/logs/`、`csr_test/logs/` 不再是正常运行输出。迁移时遗留的
14 MB CSR 全 trace 已删除；新签名回归不再产生这类日志。官方数据集输出改到
`regression/reports/dataset/`；原有 5 份证据移到其 `legacy/` 子目录，输入
目录 `coe/test_dataset/` 不再承载报告。

数据集日志默认按模式保留最近 2 次：

```bash
make prune_dataset_reports
make prune_dataset_reports DATASET_REPORT_KEEP=1
```

清理器只删除标准时间戳命名的 `run_core_diff`/`run_dataset` 文件。当前策略
限制跨运行累积，不限制单个 MMIO trace 文件的最大体积。

## 12. 当前已知验证缺口

- rv32ui 启用的 40 项全部通过；`fence_i` 与 `ma_data` 已排除，相关能力
  仍是明确缺口，恢复测试前不得宣称支持。
- 指令侧地址别名和固定数据集指令替换会削弱通用 CPU 验证可信度。
- Spike checker 仍主要比较 PC/instruction/GPR，不是完整 architectural-state diff。
- board trace 没有独立外设参考模型。
- final idle loop 使用已知 PC/指令模式，不是通用签名协议。
- 旧流水级性能统计仍与当前顺序流水线级名耦合；接入 ROB/IQ 后必须替换为新微架构统计，不能参与功能 PASS/FAIL。
- `+quiet_commit` 已不再控制当前 RTL 退休打印，但兼容参数和 `sim_main.cpp` 的自动注入仍存在，后续清理时需要同步 Makefile。
- `sim_main.cpp` 的参数解析已拆到 `SimConfig`，但驱动、参考模型、统计和
  verdict 仍耦合；本轮没有继续扩大 C++ 拆分。
- Yosys 映射后的全核 `ltp` 会把寄存器反馈误报为组合环路，不能作为当前
  Fmax 证据；Vivado 尚未配置，当前只有资源趋势，没有 post-route 时序签核。

## 13. 文档维护记录

| 日期 | 任务 | 验证架构变化 |
|---|---|---|
| 2026-07-30 | 双发射验证基线 | 单条 DPI 改为双槽、按年龄驱动 Spike、增加协议检查和退休宽度统计 |
| 2026-07-30 | 数据集日志保留 | 增加每模式最近 2 次的自动清理和独立单测 |
| 2026-07-30 | 建立长期文档 | 首次完整整理模式、plusargs、判定、日志和已知缺口 |
| 2026-07-30 | AI 交接与 ISA 精简 | Spike ISA 去除 Zbb/Zbc/Zbkx；删除旧 bitmanip 单元测试，新增 8 编码非法指令定向测试 |
| 2026-07-30 | 高性能流程与 JAL 预测 | 增加固定性能微套件、相同条件 A/B 规则；控制流修改后 rv32ui 维持 40/42 |
| 2026-07-30 | 排除两个未实现测试 | 导入器和回归显式排除 fence_i/ma_data，启用集改为 40 项并验证 40/40；功能缺口继续保留 |
| 2026-07-30 | 自主 ROB 骨架 | 新增 `make test_rob`，覆盖双宽握手、年龄顺序、恢复、异常/MRET、full reuse、环形跨界和迟到完成拒绝 |
| 2026-07-30 | ROB 影子接入 | 整核增加 tag 传播、WB 期望记分板和 ROB 退休逐字段断言；Spike/CSR/RV32UI/性能回归通过 |
| 2026-07-31 | ROB→GPR 与验证平台重构 | ROB accepted retirement 接管 GPR；统一 manifest/runner/executor/verdict/stats/result，CSR 改为退休签名终止 |
| 2026-07-31 | 官方 v2 测试迁移 | v2 输入和生成脚本迁入 `coe/test_dataset`；core diff/board trace 统一读取 `irom-v2/dram-v2/v2.elf` |
| 2026-07-31 | myCPU 顶层封装 | DPI、退休影子检查和性能统计迁入独立monitor；early-dcache仅结构迁移，验证协议、marker和判定不变 |
| 2026-07-31 | minstret 双宽退休计数 | smoke/full 增加csr_retire_counter门禁；验证0/1/2计数、显式写优先和RV32跨半部进位 |
| 2026-07-31 | LSU早期探测与Yosys闭环 | 新增early candidate/blocked/hit归因及可重复综合入口；full更新为76/76，报告固定覆盖不累积 |
| 2026-08-01 | 双端口取指 | 新增dual_fetch定向套件与FETCH-STATS统一解析；full更新为77/77，既有Spike/CSR/RV32UI判定不变 |
| 2026-08-01 | 第二译码槽与同包分类 | 新增pair_decode定向套件与PAIR-DECODE-STATS；full更新为78/78，活动退休差分判定不变 |
| 2026-08-01 | ROB terminal retirement | 外部DPI/Spike、CSR/trap/MRET/IRQ/minstret切到accepted ROB head；ROB定向增加IRQ清窗与CSR单口；full保持78/78 |
| 2026-08-02 | 精确store提交与功能回归修复 | 新增dcache/MEM门禁、连续tagged store、异常store、store epoch replay与ROB operand pending覆盖；CSR 13/13、full 79/79；日志仍默认有界且调试打印仅plusarg启用 |
| 2026-08-02 | 路线改为乱序单发射 | 验证判定和SoC接口无变化；后续新增单宽rename/IQ/LSQ测试，不再建设双dispatch正确性门禁 |
| 2026-08-02 | producer tag/ready阶段0 | ROB定向增加producer identity、exact-tag/generation和双load-query覆盖；性能5/5、CSR 13/13、full 79/79，报告生命周期不变 |
| 2026-08-02 | run_core_diff CSR年龄旁路修复 | `tb_rob`增加CSR年龄/地址/方向定向；完整core diff在560390643周期到最终自旋点，CSR 13/13、full 79/79；报告保留策略无变化 |
| 2026-08-02 | LSU消歧/转发与DCache快路 | `tb_rob`增加unknown/nonalias/full-byte/partial-byte/MMIO门禁；`tb_dcache`增加S_RESP期间store不得假ready及主hit同拍完成；新增按plusarg启用的LSU/DRAM归因打印，默认报告生命周期和Spike判定不变；CSR 13/13、full 79/79、性能5/5 |
| 2026-08-02 | Store协议收敛与tagged load返回 | MEM/DCache定向改为请求fire后下一拍tagged ack，并检查miss response id跨背压/输入切换稳定；trap-kill副作用断言允许已获ROB-head授权的store；最终full 79/79、性能5/5，v2 core diff在469043184周期到最终自旋，报告生命周期无变化 |
| 2026-08-02 | 单项非阻塞Load完成槽 | `tb_mem_stage_dcache`增加miss detach、年轻ALU越过和旧tag返回门禁；性能5/5、full 79/79。报告仍覆盖写current，失败Store-buffer原型未进入活动验证架构；本阶段未重跑v2长测 |
| 2026-08-02 | pending Load存活查询与迟到响应丢弃 | `tb_rob`增加分支恢复/终止退休live-tag门禁，`tb_mem_stage_dcache`增加killed response drop；性能5/5为94314/79206/0.839812，full 79/79；报告结构与有界生命周期无变化 |
| 2026-08-02 | miss detach收益门禁与v2 A/B | `tb_mem_stage_dcache`强制enable继续覆盖detach协议；整机仅在EX2有年轻非Load时detach。短性能5/5为94300/79206/0.839936，full 79/79；v2 Spike PASS为472692801/380344568/0.804634。refill按line放宽L0实验使linkedlist FAIL并已回退 |
| 2026-08-02 | v2硬约束审计 | `+v2_mode`与旧dataset兼容模式分离，官方v2终点收紧为唯一PC/指令；统一`[V2-MMIO]`、`[V2 REACHED...]`与RTL_ONLY输出。参数单测及全核lint通过，完整Spike构建因本机缺少`riscv/mmu.h`未执行 |
| 2026-08-02 | 乱序单发射 checkpoint 00 | 新增逐步骤实施日志和绿色checkpoint规则；现有测试判定、报告目录与退休差分协议无变化，Spike构建缺口继续显式保留 |
| 2026-08-02 | blocked issue checkpoint 01 | 新增`test_blocked_issue`并接入smoke/full；独立suite 1/1、全部非Spike smoke模块和全核lint通过。最新已执行full仍为79/79；新manifest预期80项，Spike构建因Boost.Regex缺失未执行 |
| 2026-08-02 | shadow rename checkpoint 02A | 新增`test_rename_shadow`并接入smoke/full，覆盖RAT/RRAT/free-list/PRF守恒、WAW、耗尽、同拍释放再分配和恢复；与blocked suite统一runner 2/2，ROB相邻回归及全核lint通过。最新full仍为79/79，manifest预期81项，未声称81/81 |
| 2026-08-03 | Spike门禁恢复 checkpoint 02B | 官方Spike在MSYS POSIX ABI下恢复；runner支持`MYCPU_SIM`/`.exe`和无git命令时的HEAD解析，ELF转换增加已与官方objcopy逐字节核对的后备路径；full 81/81、固定性能5/5、v2 472694835/380344568/0.804630均PASS |
| 2026-08-03 | rename恢复接口 checkpoint 03A | 扩展`tb_rename_shadow`/`tb_rob`覆盖双退休WAW、ROB年龄扫描、隐藏physical保活、年轻映射杀死和completion→physical identity；定向三项、统一runner 2/2和全核lint PASS。活动数据路未变，未重跑full/v2 |
| 2026-08-03 | 活动rename checkpoint 03B | 增加rename/ROB/PRF集成断言；模块定向、CSR 11/11、相同78项full测试、固定性能5/5和v2全量Spike差分均PASS；显式`MYCPU_SIM`跳过冗余默认simulator准备，因此full归档为80条PASS记录而非02B的81条 |

## 14. checkpoint 03B验证边界

- 顶层动态断言检查rename fire与ROB dispatch同token、目的分配为非零且不复用当前
  live mapping、非目的指令不分配PRF、accepted physical WB不写p0；模块内部继续
  检查RAT/RRAT/free-list/PRF零寄存器与守恒；
- 首次整机仿真在SoC安全复位生效前触发p0断言，修复为观察到真实reset后才武装
  assertion；功能同步复位语义不变。该失败和修复均属于验证记录；
- full归档`20260803_165809`含2个prepare和78个实际测试，全部PASS；runner仅在
  明确给出`MYCPU_SIM`时跳过默认构建，测试用例仍对可执行文件做存在性检查；
- v2 100k探针无mismatch；第一轮全量在280M cycles后因外层2004秒超时终止，
  第二轮用70分钟窗口完整PASS。有效报告为
  `regression/reports/dataset/run_core_diff_20260803_173420.summary.txt`；
- Spike checker仍以退休PC/instruction/GPR为主，PRF内部状态由RTL断言和定向测试
  覆盖，不等价于独立参考模型逐physical比较。IQ接入时必须新增oldest-ready、
  physical wakeup、flush和端口兼容定向，不能只沿用本阶段测试。

checkpoint 04A已新增`issue_queue` suite，覆盖受限oldest-ready、禁止年轻load
越过、精确physical双源唤醒、错误tag不得唤醒、WB+enqueue同拍、满队列交换、
压紧和flush。首轮PASS但有新宽度告警，修复后独立测试无新增告警；相邻runner
4/4、全核lint和pipeline烟测PASS。IQ尚未活动，因此本阶段未执行full/v2。

## 15. checkpoint 04B活动IQ门禁

- 集成断言要求`rename_fire == rename_dispatch_fire == iq_enqueue_fire`，目的分配必须非零且
  不复用live mapping，accepted physical completion不得写p0；IQ内部继续检查count、
  valid压紧、full交换和错误tag不唤醒；
- 定向门禁：`test_rename_shadow`、`test_rob`、`test_blocked_issue`、`test_issue_queue`全部PASS。
  IQ新增同拍EX2/MEM双源唤醒覆盖；旧blocked-slot保留为历史兼容回归，不再是活动调度器；
- 静态门禁：最终52模块`-Wall --lint-only`退出0，183条既有告警，`UNOPTFLAT=0`、
  `errors=0`。曾出现的valid/ready组合环必须记录为已结构修复，不能用`Wno-UNOPTFLAT`通过；
- Spike门禁：五项5/5；full实际79/79，归档`20260804_135259`；CSR 11/11；v2 100k
  77378 commits无mismatch；v2全量492872745 cycles / 380344568 commits / IPC 0.771689，
  cycle 492872729首次最终自旋并稳定16拍，报告`run_core_diff_20260804_135528.summary.txt`；
- `divtest`曾因early D-cache按architectural rd错误旁路而失配，VCD定位后改成physical tag。
  这是多项rename/IQ特有的WAW验证点，后续LSQ测试必须继续覆盖；
- v2准备脚本两次因受限MSYS march探测失败，均未进入RTL；复用已核验ELF/HEX并跳过
  prepare依赖后短探针PASS。验证报告必须区分INFRA失败、短探针和完整PASS。

## 16. checkpoint 05A独立LSQ验证

- `tb_lsq`覆盖未知旧store阻塞、部分覆盖阻塞、两个旧store互补字节合并、非别名放行、
  MMIO屏障、exact-tag store元数据查询、full同拍退休/分配、年轻store不得影响旧load、
  ROB index 14→15→0→1环绕恢复以及全flush；
- 首次功能PASS仍发现width/latch告警，修正后最终定向PASS；独立`-Wall --timing` lint仅剩
  `cpu_rob_pkg.ROB_COUNT_WIDTH`在该小top未使用，LSQ自身`latch/width/UNOPTFLAT/error`均为0；
- 首次lint忘记`--timing`的15条`NEEDTIMINGOPT`明确记录为命令失败，不计RTL失败；受限沙箱
  对`C:/msys64/tmp`的写失败同样属于INFRA，授权临时目录复跑后通过；
- smoke 13/13；full从04B的79项增加LSQ后为80/80，归档`20260804_195242`；pipeline
  仍为2318/1795/0.774374。因为LSQ未活动，本阶段不重复v2，05B接线必须重新跑完整门禁。

## 17. checkpoint 05B影子一致性门禁

- memory dispatch断言要求真实dispatch时LSQ ready且allocation valid；LSQ自身继续检查exact-tag
  update只能命中一个live entry、count/压紧、retire和recovery不变量；
- 每个MEM load候选逐拍断言LSQ与ROB的blocked/forward-valid相同，forward时data相同；每个ROB
  head store候选逐拍断言LSQ exact-tag查询ready且地址、wdata、byte-enable、MMIO完全相同；
- 53模块全量重建PASS；pipeline和固定五项5/5 PASS且周期逐项与04B一致；CSR 11/11；官方v2
  100k为77378 commits且无mismatch/断言；
- full首次为CPU/RTL相关80项PASS、`sim_config`和`retire_protocol`两项FAIL。两份gzip日志都显示
  `Cannot create temporary file in /tmp/: Permission denied`，未进入RTL；授权同一命令复跑后82/82。
  该失败必须保留为INFRA记录，不能删除，也不能计作CPU功能失败；
- 首次全量工具运行在140000000 cycles / 107760898 commits后被对话/工具上下文中断，
  一次后台启动参数错误只执行`export`且未进入RTL；两者均为INFRA，不计PASS或FAIL；
- 最终全量报告`run_core_diff_20260804_213415.summary.txt`明确`RESULT: PASSED`且exit code 0：
  492872745 cycles / 380344568 commits / IPC 0.771689，cycle 492872729首次最终自旋，
  stderr为空；因此05B可存档；
- 05C把MEM load和head-store查询权威切到LSQ时，仍须暂时保留反向shadow comparator并重新执行
  全部门禁。

## 18. checkpoint 05C权威切换门禁

- MEM load、EX2 early-load和head-store三类活动消费者均改用LSQ结果；ROB查询仍每拍
  比较blocked/forward/data或metadata，但不再驱动这些消费者；
- `tb_lsq`新增early端口的unknown-store、alias和non-alias定向；LSQ定向、53模块重建、
  pipeline、固定五项、CSR 11/11及当前manifest full 80/80均PASS；
- 全核`-Wall --lint-only`为errors 0、183条legacy warnings、`UNOPTFLAT=0`；第一次pipeline
  runner因模拟器路径缺`.exe`在进入RTL前报missing artifact，改正后PASS，归类为INFRA；
- v2 100k为100000 cycles / 77378 commits / IPC 0.773780，无mismatch或反向断言；
  全量报告`run_core_diff_20260804_224022.summary.txt`明确`RESULT: PASSED`和exit code 0：
  492872745 cycles / 380344568 commits / IPC 0.771689，cycle 492872729首次最终自旋，
  Error Context为空且stderr为空；因此05C可以`checkpoint-05c-active-lsq`存档。
