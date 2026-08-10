# myCPU 测试与回归指南

本文档说明当前 RV32 CPU 的基础回归、RT-Thread CoreMark 和波形调试入口。

## 一、基础回归

```sh
make regression
```

统一回归覆盖：

- `c_tests`：现有普通 C 裸机测试；
- `csr`：CSR 回归；
- `riscv-tests`：当前已接入的 RISC-V 测试；

回归报告输出在 `regression/reports/`，包括 CSV、HTML 和单项日志。

## 二、RT-Thread CoreMark

裸机 CoreMark 的外部源码已经不在当前工程中，因此不再提供
`regression_coremark`。当前入口为：

```sh
make rtthread_coremark_run
```

进入 `msh` 后输入 `coremark`。需要生成上板镜像时使用：

```sh
make rtthread_coremark_coe
```

## 三、波形调试

默认不生成 VCD，以避免长程序产生过大的波形文件。需要波形时，向仿真器
显式传入 `+vcd` 或 `+wave`：

```sh
./obj_dir/Vstudent_top ... +vcd
```

`+no_wave` 仍会强制关闭波形，即使同时传入 `+vcd` 或 `+wave`。VCD 开关
只影响输出，不影响 TEST PASS/FAIL、difftest 或统计信息。

## 四、修改 RTL 后的推荐流程

1. 运行基础回归：

   ```sh
   make regression
   ```

2. 运行 RT-Thread CoreMark：

   ```sh
   make rtthread_coremark_run
   ```

3. 上述测试通过后，再进行 Vivado timing 分析与 FPGA 验证。
