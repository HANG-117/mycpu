# ==============================================================================
# MyCPU Verilator + Spike Difftest Makefile
# ==============================================================================
#使用教程
#make run 运行目标测试
#make run_all 运行所有测试
#make clean 清理所有生成的文件
#make prepare_tests 准备测试文件
#make run DIFFTEST=0 运行目标测试但不进行差分测试（适合调试）



# --- 1. 基础配置 ---
TOP_MODULE = student_top
RTL_DIR    = ./rtl
SIM_DIR    = ./sim
OBJ_DIR    = ./obj_dir
SIM_EXEC   = $(OBJ_DIR)/V$(TOP_MODULE)
TEST ?= floatemu
DIFFTEST ?= 1
ifeq ($(DIFFTEST),0)
DIFF_ARG = +no_difftest
else
DIFF_ARG = 
endif

ELF_FILE = tests/elf/$(TEST)
HEX_FILE = tests/hex/$(TEST).irom.hex
DRAM_HEX_FILE = tests/hex_ram/$(TEST).dram.hex

#官方测试
IROM_FILE = coe/withMext_fixed/irom-v2.hex
DRAM_FILE = coe/withMext_fixed/dram.hex
# --- 2. 源码文件查找 ---
# 包含所有的 SystemVerilog 源码目录
V_INC_DIRS = $(RTL_DIR)/package $(RTL_DIR)/core $(RTL_DIR)/core_top $(RTL_DIR)/soc  $(RTL_DIR)/ram 
# Verilator 顶层文件
V_TOP_FILE = $(RTL_DIR)/soc/student_top.sv
# 第二阶段新增显式源文件：避免 Verilator 找不到 clint_timer.sv
V_EXTRA_FILES = $(RTL_DIR)/soc/clint_timer.sv

# Verilator 需要显式把 package 文件放在顶层文件之前编译；
# -I 只负责搜索 include / 头文件，不会自动编译 package。
V_PKG_FILES = $(sort $(wildcard $(RTL_DIR)/package/*.sv))

# C++ 裁判文件
C_SRC      = $(SIM_DIR)/sim_main.cpp

# --- 3. Spike 依赖路径 ---
# 假设你的 Spike 安装在 /usr/local，如果不同请修改这里
SPIKE_PATH = /usr/local
SPIKE_INC  = $(SPIKE_PATH)/include
SPIKE_LIB  = $(SPIKE_PATH)/lib

# --- 4. 编译参数配置 ---
# Verilator 参数
VFLAGS  = --cc --exe --build -j 8 
VFLAGS += --top-module $(TOP_MODULE)
VFLAGS += $(addprefix -I, $(V_INC_DIRS))  # 告诉 Verilator 去哪里找 include 或 package 文件
VFLAGS += -Wno-fatal                      # 忽略一些不致命的警告（初期很有用）
VFLAGS += --trace                       # 可选：如果你之后需要生成波形图查看，取消注释这行
VFLAGS += --public                       # 允许 C++ 通过层次化路径访问内部信号 (用于 cache 统计)
VFLAGS += -DENABLE_DIFFTEST -DVIVADO_SIM_DEBUG


# GCC (C++) 参数
CFLAGS  = -std=c++17 -I$(SPIKE_INC) -O2
# 链接器参数：链接 Spike 库，并通过 rpath 解决动态库找不到的问题
LDFLAGS = -L$(SPIKE_LIB) -lriscv -lfesvr -Wl,-rpath,$(SPIKE_LIB)

# ==============================================================================
# 构建目标 (Targets)
# ==============================================================================
.PHONY: all build sim run run_t08 clean run_all prepare_tests

# 默认目标：先编译，再运行
all: build run

prepare_tests:
	@echo "-------------------------------------------------------"
	@echo "=> [0/2] Preparing test files (running scripts)..."
	@echo "-------------------------------------------------------"
	@cd tests && bash build_c_tests.sh
	@cd tests && python3 convert_all.py
# 仅执行编译：完整 build 会先准备 tests，再编译仿真器
build: prepare_tests $(SIM_EXEC)

# 只编译 Verilator 仿真器，不重新准备 tests，方便单测 csr_test/out/*.hex
sim: $(SIM_EXEC)

$(SIM_EXEC): $(V_PKG_FILES) $(V_TOP_FILE) $(V_EXTRA_FILES) $(C_SRC)
	@echo "-------------------------------------------------------"
	@echo "=> [1/2] Building Verilator Simulation Model..."
	@echo "-------------------------------------------------------"
	verilator $(VFLAGS) $(V_PKG_FILES) $(V_TOP_FILE) $(V_EXTRA_FILES) $(C_SRC) -CFLAGS "$(CFLAGS)" -LDFLAGS "$(LDFLAGS)"

# 运行仿真
run: build $(SIM_EXEC) 
	@echo "-------------------------------------------------------"
	@echo "=> [2/2] Running Difftest for $(TEST)..."
	@echo "-------------------------------------------------------"
	# 执行时，按我们 C++ 里的约定传入参数
	./$(SIM_EXEC) $(ELF_FILE) +hex_file=$(HEX_FILE) +dram_file=$(DRAM_HEX_FILE) $(DIFF_ARG) +ecall_exit

run_all:
	@python3 run_all.py

run_Mext:
	@echo "-------------------------------------------------------"
	@echo "=> Running with official irom/dram files..."
	@echo "-------------------------------------------------------"
	./$(SIM_EXEC) +hex_file=$(IROM_FILE) +dram_file=$(DRAM_FILE) $(DIFF_ARG) +ecall_exit +no_difftest
# 清理编译生成的文件
clean:
	@echo "=> Cleaning up..."
	rm -rf $(OBJ_DIR)
	rm -f wave.vcd
	rm -f tests/logs/*
	rm -f tests/hex/*.hex
	rm -f tests/hex_ram/*.hex
	rm -f tests/vcd/*.vcd