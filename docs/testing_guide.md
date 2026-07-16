# myCPU 测试与回归指南

本文档说明当前 RV32 裸机 CPU 的回归、微架构压力测试、CoreMark
正确性测试和波形调试入口。测试均复用项目已有的 ELF、IROM/DRAM
镜像和 Verilator 流程。

## 一、基础回归

```sh
make regression
```

统一回归覆盖：

- `c_tests`：现有普通 C 裸机测试；
- `csr`：CSR 回归；
- `riscv-tests`：当前已接入的 RISC-V 测试；
- `CoreMark` 状态：由 regression 配置记录。若 CoreMark 适配被关闭或
  尚未配置，报告应标记为 `NOT_CONFIGURED`，而不是失败。

回归报告输出在 `regression/reports/`，包括 CSV、HTML 和单项日志。

## 二、新增微架构压力测试

这些测试使用现有裸机启动、链接、镜像生成和 Verilator 运行流程。测试
通过时使用 `gp=1` 结束，失败时使用 `gp=2` 结束。

### 1. `mul_load_store_stress`

```sh
make run TEST=mul_load_store_stress
```

目的：验证以下指令和交互路径：

- `lw` / `lh`；
- `sw` / `sh`；
- `mul`；
- load-use hazard；
- forwarding；
- MUL stall 与 LSU 的交互。

### 2. `pointer_chase_test`

```sh
make run TEST=pointer_chase_test
```

目的：用 64 节点随机链模拟 CoreMark 的链表访问模式，验证：

- 指针追踪访问；
- 随机地址访问；
- DCache tag/index 路径；
- early probe / load-use 路径；
- `lw`、`lh` 和 `sh`。

测试先进行一轮链表预热，再以相同的随机顺序重复遍历；因此后续访问在
没有其他驱逐源时应产生 DCache hit。可从仿真的 `[DCACHE-STATS]` 输出
确认实际命中情况。

## 三、性能测试

CoreMark 入口：

```sh
make regression_coremark
```

当前用途：

- CoreMark 正确性验证；
- 为后续性能评估保留统一的运行与报告入口。

报告记录的主要指标包括：

- `cycles`；
- `IPC`；
- `CPI`。

在迭代次数、计时来源和编译参数全部明确前，不应将该结果解释为可比较的
正式跑分。

## 四、波形调试

默认不生成 VCD，以避免长程序产生过大的波形文件。需要波形时，向仿真器
显式传入 `+vcd` 或 `+wave`：

```sh
./obj_dir/Vstudent_top ... +vcd
```

`+no_wave` 仍会强制关闭波形，即使同时传入 `+vcd` 或 `+wave`。VCD 开关
只影响输出，不影响 TEST PASS/FAIL、difftest 或统计信息。

## 五、修改 RTL 后的推荐流程

1. 运行基础回归：

   ```sh
   make regression
   ```

2. 运行微架构压力测试：

   ```sh
   make run TEST=mul_load_store_stress
   make run TEST=pointer_chase_test
   ```

3. 运行 CoreMark：

   ```sh
   make regression_coremark
   ```

4. 上述测试通过后，再进行 Vivado timing 分析与 FPGA 验证。
