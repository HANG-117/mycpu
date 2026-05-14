# myCPU 项目长期记忆

## 项目概况
- 项目路径：~/Desktop/mycpu/
- 目标板：Kintex-7 FPGA
- CPU：五级流水线 RV32I，BTB 分支预测，冒险转发
- 顶层模块：myCPU（rtl/core_top/myCPU.sv）
- 仿真工具：Verilator（WSL，LAPTOP-F51Q9NPM）
- 用户名：dream，使用中文交流

## 存储器规格（重要）
| 存储器 | 深度 | 位宽 | 类型 | Xilinx IP |
|---|---|---|---|---|
| IROM | 4096 字 | 32-bit | 异步 ROM（dist_mem_gen） | 地址 PC[13:2] → 12-bit |
| DRAM | 65536 字 | 32-bit | 同步 BRAM（dist_mem_gen） | 地址 perip_addr[17:2] → 16-bit |

## 地址映射
- IROM：PC 字节地址，`inst_addr = pc[13:2]`（student_top.sv）
- DRAM：`0x80100000 ~ 0x8013FFFF`，`dram_addr = perip_addr[17:2]`
- MMIO：`0x80200000+`，SW/KEY/LED/SEG/CNT

## 验证平台（sim/ 目录）
- `sim/coe2hex.py`：将 Xilinx .coe 文件转换为 $readmemh 格式 .hex
  - 用法：`python3 coe2hex.py <in.coe> <out.hex> --depth N`
  - irom：depth=4096，dram：depth=65536
- `sim/irom.hex`：当前测试程序（1271 条指令 + 补零）
- `sim/dram.hex`：当前数据内存（12 条有效数据 + 补零）

## 关键设计细节
- IROM 是**异步**读：仿真中每拍 eval() 前先更新 irom_data
- DRAM 有 **1拍读延迟**：mem_stage 内有 mem_wait_q 状态机处理
- perip_be 是 4-bit WEA，SB/SH/SW 字节掩码不同
- regfile 使用 Xilinx RAM32M 原语，Verilator 需条件编译绕过
- Verilator --top-module 大小写敏感，必须用 myCPU（不是 mycpu）

## 工具链
- riscv64-gcc 10.2.0（WSL）
- Spike（~/riscv-spike/bin/）
- riscv-tests（rv32ui-p-*）
