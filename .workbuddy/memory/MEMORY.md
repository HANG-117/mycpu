# MEMORY.md - 长期记忆

## 用户背景
- IC设计工程师，熟练掌握SystemVerilog
- 项目：基于 Kintex-7 FPGA 的 5 级流水线 RV32I 处理器（mycpu）
- 分支：Zheng_Xinke

## 项目架构
- 流水线：IF → ID → EX → MEM → WB（5级）
- 使用 `cpu_pkg::ctrl_t` struct 打包流水线控制信号（pc, instr, rd, alu_op, branch, jump, load, store, wb_sel 等）
- 目录结构：`rtl/core/core_stage/`（各级子模块）、`rtl/core/core_top/myCPU.sv`（顶层）、`rtl/core/global/`（cpu_pkg.sv, core_defs.sv）
- 寄存器堆使用 LUT RAM（RAM32M / riscv_xilinx_2r1w），组合读，1写端口

## 已知遗留问题
- BRAM读取有1周期延迟，当前设计寄存器堆是组合读（testbench用stub掩盖了时序问题）
- 若要用BRAM做寄存器堆，需扩展为6级流水线（ID1译码/ID2读寄存器）
- iROM建议使用Block RAM，寄存器堆建议保持LUT RAM（或加时序约束）

## 关键约束/偏好
- EX阶段分支跳转目标地址计算路径曾有严重时序违例（Slack=-3.102ns），优化中
- 风格：严谨，要求时序分析报告/延迟估算表格支撑方案

## 打包重构后连线错误修复记录（2026-04-25，已全部修复）
1. 声明了 `ex_imm`、`wb_alu_result`、`wb_mem_result`、`wb_pc_plus4`、`reg_rdata1`、`reg_rdata2`、`mem_imm`
2. `u_ex_stage` 补齐 `ex_imm_i` 连接；`ex_rs2_val_o` 连到 `ex_rs2_val`（MEM Store 透传），`ex_fwd_rs1_val_o` 连到 `ex_fwd_rs1_val`（BLTU/BGEU 无符号比较）
3. `u_ex_mem_reg` 补齐 `ex_mem_imm_i(ex_imm)` / `ex_mem_imm_o(mem_imm)`
4. `u_mem_wb_reg` 补齐 `mem_wb_pc_plus4_i(mem_ctrl_w.pc+4)` 及三个输出信号
5. `u_wbu` 补齐 `wb_pc_plus4_i(wb_pc_plus4)`
6. `branch_target` 改为 `ex_ctrl_w.pc + ex_imm`（修正跨级数据混用功能错误）
7. 修复 `br_result_ltu` 比较信号：从 `fwd_rs1_val`（组合前递输出）改为 `ex_fwd_rs1_val`（ex_stage 透传输出），确保无符号分支比较使用 ALU 输入侧的值
8. 恢复完整 `$display` 调试输出（WB/MEM_STORE/MEM_LOAD/BRANCH_TAKEN/FLUSH/STALL）和仿真计数器逻辑
