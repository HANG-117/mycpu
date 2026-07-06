# ==============================================================================
# MyCPU Verilator + Spike Difftest Makefile
# ==============================================================================
# 使用教程：
#   make run                    默认运行 tests/ 下的 floatemu
#   make run TEST=xxx            运行 tests/ 下的单个 C 测试
#   make run_all                 只运行 tests/elf 下的测试集，不运行官方 v2
#
#   make run_v2_core_diff        官方 v2 核心差分模式：
#                                用 Spike 差分，开启 +v2_flat_mmio。
#                                目标：验证 CPU 指令级是否正确。
#
#   make run_v2_board_trace      官方 v2 板级外设 trace 模式：
#                                不用 Spike 差分，不开 shadow MMIO。
#                                目标：验证真实 0x8020_xxxx 外设访问。
#
#   make run_v2                  兼容别名，等价于 make run_v2_core_diff
#
#   make clean                   清理常规生成文件
#   make clean_v2                清理所有 v2 转换产物和 v2 reports
# ==============================================================================

SHELL := /bin/bash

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

ELF_FILE      = tests/elf/$(TEST)
HEX_FILE      = tests/hex/$(TEST).irom.hex
DRAM_HEX_FILE = tests/hex_ram/$(TEST).dram.hex

# --- 1.1 官方 v2 测试配置 ---
V2_DIR        = coe/withMext_fixed
V2_IROM_COE   = $(V2_DIR)/irom-v2.coe
V2_DRAM_COE   = $(V2_DIR)/dram.coe
V2_IROM_HEX   = $(V2_DIR)/irom-v2.hex
V2_DRAM_HEX   = $(V2_DIR)/dram.hex
V2_ELF        = $(V2_DIR)/v2.elf
V2_PREPARE    = $(V2_DIR)/prepare_v2.py

# 官方 v2 预计可能跑很久。可以命令行覆盖：
#   make run_v2_core_diff V2_MAX_CYCLES=1000000000
#   make run_v2_board_trace V2_MAX_CYCLES=1200000000
V2_MAX_CYCLES ?= 5000000000
V2_PROGRESS_INTERVAL ?= 10000000
V2_HISTORY_SIZE ?= 200
V2_REPORT_DIR ?= $(V2_DIR)/reports

# --- 2. 源码文件查找 ---
V_INC_DIRS = $(RTL_DIR)/package $(RTL_DIR)/core $(RTL_DIR)/core_top $(RTL_DIR)/soc $(RTL_DIR)/ram

V_TOP_FILE    = $(RTL_DIR)/soc/student_top.sv
V_EXTRA_FILES = $(RTL_DIR)/soc/clint_timer.sv
V_PKG_FILES   = $(sort $(wildcard $(RTL_DIR)/package/*.sv))

# 这些文件作为依赖，保证你改了 core/myCPU/ex/mem/perip_bridge 等 RTL 后会重新 Verilate。
# 注意：命令行仍然只显式传 package + student_top + clint_timer，其余模块由 -I 目录查找。
V_RTL_DEPS = \
	$(sort $(wildcard $(RTL_DIR)/package/*.sv)) \
	$(sort $(wildcard $(RTL_DIR)/core/*.sv)) \
	$(sort $(wildcard $(RTL_DIR)/core_top/*.sv)) \
	$(sort $(wildcard $(RTL_DIR)/soc/*.sv)) \
	$(sort $(wildcard $(RTL_DIR)/ram/*.sv))

C_SRC = $(SIM_DIR)/sim_main.cpp

# --- 3. Spike 依赖路径 ---
SPIKE_PATH = /usr/local
SPIKE_INC  = $(SPIKE_PATH)/include
SPIKE_LIB  = $(SPIKE_PATH)/lib

# --- 4. 编译参数配置 ---
VFLAGS  = --cc --exe --build -j 8
VFLAGS += --top-module $(TOP_MODULE)
VFLAGS += $(addprefix -I, $(V_INC_DIRS))
VFLAGS += -Wno-fatal
VFLAGS += --trace
VFLAGS += -DENABLE_DIFFTEST -DVIVADO_SIM_DEBUG

CFLAGS  = -std=c++17 -I$(SPIKE_INC) -O2
LDFLAGS = -L$(SPIKE_LIB) -lriscv -lfesvr -Wl,-rpath,$(SPIKE_LIB)

# ==============================================================================
# 构建目标
# ==============================================================================
.PHONY: all build sim run run_all clean prepare_tests prepare_v2 \
        run_v2 run_v2_core_diff run_v2_board_trace clean_v2

all: build run

prepare_tests:
	@echo "-------------------------------------------------------"
	@echo "=> [0/2] Preparing test files (running scripts)..."
	@echo "-------------------------------------------------------"
	@cd tests && bash build_c_tests.sh
	@cd tests && python3 convert_all.py

# 完整 build 会先准备 tests，再编译仿真器。run_all 仍然只针对 tests。
build: prepare_tests $(SIM_EXEC)

# 只编译 Verilator 仿真器，不重新准备 tests。
sim: $(SIM_EXEC)

$(SIM_EXEC): $(V_RTL_DEPS) $(C_SRC)
	@echo "-------------------------------------------------------"
	@echo "=> [1/2] Building Verilator Simulation Model..."
	@echo "-------------------------------------------------------"
	verilator $(VFLAGS) $(V_PKG_FILES) $(V_TOP_FILE) $(V_EXTRA_FILES) $(C_SRC) -CFLAGS "$(CFLAGS)" -LDFLAGS "$(LDFLAGS)"

# 运行 tests/ 下的单个 C 测试
run: build $(SIM_EXEC)
	@echo "-------------------------------------------------------"
	@echo "=> [2/2] Running Difftest for $(TEST)..."
	@echo "-------------------------------------------------------"
	./$(SIM_EXEC) $(ELF_FILE) +hex_file=$(HEX_FILE) +dram_file=$(DRAM_HEX_FILE) $(DIFF_ARG) +ecall_exit

# 只运行 tests/elf 下的测试集，不运行官方 v2。
run_all:
	@python3 run_all.py

# 生成官方 v2 的 hex/bin/elf
prepare_v2:
	@echo "-------------------------------------------------------"
	@echo "=> [V2 0/2] Preparing official v2 image..."
	@echo "-------------------------------------------------------"
	@test -f $(V2_IROM_COE) || (echo "Missing $(V2_IROM_COE)" && exit 1)
	@test -f $(V2_DRAM_COE) || (echo "Missing $(V2_DRAM_COE)" && exit 1)
	@test -f $(V2_PREPARE)  || (echo "Missing $(V2_PREPARE). Please copy prepare_v2.py to $(V2_DIR)/" && exit 1)
	@cd $(V2_DIR) && python3 ./prepare_v2.py

# 兼容旧习惯：make run_v2 等价于 make run_v2_core_diff
run_v2: run_v2_core_diff

# ==============================================================================
# 官方 v2：核心差分模式
#
# 用途：
#   验证 CPU 核心指令级行为是否和 Spike 一致。
#
# 特点：
#   1. 开 Spike difftest。
#   2. 开 +v2_flat_mmio，让 0x8020_xxxx 在 RTL 中临时变成 shadow RAM。
#   3. 这是为了匹配 Spike 的 flat memory 语义。
#   4. 不用于验证真实 FPGA LED / SEG / CNT 外设行为。
#
# 短跑：
#   make run_v2_core_diff V2_MAX_CYCLES=1000000 V2_PROGRESS_INTERVAL=100000
#
# 长跑：
#   make run_v2_core_diff
#
# 日志：
#   coe/withMext_fixed/reports/run_v2_core_diff_时间戳.log
#   coe/withMext_fixed/reports/run_v2_core_diff_时间戳.summary.txt
# ==============================================================================
run_v2_core_diff: sim prepare_v2
	@mkdir -p $(V2_REPORT_DIR)
	@TS=$$(date +%Y%m%d_%H%M%S); \
	LOG="$(V2_REPORT_DIR)/run_v2_core_diff_$${TS}.log"; \
	REPORT="$(V2_REPORT_DIR)/run_v2_core_diff_$${TS}.summary.txt"; \
	START_TIME=$$(date +%s); \
	echo "-------------------------------------------------------"; \
	echo "=> [V2 CORE DIFF] Running official v2 with Spike difftest..."; \
	echo "-------------------------------------------------------"; \
	echo "MODE              = core_diff"; \
	echo "SPIKE_DIFF        = enabled"; \
	echo "V2_FLAT_MMIO      = enabled"; \
	echo "MAX_CYCLES        = $(V2_MAX_CYCLES)"; \
	echo "PROGRESS_INTERVAL = $(V2_PROGRESS_INTERVAL)"; \
	echo "HISTORY_SIZE      = $(V2_HISTORY_SIZE)"; \
	echo "LOG               = $$LOG"; \
	echo "REPORT            = $$REPORT"; \
	echo "-------------------------------------------------------"; \
	set -o pipefail; \
	./$(SIM_EXEC) $(V2_ELF) \
		+hex_file=$(V2_IROM_HEX) \
		+dram_file=$(V2_DRAM_HEX) \
		+v2_mode \
		+v2_flat_mmio \
		+quiet_commit \
		+no_wave \
		+max_cycles=$(V2_MAX_CYCLES) \
		+progress_interval=$(V2_PROGRESS_INTERVAL) \
		+history_size=$(V2_HISTORY_SIZE) \
		2>&1 | tee "$$LOG"; \
	RUN_RESULT=$$?; \
	END_TIME=$$(date +%s); \
	ELAPSED=$$((END_TIME - START_TIME)); \
	{ \
		echo "===================================================="; \
		echo " Official V2 Core Difftest Report"; \
		echo "===================================================="; \
		echo "Date              : $$(date)"; \
		echo "Mode              : core_diff"; \
		echo "Spike difftest    : enabled"; \
		echo "V2 flat MMIO      : enabled"; \
		echo "Elapsed seconds   : $$ELAPSED"; \
		echo "Exit code         : $$RUN_RESULT"; \
		echo "Max cycles        : $(V2_MAX_CYCLES)"; \
		echo "Progress interval : $(V2_PROGRESS_INTERVAL)"; \
		echo "History size      : $(V2_HISTORY_SIZE)"; \
		echo "Log file          : $$LOG"; \
		echo ""; \
		echo "-------------------- Result ------------------------"; \
		if grep -q -E "V2 TEST PASSED|V2 REACHED FINAL IDLE LOOP|TEST PASSED" "$$LOG"; then \
			echo "RESULT            : PASSED"; \
			echo "Reason            : official v2 reached final idle loop without mismatch"; \
		elif grep -q -E "Difftest Error|Mismatch|mismatch|FAILED|TEST FAILED" "$$LOG"; then \
			echo "RESULT            : FAILED"; \
			echo "Reason            : difftest mismatch or failure detected"; \
		elif grep -q -E "Max cycles reached|max_cycles|MAX CYCLES|without mismatch|WITHOUT MISMATCH" "$$LOG"; then \
			echo "RESULT            : REACHED MAX CYCLES WITHOUT MISMATCH"; \
			echo "Reason            : no mismatch before configured max cycle"; \
		elif [ "$$RUN_RESULT" -eq 0 ]; then \
			echo "RESULT            : FINISHED WITH EXIT CODE 0"; \
			echo "Reason            : simulation ended normally"; \
		else \
			echo "RESULT            : ABNORMAL EXIT"; \
			echo "Reason            : simulation returned non-zero exit code"; \
		fi; \
		echo ""; \
		echo "---------------- Performance / BP Stats ------------"; \
		grep -E '^\[SIM-STATS\]|^\[BP-STATS' "$$LOG" | tail -20 || true; \
		echo ""; \
		echo "---------------- Last Progress Lines ---------------"; \
		grep -E "V2-PROGRESS|cycle=" "$$LOG" | tail -20 || true; \
		echo ""; \
		echo "---------------- Error Context ----------------------"; \
		grep -n -E "Difftest Error|Mismatch|mismatch|FAILED|TEST FAILED" "$$LOG" | tail -40 || true; \
		echo ""; \
		echo "---------------- Final 100 Lines --------------------"; \
		tail -100 "$$LOG" || true; \
		echo "===================================================="; \
	} > "$$REPORT"; \
	echo ""; \
	echo "-------------------------------------------------------"; \
	echo "=> V2 core diff finished."; \
	echo "=> Log    : $$LOG"; \
	echo "=> Report : $$REPORT"; \
	echo "-------------------------------------------------------"; \
	exit $$RUN_RESULT

# ==============================================================================
# 官方 v2：板级真实 MMIO trace 模式
#
# 用途：
#   验证 irom-v2 是否真的访问 0x8020_xxxx 外设，
#   以及 CPU/mem_stage/perip_bridge 是否真的发出了 LED/SEG/CNT 读写。
#
# 特点：
#   1. 不开 Spike difftest：+no_difftest。
#   2. 不开 +v2_flat_mmio。
#   3. 0x8020_xxxx 保持真实板级 MMIO 行为。
#   4. 需要你在 mem_stage.sv / perip_bridge.sv 中加入 MMIO trace 打印，
#      例如 [MMIO-WR]、[MMIO-RD]、[BRIDGE-WR-LED]、[BRIDGE-WR-SEG]、[BRIDGE-WR-CNT]。
#
# 推荐运行：
#   make run_v2_board_trace V2_MAX_CYCLES=1200000000 V2_PROGRESS_INTERVAL=10000000
#
# 日志：
#   coe/withMext_fixed/reports/run_v2_board_trace_时间戳.log
#   coe/withMext_fixed/reports/run_v2_board_trace_时间戳.summary.txt
# ==============================================================================
run_v2_board_trace: sim prepare_v2
	@mkdir -p $(V2_REPORT_DIR)
	@TS=$$(date +%Y%m%d_%H%M%S); \
	LOG="$(V2_REPORT_DIR)/run_v2_board_trace_$${TS}.log"; \
	REPORT="$(V2_REPORT_DIR)/run_v2_board_trace_$${TS}.summary.txt"; \
	START_TIME=$$(date +%s); \
	echo "-------------------------------------------------------"; \
	echo "=> [V2 BOARD TRACE] Running official v2 with real MMIO..."; \
	echo "-------------------------------------------------------"; \
	echo "MODE              = board_trace"; \
	echo "SPIKE_DIFF        = disabled"; \
	echo "V2_FLAT_MMIO      = disabled"; \
	echo "REAL_MMIO         = enabled"; \
	echo "MAX_CYCLES        = $(V2_MAX_CYCLES)"; \
	echo "PROGRESS_INTERVAL = $(V2_PROGRESS_INTERVAL)"; \
	echo "HISTORY_SIZE      = $(V2_HISTORY_SIZE)"; \
	echo "LOG               = $$LOG"; \
	echo "REPORT            = $$REPORT"; \
	echo "-------------------------------------------------------"; \
	set -o pipefail; \
	./$(SIM_EXEC) $(V2_ELF) \
		+hex_file=$(V2_IROM_HEX) \
		+dram_file=$(V2_DRAM_HEX) \
		+v2_mode \
		+no_difftest \
		+quiet_commit \
		+no_wave \
		+max_cycles=$(V2_MAX_CYCLES) \
		+progress_interval=$(V2_PROGRESS_INTERVAL) \
		+history_size=$(V2_HISTORY_SIZE) \
		2>&1 | tee "$$LOG"; \
	RUN_RESULT=$$?; \
	END_TIME=$$(date +%s); \
	ELAPSED=$$((END_TIME - START_TIME)); \
	{ \
		echo "===================================================="; \
		echo " Official V2 Board MMIO Trace Report"; \
		echo "===================================================="; \
		echo "Date              : $$(date)"; \
		echo "Mode              : board_trace"; \
		echo "Spike difftest    : disabled"; \
		echo "V2 flat MMIO      : disabled"; \
		echo "Real MMIO         : enabled"; \
		echo "Elapsed seconds   : $$ELAPSED"; \
		echo "Exit code         : $$RUN_RESULT"; \
		echo "Max cycles        : $(V2_MAX_CYCLES)"; \
		echo "Progress interval : $(V2_PROGRESS_INTERVAL)"; \
		echo "History size      : $(V2_HISTORY_SIZE)"; \
		echo "Log file          : $$LOG"; \
		echo ""; \
		echo "-------------------- Result ------------------------"; \
		if grep -q -E "V2 REACHED FINAL IDLE LOOP|V2 TEST PASSED|TEST PASSED" "$$LOG"; then \
			echo "RESULT            : REACHED FINAL IDLE LOOP"; \
			echo "Reason            : official v2 reached its final self-loop in real-MMIO simulation"; \
		elif grep -q -E "Max cycles reached|max_cycles|MAX CYCLES" "$$LOG"; then \
			echo "RESULT            : REACHED MAX CYCLES"; \
			echo "Reason            : simulation did not reach final idle loop before max cycle"; \
		elif [ "$$RUN_RESULT" -eq 0 ]; then \
			echo "RESULT            : FINISHED WITH EXIT CODE 0"; \
			echo "Reason            : simulation ended normally"; \
		else \
			echo "RESULT            : ABNORMAL EXIT"; \
			echo "Reason            : simulation returned non-zero exit code"; \
		fi; \
		echo ""; \
		echo "-------------------- MMIO Summary -------------------"; \
		echo "MMIO-WR total      : $$(grep -c -E '\\[MMIO-WR\\]|\\[BRIDGE-WR-MMIO\\]|\\[BRIDGE-WR-LED\\]|\\[BRIDGE-WR-SEG\\]|\\[BRIDGE-WR-CNT\\]' "$$LOG" || true)"; \
		echo "MMIO-RD total      : $$(grep -c -E '\\[MMIO-RD\\]|\\[BRIDGE-RD-MMIO\\]|\\[BRIDGE-RD-CNT\\]' "$$LOG" || true)"; \
		echo "LED writes         : $$(grep -c -E '\\[BRIDGE-WR-LED\\]|addr=0x80200040' "$$LOG" || true)"; \
		echo "SEG writes         : $$(grep -c -E '\\[BRIDGE-WR-SEG\\]|addr=0x80200020' "$$LOG" || true)"; \
		echo "CNT writes         : $$(grep -c -E '\\[BRIDGE-WR-CNT\\]|addr=0x80200050' "$$LOG" || true)"; \
		echo ""; \
		echo "---------------- Performance / BP Stats ------------"; \
		grep -E '^\[SIM-STATS\]|^\[BP-STATS' "$$LOG" | tail -20 || true; \
		echo ""; \
		echo "---------------- Last MMIO Lines --------------------"; \
		grep -E "MMIO|BRIDGE-WR|BRIDGE-RD|8020" "$$LOG" | tail -80 || true; \
		echo ""; \
		echo "---------------- Last Progress Lines ---------------"; \
		grep -E "V2-PROGRESS|cycle=" "$$LOG" | tail -20 || true; \
		echo ""; \
		echo "---------------- Final 100 Lines --------------------"; \
		tail -100 "$$LOG" || true; \
		echo "===================================================="; \
	} > "$$REPORT"; \
	echo ""; \
	echo "-------------------------------------------------------"; \
	echo "=> V2 board trace finished."; \
	echo "=> Log    : $$LOG"; \
	echo "=> Report : $$REPORT"; \
	echo "-------------------------------------------------------"; \
	exit $$RUN_RESULT

clean:
	@echo "=> Cleaning up..."
	rm -rf $(OBJ_DIR)
	rm -f wave.vcd
	rm -f tests/logs/*
	rm -f tests/hex/*.hex
	rm -f tests/hex_ram/*.hex
	rm -f tests/vcd/*.vcd

clean_v2:
	@echo "=> Cleaning v2 generated files and reports..."
	rm -f $(V2_IROM_HEX) $(V2_DRAM_HEX)
	rm -f $(V2_DIR)/irom-v2.bin $(V2_DIR)/dram.bin
	rm -f $(V2_DIR)/v2_image.S $(V2_DIR)/v2_link.ld $(V2_ELF)
	rm -rf $(V2_REPORT_DIR)
