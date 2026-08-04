# MyCPU 当前 SoC 架构

## 1. 文档范围

本文描述仓库当前 RTL 的实际结构，不把乱序单发射路线图中的未实现模块写成现状。
当前 CPU 是 RV32IM_Zicsr 六级、双取指、双槽译码观察/单 dispatch/单选择发射
的过渡内核。主路径仍按序，但活动 RTL 已有一个 blocked-token 槽：最老指令因
源未就绪阻塞时，可以暂存该 token，并让一条已就绪的年轻简单 ALU 指令从直接
路径先发射。因此它已有非常有限的乱序旁路，但尚无 RAT/PRF、通用 IQ、LSQ 或
可扩展的乱序执行，不能称为完整乱序单发射核。
GPR、CSR、trap/MRET/interrupt、`minstret` 和对外退休事件已经由 ROB 年龄
退休端提交；store/MMIO 由无异常 ROB head 通过带 tag 的 MEM sink 精确发出。
`FENCE`/`FENCE.I` 当前作为合法 no-op 兼容，不具备 ICache 一致性语义。

主要源码入口：

- SoC 仿真顶层：`rtl/soc/student_top.sv`
- CPU 顶层：`rtl/core_top/myCPU.sv`
- 外设与存储桥：`rtl/soc/perip_bridge.sv`
- 指令存储：`rtl/ram/IROM.sv`
- 数据存储后端：`rtl/soc/dram_backend.sv`

当前所有 Verilator 功能验证都直接以 `student_top` 为顶层。`miniSoc` 已被用户
放弃，不属于当前维护、构建或验证路径，后续修改不得依赖它。

## 2. 顶层结构

```mermaid
flowchart LR
    CLK["CPU clock / 50 MHz peripheral clock / reset"] --> TOP["student_top"]
    INPUT["virtual_sw / virtual_key"] --> CDC["two-flop CPU-domain synchronizers"]
    CDC --> BRIDGE["perip_bridge"]

    TOP --> CPU["myCPU<br/>RV32IM_Zicsr"]
    CPU -->|"PC / PC+4"| IROM["two IROM read banks<br/>2 x (16384 x 32)"]
    IROM -->|"slot0 / slot1"| CPU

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

1. IF：两个相邻 PC 的组合 IROM 取指、双槽预测元数据、两项有序 IF 队列；
2. ID：lane0 完整译码/寄存器读取/流水相关性检查，lane1 并行译码与同包分类；
3. EX1：操作数前递、地址操作数准备、早期 DCache L0 探测；
4. EX2：ALU、分支解析、CSR 运算、MUL/DIV、地址异常检测；
5. MEM：DCache、DRAM refill、uncached/MMIO 访问；
6. WB/Retire：WB 选择执行结果并按 tag 完成 ROB；accepted ROB head 产生
   GPR/CSR、trap/MRET/interrupt、`minstret` 和对外退休事件。

各流水寄存器携带 valid，并使用本级 `allowin/result_valid` 握手。trap 和分支恢复会清除更年轻的流水 token。

每个被接受的 fetch group 包含 `PC` 和 `PC+4`。固定队列同时暴露队首与
年轻槽；lane0 每拍最多向活动后端 dispatch 一条，lane1 同拍进入
`cpu_pair_decode` 形成译码 metadata，但不分配 ROB、不读取第二组操作数。
若 slot0 预测 taken，
slot1 不进入队列；否则 slot1 有效，并可用自己的预测目标决定下一组 PC；
两个槽均不 taken 时 PC 增加 8。固定两项 main/skid 队列按年龄保存 PC、
instruction 和预测训练元数据，满队列对 PC 施加反压。

### 4.2 执行单元

- 整数 ALU；
- 乘法器；
- 迭代除法器；
- 分支/跳转解析；
- CSR 读改写；
- load/store 地址形成和对齐检查。

长延迟单元通过 ready/valid 反压 EX2。当前所有构建已经接入 ROB 作为年龄
顺序完成/提交容器，并有一个只保存 blocked token 的最小发射槽；每拍仍最多
选择一条指令。该槽不是通用保留站，当前仍没有物理寄存器、重命名、通用 IQ
或独立 LSQ，见 4.6。

### 4.3 相关性与前递

当前使用架构寄存器号进行 RAW 检查和流水级前递：

- EX2 fast bypass；
- EX/MEM 结果前递；
- MEM/WB 写回前递；
- DCache L0 early probe；
- 早期 store payload overlay。
- ROB youngest producer identity 与 exact-tag 结果旁路。

load 的 L0 probe 基址按“最新且已就绪的生产者”选择：EX2 fast bypass 优先，
其次是 EX/MEM bypass，再其次是 WB。EX2 保留独立地址加法器；EX/MEM 与 WB
共享第二个加法器。若最近生产者尚未给出 bypass，probe 必须阻塞，不能使用
更老的值；同一个修正后地址也送入 EX1 store overlay 比较。

这套逻辑仍属于顺序流水线，但 operand token 已不再只携带架构 rs。ID 查询
ROB 中最年轻 live writer，把它的12位 generation tag和ready随rs1/rs2写入
ID/EX；未完成源不阻塞dispatch，而是在EX1按精确tag等待EX2、EX/MEM或ROB
result port。ID/EX被下游阻塞时会粘住已返回值，因此producer随后退休也不会
丢失结果。slot已恢复/复用而generation不匹配时禁止供值。引入重命名和IQ后，
这套过渡tag将演进为物理寄存器ready/tag，而不是继续扩大架构rd比较网络。

`cpu_blocked_issue_slot` 保存一个因源未就绪而从 ID/EX 溢出的老 token，按 ROB
generation tag 监听单一 MEM/WB 完成广播。槽内老 token 未就绪期间，一条已
就绪的年轻简单 ALU token 可以继续走直接路径；槽内 token 就绪后优先选择它。
该机制只形成深度一、类别受限的乱序发射，不支持从多项窗口中 oldest-ready
选择，也没有 load/store 投机、通用完成仲裁或重命名恢复。

lane1 当前通过项目原有 `decoder` 的第二实例得到 rs1/rs2/rd、真实源使用位、
ALU/load/store/branch/jump/M/CSR/SYSTEM/illegal 分类。`cpu_pair_decode` 比较
lane0 目的寄存器与 lane1 真实源，给出同包 RAW/WAW、lane0 控制屏障、当前
串行化类别及“独立双简单ALU”候选。该路径是下一阶段双 dispatch 的协议边界，
不代表 lane1 已经执行；WAW 在未来 rename 后会被消除，memory/M/CSR 的保守
串行化也会分别由 IQ/LSQ/terminal 规则替代。该观察数据用于前端统计，不再
作为建设双dispatch的入口。

### 4.4 分支预测与恢复

`branch_predictor` 保存 local/global/chooser 状态。预测信息随指令进入流水线，实际结果在后端解析：

- IF 从有效指令字直接识别 JAL 并计算 `PC + j_imm`，首次出现不依赖 BTB；
- BTB 的 L0/L1 路径继续处理条件分支和 JALR；
- slot0/slot1 都有 L0/L1 查询；两槽当前读取同一已提交 GHR 快照，尚未进行
  slot0 条件分支预测向 slot1 串接的包内推测历史；
- L1 返回可以匹配 IF 队列 main 或 skid；修正非队首 slot1 时保留它和更老项，
  只清除更年轻项并重定向 PC；
- trap/mret redirect 优先级最高；
- 后端 branch mispredict 次之；
- 前端一级预测修正最后；
- 恢复时刷新更年轻流水级。

未来乱序核必须把预测恢复点与 ROB 年龄、RAT/free-list 恢复绑定。

### 4.5 退休、CSR 与精确异常

当前必须区分执行完成、架构退休和存储副作用三个边界：

- MEM/WB 每周期最多产生一条带 tag 的 completion，只更新 ROB ready/result
  元数据，并继续供流水线前递使用；它不再直接写 GPR/CSR 或驱动 Spike；
- accepted ROB head 每周期最多两条，按 lane0 older、lane1 younger 驱动 GPR、
  `minstret`、对外 DPI/Spike，并形成 CSR/trap/MRET/IRQ 的精确年龄边界；
- store 在流水 MEM 阶段只形成完成 metadata，不产生写副作用；无异常 store
  成为 ready ROB lane0 后，才以 `{tag,addr,wdata,be,is_mmio}` 送到 MEM sink；
  sink 接受后寄存 `{done_valid,done_tag}`，ROB 只接受 tag 匹配的 store head。

CSR 文件只有一个架构写口，因此 ROB 在 lane0 为 CSR 时只接受 lane0；年轻
lane1 留到下一拍。同步异常和 MRET 作为 terminal 项在 head 触发并清空所有
年轻项。IRQ pending 时本拍退休容量降为一条，接受最老正常 head 后以它的
`next_pc` 作为精确中断边界，再清空 ROB。旧第三 GPR 写口仍为兼容接口，但已
恒置无效；IRQ 前指令的 GPR 结果直接来自 accepted ROB lane。

CSR 执行读值除了观察相邻 EX/MEM、MEM/WB 和本拍架构 commit，还会按当前
CSR 的 ROB tag 与 CSR 地址查询活动窗口。ROB 只返回比当前项更老的、已完成、
无异常且 `csr_write=1` 的同地址项；若有多个匹配则取年龄最年轻者。这样已离开
固定流水旁路窗口、但被更老 head 阻塞而尚未提交的 CSR 写仍对年轻 CSR 可见。
read-only CSR、当前项和更年轻项不会供值；CSR file 的实际写口仍只由 accepted
ROB head 驱动；当前硬连零的 `SATP` 显式排除所有写旁路。因此该路径是执行
旁路，不是投机架构提交。

`minstret` 直接消费本拍 accepted、且不是同步异常的 0/1/2 条计数；不再有
MRET/IRQ 过渡补计路径。

已经支持：

- illegal instruction；
- breakpoint；
- ecall；
- load/store address misaligned；
- mret；
- machine software/timer interrupt。

当前外部中断输入在 `student_top` 中固定为 0。

### 4.6 活动 ROB 与 terminal retirement

`rtl/core/rob.sv` 与 `rtl/package/cpu_rob_pkg.sv` 已在 Verilator 和综合构建中
统一例化。活动流水 payload 从 ID/EX 到 MEM/WB 传播 `rob_tag`：

- ID token 真正进入 EX1 时向 lane0 分配一项；
- 普通指令在 WB 按 tag 写 completion；
- 后端发现分支误预测时，以 resolving branch tag 选择性取消更年轻项；
- ROB 给出两槽 retirement offer，寄存器堆只消费
  `retire_accept` 对应的 fire；
- Verilator 继续用 WB completion 保存的 PC、instruction、rd、写回值逐字段检查
  ROB 年龄退休；
- x0 写入按架构语义归一为 `rd_wen=0`。

寄存器堆现在消费两个 ROB commit 写口；第三个兼容写口仍存在但恒为无效。
同地址双写选择和组合读旁路保持 lane1 比 lane0 年轻。WB 的结果/使能仍必须
保留给 ROB completion、EX1 前递、ID/EX 同拍修正，不能把“停止直接提交”
误写成“删除 WB 完成/前递”。

该模块是按 myCPU 现有命名和退休协议自主设计的 16 项环形结构：

- 每周期最多分配、接收完成、退休各两项；
- 完成允许乱序，退休严格从 head 按年龄产生 lane0/lane1；
- lane0 异常或 MRET 独占退休；lane1 异常可在一条更老正常指令之后退休；
- terminal retirement 自动清除更年轻项；
- IRQ retirement 只接受最老一项后清空窗口；
- lane0 CSR 独占单口 CSR commit，年轻项延后一拍；
- branch recovery 保留 recovery tag 及其更老项；
- 4 位槽号与每槽 8 位 generation 组成 12 位 tag，拒绝回卷后迟到完成；
- 满队列可在同周期退二进二，不引入结构性空泡。

ROB 保存精确提交所需的 GPR、branch、store、CSR、MMIO 与异常元数据。当前
GPR、CSR、同步异常、MRET、中断采样、`minstret`、store/MMIO 和对外双槽
退休包都受 accepted head 年龄控制。store 地址、数据和 byte enable 随 WB
completion 写入 ROB；异常 store 不发内存请求即可 terminal retirement。
当前还没有独立 LSQ，但 ROB 已承担第一阶段 LSU 年龄查询：

- 地址尚未完成的更老 store 继续阻塞 load；
- MMIO/uncached load 与更老 store 保持严格顺序；
- cacheable load 可以越过地址已知且字节范围不重叠的更老 cacheable store；
- 同一对齐字内按年龄从老到新合并 store byte lane；如果这些 store 完整覆盖
  load 所需 byte-enable，MEM 直接使用最年轻覆盖值，不访问 DCache；
- 部分覆盖当前仍保守等待，尚未实现“DCache 基值 + store bytes”合并重放。

该查询只改变 load 的执行等待，不改变 store 的精确副作用边界；store 仍只从
无异常 ROB head 发出。活动指令仍按固定流水顺序发射，因此这里是 LSQ 前置
能力，不代表完整乱序 LSU。

每次真正接受 store 副作用时，MEM 递增 8 位 store epoch。L0 early load 的
数据和 epoch 在 EX1 同拍锁存；若 load 到达 MEM 时 epoch 已变化，旧快照失效
并走主 DCache replay。这解决“store 与早期探测同拍提交”时旧数据配上新版本的
错误窗口。L0 snapshot 在成为 dependent consumer 的 producer 值前还必须满足：
该 load 没有未消解/重叠的更老 live store，且 snapshot epoch 等于当前 store
epoch；否则 consumer 在EX1等待正式MEM响应或 ROB store forwarding。8位回卷在当前16项ROB窗口内不会混淆一个
仍存活的load。
活动 dispatch/执行仍是单宽；恢复积压时 ROB 可以同拍退休两条，这是真实
双退休，但不等价于双发射或乱序执行。

### 4.7 CPU 顶层模块边界

`myCPU.sv` 当前保留流水级实例、相邻握手和SoC端口，原先零散的
跨级控制和双宽准备逻辑已收口为六个子系统：

- `cpu_redirect_ctrl`：trap/mret、分支误预测和L1前端修正仲裁；
- `cpu_privileged_ctrl`：CSR旁路、CSR文件、trap/MRET、interrupt与younger kill；
- `cpu_retire_ctrl`：ROB分配/完成/恢复/退休、GPR/CSR/terminal 边界和对外退休；
- `cpu_early_dcache_ctrl`：早期load探测依赖判定和旧store覆盖状态；
- `cpu_pair_decode`：lane1组合译码与同包依赖/控制类别分类；
- `cpu_verification_monitor`：仅仿真使用的DPI退休和性能监视。

`cpu_pair_decode` 没有新增时序状态或架构副作用；其余五项顶层封装也只改变
RTL组织。SoC 地址映射没有变化。

## 5. 存储体系

### 5.1 指令侧

当前指令侧使用两个内容相同的 `IROM` 只读 bank，形成两个独立的
16384×32 组合读口：

```text
slot0 index = pc[15:2]
slot1 index = (pc + 4)[13:2]
```

Verilator 的两个 bank 使用同一个 `+hex_file` 和 `$readmemh` 初始化；FPGA 的
两个 IROM 实例使用同一工程初始化镜像。该复制实现优先保证双读功能，器件
原生双读/宽读映射和最终时序在双宽功能稳定后统一优化。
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
- 主阵列使用异步读，cache hit 在请求拍直接返回；miss/refill 仍使用注册响应；
- CPU侧请求和响应携带12位opaque id，当前使用ROB slot+generation tag；main hit
  返回当前请求tag，miss在接收拍锁存tag，refill响应在背压期间保持该tag；MEM
  只允许tag与当前load token一致的响应进入完成路径；
- MEM包含一个单项pending-load槽。冷miss请求真正被DCache接受且EX2已有年轻
  非Load token时，槽内保存原Load的MEM/WB metadata和ROB tag，EX/MEM释放；
  没有可隐藏工作的miss继续占住原token直接等待，避免无收益的完成口仲裁。
  旧Load响应后续按保存tag进入单一MEM/WB完成口，pending响应优先；
- 该槽不支持第二个并行miss；pending有效或DCache refill busy时，年轻Load不
  使用L0快照并保守等待。pending槽持续用完整generation tag查询ROB存活性；
  同拍分支恢复、flush或trap/MRET/IRQ终止退休若杀死该tag，槽保留为tombstone，
  直到匹配DCache响应到达后直接吞掉，绝不形成MEM/WB结果；
- `S_RESP` 只交付已经接受的 load，不再对新 store 错误宣告 ready；在途 load
  响应优先于同拍出现的 ROB-head store，store 等待 DCache 回到 idle 后重试；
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

Verilator 的 `+v2_flat_mmio` 会把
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

## 8. 向乱序单发射演进时的边界

必须保持的 SoC 外部边界：

- IROM/未来 ICache 的取指接口；
- DCache 到 DRAM backend 的 ready/valid 接口；
- uncached/MMIO 总线；
- CLINT 中断输入；
- `retire_bundle_t` 架构退休接口。

必须重做的 CPU 内部结构：

- 双取指和两项 IF queue 保留，但 dispatch/rename 每拍最多一条；lane1分类只作
  前端观察，不再建设第二组操作数或双 ID/EX；
- ROB allocation 继续只使用 lane0；现有双退休接口可以保留以排空完成积压；
- 单宽 RAT、物理寄存器和 free list；
- IQ/wakeup/select 单选择口；
- 解耦整数/分支、LSU、MDU，并对多周期完成做单写回仲裁；
- LSQ、store-to-load forwarding 与 load replay；
- 已有 ROB-head tagged store sink 继续作为精确副作用出口。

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
| 2026-08-01 | 双端口取指 | CPU/IROM 边界增加 PC+4/slot1，前端加入双槽预测与两项有序 IF 队列；译码、发射和执行仍单宽 |
| 2026-08-01 | 第二译码槽与同包分类 | IF队列暴露年轻槽，新增lane1组合译码及RAW/WAW/控制/串行化分类；活动dispatch/执行、SoC地址和MMIO无变化 |
| 2026-08-01 | ROB terminal retirement | GPR/CSR/trap/MRET/IRQ/minstret及对外退休改由accepted ROB head产生；WB仅completion/前递；store/MMIO仍在顺序MEM边界 |
| 2026-08-02 | 精确store提交与回归修复 | student_top为唯一活动仿真顶层；store/MMIO改由ROB-head tagged sink发出；增加older-store load barrier、EX1 store epoch重放和ROB completed/pending源查询；当前仍顺序单发射 |
| 2026-08-02 | 路线改为乱序单发射 | 当前RTL无新增乱序模块；双取指保留为缓冲，后端目标收敛为单rename/dispatch/issue、IQ单选择口和LSQ |
| 2026-08-02 | producer tag/ready阶段0 | ID/EX源操作数增加精确ROB producer tag/ready，EX1按tag等待结果；L0 load唤醒增加older-store与epoch门禁；仍是顺序单发射 |
| 2026-08-02 | run_core_diff CSR年龄旁路修复 | ROB增加按当前tag/CSR地址限定的更老已完成写旁路；CSR架构写和SoC外部接口不变，仍在accepted head提交 |
| 2026-08-02 | LSU地址消歧、store转发与DCache命中快路 | ROB按年龄/地址/byte-enable允许非别名load越过更老store并对完整覆盖做转发；修复S_RESP假ready丢store，主DCache hit改为同拍返回；仍无独立LSQ/IQ，后端仍顺序单发射 |
| 2026-08-02 | Store协议收敛与tagged load返回 | store sink恢复fire后下一拍寄存done tag，store退休拍不接受lane1；DCache miss响应携带发起ROB generation tag，MEM仅消费匹配token；仍无IQ/LSQ/通用乱序执行 |
| 2026-08-02 | 单项非阻塞Load完成槽 | MEM增加一个tagged pending-load槽：冷miss可脱离EX/MEM，年轻非访存token可先通过，旧Load随后按tag完成；refill期间禁止年轻L0快照。dispatch/issue仍按序单宽，尚无IQ/RAT/PRF/独立LSQ |
| 2026-08-02 | pending Load存活查询与迟到响应丢弃 | ROB增加exact-generation live-tag查询，并纳入同拍分支恢复及终止退休；被杀pending槽保持tombstone直到匹配DCache响应被吞掉。SoC外部接口、地址和MMIO架构无变化 |
| 2026-08-02 | 有收益工作感知的miss detach | pending槽只在EX2已有年轻非Load token时接收miss；无年轻工作时保留原直接等待路径。L0 refill安全门禁保持全局保守，SoC外部接口无变化 |
| 2026-08-02 | v2硬约束与当前发射状态审计 | 本轮代码未改变CPU/SoC数据通路；文档补记活动RTL已有一项blocked-token有限乱序旁路，但仍非完整RAT/PRF/IQ/LSQ乱序核 |
| 2026-08-02 | 乱序单发射 checkpoint 00 | 仅建立实施日志、工作分支与存档流程；CPU/SoC 数据通路和外部接口无架构变化 |
| 2026-08-02 | blocked issue checkpoint 01 | 仅新增现有`cpu_blocked_issue_slot`的定向验证和回归入口；CPU/SoC RTL、发射策略与外部接口无架构变化 |
| 2026-08-02 | shadow rename checkpoint 02A | 新增未由`myCPU`例化的RAT/RRAT/free-list及48项PRF开发模块；活动寄存器堆、ROB字段、dispatch/issue/retirement和SoC外部接口均未切换 |
| 2026-08-03 | Spike门禁恢复 checkpoint 02B | 仅修改本机构建、镜像转换和回归runner；CPU/SoC RTL、活动数据路、地址空间与外部接口均未改变，shadow rename仍未接线 |
| 2026-08-03 | rename恢复接口 checkpoint 03A | ROB新增存活窗口物理映射扫描输出，retire/top新增未消费的physical handoff；活动GPR读写、dispatch/issue、地址空间和SoC外部接口仍未切换 |
| 2026-08-03 | 活动rename checkpoint 03B | RAT/RRAT/free-list/48项PRF进入活动数据路，ROB携带new/old physical并在退休/分支恢复时维护映射；架构GPR保留退休镜像，SoC地址、MMIO和外部接口不变；dispatch/issue仍单宽且只有单项blocked槽，尚无通用IQ/LSQ |

## 10. checkpoint 03B后的活动寄存器路径

```text
IF/ID arch rs1/rs2 -> RAT -> PRF value/ready -> ID/现有单项blocked槽
                         dispatch dst -> free-list -> ROB(new/old physical)
accepted completion -------------------------------> PRF
accepted ROB retirement -> RRAT/free old physical + 架构GPR镜像
branch recovery -> ROB存活扫描 -> RAT/free-list选择恢复
```

这已经是活动物理寄存器重命名，但还不是完整乱序单发射：取指/译码可以缓冲两条，
rename/dispatch/issue每拍仍最多一条；只有原有单项blocked token允许有限越过，没有
多项oldest-ready IQ，也没有独立LSQ或通用完成仲裁。MMIO、CSR、store、异常和中断
仍只从accepted ROB head产生精确架构副作用。

checkpoint 04A新增未由`myCPU`例化的深度4`cpu_issue_queue`，并让流水token携带
physical rs1/rs2/dst。活动调度拓扑仍是上一节的direct path加单项blocked槽；
新IQ只有在04B接线并通过完整门禁后才能写入活动架构图。

## 11. checkpoint 04B活动IQ拓扑（候选）

```text
IF/ID -> RAT/PRF -> rename/ROB allocate -> depth-4 compact IQ -> single EX1 issue
                       |                         ^
                       | EX2 physical wake -----|
                       | MEM physical wake -----|
                       ` accepted ROB WB -------|

ROB head accepted retirement -> RRAT/free old physical + architectural side effects
branch/trap/terminal recovery -> RAT/free-list recovery + flush IQ/younger pipeline
```

当前是单rename、单dispatch、单select、单issue和顺序提交。IQ队头ready时可发任意类型；
队头等待操作数时，只允许年轻、无副作用的simple-ALU越过。所有load/store仍受原MEM、
ROB older-store查询、DCache和提交端口约束；没有独立LSQ、load replay或通用内存消歧，
因此不得把该拓扑描述为“完整乱序load/store”。CSR、MMIO、store、exception、MRET和IRQ
仍只在accepted ROB head产生精确架构副作用。

early D-cache的流水基址前递现在按physical source/destination精确匹配，不再按架构寄存器号
猜测WAW关系。SoC地址空间、IROM/DRAM/MMIO映射、外设桥和顶层接口均未改变。

该拓扑已通过full 79/79和官方v2全量Spike差分；v2终点为492872745 cycles /
380344568 commits / IPC 0.771689。验证通过只证明精确架构状态和现有限制成立，不把尚未
实现的LSQ、load replay或乱序内存副作用写入活动架构能力。

## 12. checkpoint 05A独立LSQ边界

05A新增深度8`cpu_lsq`开发模块，但`myCPU`尚未例化。模块具有memory-token分配、地址/数据
更新、older-store年龄查询、完整字节覆盖forward、双退休压紧和branch恢复接口；它只通过
独立定向和回归suite验证。活动SoC仍使用ROB内的store metadata、load-order查询和head-store
提交路径，地址空间、DCache、MMIO及04B IQ拓扑均不变。05B只有在同时切换分配、完成、查询、
退休和恢复五个边界后，才能把LSQ写入活动架构图。

## 13. checkpoint 05B影子LSQ拓扑

```text
memory dispatch ----+----> ROB memory entry (authoritative query/commit)
                    `----> 16-entry LSQ shadow (exact same ROB tag)
store EX/MEM metadata ----> ROB + LSQ
ROB dual retirement ------> LSQ remove/compact
branch/trap recovery ------> ROB/rename/IQ/LSQ synchronized recovery

MEM load query ----> ROB result ----> active MEM control
                `--> LSQ result ----> cycle-by-cycle assertion comparator
head store query -> ROB metadata ---> active store commit
                 `-> LSQ metadata --> cycle-by-cycle assertion comparator
```

LSQ容量取`ROB_ENTRY_NUM`，影子接入不会比ROB更早施加memory-token容量背压。分配、metadata、
退休与恢复状态已经在活动整机中逐拍运行，但查询结果尚不控制流水线；当前内存顺序的权威来源
仍是ROB。因此05B可称为“活动影子LSQ”，不能称为“LSQ已接管内存乱序”。地址空间、DCache、
MMIO、单issue和顺序retire均未改变。该拓扑已通过完整v2：492872745 cycles / 380344568
commits / IPC 0.771689，整机周期与04B一致。

## 14. checkpoint 05C活动LSQ查询拓扑

```text
MEM load query ----> LSQ blocked/forward/data ----> active MEM control
                `--> ROB blocked/forward/data ----> reverse comparator
EX2 load query ----> LSQ early blocked ----------> active fast-bypass gate
                `--> ROB early blocked ----------> reverse comparator
ROB head-store tag -> LSQ exact-tag metadata ----> active store commit
                 `-> ROB metadata ---------------> reverse comparator
```

ROB仍决定精确head retirement并提供head-store tag，LSQ不能越过ROB提交store；改变的是
load ordering/forwarding和head-store payload的查询权威。年轻memory仍不能越过blocked IQ
head，也没有violation detect/replay或部分覆盖byte merge，因此不宣称通用内存乱序。
该拓扑已通过完整v2：492872745 cycles / 380344568 commits / IPC 0.771689，
cycle 492872729首次最终自旋，与05B周期完全一致。
