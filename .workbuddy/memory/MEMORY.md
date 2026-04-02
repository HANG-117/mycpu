# 项目长期记忆

## 项目概述
- **项目**：e:/比赛/竞业达杯/mycpu — 竞业达杯参赛项目
- **内容**：RV32I 5级流水线 RISC-V CPU（SystemVerilog，目标 Xilinx FPGA）
- **阶段**：IF → ID → EX → MEM → WB（全流水线已连通）
- **PC起始地址**：0x8000_0000

## 模块完成状态（截至 2026-04-02）
| 模块 | 状态 |
|------|------|
| pc_reg, if_stage, if_id_regfile | ✅ 完整 |
| decoder, imm_gen, id_stage | ✅ Bug已修复 |
| id_ex_reg, ex_mem_reg | ✅ 完整 |
| alu, ex_stage | ✅ Bug已修复 |
| regfile (riscv_xilinx_2r1w) | ✅ 完整（RAM32M原语） |
| mem_stage | ✅ Bug已修复（2026-04-02） |
| mem_wb_reg | ✅ 已实现（2026-04-02） |
| wbu | ✅ 已实现（2026-04-02） |
| control（Hazard+Forward） | ✅ 已接入顶层（2026-04-02） |
| top/myCPU.sv | ✅ 全流水线连通，stall/flush/前递全接（2026-04-02） |

## 已知设计约束
- 寄存器堆 (`regfile.sv`) 使用 Xilinx `RAM32M` 原语，不可在标准仿真中直接使用（需 stub 或替换为普通 reg 数组）
- `myCPU.sv` 新增 dmem 总线端口（dmem_addr/we/wmask/wdata/rdata），需同步更新仿真 testbench
- 分支/跳转在 EX/MEM 级判断（branch_taken），flush IF/ID 和 ID/EX 两级
- 数据前递：control.ForwardA/B 选择 EX/MEM 前递或 MEM/WB 前递，在 myCPU 中用 fwd_rs1_val/fwd_rs2_val 多路选择后送 ex_stage

## 仿真测试
- 测试文件位于 `sim/tb/`，需要 Icarus Verilog
- Windows 运行：`sim/run_sim.ps1`
- Linux 运行：`sim/Makefile`
- **tb_myCPU.sv**（2026-04-02 完成）：全流水线集成测试，24 项全 PASS
  - 内置 `riscv_xilinx_2r1w` stub（绕过 RAM32M 原语）
  - 覆盖 ALU/Load-Store/分支/数据冒险/控制冒险

## 已知修复的 myCPU.sv 设计 Bug（2026-04-02）
1. branch_taken case 编码与 RISC-V funct3 不对应 → 修正为 BEQ=000/BNE=001/BLT=100/BGE=101
2. 分支目标地址用了 alu_result（rs1-rs2），应为 PC+imm；JAL/JALR 才用 alu_result
