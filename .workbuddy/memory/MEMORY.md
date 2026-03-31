# 项目长期记忆

## 项目概述
- **项目**：e:/比赛/竞业达杯/mycpu — 竞业达杯参赛项目
- **内容**：RV32I 5级流水线 RISC-V CPU（SystemVerilog，目标 Xilinx FPGA）
- **阶段**：IF → ID → EX → MEM（未实现）→ WB（未实现）
- **PC起始地址**：0x8000_0000

## 模块完成状态（截至 2026-03-31）
| 模块 | 状态 |
|------|------|
| pc_reg, if_stage, if_id_regfile | ✅ 完整 |
| decoder, imm_gen, id_stage | ✅ Bug已修复 |
| id_ex_reg, ex_mem_reg | ✅ 完整 |
| alu, ex_stage | ✅ Bug已修复 |
| regfile (riscv_xilinx_2r1w) | ✅ 完整（RAM32M原语） |
| mem_stage, mem_wb_reg, wbu | ❌ 空文件，未实现 |

## 已知设计约束
- 寄存器堆 (`regfile.sv`) 使用 Xilinx `RAM32M` 原语，不可在标准仿真中直接使用（需 stub 或替换为普通 reg 数组）
- 顶层 `myCPU.sv` 中 `pc_sel_i` 硬接 0（暂不支持跳转），`reg_rd_wdata` 硬接 0（WB未实现）

## 仿真测试
- 测试文件位于 `sim/tb/`，需要 Icarus Verilog
- Windows 运行：`sim/run_sim.ps1`
- Linux 运行：`sim/Makefile`
