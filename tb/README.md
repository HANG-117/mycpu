# myCPU Verilator 仿真说明

## 环境要求

| 软件 | 最低版本 |
|------|---------|
| Verilator | 4.228 或更高（推荐 5.x） |
| g++ / clang++ | C++17 |
| Python 3 | 用于 COE→MEM 转换 |
| make | 任意版本 |

Ubuntu/Debian 安装：
```bash
sudo apt install verilator g++ make python3
```

## 快速上手

### 1. 准备 .mem 文件（在 Windows/Linux 均可运行）

```bash
cd /path/to/mycpu
python3 tb/coe2mem.py coe/src0/irom.coe coe/src0/irom.mem
python3 tb/coe2mem.py coe/src0/dram.coe coe/src0/dram.mem
python3 tb/coe2mem.py coe/src1/irom.coe coe/src1/irom.mem
python3 tb/coe2mem.py coe/src1/dram.coe coe/src1/dram.mem
python3 tb/coe2mem.py coe/src2/irom.coe coe/src2/irom.mem
python3 tb/coe2mem.py coe/src2/dram.coe coe/src2/dram.mem
```

### 2. 编译仿真器

```bash
cd tb
make build
```

编译产物在 `tb/obj_dir/VmyCPU`。

### 3. 运行仿真

```bash
# 运行 src0（默认）
make run

# 运行 src1
make run TEST_CASE=1

# 运行 src2，指定超时 2ms
make run TEST_CASE=2 TIMEOUT_NS=2000000

# 一次跑完所有三组
make run-all

# 使用 BRAM 同步模式（+1 cycle 延迟）
make run IROM_MODE=1
```

### 4. 直接运行可执行文件

```bash
./tb/obj_dir/VmyCPU \
    --test 0          \   # 0/1/2 → coe/src0~src2
    --irom-mode 0     \   # 0=异步, 1=BRAM同步
    --timeout 5000000 \   # 仿真时间上限（ns）
    --mem-root ../coe     # .mem 文件根目录
```

## 输出说明

```
[SIM] t=210 ns | LED <= 0x0000002A  (dec: 42)   ← LED 写入实时打印
[SIM] t=410 ns | SEG <= 0x00000064  (dec: 100)

[SIM] ===  Register File Snapshot  ===
  x0  (zero) = 0x00000000  (0)
  x1  (  ra) = 0x00000010  (16)
  ...
  x10 (  a0) = 0x0000002A  (42)    ← 函数返回值通常在 a0
```

## 与 Vivado xsim 的差异

| 特性 | Verilator | Vivado xsim |
|------|-----------|-------------|
| RAM32M 原语 | 替换为行为实现（`ifdef VERILATOR）| 链接 unisims_ver 库 |
| X 态仿真 | 不模拟 X 态（全 0 初始化）| 完整 X 态 |
| 仿真速度 | 极快（编译到 native 二进制）| 较慢 |
| VCD 波形 | 支持（--trace，生成 dump.vcd）| 支持 |
| 综合影响 | `ifdef VERILATOR 块不会被综合 | 无关 |

## 文件说明

```
tb/
├── sim_main.cpp          ← Verilator C++ harness（本文件）
├── Makefile              ← 编译与运行脚本
├── coe2mem.py            ← COE → .mem 转换工具
├── tb_cpu_bram.sv        ← Vivado xsim testbench（保留）
├── obj_dir/              ← Verilator 编译产物（make clean 删除）
└── README.md             ← 本文件

rtl/core/riscv_xilinix_2r1w.sv  ← 添加了 `ifdef VERILATOR 行为实现
```

## 常见问题

**Q: `verilator: command not found`**  
→ `sudo apt install verilator` 或从源码编译安装 5.x 版本

**Q: 编译报 `unknown module 'RAM32M'`**  
→ 确认编译命令里有 `-DVERILATOR`（Makefile 已包含，手动调用时需加）

**Q: 运行报 `cannot open 'coe/src0/irom.mem'`**  
→ 先运行第一步 `python3 tb/coe2mem.py` 生成 .mem 文件

**Q: 仿真结果与 Vivado 不同**  
→ Verilator 不模拟 X 态，初始值全为 0；如果 RTL 依赖 X 态传播行为会有差异（通常是好事）
