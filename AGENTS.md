# AGENTS.md

RV32IM_Zicsr 六级流水线 CPU（myCPU），Verilator + Spike 差分验证，镜像最终要上 FPGA 看 LED / SEG / CNT。

## 常用命令

```bash
make sim                        # 编译仿真器到 build/obj/Vstudent_top
make lint                       # verilator --lint-only 全量 RTL
make sw                         # 编译 tests/src 的 C 测试并生成 HEX
make run TEST=pipeline          # 单测（默认 DIFFTEST=1）
make run TEST=sort DIFFTEST=0   # 只跑 RTL
make test                       # C + CSR 回归
make test SUITES=rv32ui         # 只跑 RV32UI（需先导入第三方镜像）
make rtos RTOS_APP=smoke        # 编译并运行 RT-Thread 镜像
make clean
```

参数：`TEST`、`DIFFTEST`、`MAX_CYCLES`、`WAVE`、`CPU_MHZ`、`JOBS`、`RTOS_APP`。
Spike 前缀默认取 `brew --prefix`，Linux 自装用 `SPIKE_PREFIX=` 覆盖。

## 代码结构

- `rtl/package/`：各流水级 data/ctrl 包，`rtl/core/`：流水线主体，`rtl/core_top/myCPU.sv`：核心顶层
- `rtl/soc/student_top.sv`：SoC 顶层，`perip_bridge.sv`：DRAM / MMIO 桥，`clint_timer.sv`：CLINT
- `rtl/ram/`：BRAM、IROM 行为模型
- `sim/sim_main.cpp`：镜像加载、Spike 差分、统计与波形；`tests/`：裸机测试与镜像转换脚本
- `mycpu_rtthread_nano/`：RT-Thread Nano 移植，镜像产物落在 `coe/rtthread_dataset/`
- `mk/config.mk`：工具链、路径、RTL 源与运行参数；`mk/sim.mk|sw.mk|test.mk|rtos.mk`：各目标规则

## 关键约束

1. **RTL 文件必须显式列进 verilator 命令行**（见 `mk/config.mk` 的 `RTL_SRCS`）。只给 `-I` 让 Verilator
   自己去找模块时，子模块文件顶部的 `import xxx_pkg::*` 会失效，报 “Can't find typedef”。
   新增 RTL 文件放在 `rtl/package|core|ram` 下会被通配符自动收进来，放在别处需要改 `RTL_SRCS`。
2. 地址映射（`perip_bridge.sv` 与 `clint_timer.sv` 是唯一真相）：
   - `0x8000_0000` IROM 取指；`[0x8010_0000, 0x8014_0000)` DRAM
   - `0x8020_0000/4` SW0/SW1、`0x8020_0010` KEY、`0x8020_0020` SEG、`0x8020_0040` LED、`0x8020_0050` CNT
   - `0x8020_0060/64/68` UART TXDATA/RXDATA/STATUS
   - `0x0200_0000` MSIP、`0x0200_4000` MTIMECMP、`0x0200_BFF8` MTIME
3. IROM 只做取指，不支持按数据读；把 rodata 读成数据会与 Spike 不一致。
4. `+no_wave` 优先于 `+vcd`/`+wave`；波形只影响输出，不影响差分与统计。
5. 统计行 `[SIM-STATS] [BP-STATS] [STALL-STATS] ...` 是回归脚本的判定输入，字段名不要随意改。
6. 上板镜像：`coe/rtthread_dataset/*.coe` 每次生成都覆盖同名文件，Vivado 换 COE 后必须重新生成
   BRAM IP 产物与 bitstream；SCRC16 镜像必须配合包含该指令的最新 RTL 重新综合。

## 测试约定

- 裸机测例通过 `[TEST PASSED] gp=1` 判定；CSR 测试在 `csr_test/` 下自带 Makefile。
- 回归统一入口 `regression/scripts/run_regression.py`，它调用 `make run_case TEST=...`；
  改 Makefile 时保留 `run_case` 目标与 `tests/elf`、`tests/hex`、`tests/hex_ram` 路径约定。
- RT-Thread smoke 的正常结束标志是日志里出现 `BRIDGE-WR-LED-REAL ... wdata=0x52540001`
  （START）与堆标记 `0x48454150`，且没有 `0xbad0` 写。
