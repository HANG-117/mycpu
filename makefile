# ==============================================================================
# MyCPU Verilator + Spike Difftest Makefile
# ==============================================================================

# --- 1. 基础配置 ---
TOP_MODULE = student_top
RTL_DIR    = ./rtl
SIM_DIR    = ./sim
OBJ_DIR    = ./obj_dir
SIM_EXEC   = $(OBJ_DIR)/V$(TOP_MODULE)
TEST ?= rv32um-p-mul

ELF_FILE = tests/elf/$(TEST)
HEX_FILE = tests/hex/$(TEST).hex

# --- 2. 源码文件查找 ---
# 包含所有的 SystemVerilog 源码目录
V_INC_DIRS = $(RTL_DIR)/package $(RTL_DIR)/core $(RTL_DIR)/core_top $(RTL_DIR)/soc  $(RTL_DIR)/ram 
# Verilator 顶层文件
V_TOP_FILE = $(RTL_DIR)/soc/student_top.sv
# 第二阶段新增显式源文件：避免 Verilator 找不到 clint_timer.sv
V_EXTRA_FILES = $(RTL_DIR)/soc/clint_timer.sv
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

# GCC (C++) 参数
CFLAGS  = -std=c++17 -I$(SPIKE_INC) -O2
# 链接器参数：链接 Spike 库，并通过 rpath 解决动态库找不到的问题
LDFLAGS = -L$(SPIKE_LIB) -lriscv -lfesvr -Wl,-rpath,$(SPIKE_LIB)

# ==============================================================================
# 构建目标 (Targets)
# ==============================================================================
.PHONY: all build run clean

# 默认目标：先编译，再运行
all: build run

# 仅执行编译
build: $(SIM_EXEC)
convert:
	@echo "-------------------------------------------------------"
	@echo "Convert elf to hex"
	@echo "-------------------------------------------------------"
	@python3 tests/convert.py

$(SIM_EXEC): $(V_TOP_FILE) $(V_EXTRA_FILES) $(C_SRC)
	@echo "-------------------------------------------------------"
	@echo "=> [1/2] Building Verilator Simulation Model..."
	@echo "-------------------------------------------------------"
	verilator $(VFLAGS) $(V_TOP_FILE) $(V_EXTRA_FILES) $(C_SRC) -CFLAGS "$(CFLAGS)" -LDFLAGS "$(LDFLAGS)"

# 运行仿真
run: $(SIM_EXEC) 
	@echo "-------------------------------------------------------"
	@echo "=> [2/2] Running Difftest for $(TEST)..."
	@echo "-------------------------------------------------------"
	# 执行时，按我们 C++ 里的约定传入参数
	./$(SIM_EXEC) $(ELF_FILE) +hex_file=$(HEX_FILE)

# 清理编译生成的文件
clean:
	@echo "=> Cleaning up..."
	rm -rf $(OBJ_DIR)
	rm -f wave.vcd