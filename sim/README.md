# mycpu 仿真测试说明

## 目录结构

```
sim/
├── run_sim.ps1          # Windows 一键运行脚本
├── Makefile             # Linux/macOS 运行脚本
├── out/                 # 编译产物（自动创建）
└── tb/
    ├── tb_alu.sv                  # ALU 单元测试
    ├── tb_decoder.sv              # 指令译码器单元测试
    ├── tb_imm_gen.sv              # 立即数生成器单元测试
    └── tb_pipeline_if_id_ex.sv    # IF→ID→EX 流水线集成测试
```

## 前置准备

安装 [Icarus Verilog](https://bleyer.org/icarus/)（Windows 安装包直接提供 `iverilog` 和 `vvp`）。

安装后确认 `iverilog` 在系统 PATH 中：
```powershell
iverilog --version
```

## 运行方式

### Windows（PowerShell）

```powershell
cd e:\比赛\竞业达杯\mycpu\sim
.\run_sim.ps1
```

### Linux / macOS

```bash
cd sim/
make all
```

### 单独运行某一测试（以 ALU 为例）

```powershell
cd e:\比赛\竞业达杯\mycpu\sim\out
iverilog -g2012 -I ..\..\rtl\core ..\tb\tb_alu.sv ..\..\rtl\core\alu.sv -o tb_alu
vvp tb_alu
```

## 测试覆盖范围

| 测试文件 | 被测模块 | 覆盖内容 |
|---------|---------|---------|
| `tb_alu.sv` | `alu.sv` | ADD/SUB/AND/OR/XOR/SLL/SRL/SRA/SLT/SLTU/LUI 共 30+ 用例 |
| `tb_decoder.sv` | `decoder.sv` | ADDI/ADD/SUB/LW/LBU/SW/BEQ/JAL/JALR/LUI/AUIPC/SRAI 共 60+ 信号检查 |
| `tb_imm_gen.sv` | `imm_gen.sv` | I/S/B/U/J 五种格式，正负边界值共 15 用例 |
| `tb_pipeline_if_id_ex.sv` | 全流水线前段 | 5 条指令顺序流过 IF→ID→EX，验证 ALU 结果 |

## 已修复的 Bug（测试前已自动修复）

| 文件 | 问题 | 修复 |
|-----|------|------|
| `alu.sv` | `include "riscv_defs.v"` 文件名错误；模块声明缺 `;` | 改为 `core_defs.sv`；补 `;` |
| `decoder.sv` | `always_comb begin :` 多余冒号 | 删除多余冒号 |
| `ex_stage.sv` | `loggic` 拼写错误；ALU 端口名 `alu_op_i` 不存在；实例化缺 `;` | 全部修正 |
| `id_stage.sv` | 端口列表缺逗号；信号名 `instr_i`/`pc_i` 未定义；decoder连接用 `.` 而不是 `,` | 全部修正 |
| `regfile.sv` | 实例化模块名 `riscv_regfile` 与实际 `riscv_xilinx_2r1w` 不符 | 改为正确名称 |

## 尚未实现的功能（测试不覆盖）

- `mem_stage.sv`（MEM 阶段）
- `mem_wb_reg.sv`（MEM/WB 流水线寄存器）
- `wbu.sv`（写回单元）
- 分支跳转 PC 重定向
- 数据冒险前递（Forwarding）
- Load-Use 冒险 Stall 控制
