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
