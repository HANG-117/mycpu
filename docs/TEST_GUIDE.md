# myCPU 测试体系说明

本文档说明当前 myCPU 项目的测试体系、适用边界和调试定位方式，面向项目组成员维护与回归使用。本文不定义新的 RTL 行为，只描述现有 CPU 能力与测试选择原则。

日常命令、统一结果目录和日志策略见 [testing_guide.md](testing_guide.md)。

## 1. CPU 支持范围

当前 CPU 的目标 ISA 与特权能力如下：

- RV32IM
- Zicsr
- Machine mode CSR
- 基础 trap / interrupt 机制
- 不支持 S mode
- 不支持 U mode
- 不支持 MMU / 虚拟地址转换

因此，测试选择必须限制在 RV32、M-mode、无分页、无用户态/监管态依赖的范围内。涉及 S/U privilege、Sv32/Sv39/Sv48/Sv57、PMP 完整权限矩阵、A/C/F/D/B/V/K/Zc 等未实现扩展的测试不应作为当前 CPU 的通过标准。

## 2. 当前测试列表

### 2.1 riscv-tests

路径：

```text
cpu_tests/01_riscv-tests
```

测试目的：

- 覆盖基础 RV32I 指令行为。
- 覆盖 RV32M 乘除法行为。
- 部分覆盖 machine-mode CSR、异常、trap、`mret` 等行为。

支持范围：

- 可作为当前 CPU 基础指令回归的主要来源。
- `rv32ui` 与 `rv32um` 和当前 RV32IM 能力匹配。
- `rv32mi` 只适合挑选 machine-mode 相关子集，需避开 CPU 未实现的特权细节。

不适用范围：

- `rv32si`：依赖 supervisor mode。
- `rv32ua`：依赖 atomic 扩展。
- `rv32uc`：依赖 compressed 扩展。
- `rv32uf` / `rv32ud`：依赖 floating-point 扩展。
- `rv32up`、`rv32uz*`：依赖当前未实现扩展。
- 全部 `rv64*`：XLEN 不匹配。

运行方法：

当前工程已有统一测试入口时，应通过项目 Makefile 或 regression 入口运行已接入的 riscv-tests 子集。运行前需要确认目标测试被编译为 RV32、M-mode、bare-metal 环境，并使用当前工程的 IROM/DRAM 镜像加载流程。

## 2.2 riscv-arch-test

路径：

```text
cpu_tests/02_riscv-arch-test
```

可以运行的范围：

- `tests/rv32i/I`：RV32I 基础整数指令。
- `tests/rv32i/M`：RV32M 乘除法指令。
- `tests/rv32i/Zicsr`：仅在确认测试 CSR 集合与当前 machine-mode CSR 实现匹配后运行。

不能直接运行的范围：

- `tests/priv`。
- 全部 `rv64e` / `rv64i`。
- `rv32e`，除非单独配置 RV32E 目标。
- `tests/rv32i` 下 A/C/F/D/B/K/V/Zc/Zicbo/Zihpm 等当前未实现扩展目录。
- Supervisor/User/MMU 相关测试，例如 `Sv`、`Sv32`、`Sv39`、`ExceptionsSv`、`Smode`、`Umode`、PMP 权限组合等。

原因：

当前 CPU 只实现 M-mode 的 RV32IM_Zicsr，不支持 S mode、U mode 和 MMU。riscv-arch-test 是体系结构合规测试集合，目录中同时包含多种 profile、扩展和特权级测试。未经筛选直接运行完整集合会把未实现功能误判为 CPU 错误。

## 2.3 CoreMark

路径：

```text
cpu_tests/03_coremark
```

测试目的：

- 验证较长 C 程序在当前 CPU 上的指令级正确性。
- 覆盖函数调用、栈、load/store、分支、乘法、链表、矩阵和状态机等综合路径。
- 作为后续性能评估入口，但当前阶段主要用于正确性回归。

difftest 机制：

- Verilator 仿真中 RTL 每提交一条指令，与 Spike 执行结果进行 PC、instruction 和寄存器写回比较。
- CoreMark 使用 `mcycle` / `minstret` 等计数器 CSR 进行计时。
- 由于 RTL 与 Spike 的时间模型不同，counter CSR 读值不能按普通 GPR 写回直接比较。
- 当前 `sim/sim_main.cpp` 对 counter CSR 读进行专门处理：Spike 仍执行该指令，但在命中 `mcycle`、`mcycleh`、`minstret`、`minstreth` 后，将 Spike 对应 GPR 同步为 RTL 写回值，避免后续 store/load 状态分叉。

运行命令：

```sh
make regression_coremark COREMARK_DIFFTEST=1
```

## 2.4 Embench

路径：

```text
cpu_tests/04_embench
```

用途：

- 提供嵌入式场景下的 C benchmark 集合。
- 覆盖排序、矩阵、CRC、AES/SHA、压缩、状态机等较复杂软件负载。
- 可作为 CoreMark 之外的长期性能与稳定性测试来源。

当前状态：

- 适合当前 RV32IM CPU 的整数类 benchmark 可以作为移植目标。
- 需要确认 linker script、启动代码、syscall stub、计时函数、输出方式与当前仿真环境匹配。
- 不应直接运行依赖 OS、完整 libc、浮点硬件或未实现 ISA 扩展的配置。

## 3. Debug 方法

difftest mismatch 定位应从提交点信息开始，而不是直接假设某一级流水线错误。

关键信息：

- PC：发生 mismatch 的提交 PC。
- instruction：该 PC 处提交的指令编码和反汇编结果。
- register mismatch：RTL 写回寄存器编号和值，与 Spike 对应寄存器值。
- memory mismatch：若寄存器 mismatch 后出现 load/store 分叉，需要向前追踪最后一次 store 来源。

定位流程：

1. 根据 mismatch PC 和 instruction 判断指令类型。
2. 若是普通 ALU/branch/load/store 指令，优先检查输入操作数、旁路、stall、访存返回值和写回路径。
3. 若是 CSR 指令，先判断 CSR 是否具有非确定性或平台相关行为。
4. 若 load 结果错误，追踪该地址在 RTL 与 Spike 中最后一次 store 的来源。
5. 若 store 数据来自先前 CSR counter 读值，应检查 difftest harness 是否对该 counter 读做了状态同步。

## 4. 当前已知问题

`mcycle` / `mcycleh` / `minstret` / `minstreth` 属于计数器 CSR，其值依赖执行时间模型：

- RTL 中 `mcycle` 按硬件周期递增。
- RTL 中 `minstret` 按提交指令计数递增。
- Spike 的执行步进与 Verilator RTL 周期不具备一一对应关系。

因此，这些 counter CSR 的读值天然不适合作为普通寄存器写回一致性比较对象。

当前解决方式位于：

```text
sim/sim_main.cpp
```

处理策略：

- Spike 仍执行 counter CSR 指令。
- RTL 仍执行 counter CSR 指令。
- difftest 不比较该条指令的 counter CSR 写回值。
- 若该指令写回 `rd != x0`，则在 Spike 执行后用 RTL 写回值同步 Spike 对应 GPR。

这样可以避免 CoreMark 中 `csrr a5,mcycle` 后续 `sw a5,...` 导致 RTL memory 与 Spike memory 分叉，同时不影响普通 CSR 和普通寄存器写回比较。
