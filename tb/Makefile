# ============================================================
# Makefile — myCPU Verilator 仿真
# ============================================================
# 用法：
#   make           — 只编译
#   make run       — 编译并运行 TEST_CASE=0 (默认)
#   make run-all   — 依次运行 src0 / src1 / src2
#   make run TEST_CASE=1   — 运行指定测试用例
#   make clean     — 清理编译产物
# ============================================================

# ── 工具链 ────────────────────────────────────────────────
VERILATOR   ?= verilator
CXX         ?= g++
VERILATOR_ROOT ?= $(shell verilator --getenv VERILATOR_ROOT 2>/dev/null)

# ── 路径 ──────────────────────────────────────────────────
PROJ_ROOT   := $(abspath $(dir $(lastword $(MAKEFILE_LIST)))/..)
RTL_DIR     := $(PROJ_ROOT)/rtl
TB_DIR      := $(PROJ_ROOT)/tb
COE_DIR     := $(PROJ_ROOT)/coe
OBJ_DIR     := $(TB_DIR)/obj_dir

# ── 参数 ──────────────────────────────────────────────────
TEST_CASE   ?= 0
IROM_MODE   ?= 0
TIMEOUT_NS  ?= 50000000000

# ── RTL 文件列表（顺序：package 优先）─────────────────────
RTL_PKGS := \
	$(RTL_DIR)/package/cpu_ctrl_pkg.sv \
	$(RTL_DIR)/package/cpu_if_pkg.sv \
	$(RTL_DIR)/package/cpu_id_pkg.sv \
	$(RTL_DIR)/package/cpu_ex_pkg.sv \
	$(RTL_DIR)/package/cpu_mem_pkg.sv

RTL_CORE := \
	$(RTL_DIR)/core/pc_reg.sv \
	$(RTL_DIR)/core/if_stage.sv \
	$(RTL_DIR)/core/if_id_reg.sv \
	$(RTL_DIR)/core/imm_gen.sv \
	$(RTL_DIR)/core/decoder.sv \
	$(RTL_DIR)/core/id_stage.sv \
	$(RTL_DIR)/core/riscv_xilinix_2r1w.sv \
	$(RTL_DIR)/core/regfile.sv \
	$(RTL_DIR)/core/id_ex_reg.sv \
	$(RTL_DIR)/core/alu.sv \
	$(RTL_DIR)/core/jump_unit.sv \
	$(RTL_DIR)/core/ex_stage.sv \
	$(RTL_DIR)/core/ex_mem.sv \
	$(RTL_DIR)/core/branch_predictor.sv \
	$(RTL_DIR)/core/mem_stage.sv \
	$(RTL_DIR)/core/mem_wb_reg.sv \
	$(RTL_DIR)/core/wbu.sv \
	$(RTL_DIR)/core/control.sv \
	$(RTL_DIR)/core/hazard_forward_unit.sv \
	$(RTL_DIR)/core/core_defs.sv

RTL_TOP := \
	$(RTL_DIR)/core_top/myCPU.sv

ALL_RTL := $(RTL_PKGS) $(RTL_CORE) $(RTL_TOP)

# Verilator wrapper（告诉 Verilator 顶层模块名）
VTOP := myCPU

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
	-O2 \
	$(addprefix -I, $(sort $(dir $(ALL_RTL)))) \
	-CFLAGS "-O2 -std=c++17"

# ── 目标 ──────────────────────────────────────────────────
.PHONY: all build run run-all clean help

all: build

help:
	@echo "Targets:"
	@echo "  make build             — 编译 Verilator 仿真器"
	@echo "  make run               — 运行 TEST_CASE=$(TEST_CASE)"
	@echo "  make run TEST_CASE=1   — 运行指定测试用例"
	@echo "  make run-all           — 依次运行 src0/src1/src2"
	@echo "  make clean             — 清理"

build: $(OBJ_DIR)/V$(VTOP)

$(OBJ_DIR)/V$(VTOP): $(ALL_RTL) $(TB_DIR)/sim_main.cpp
	@echo "[MAKE] Verilating..."
	$(VERILATOR) $(VFLAGS) \
		$(ALL_RTL) \
		$(TB_DIR)/sim_main.cpp
	@echo "[MAKE] Build complete: $(OBJ_DIR)/V$(VTOP)"

run: build
	@echo ""
	@echo "[MAKE] === Running TEST_CASE=$(TEST_CASE), IROM_MODE=$(IROM_MODE) ==="
	$(OBJ_DIR)/V$(VTOP) \
		--test $(TEST_CASE) \
		--irom-mode $(IROM_MODE) \
		--timeout $(TIMEOUT_NS) \
		--mem-root $(COE_DIR)

run-all: build
	@for tc in 0 1 2; do \
		echo ""; \
		echo "################################################################"; \
		echo "[MAKE] Running src$$tc ..."; \
		echo "################################################################"; \
		$(OBJ_DIR)/V$(VTOP) \
			--test $$tc \
			--irom-mode $(IROM_MODE) \
			--timeout $(TIMEOUT_NS) \
			--mem-root $(COE_DIR) || true; \
	done

clean:
	rm -rf $(OBJ_DIR)
	@echo "[MAKE] Cleaned."
