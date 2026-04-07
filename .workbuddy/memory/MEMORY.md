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
- 分支/跳转在 EX 级判断（branch_taken），flush IF/ID、ID/EX 和 EX/MEM 三级（2026-04-07修改）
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

## 已知修复的 CPU 设计 Bug（2026-04-05）
1. **P0: mem_stage SRAM 延迟问题** → 移除内部 addr_offset_q/funct3_q/mem_read_q 寄存器和 mem_stall 停顿信号，改为纯组合逻辑读取。mem_stall_o 保留为 0 保持接口兼容
2. **P0: mem_wb_reg.stall_i 硬编码为 0** → 改接 mem_stall_w（虽然当前 mem_stall_w=0，但未来如果恢复延迟则正确连接）
3. **P0: 分支指令 ALU 操作码错误** → decoder.sv 中分支(7'b1100011)的 alu_op 从默认 ALU_ADD 改为 ALU_SUB，alu_rs2_sel 从 1(imm) 改为 0(rs2寄存器值)
4. **P0: BLTU/BGEU 无符号比较不正确** → 新增独立无符号比较器 `br_result_ltu = ($unsigned(ex_mem_fwd_rs1) < $unsigned(ex_mem_rs2_val))`；为此在 ex_mem_reg 中新增 ex_mem_fwd_rs1 信号保存前递后的 rs1 值
5. **P1: pc_sel_w 赋值遗漏** → 恢复 `assign pc_sel_w = branch_taken_w`
6. 修改后 tb_myCPU 全部 24 项测试 PASS

## 架构优化（2026-04-07）
1. **分支判断提前** → 将分支/跳转判断从 EX_MEM 级提前到 EX 级
   - 使用 `ex_alu_result` 而不是 `ex_mem_alu_result` 进行条件判断
   - 使用 `ex_fwd_rs1_val` 和 `ex_rs2_val` 进行无符号比较
   - EX/MEM 寄存器冲刷信号改为 `id_ex_flush`（分支发生时冲刷）
   - 性能提升：减少了一个周期的分支延迟槽
   - 测试验证：所有 24 项测试通过
