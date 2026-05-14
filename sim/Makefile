# ============================================================
# Makefile - myCPU Verilator仿真平台
# ============================================================
# 使用方法：
#   make            # 编译仿真程序
#   make run        # 运行仿真
#   make clean      # 清理生成文件
# ============================================================

# ============================================================
# 配置
# ============================================================
PROJECT_ROOT := $(shell cd .. && pwd)
RTL_DIR := $(PROJECT_ROOT)/rtl
SIM_DIR := $(shell pwd)
IP_SIM_DIR := $(SIM_DIR)/IP_sim
OBJ_DIR := $(SIM_DIR)/obj
BIN_DIR := $(SIM_DIR)
LOG_DIR := $(SIM_DIR)/logs

# Verilator配置
VERILATOR := verilator
VERILATOR_VERSION := $(shell $(VERILATOR) --version 2>/dev/null | head -1)
VERILATOR_FLAGS := --cc --build
VERILATOR_FLAGS += --verilate-jobs 6        # 6核并行编译
VERILATOR_FLAGS += -O2                   # O2优化
# VERILATOR_FLAGS += --trace-fst           # 暂时禁用波形追踪
VERILATOR_FLAGS += --trace-depth 99      # 波形追踪深度
VERILATOR_FLAGS += --x-assign unique     # X赋值唯一
VERILATOR_FLAGS += --x-initial unique    # X初始值唯一
VERILATOR_FLAGS += -DFMT_SUPPORTED       # 启用格式化支持
VERILATOR_FLAGS += -DSIMULATION          # 定义仿真标志
VERILATOR_FLAGS += -Wno-TIMESCALEMOD     # 禁用timescale警告
VERILATOR_FLAGS += -Wno-WIDTHEXPAND      # 禁用宽度扩展警告
VERILATOR_FLAGS += -Wno-WIDTHTRUNC       # 禁用宽度截断警告
VERILATOR_FLAGS += -Wno-CASEINCOMPLETE   # 禁用case不完整警告
VERILATOR_FLAGS += -I$(RTL_DIR)/core     # 添加core目录到include路径
VERILATOR_FLAGS += -I$(RTL_DIR)/package  # 添加package目录到include路径
VERILATOR_FLAGS += -CFLAGS "-O2 -std=c++17"
VERILATOR_FLAGS += -LDFLAGS "-lpthread -lstdc++"

# C++编译配置
VERILATOR_ROOT := /opt/homebrew/Cellar/verilator/5.048/share/verilator
CPPFLAGS := -O2 -std=c++17 -Wall
CPPFLAGS += -DTOP_NAME=Vstudent_top
CPPFLAGS += -I$(OBJ_DIR)/obj_dir
CPPFLAGS += -I$(VERILATOR_ROOT)/include
LDFLAGS := -lpthread -lstdc++

# ============================================================
# RTL源文件列表
# ============================================================
PKG_FILES := $(RTL_DIR)/package/cpu_ctrl_pkg.sv \
             $(RTL_DIR)/package/cpu_ex_pkg.sv \
             $(RTL_DIR)/package/cpu_id_pkg.sv \
             $(RTL_DIR)/package/cpu_if_pkg.sv \
             $(RTL_DIR)/package/cpu_mem_pkg.sv

CORE_FILES := $(RTL_DIR)/core/core_defs.sv \
              $(RTL_DIR)/core/alu.sv \
              $(RTL_DIR)/core/branch_predictor.sv \
              $(RTL_DIR)/core/control.sv \
              $(RTL_DIR)/core/decoder.sv \
              $(RTL_DIR)/core/div.sv \
              $(RTL_DIR)/core/ex_mem.sv \
              $(RTL_DIR)/core/ex_stage.sv \
              $(RTL_DIR)/core/hazard_forward_unit.sv \
              $(RTL_DIR)/core/id_ex_reg.sv \
              $(RTL_DIR)/core/id_stage.sv \
              $(RTL_DIR)/core/if_id_reg.sv \
              $(RTL_DIR)/core/if_stage.sv \
              $(RTL_DIR)/core/imm_gen.sv \
              $(RTL_DIR)/core/jump_check.sv \
              $(RTL_DIR)/core/jump_unit.sv \
              $(RTL_DIR)/core/mem_stage.sv \
              $(RTL_DIR)/core/mem_wb_reg.sv \
              $(RTL_DIR)/core/mul.sv \
              $(RTL_DIR)/core/pc_reg.sv \
              $(RTL_DIR)/core/regfile.sv \
              $(RTL_DIR)/core/riscv_regfile.sv \
              $(RTL_DIR)/core/riscv_xilinix_2r1w.sv \
              $(RTL_DIR)/core/wbu.sv

CORE_TOP_FILES := $(RTL_DIR)/core_top/myCPU.sv

SOC_FILES := $(RTL_DIR)/soc/counter.sv \
             $(RTL_DIR)/soc/display_seg.sv \
             $(RTL_DIR)/soc/dram_driver.sv \
             $(RTL_DIR)/soc/perip_bridge.sv \
             $(RTL_DIR)/soc/seg7.sv \
             $(RTL_DIR)/soc/student_top.sv

SIM_FILES := $(IP_SIM_DIR)/IROM_sim.v \
             $(IP_SIM_DIR)/BRAM_sim.v \
             $(IP_SIM_DIR)/RAM32M_sim.v

RTL_FILES := $(PKG_FILES) $(CORE_FILES) $(CORE_TOP_FILES) $(SOC_FILES) $(SIM_FILES)

# ============================================================
# 目标
# ============================================================
BINARY := $(SIM_DIR)/Vstudent_top
VERILATOR_DIR := $(OBJ_DIR)/obj_dir
VM_SUPPORT := $(VERILATOR_DIR)/Vstudent_top__Syms.h
VM_FILES := $(VERILATOR_DIR)/Vstudent_top.mk

# ============================================================
# 默认目标
# ============================================================
.PHONY: all run clean rebuild help info

all: info $(BINARY)
	@echo ""
	@echo "[OK] Build completed: $(BINARY)"
	@echo ""

info:
	@echo "=================================================="
	@echo "  myCPU Verilator Simulation Build"
	@echo "=================================================="
	@echo "Verilator: $(VERILATOR_VERSION)"
	@echo "RTL files: $(words $(RTL_FILES)) files"
	@echo "Output:    $(BINARY)"
	@echo "=================================================="

# ============================================================
# 编译
# ============================================================
$(VM_FILES): $(RTL_FILES)
	@echo ""
	@echo "[1/3] Compiling Verilog with Verilator..."
	@mkdir -p $(OBJ_DIR)
	cd $(OBJ_DIR) && $(VERILATOR) $(VERILATOR_FLAGS) \
		--top-module student_top \
		--exe $(SIM_DIR)/sim_main.cpp \
		$(RTL_FILES)
	@echo "[OK] Verilog compilation completed"

# 使用Verilator生成的Makefile编译
$(BINARY): $(VM_FILES)
	@echo ""
	@echo "[2/3] Building model with generated Makefile..."
	@$(MAKE) -C $(VERILATOR_DIR) -f Vstudent_top.mk -j6
	@echo "[OK] Model build completed"

# ============================================================
# 运行仿真
# ============================================================
run: $(BINARY)
	@echo ""
	@echo "=================================================="
	@echo "[RUN] Starting simulation..."
	@echo "=================================================="
	mkdir -p $(LOG_DIR)
	cd $(VERILATOR_DIR) && ./Vstudent_top --log-dir $(SIM_DIR)/logs $(ARGS)

# ============================================================
# 重新编译
# ============================================================
rebuild:
	$(MAKE) clean
	$(MAKE) all

# ============================================================
# 清理
# ============================================================
clean:
	@echo "[CLEAN] Cleaning build files..."
	rm -rf $(OBJ_DIR)
	rm -rf $(BINARY)
	rm -rf $(LOG_DIR)
	@echo "[OK] Clean completed"

# ============================================================
# 帮助
# ============================================================
help:
	@echo ""
	@echo "=================================================="
	@echo "  myCPU Verilator Simulation - Help"
	@echo "=================================================="
	@echo ""
	@echo "Targets:"
	@echo "  make            - Build simulation binary"
	@echo "  make run        - Run simulation"
	@echo "  make run ARGS='--sw 0x1234'  - Run with SW input"
	@echo "  make rebuild    - Clean and rebuild"
	@echo "  make clean      - Remove build files"
	@echo ""
