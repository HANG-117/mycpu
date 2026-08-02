# MyCPU 乱序单发射实施日志

本日志逐步记录从当前有限越序原型演进到完整乱序单发射后端的实施证据。路线图
写目标，本日志只写已经发生的操作和实际结果。每个绿色 checkpoint 都必须同时
满足对应阶段的定向测试与回归门禁；未执行的验证一律标为未验证。

## 记录格式

每个步骤固定记录：

- 目标和单一主要假设；
- 参考设计与本项目适配取舍；
- 修改文件；
- 执行命令和实际结果；
- 风险、失败实验和未执行验证；
- 本地 Git checkpoint 提交号。

## 外部参考与采用边界

- [RSD](https://github.com/rsd-devel/rsd)：主要结构参考。它同为 RV32、
  SystemVerilog、FPGA/Verilator 方向；参考其 RenameLogic、Scheduler、
  ActiveList 和 LoadStoreUnit 的职责划分，不复制其多发射规模和 RTL。
- [RIDECORE](https://github.com/ridecore/ridecore)：用于交叉检查传统 Verilog/FPGA
  乱序实现的模块边界；不直接移植代码。
- [BOOM](https://github.com/riscv-boom/riscv-boom)：用于核对 RAT/free-list/busy
  table、ROB 精确提交、issue queue 和 LSU 不变量；Chisel 实现不作为代码来源。

MyCPU 第一版固定为每拍最多单 rename、单 dispatch、单 issue。保留现有 16 项
ROB、双取指缓冲和按年龄退休接口，逐步加入 48 项 PRF、单宽重命名、紧凑 IQ、
完成仲裁和保守 LSQ。每一阶段先保持旧路径可比较，再切换活动数据通路。

## 2026-08-02：步骤 0——基线审计与工作分支

### 目标

在任何乱序 RTL 修改前，确认真实活动结构、封存已有 v2/MMIO 修正，并建立独立
工作分支和可复查记录。

### 审计结论

- 起始 HEAD：`33c5a0d0d80d75aa041017e2d8c7a59a10428db9`；起始分支：
  `双发射`；工作区原有 10 个未提交文件，均属于 v2/MMIO 硬约束修正。
- 当前后端不是完整乱序核。活动 RTL 为单 dispatch/单选择，含 16 项 ROB 和一个
  `cpu_blocked_issue_slot`；老 token 未就绪时至多允许一条年轻 ready 简单 ALU
  越过。尚无 RAT、RRAT、PRF、通用 IQ 或独立 LSQ。
- Git 留有 2026-07-27 的交互式 rebase 元数据，目标分支为`尝试提升ipc`，
  `orig-head=febbbbdd2a9cadf67552cec3c59c9e4f6656462c`，与当前 HEAD/分支不一致。
  使用 `git rebase --quit` 只清除遗留元数据；清理前后 HEAD 和 10 个工作区文件
  保持不变。没有使用可能重置历史的 `git rebase --abort`。
- 已建立本地分支 `ooo-single-issue`，不推送远端。

### 已执行验证

- `make test_sim_config`：PASS，输出
  `[PASS] simulation configuration and signature checks`；由于 MSYS2 `/tmp` 写权限，
  该测试经用户授权在沙箱外执行。
- Verilator 全核 `--lint-only -Wno-fatal -Wno-UNOPTFLAT`：PASS；保留既有
  `TIMESCALEMOD` 和 IROM/端口位宽告警。
- `git diff --check`（限定 10 个变更文件）：退出码 0；仅有本机 LF→CRLF 提示。
- 完整 `make -B sim`、Spike、full 和 v2：本步骤尚未重跑；此前审计确认当前
  MSYS2 缺少 `/usr/local/include/riscv/mmu.h`，必须在进入活动重命名接线前恢复
  Spike 构建门禁。

### 存档状态

- checkpoint 00 本地标签：`checkpoint-00-v2-baseline`。标签在本节和既有
  v2/MMIO 修改提交后建立；实际提交号以
  `git rev-parse checkpoint-00-v2-baseline` 为准。
- 本步骤不修改 CPU/SoC 数据通路，不声称任何 IPC 或 PPA 改善。

## 2026-08-02：步骤 1——既有 blocked-token 槽独立门禁

### 目标和边界

在扩展等待窗口前，证明现有一项槽不会被错误generation唤醒、不会丢失spill同拍
完成，并能在恢复时无条件清空。本步骤只新增验证，不改变活动CPU RTL。

### 修改

- 新增`tests/tb_blocked_issue_slot.sv`和`make test_blocked_issue`；
- manifest新增`blocked_issue` suite并加入smoke/full，统一runner和报告生命周期
  不变；
- 定向场景：reset、blocked spill、same-index/new-generation拒绝、matching wakeup、
  same-edge spill+wakeup、两个源分别唤醒、same-edge wakeup+consume、flush resident
  和flush覆盖新spill。

### 验证结果

- blocked issue：PASS；统一runner独立suite：1/1 PASS；
- ROB、DCache、MEM/DCache、pair decode：全部PASS；
- SimConfig、退休协议、寄存器堆、CSR退休计数、dual fetch：全部PASS；
- 全核lint和manifest JSON解析：PASS；`git diff --check`退出码0；
- 功能RTL未变，未执行性能A/B和PPA。

### Spike工具链恢复记录

- `make -B sim`失败于缺少`/usr/local/include/riscv/mmu.h`；本机无其他Spike安装；
- 依据Spike官方README安装MSYS2 UCRT64 Boost 1.90和DTC 1.7.2，克隆官方源码
  `3d8eb089bd289c59dcb506f197a172e02beb7b5b`；
- configure能找到DTC、Boost头和lib目录，但找不到Boost.Regex库而退出。当前
  MSYS2包确实没有`libboost_regex*`；未生成或安装Spike。失败的临时源码目录
  已删除，已安装的Boost/DTC构建依赖保留；
- full/performance/v2继续标为未验证。shadow模块可继续开发，但在接通活动rename
  之前必须恢复Spike门禁。

### 存档状态

- checkpoint 01本地标签：`checkpoint-01-blocked-issue-gate`；实际提交号以
  `git rev-parse checkpoint-01-blocked-issue-gate`为准。

## 2026-08-02：步骤 2A——shadow RAT/RRAT/free-list/PRF

### 目标和边界

先建立可独立证明的单宽重命名状态，再考虑接入活动流水。该步骤不例化到
`myCPU.sv`，不改变架构寄存器读写、dispatch、issue、retirement 或 SoC 接口，
因此不能声称活动重命名或完整乱序单发射已经实现。

### 修改

- `cpu_rob_pkg.sv`把物理寄存器规模统一为48项，tag宽度仍为6位；
- 新增`cpu_rename_state.sv`：32项RAT、32项RRAT、p32–p47初始空闲、单分配口、
  retirement释放old physical、同拍释放再分配和恢复到已提交映射；
- 新增`cpu_physical_regfile.sv`：48×32位PRF及ready位图；allocation清ready，
  writeback置ready并提供当拍旁路，恢复只保留已提交映射为live的语义；
- 新增`tb_rename_shadow.sv`、`make test_rename_shadow`和manifest suite，并加入
  smoke/full。ready位图的反值承担busy语义，没有另外声称一套活动busy table；
- 模块内加入x0固定、映射范围、RAT/RRAT唯一性、映射不得出现在free-list、
  recovery期间不得分配等断言。

### 临界验证和实际结果

- 第一轮`make test_rename_shadow`功能PASS，但Verilator报告tag比较位宽扩展和多个
  always块共享循环变量的`MULTIDRIVEN`告警；未建立checkpoint；
- 改为显式物理tag上限类型、局部循环变量和定宽free count后重跑：PASS，输出
  `[RENAME-SHADOW-TEST] PASS`，上述新告警全部消失；
- 定向覆盖reset映射、x0/无目的不分配、首次p32分配、PRF busy/写回旁路、WAW、
  提交不得覆盖年轻RAT、old physical释放、free-list耗尽反压、无目的继续通过、
  同拍提交释放再分配、回收tag上的旧写回不得压过新allocation和全量恢复；
- `make test_rob test_blocked_issue`：两者PASS；统一runner执行
  `blocked_issue,rename_shadow`：2/2 PASS；manifest JSON解析PASS；
- Verilator整核`-Wall --lint-only -Wno-fatal -Wno-UNOPTFLAT`：退出码0，仅保留
  既有timescale、unused、reset和IROM/端口类告警；`git diff --check`退出码0，
  只有本机LF→CRLF提示；
- 最近完整full仍是历史79/79。两个新增suite使当前manifest预期81项，但Spike
  simulator仍因Boost.Regex缺失无法构建，所以没有81/81、五项性能或v2结论。

### 存档状态和下一门禁

- checkpoint 02A本地标签：`checkpoint-02a-shadow-rename`；实际提交号以
  `git rev-parse checkpoint-02a-shadow-rename`为准；
- 在接通活动rename前，必须恢复Spike构建并重跑full、固定五项和官方v2；之后
  才允许让ROB实际携带new/old physical并把操作数读取迁移到PRF。
