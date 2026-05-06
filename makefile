# =============================
# RISC‑V CPU 仿真 Makefile
# =============================

VERILATOR ?= verilator
VFLAGS    += -Wall -Wno-fatal
VFLAGS    += --cc --exe --build
VFLAGS    += --top-module top

RTL_DIR   := rtl
PACKAGES  := $(wildcard $(RTL_DIR)/package/*.sv)
CORE      := $(wildcard $(RTL_DIR)/core/*.sv)
SOC       := $(wildcard $(RTL_DIR)/soc/*.sv)
CORE_TOP  := $(wildcard $(RTL_DIR)/core_top/*.sv)
SIM_SRC   := sim_main.cpp sim_stubs.sv

SRCS      := $(SIM_SRC) $(PACKAGES) $(CORE) $(SOC) $(CORE_TOP)

OBJ_DIR   := obj_dir
EXEC      := $(OBJ_DIR)/Vtop
LOG       := full_report.log

.PHONY: all
all: run

.PHONY: run
run: clean $(EXEC)
	./$(EXEC) > $(LOG)

# 依赖中移除了字面 Makefile，改用源文件和 Makefile 自身的动态引用（可选）
$(EXEC): $(SRCS)
	$(VERILATOR) $(VFLAGS) \
		-I$(RTL_DIR)/package \
		-I$(RTL_DIR)/core \
		-I$(RTL_DIR)/soc \
		-I$(RTL_DIR)/core_top \
		$(SIM_SRC) $(PACKAGES) $(CORE) $(SOC) $(CORE_TOP)

.PHONY: clean
clean:
	rm -rf $(OBJ_DIR) $(LOG)