# ============================================================
# Makefile — mycpu Verilator 仿真（当前分支 m扩展+csr_2+ex拆分_1）
# ============================================================
# 用法：
#   make              — 只编译 Verilator 仿真器
#   make run          — 编译并用默认 COE 跑仿真
#   make run COE=dram — 用指定的 COE 文件
#   make clean        — 清理编译产物
# ============================================================

# ── 工具链 ────────────────────────────────────────────────
VERILATOR   ?= verilator
CXX         ?= g++
VERILATOR_ROOT ?= $(shell verilator --getenv VERILATOR_ROOT 2>/dev/null)

# ── 路径 ──────────────────────────────────────────────────
PROJ_ROOT   := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
RTL_DIR     := $(PROJ_ROOT)/rtl
SIM_DIR     := $(PROJ_ROOT)/sim
COE_DIR     := $(PROJ_ROOT)/fpga_build/withMext/demo
OBJ_DIR     := $(PROJ_ROOT)/obj_dir

# ── 参数 ──────────────────────────────────────────────────
COE         ?= irom
TEST        ?= main
MAX_CYCLES  ?= 100000
DIFFTEST    ?= 1
HEX_DIR     := $(PROJ_ROOT)/tests/hex
HEX_RAM_DIR := $(PROJ_ROOT)/tests/hex_ram
ELF_DIR     := $(PROJ_ROOT)/tests/elf

# ── RTL 文件列表（顺序：package 优先）─────────────────────
RTL_PKGS := \
	$(RTL_DIR)/package/cpu_ctrl_pkg.sv \
	$(RTL_DIR)/package/cpu_if_pkg.sv \
	$(RTL_DIR)/package/cpu_id_pkg.sv \
	$(RTL_DIR)/package/cpu_ex_pkg.sv \
	$(RTL_DIR)/package/cpu_mem_pkg.sv \
	$(RTL_DIR)/package/cpu_csr_pkg.sv

RTL_CORE := \
	$(RTL_DIR)/core/pc_reg.sv \
	$(RTL_DIR)/core/if_stage.sv \
	$(RTL_DIR)/core/if_id_reg.sv \
	$(RTL_DIR)/core/imm_gen.sv \
	$(RTL_DIR)/core/decoder.sv \
	$(RTL_DIR)/core/id_stage.sv \
	$(RTL_DIR)/core/riscv_regfile.sv \
	$(RTL_DIR)/core/regfile.sv \
	$(RTL_DIR)/core/id_ex_reg.sv \
	$(RTL_DIR)/core/alu.sv \
	$(RTL_DIR)/core/jump_unit.sv \
	$(RTL_DIR)/core/jump_check.sv \
	$(RTL_DIR)/core/ex1_stage.sv \
	$(RTL_DIR)/core/ex1_ex2_reg.sv \
	$(RTL_DIR)/core/ex2_stage.sv \
	$(RTL_DIR)/core/ex_mem_reg.sv \
	$(RTL_DIR)/core/mul.sv \
	$(RTL_DIR)/core/div.sv \
	$(RTL_DIR)/core/csr_file.sv \
	$(RTL_DIR)/core/trap_ctrl.sv \
	$(RTL_DIR)/core/branch_predictor.sv \
	$(RTL_DIR)/core/mem_stage.sv \
	$(RTL_DIR)/core/mem_wb_reg.sv \
	$(RTL_DIR)/core/wbu.sv \
	$(RTL_DIR)/core/control.sv \
	$(RTL_DIR)/core/hazard_forward_unit.sv \
	$(RTL_DIR)/core/core_defs.sv \
	$(RTL_DIR)/core/cache_controller.sv

RTL_RAM := \
	$(RTL_DIR)/ram/BRAM.sv \
	$(RTL_DIR)/ram/IROM.sv

RTL_SOC := \
	$(RTL_DIR)/soc/IROM_128bit.sv \
	$(RTL_DIR)/soc/dram_driver.sv \
	$(RTL_DIR)/soc/perip_bridge.sv \
	$(RTL_DIR)/soc/seg7.sv \
	$(RTL_DIR)/soc/display_seg.sv \
	$(RTL_DIR)/soc/counter.sv \
	$(RTL_DIR)/soc/uart.sv \
	$(RTL_DIR)/soc/twin_controller.sv \
	$(RTL_DIR)/soc/clint_timer.sv \
	$(RTL_DIR)/soc/student_top.sv \
	$(RTL_DIR)/soc/top.sv

RTL_TOP := \
	$(RTL_DIR)/core_top/myCPU.sv

ALL_RTL := $(RTL_PKGS) $(RTL_CORE) $(RTL_RAM) $(RTL_SOC) $(RTL_TOP)

# Verilator wrapper
VTOP := student_top

# ── Verilator 编译标志 ─────────────────────────────────────
VFLAGS := \
	--cc \
	--sv \
	--exe \
	--build \
	--top-module $(VTOP) \
	--Mdir $(OBJ_DIR) \
	--prefix V$(VTOP) \
	-Wall \
	-Wno-UNUSED \
	-Wno-UNDRIVEN \
	-Wno-PINCONNECTEMPTY \
	-Wno-WIDTHTRUNC \
	-Wno-WIDTHEXPAND \
	-Wno-ENUMVALUE \
	-Wno-EOFNEWLINE \
	-Wno-DECLFILENAME \
	-Wno-IMPORTSTAR \
	-Wno-SYNCASYNCNET \
	--trace \
	--public-flat-rw \
	-O2 \
	$(addprefix -I, $(sort $(dir $(ALL_RTL)))) \
	-CFLAGS "-O2 -std=c++17"

# ── 目标 ──────────────────────────────────────────────────
.PHONY: all build run clean help

all: build

help:
	@echo "Targets:"
	@echo "  make build           — 编译 Verilator 仿真器"
	@echo "  make run             — 编译并运行（默认 COE=irom）"
	@echo "  make run COE=dram    — 用 dram.coe 运行"
	@echo "  make clean           — 清理编译产物"

build: $(OBJ_DIR)/V$(VTOP)

$(OBJ_DIR)/V$(VTOP): $(ALL_RTL) $(SIM_DIR)/sim_main.cpp
	@echo "[MAKE] Verilating..."
	$(VERILATOR) $(VFLAGS) \
		$(ALL_RTL) \
		$(SIM_DIR)/sim_main.cpp
	@echo "[MAKE] Build complete: $(OBJ_DIR)/V$(VTOP)"

ifeq ($(DIFFTEST),0)
DIFF_ARG = +no_difftest
else
DIFF_ARG =
endif

run: build
	@echo ""
	@echo "[MAKE] === Running TEST=$(TEST) with MAX_CYCLES=$(MAX_CYCLES) ==="
	$(OBJ_DIR)/V$(VTOP) $(ELF_DIR)/$(TEST) +hex_file=$(HEX_DIR)/$(TEST).irom.hex +dram_file=$(HEX_RAM_DIR)/$(TEST).dram.hex $(DIFF_ARG) +ecall_exit

clean:
	rm -rf $(OBJ_DIR)
	@echo "[MAKE] Cleaned."
