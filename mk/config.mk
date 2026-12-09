# ==============================================================================
# 工具链、路径与公共参数
# ==============================================================================

# ---------------------------------------------------------------- 工具与产物目录
BUILD_DIR ?= build
OBJ_DIR   := $(BUILD_DIR)/obj
SIM       := $(OBJ_DIR)/Vstudent_top
TOP       := student_top
JOBS      ?= $(shell sysctl -n hw.ncpu 2>/dev/null || nproc 2>/dev/null || echo 4)

# Spike 安装前缀：Homebrew 用 $(brew --prefix)，Linux 自装一般落在 /usr/local。
SPIKE_PREFIX ?= $(shell brew --prefix 2>/dev/null || echo /usr/local)
SPIKE_INC    := $(SPIKE_PREFIX)/include
SPIKE_LIB    := $(SPIKE_PREFIX)/lib

# ---------------------------------------------------------------- 运行参数
TEST       ?= pipeline     # 测例名，对应 tests/elf/<名字>
DIFFTEST   ?= 1            # 1=与 Spike 逐条比对，0=只跑 RTL
MAX_CYCLES ?= 2000000      # 单测最大仿真周期
WAVE       ?= 0            # 1=输出 $(BUILD_DIR)/wave/<TEST>.vcd
CPU_MHZ    ?= 350          # 性能换算频率

RTOS_APP           ?= smoke    # smoke | coremark
RTOS_MAX_CYCLES    ?= 12000000

# 回归套件：c_tests（tests/src 的 C 测例）+ csr（CSR/异常/中断定向）。
# rv32ui 需要先导入 riscv-tests 镜像（tests/import_rv32ui.py），默认不跑。
SUITES             ?= c_tests,csr

ELF_FILE  := tests/elf/$(TEST)
HEX_FILE  := tests/hex/$(TEST).irom.hex
DRAM_HEX  := tests/hex_ram/$(TEST).dram.hex

# ---------------------------------------------------------------- RTL 源文件
# 所有 RTL 文件都必须显式列进 verilator 命令行。只给 -I 让 Verilator 自己找模块，
# 子模块顶部的 import xxx_pkg::* 会失效（报 Can't find typedef）。
PKG_SRCS  := $(sort $(wildcard rtl/package/*.sv))
CORE_SRCS := $(sort $(wildcard rtl/core/*.sv))
RAM_SRCS  := $(sort $(wildcard rtl/ram/*.sv))
CPU_TOP   := rtl/core_top/myCPU.sv
SOC_TOP   := rtl/soc/student_top.sv
RTL_SRCS  := $(PKG_SRCS) $(CORE_SRCS) $(RAM_SRCS) $(CPU_TOP) $(SOC_TOP)
INC_DIRS  := rtl/package rtl/core rtl/core_top rtl/soc rtl/ram

CXX_SRC   := sim/sim_main.cpp
CXX_HDRS  := $(wildcard sim/*.hpp)

# ---------------------------------------------------------------- 编译与链接
VFLAGS  := --cc --exe --build -j $(JOBS) --top-module $(TOP) -Wno-fatal --assert --trace
VFLAGS  += $(addprefix -I,$(INC_DIRS))
VFLAGS  += -DENABLE_DIFFTEST -DVIVADO_SIM_DEBUG
CFLAGS  := -std=c++17 -I$(SPIKE_INC) -O2
LDFLAGS := -L$(SPIKE_LIB) -lriscv -lfesvr -Wl,-rpath,$(SPIKE_LIB)

# ---------------------------------------------------------------- 运行参数拼接
RUN_FLAGS := +cpu_freq_mhz=$(CPU_MHZ) +quiet_commit
ifeq ($(DIFFTEST),0)
RUN_FLAGS += +no_difftest
endif
ifeq ($(WAVE),1)
RUN_FLAGS += +vcd +vcd_dir=$(BUILD_DIR)/wave
else
RUN_FLAGS += +no_wave
endif
