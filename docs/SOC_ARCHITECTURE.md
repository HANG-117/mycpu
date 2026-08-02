# MyCPU 当前 SoC 架构

## 1. 文档范围

本文描述仓库当前 RTL 的实际结构，不把乱序双发射路线图中的未实现模块写成现状。
当前 CPU 是 RV32IM_Zicsr 六级、单发射、顺序执行、顺序退休内核。
`FENCE`/`FENCE.I` 当前作为合法 no-op 兼容，不具备 ICache 一致性语义。

主要源码入口：

- SoC 仿真顶层：`rtl/soc/student_top.sv`
- CPU 顶层：`rtl/core_top/myCPU.sv`
- 外设与存储桥：`rtl/soc/perip_bridge.sv`
- 指令存储：`rtl/ram/IROM.sv`
- 数据存储后端：`rtl/soc/dram_backend.sv`

## 2. 顶层结构

```mermaid
flowchart LR
    CLK["CPU clock / 50 MHz peripheral clock / reset"] --> TOP["student_top"]
    INPUT["virtual_sw / virtual_key"] --> CDC["two-flop CPU-domain synchronizers"]
    CDC --> BRIDGE["perip_bridge"]

    TOP --> CPU["myCPU<br/>RV32IM_Zicsr"]
    CPU -->|"PC"| IROM["IROM<br/>16384 x 32"]
    IROM -->|"instruction"| CPU

    CPU -->|"uncached peripheral bus"| BRIDGE
    CPU -->|"DCache refill/writeback request"| BRIDGE
    BRIDGE --> DRAM["dram_backend + BRAM"]
    BRIDGE --> CLINT["CLINT timer/software IRQ"]
    BRIDGE --> DEV["LED / SEG / CNT / SW / KEY"]

    CLINT -->|"MSIP / MTIP"| CPU
    DEV --> OUTPUT["virtual_led / virtual_seg"]
```

`student_top` 负责：

- 对外提供 CPU 时钟、50 MHz 外设时钟、复位和虚拟板级 IO；
- 把外部复位同步到 CPU 时钟域；
- 把 SW/KEY 通过两级寄存器同步到 CPU 时钟域；
- 例化 CPU、IROM 和外设桥；
- 可选地把上板诊断状态叠加到 LED 高位。

## 3. 时钟与复位

| 信号 | 用途 |
|---|---|
| `w_cpu_clk` | CPU、DCache、DRAM backend、CLINT、LED/SEG 控制主时钟 |
| `w_clk_50Mhz` | CNT 外设计数时钟 |
| `w_clk_rst` | 顶层输入，高电平有效 |
| `safe_cpu_rst` | `w_clk_rst` 经两级 CPU 时钟域同步后的 CPU 复位 |

注意：

- CPU 使用 `safe_cpu_rst`；
- `perip_bridge` 当前直接使用 `w_clk_rst`；
- SW/KEY 从外部输入同步到 CPU 域；
- CNT 内部跨 CPU/CNT 两个时钟域，修改时必须继续检查 CDC。

## 4. CPU 微架构

### 4.1 当前流水线

```text
PC/IF -> IF/ID -> ID -> ID/EX -> EX1 -> EX1/EX2
      -> EX2 -> EX/MEM -> MEM -> MEM/WB -> WB/Retire
```

按功能划分为六级：

1. IF：PC、组合 IROM 取指、分支预测元数据；
2. ID：译码、寄存器读取、相关性检查；
3. EX1：操作数前递、地址操作数准备、早期 DCache L0 探测；
4. EX2：ALU、分支解析、CSR 运算、MUL/DIV、地址异常检测；
5. MEM：DCache、DRAM refill、uncached/MMIO 访问；
6. WB：结果选择、寄存器写回、CSR/trap 与架构退休。

各流水寄存器携带 valid，并使用本级 `allowin/result_valid` 握手。trap 和分支恢复会清除更年轻的流水 token。

### 4.2 执行单元

- 整数 ALU；
- 乘法器；
- 迭代除法器；
- 分支/跳转解析；
- CSR 读改写；
- load/store 地址形成和对齐检查。

长延迟单元通过 ready/valid 反压 EX2。当前所有构建已经接入 ROB 作为年龄
顺序完成/提交容器，但仍没有保留站、物理寄存器、重命名或乱序发射队列；
执行本身仍是单发射顺序流水，见 4.6。

### 4.3 相关性与前递

当前使用架构寄存器号进行 RAW 检查和流水级前递：

- EX2 fast bypass；
- EX/MEM 结果前递；
- MEM/WB 写回前递；
- DCache L0 early probe；
- 早期 store payload overlay。

load 的 L0 probe 基址按“最新且已就绪的生产者”选择：EX2 fast bypass 优先，
其次是 EX/MEM bypass，再其次是 WB。EX2 保留独立地址加法器；EX/MEM 与 WB
共享第二个加法器。若最近生产者尚未给出 bypass，probe 必须阻塞，不能使用
更老的值；同一个修正后地址也送入 EX1 store overlay 比较。

这套逻辑属于顺序流水线。引入重命名和 IQ 后，应由物理寄存器 ready/tag 替代，不能继续扩展固定流水级比较网络。

### 4.4 分支预测与恢复

`branch_predictor` 保存 local/global/chooser 状态。预测信息随指令进入流水线，实际结果在后端解析：

- IF 从有效指令字直接识别 JAL 并计算 `PC + j_imm`，首次出现不依赖 BTB；
- BTB 的 L0/L1 路径继续处理条件分支和 JALR；
- trap/mret redirect 优先级最高；
- 后端 branch mispredict 次之；
- 前端一级预测修正最后；
- 恢复时刷新更年轻流水级。

未来乱序核必须把预测恢复点与 ROB 年龄、RAT/free-list 恢复绑定。

### 4.5 退休、CSR 与精确异常

当前存在两个不同且必须明确区分的边界：

- 旧 MEM/WB completion 每周期最多一条，继续驱动外部 DPI/Spike、CSR、
  trap 和当前 store/MMIO 副作用；
- ROB accepted retirement 最多两条，已经驱动普通 GPR 的两个年龄有序写口。
- `minstret` 已接收两位架构退休数量：普通指令来自 ROB accept；MRET 和旧
  IRQ 边界当前指令在 terminal retirement 迁移前暂由显式桥接补计。

IRQ 在旧 WB 同拍触发时，当前用寄存器堆第三写口临时桥接被中断指令的 GPR
结果，写口年龄优先级为 IRQ bridge > ROB lane1 > ROB lane0。该桥接是过渡
实现，不代表三写口是最终 PRF 方案。

已经支持：

- illegal instruction；
- breakpoint；
- ecall；
- load/store address misaligned；
- mret；
- machine software/timer interrupt。

当前外部中断输入在 `student_top` 中固定为 0。

### 4.6 活动 ROB 与 GPR 提交迁移

`rtl/core/rob.sv` 与 `rtl/package/cpu_rob_pkg.sv` 已在 Verilator 和综合构建中
统一例化。活动流水 payload 从 ID/EX 到 MEM/WB 传播 `rob_tag`：

- ID token 真正进入 EX1 时向 lane0 分配一项；
- 普通指令在旧 WB 提交时按 tag 写完成；
- 后端发现分支误预测时，以 resolving branch tag 选择性取消更年轻项；
- ROB 给出两槽 retirement offer，寄存器堆只消费
  `retire_accept` 对应的 fire；
- Verilator 继续用旧 WB 保存的 PC、instruction、rd、写回值逐字段检查
  ROB 年龄退休；
- x0 写入按架构语义归一为 `rd_wen=0`。

寄存器堆现在有两个 ROB commit 写口和一个临时 IRQ bridge 写口；同地址写的
选择和组合读旁路使用相同年龄优先级。旧 WB 的结果/使能仍必须保留给
ROB completion、EX1 前递、ID/EX 同拍修正，不能把“停止直接写 GPR”误写成
“删除 WB 完成/前递”。

该模块是按 myCPU 现有命名和退休协议自主设计的 16 项环形结构：

- 每周期最多分配、接收完成、退休各两项；
- 完成允许乱序，退休严格从 head 按年龄产生 lane0/lane1；
- lane0 异常或 MRET 独占退休；lane1 异常可在一条更老正常指令之后退休；
- terminal retirement 自动清除更年轻项；
- branch recovery 保留 recovery tag 及其更老项；
- 4 位槽号与每槽 8 位 generation 组成 12 位 tag，拒绝回卷后迟到完成；
- 满队列可在同周期退二进二，不引入结构性空泡。

ROB 保存未来精确提交所需的 GPR、物理目的寄存器、branch、store、CSR、MMIO
与异常元数据。当前只完成普通 GPR 提交权迁移；对外退休包、CSR、同步异常、
MRET、中断采样、store 和 MMIO 尚未迁到 ROB head。flush 最多在
该拍接受两条已 ready 的更老指令，并用断言禁止静默丢失第三条 ready head；
这仍是单发射过渡约束，不是完整 terminal retirement。

### 4.7 CPU 顶层模块边界

`myCPU.sv` 当前保留流水级实例、相邻握手和SoC端口，原先零散的
跨级控制已收口为五个子系统：

- `cpu_redirect_ctrl`：trap/mret、分支误预测和L1前端修正仲裁；
- `cpu_privileged_ctrl`：CSR旁路、CSR文件、trap/MRET、interrupt与younger kill；
- `cpu_retire_ctrl`：ROB分配/完成/恢复/退休、GPR写口和过渡退休适配；
- `cpu_early_dcache_ctrl`：早期load探测依赖判定和旧store覆盖状态；
- `cpu_verification_monitor`：仅仿真使用的DPI退休和性能监视。

这次分层只改变RTL组织，没有增加新流水级、时序状态或修改地址映射。

## 5. 存储体系

### 5.1 指令侧

当前指令侧是 `IROM` 的 16384×32 组合读：

```text
IROM index = pc[15:2]
```

Verilator 使用 `+hex_file` 和 `$readmemh` 初始化，FPGA 使用工程内的 IROM 实现/初始化文件。
当前仿真镜像仍以 32-bit word hex 为标准格式；后续双发射取指可以在保持 64 KiB 容量的前提下，把内部组织改成 8192×64。

当前限制：

- 顶层没有对 PC 地址范围做有效性检查，地址会按低位映射到 IROM；
- 没有独立 ICache、总线握手或 `fence.i` invalidation；
- 不支持从 DRAM 正确取指和自修改代码一致性；
- `if_stage.sv` 的官方数据集固定 PC/指令替换只在 Verilator `+dataset_patch_jal` 打开时启用；普通裸机和 RTOS 镜像默认看到原始 IROM 指令流。

### 5.2 数据侧

DRAM 地址范围为：

```text
[0x8010_0000, 0x8014_0000)
```

数据路径：

```text
MEM -> DCache -> dram request/response -> perip_bridge
    -> dram_backend -> BRAM
```

当前 DCache：

- 4 KiB、direct-mapped、256 个 set；
- 每行 4 个 32-bit word，即 16 B line；
- tag/index/data 使用分布式 RAM 风格结构；
- 64 项 word-granular L0 用于早期 load-use 命中；
- L0 地址可消费 EX2/EXMEM/WB 的已就绪基址前递，未就绪依赖不发探测；
- miss 通过 DRAM backend refill；
- MMIO/CLINT 不进入 DCache。

`dram_backend` 对外给出 ready/valid 请求响应接口，并匹配 BRAM 的寄存读延迟。

## 6. 地址映射

| 地址/范围 | 当前语义 |
|---|---|
| `0x8000_0000`–`0x8000_ffff` | 预期 IROM 程序区域；硬件索引实际使用 PC[15:2] |
| `0x8010_0000`–`0x8013_ffff` | DCache/DRAM/BRAM |
| `0x0200_0000` | CLINT MSIP |
| `0x0200_4000/4` | CLINT MTIMECMP low/high |
| `0x0200_bff8/c` | CLINT MTIME low/high |
| `0x8020_0000` | SW0 |
| `0x8020_0004` | SW1 |
| `0x8020_0010` | KEY |
| `0x8020_0020` | SEG |
| `0x8020_0040` | LED |
| `0x8020_0050` | CNT |

Verilator 的 `+v2_flat_mmio`/兼容别名 `+dataset_flat_mmio` 会把
`[0x8020_0000, 0x8020_1000)` 替换为 shadow RAM。综合和真实板级模式不会启用该 RAM。

## 7. 外设桥

`perip_bridge` 包含：

- DRAM backend；
- CLINT；
- LED 寄存器；
- SEG 数据寄存器和扫描驱动；
- CNT 控制与读数；
- SW/KEY 读取；
- Verilator-only flat MMIO shadow 和 MMIO trace。

读数据优先级：

1. flat MMIO shadow；
2. CLINT；
3. CNT；
4. 普通 MMIO。

DRAM 走独立 request/response 通道，不经过普通 `perip_rdata` 读 mux。

## 8. 向乱序双发射演进时的边界

必须保持的 SoC 外部边界：

- IROM/未来 ICache 的取指接口；
- DCache 到 DRAM backend 的 ready/valid 接口；
- uncached/MMIO 总线；
- CLINT 中断输入；
- `retire_bundle_t` 架构退休接口。

必须重做的 CPU 内部结构：

- 双宽前端与 instruction queue；
- ROB；
- RAT、物理寄存器和 free list；
- IQ/wakeup/select；
- 双执行端口；
- LSQ；
- 双退休 CSR/trap/interrupt 控制。

MMIO、CSR、store 和中断必须保持顺序、精确、不可投机地产生外部副作用。

## 9. 文档维护记录

| 日期 | 任务 | 架构文档变化 |
|---|---|---|
| 2026-07-30 | 双发射验证基线 | 建立退休接口、记录当前顺序 CPU 和未来 ROB 边界 |
| 2026-07-30 | 数据集日志保留 | SoC 数据通路无变化 |
| 2026-07-30 | 建立长期文档 | 首次按当前 RTL 完整整理 SoC 层次、地址和已知限制 |
| 2026-07-30 | AI 交接与 ISA 精简 | ISA 收敛为 RV32IM_Zicsr；删除 CLZ/CTZ/CPOP/ORC.B/ROR/ZEXT.H/CLMUL/XPERM4 译码、流水控制和执行单元 |
| 2026-07-30 | 高性能流程与 JAL 预测 | IF 增加不依赖 BTB 的 direct-JAL target；其余流水、退休和 SoC 外部接口不变 |
| 2026-07-30 | 排除两个未实现测试 | 仅调整 rv32ui 验证集合，CPU/SoC 数据通路和功能声明不变；FENCE.I 一致性仍未实现 |
| 2026-07-30 | 自主 ROB 骨架 | 新增未接入活动数据通路的 16 项双宽 ROB 开发模块；当前 SoC 外部接口和顺序核行为不变 |
| 2026-07-30 | ROB 影子接入 | 流水 token 增加 tag；Verilator 下接入单分配/WB 完成/分支恢复/年龄退休对照，综合和架构提交路径不变 |
| 2026-07-31 | ROB→GPR 提交迁移与验证平台重构 | ROB 改为所有构建活动实例并接管普通 GPR 两槽提交；IRQ 暂用第三写口桥接；验证平台变化不改变 SoC 地址/MMIO |
| 2026-07-31 | 官方 v2 测试迁移 | 无 CPU/SoC 架构变化；仅将验证镜像输入统一到 `coe/test_dataset` |
| 2026-07-31 | myCPU 顶层封装 | 数据通路和时序不变；新增 redirect、privileged、retire、early-dcache、verification 五个明确子系统边界 |
| 2026-07-31 | minstret 双宽退休计数 | minstret 普通路径改由 ROB accepted retirement 计数0/1/2；MRET/IRQ保留显式过渡桥接 |
| 2026-07-31 | LSU早期探测与Yosys闭环 | L0 probe新增EX2/EXMEM/WB基址前递；EX2独立、EXMEM/WB共享地址加法器；SoC外部接口不变 |
