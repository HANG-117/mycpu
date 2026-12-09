# MyCPU

RV32IM_Zicsr 六级流水线 CPU，Verilator 仿真 + Spike 逐条差分验证，可运行裸机 C 程序、
RISC-V 官方 RV32UI 测试、CSR/中断定向测试和 RT-Thread Nano + CoreMark。

## 特性

- 六级流水线：IF → ID → EX1 → EX2 → MEM → WB，带分支预测与 flush/stall 控制
- RV32I + M（MUL/DIV）+ Zicsr：trap/mret、CLINT 定时器与软中断、`mtime` 计时
- ICache 取指，DCache/DRAM 后端访存，MMIO 旁路
- 外设桥：LED / SEG / CNT / SW / KEY / UART，上板与仿真同一套地址语义
- 自定义 SCRC16 指令，供 CoreMark 加速
- 与 Spike 比对 PC / 指令 / 写回寄存器，报错时打印最近提交窗口

## 依赖

| 工具 | 用途 |
|---|---|
| Verilator ≥ 5.0 | RTL 仿真 |
| riscv64-unknown-elf-gcc | 编译测试程序（`-march=rv32im_zicsr -mabi=ilp32`） |
| Spike（含 `riscv/sim.h`、`libriscv`、`libfesvr`） | 差分参考模型 |
| Python 3 | 镜像转换与回归脚本 |

macOS 用 Homebrew 安装即可，Makefile 会自动从 `brew --prefix` 找 Spike；
Linux 自装用 `make SPIKE_PREFIX=/你的/前缀` 覆盖。

## 快速开始

```bash
make help                        # 全部命令
make sim                         # 编译 Verilator 仿真器到 build/obj
make run TEST=pipeline           # 编译并运行单个测例（默认开 Spike 差分）
make run TEST=sort WAVE=1        # 同时输出 VCD 波形到 build/wave/
make run TEST=sort DIFFTEST=0    # 只跑 RTL，不做差分
make test                        # C + CSR 回归（rv32ui 需先导入素材，见下）
make test SUITES=rv32ui          # 只跑已导入的 RV32UI 官方测试
make rtos RTOS_APP=smoke         # 编译并运行 RT-Thread Nano
make clean                       # 清理 build/ 与测例产物
```

RV32UI 官方测试镜像不在仓库里，需要本地有 riscv-tests 源码时先执行
`python3 tests/import_rv32ui.py` 导入，再把 `regression/config/suites.json`
里 `rv32ui` 的 `enabled` 打开。

## 目录结构

```text
rtl/package/   各流水级数据包与控制包
rtl/core/      流水线主体：取指、译码、EX1/EX2、访存、写回、CSR、Cache、预测器
rtl/core_top/  myCPU 顶层
rtl/soc/       student_top、外设桥、DRAM/IROM、CLINT、UART
rtl/ram/       BRAM / IROM 行为模型
sim/           sim_main.cpp：镜像加载、Spike 差分、统计与波形
tests/         C 测试源码、启动代码、链接脚本、镜像转换脚本
csr_test/      CSR 与异常/中断定向测试
regression/    统一回归脚本与套件配置
mycpu_rtthread_nano/  RT-Thread Nano 移植与镜像构建
coe/           已构建好的上板 COE 镜像
fpga_build/    Vivado 约束与 IP
mk/            Makefile 子模块（config / sim / sw / test / rtos）
```

## 常用参数

| 参数 | 默认 | 说明 |
|---|---|---|
| `TEST` | `pipeline` | 测例名，对应 `tests/elf/<名字>` |
| `DIFFTEST` | `1` | `1` 与 Spike 比对，`0` 只跑 RTL |
| `MAX_CYCLES` | `2000000` | 单测最大仿真周期 |
| `WAVE` | `0` | `1` 输出 `build/wave/<TEST>.vcd` |
| `CPU_MHZ` | `350` | 性能换算频率 |
| `JOBS` | CPU 核数 | verilator 并行度 |
| `RTOS_APP` | `smoke` | `smoke` 或 `coremark` |
| `SUITES` | `c_tests,csr` | `make test` 跑的回归套件 |

## 内存映射

| 区间 | 用途 |
|---|---|
| `0x8000_0000` | IROM（只取指） |
| `0x8010_0000 ~ 0x8014_0000` | DRAM |
| `0x8020_0000 / 0x8020_0004` | SW0 / SW1 |
| `0x8020_0010` | KEY |
| `0x8020_0020` | SEG |
| `0x8020_0040` | LED |
| `0x8020_0050` | CNT |
| `0x8020_0060 ~ 0x8020_0068` | UART TXDATA / RXDATA / STATUS |
| `0x0200_0000 / 0x0200_4000 / 0x0200_BFF8` | CLINT：MSIP / MTIMECMP / MTIME |

## 说明

- 所有 RTL 文件都显式列进 verilator 命令行，只靠 `-I` 让 Verilator 自己找模块会导致
  package 作用域失效（子模块顶部 `import` 找不到类型）。
- IROM 只做取指，不支持按数据读；把 rodata 当数据读会与 Spike 不一致。
- `+no_wave` 优先于 `+vcd`；波形只影响输出，不影响差分与统计。
- 回归判定依赖 `[SIM-STATS] [BP-STATS] [STALL-STATS]` 等统计行，字段名不要随意改。
- 上板镜像 `coe/rtthread_dataset/*.coe` 每次生成都覆盖同名文件，Vivado 换 COE 后
  需要重新生成 BRAM IP 产物与 bitstream。
