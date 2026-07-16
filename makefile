#
# MyCPU Verilator + Spike build targets
#
#   make / make all        Build simulator and run the default C smoke test.
#   make build             Build test images and the Verilator simulator.
#   make sim               Build only the Verilator simulator.
#   make run               Run the default led_test with Spike difftest.
#   make run_all           Run all tests/elf C tests.
#   make import_rv32ui     Import and run RV32UI tests.
#   make run_rv32ui        Run imported RV32UI tests.
#   make run_csr           Run CSR/trap/interrupt focused tests.
#   make test_dcache       Run DCache directed tests.
#   make test_mul          Run MUL directed tests.
#   make run_core_diff     Run official dataset with Spike + flat shadow MMIO.
#   make run_dataset       Run official dataset in RTL-only real-MMIO mode.
#   make coremark          Build and run CoreMark bare-metal benchmark.
#   make clean             Remove common simulation generated files.
#   make clean_dataset     Remove official dataset generated files/reports.
#   make clean_coremark    Remove CoreMark generated files.
#
SHELL := /bin/bash

TOP_MODULE := student_top
RTL_DIR    := ./rtl
SIM_DIR    := ./sim
OBJ_DIR    := ./obj_dir
SIM_EXEC   := $(OBJ_DIR)/V$(TOP_MODULE)

DEFAULT_ELF      := tests/elf/led_test
DEFAULT_IROM_HEX := tests/hex/led_test.irom.hex
DEFAULT_DRAM_HEX := tests/hex_ram/led_test.dram.hex

DATASET_DIR        := coe/test_dataset
DATASET_IROM_COE   := $(DATASET_DIR)/irom.coe
DATASET_DRAM_COE   := $(DATASET_DIR)/dram.coe
DATASET_IROM_HEX   := $(DATASET_DIR)/irom.hex
DATASET_DRAM_HEX   := $(DATASET_DIR)/dram.hex
DATASET_IROM_BIN   := $(DATASET_DIR)/irom.bin
DATASET_DRAM_BIN   := $(DATASET_DIR)/dram.bin
DATASET_ELF        := $(DATASET_DIR)/irom.elf
DATASET_PREPARE    := $(DATASET_DIR)/prepare.py
DATASET_REPORT_DIR := $(DATASET_DIR)/reports

COREMARK_DIR      := coremark
COREMARK_BUILD    := $(COREMARK_DIR)/build/mycpu
COREMARK_ELF      := $(COREMARK_BUILD)/coremark.elf
COREMARK_IROM_HEX := $(COREMARK_BUILD)/coremark.irom.hex
COREMARK_DRAM_HEX := $(COREMARK_BUILD)/coremark.dram.hex
COREMARK_REPORT_DIR := $(COREMARK_DIR)/reports

V_INC_DIRS := $(RTL_DIR)/package $(RTL_DIR)/core $(RTL_DIR)/core_top $(RTL_DIR)/soc $(RTL_DIR)/ram

V_TOP_FILE    := $(RTL_DIR)/soc/student_top.sv
V_EXTRA_FILES := $(RTL_DIR)/soc/clint_timer.sv
V_PKG_FILES   := $(sort $(wildcard $(RTL_DIR)/package/*.sv))

V_RTL_DEPS := \
	$(sort $(wildcard $(RTL_DIR)/package/*.sv)) \
	$(sort $(wildcard $(RTL_DIR)/core/*.sv)) \
	$(sort $(wildcard $(RTL_DIR)/core_top/*.sv)) \
	$(sort $(wildcard $(RTL_DIR)/soc/*.sv)) \
	$(sort $(wildcard $(RTL_DIR)/ram/*.sv))

C_SRC := $(SIM_DIR)/sim_main.cpp

SPIKE_PATH := /usr/local
SPIKE_INC  := $(SPIKE_PATH)/include
SPIKE_LIB  := $(SPIKE_PATH)/lib

VFLAGS  := --cc --exe --build -j 8
VFLAGS  += --top-module $(TOP_MODULE)
VFLAGS  += $(addprefix -I, $(V_INC_DIRS))
VFLAGS  += -Wno-fatal
VFLAGS  += --trace
VFLAGS  += -DENABLE_DIFFTEST -DVIVADO_SIM_DEBUG

CFLAGS  := -std=c++17 -I$(SPIKE_INC) -O2
LDFLAGS := -L$(SPIKE_LIB) -lriscv -lfesvr -Wl,-rpath,$(SPIKE_LIB)

.PHONY: all build sim run run_all run_rv32ui import_rv32ui \
	run_csr clean_csr test_dcache test_mul \
	prepare_dataset run_core_diff run_dataset clean_dataset \
	coremark clean_coremark clean

all: build run

prepare_tests:
	@echo "=> Preparing C tests..."
	@cd tests && bash build_c_tests.sh
	@cd tests && python3 convert_all.py

build: prepare_tests $(SIM_EXEC)

sim: $(SIM_EXEC)

$(SIM_EXEC): $(V_RTL_DEPS) $(C_SRC)
	@echo "=> Building Verilator simulation model..."
	verilator $(VFLAGS) $(V_PKG_FILES) $(V_TOP_FILE) $(V_EXTRA_FILES) $(C_SRC) \
		-CFLAGS "$(CFLAGS)" -LDFLAGS "$(LDFLAGS)"

run: build
	@echo "=> Running default led_test difftest..."
	./$(SIM_EXEC) $(DEFAULT_ELF) \
		+hex_file=$(DEFAULT_IROM_HEX) \
		+dram_file=$(DEFAULT_DRAM_HEX) \
		+ecall_exit

run_all:
	@python3 run_all.py

run_rv32ui:
	@python3 run_all.py --prefix rv32ui-p- --expected-count 42 --stats run_rv32ui_stats.csv

import_rv32ui:
	@python3 tests/import_rv32ui.py
	@$(MAKE) run_rv32ui

run_csr:
	@$(MAKE) -C csr_test run_all

clean_csr:
	@$(MAKE) -C csr_test clean

test_dcache:
	iverilog -g2012 -DVERILATOR -s tb_dcache -o dcache_tb.vvp \
		$(RTL_DIR)/core/dcache.sv $(RTL_DIR)/ram/BRAM.sv \
		$(RTL_DIR)/soc/dram_backend.sv tests/tb_dcache.sv
	vvp dcache_tb.vvp
	iverilog -g2012 -DVERILATOR -s tb_mem_stage_dcache -o mem_dcache_tb.vvp \
		$(RTL_DIR)/package/cpu_ex_pkg.sv $(RTL_DIR)/package/cpu_mem_pkg.sv \
		$(RTL_DIR)/core/dcache.sv $(RTL_DIR)/core/mem_stage.sv \
		$(RTL_DIR)/ram/BRAM.sv $(RTL_DIR)/soc/dram_backend.sv \
		tests/tb_mem_stage_dcache.sv
	vvp mem_dcache_tb.vvp

test_mul:
	iverilog -g2012 -s tb_mul -o mul_tb.vvp \
		$(RTL_DIR)/core/mul.sv tests/tb_mul.sv
	vvp mul_tb.vvp

prepare_dataset:
	@echo "=> Preparing official dataset image..."
	@test -f $(DATASET_IROM_COE) || (echo "Missing $(DATASET_IROM_COE)" && exit 1)
	@test -f $(DATASET_DRAM_COE) || (echo "Missing $(DATASET_DRAM_COE)" && exit 1)
	@test -f $(DATASET_PREPARE)  || (echo "Missing $(DATASET_PREPARE)" && exit 1)
	@cd $(DATASET_DIR) && python3 ./prepare.py

run_core_diff: sim prepare_dataset
	@mkdir -p $(DATASET_REPORT_DIR)
	@TS=$$(date +%Y%m%d_%H%M%S); \
	LOG="$(DATASET_REPORT_DIR)/run_core_diff_$${TS}.log"; \
	REPORT="$(DATASET_REPORT_DIR)/run_core_diff_$${TS}.summary.txt"; \
	START_TIME=$$(date +%s); \
	echo "=> Running official dataset with Spike difftest..."; \
	set -o pipefail; \
	./$(SIM_EXEC) $(DATASET_ELF) \
		+hex_file=$(DATASET_IROM_HEX) \
		+dram_file=$(DATASET_DRAM_HEX) \
		+dataset_mode \
		+dataset_flat_mmio \
		+quiet_commit \
		+no_wave \
		+max_cycles=5000000000 \
		+progress_interval=10000000 \
		+history_size=200 \
		2>&1 | tee "$$LOG"; \
	RUN_RESULT=$$?; \
	END_TIME=$$(date +%s); \
	ELAPSED=$$((END_TIME - START_TIME)); \
	{ \
		echo "===================================================="; \
		echo " Official Dataset Core Difftest Report"; \
		echo "===================================================="; \
		echo "Date              : $$(date)"; \
		echo "Mode              : core_diff"; \
		echo "Spike difftest    : enabled"; \
		echo "Dataset flat MMIO : enabled"; \
		echo "Elapsed seconds   : $$ELAPSED"; \
		echo "Exit code         : $$RUN_RESULT"; \
		echo "Log file          : $$LOG"; \
		echo ""; \
		echo "-------------------- Result ------------------------"; \
		if grep -q -E "DATASET REACHED FINAL IDLE LOOP|TEST PASSED" "$$LOG"; then \
			echo "RESULT            : PASSED"; \
			echo "Reason            : official dataset reached final idle loop without mismatch"; \
		elif grep -q -E "Difftest Error|Mismatch|mismatch|FAILED|TEST FAILED" "$$LOG"; then \
			echo "RESULT            : FAILED"; \
			echo "Reason            : difftest mismatch or failure detected"; \
		elif grep -q -E "Max cycles reached|max_cycles|MAX CYCLES|without mismatch|WITHOUT MISMATCH" "$$LOG"; then \
			echo "RESULT            : REACHED MAX CYCLES WITHOUT MISMATCH"; \
			echo "Reason            : no mismatch before max cycle"; \
		elif [ "$$RUN_RESULT" -eq 0 ]; then \
			echo "RESULT            : FINISHED WITH EXIT CODE 0"; \
			echo "Reason            : simulation ended normally"; \
		else \
			echo "RESULT            : ABNORMAL EXIT"; \
			echo "Reason            : simulation returned non-zero exit code"; \
		fi; \
		echo ""; \
		echo "---------------- Performance / BP Stats ------------"; \
		grep -E '^\[SIM-STATS\]|^\[BP-STATS|^\[STALL-STATS\]|^\[RAW-STATS\]|^\[LOAD-POT-STATS\]|^\[DCACHE-STATS\]' "$$LOG" | tail -30 || true; \
		echo ""; \
		echo "---------------- Last Progress Lines ---------------"; \
		grep -E "DATASET-PROGRESS|cycle=" "$$LOG" | tail -20 || true; \
		echo ""; \
		echo "---------------- Error Context ----------------------"; \
		grep -n -E "Difftest Error|Mismatch|mismatch|FAILED|TEST FAILED" "$$LOG" | tail -40 || true; \
		echo ""; \
		echo "---------------- Final 100 Lines --------------------"; \
		tail -100 "$$LOG" || true; \
		echo "===================================================="; \
	} > "$$REPORT"; \
	echo "=> Log    : $$LOG"; \
	echo "=> Report : $$REPORT"; \
	exit $$RUN_RESULT

run_dataset: sim prepare_dataset
	@mkdir -p $(DATASET_REPORT_DIR)
	@TS=$$(date +%Y%m%d_%H%M%S); \
	LOG="$(DATASET_REPORT_DIR)/run_dataset_$${TS}.log"; \
	REPORT="$(DATASET_REPORT_DIR)/run_dataset_$${TS}.summary.txt"; \
	START_TIME=$$(date +%s); \
	echo "=> Running official dataset with real MMIO..."; \
	set -o pipefail; \
	./$(SIM_EXEC) $(DATASET_ELF) \
		+hex_file=$(DATASET_IROM_HEX) \
		+dram_file=$(DATASET_DRAM_HEX) \
		+dataset_mode \
		+no_difftest \
		+quiet_commit \
		+no_wave \
		+max_cycles=5000000000 \
		+progress_interval=10000000 \
		+history_size=200 \
		2>&1 | tee "$$LOG"; \
	RUN_RESULT=$$?; \
	END_TIME=$$(date +%s); \
	ELAPSED=$$((END_TIME - START_TIME)); \
	{ \
		echo "===================================================="; \
		echo " Official Dataset Board MMIO Trace Report"; \
		echo "===================================================="; \
		echo "Date              : $$(date)"; \
		echo "Mode              : dataset"; \
		echo "Spike difftest    : disabled"; \
		echo "Dataset flat MMIO : disabled"; \
		echo "Real MMIO         : enabled"; \
		echo "Elapsed seconds   : $$ELAPSED"; \
		echo "Exit code         : $$RUN_RESULT"; \
		echo "Log file          : $$LOG"; \
		echo ""; \
		echo "-------------------- Result ------------------------"; \
		if grep -q -E "DATASET REACHED FINAL IDLE LOOP|TEST PASSED" "$$LOG"; then \
			echo "RESULT            : REACHED FINAL IDLE LOOP"; \
			echo "Reason            : official dataset reached its final self-loop in real-MMIO simulation"; \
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
		grep -E '^\[SIM-STATS\]|^\[BP-STATS|^\[STALL-STATS\]|^\[RAW-STATS\]|^\[LOAD-POT-STATS\]|^\[DCACHE-STATS\]' "$$LOG" | tail -30 || true; \
		echo ""; \
		echo "---------------- Last MMIO Lines --------------------"; \
		grep -E "MMIO|BRIDGE-WR|BRIDGE-RD|8020" "$$LOG" | tail -80 || true; \
		echo ""; \
		echo "---------------- Last Progress Lines ---------------"; \
		grep -E "DATASET-PROGRESS|cycle=" "$$LOG" | tail -20 || true; \
		echo ""; \
		echo "---------------- Final 100 Lines --------------------"; \
		tail -100 "$$LOG" || true; \
		echo "===================================================="; \
	} > "$$REPORT"; \
	echo "=> Log    : $$LOG"; \
	echo "=> Report : $$REPORT"; \
	exit $$RUN_RESULT

coremark: sim
	@mkdir -p $(COREMARK_REPORT_DIR)
	@TS=$$(date +%Y%m%d_%H%M%S); \
	LOG="$(COREMARK_REPORT_DIR)/coremark_$${TS}.log"; \
	REPORT="$(COREMARK_REPORT_DIR)/coremark_$${TS}.summary.txt"; \
	START_TIME=$$(date +%s); \
	echo "=> CoreMark log: $$LOG" | tee "$$LOG"; \
	echo "=> Building CoreMark bare-metal image..." | tee -a "$$LOG"; \
	set -o pipefail; \
	bash $(COREMARK_DIR)/build_mycpu.sh 2>&1 | tee -a "$$LOG"; \
	BUILD_RESULT=$$?; \
	if [ "$$BUILD_RESULT" -ne 0 ]; then \
		END_TIME=$$(date +%s); \
		ELAPSED=$$((END_TIME - START_TIME)); \
		{ \
			echo "===================================================="; \
			echo " CoreMark Report"; \
			echo "===================================================="; \
			echo "Date              : $$(date)"; \
			echo "Mode              : coremark"; \
			echo "Elapsed seconds   : $$ELAPSED"; \
			echo "Build exit code   : $$BUILD_RESULT"; \
			echo "Run exit code     : not run"; \
			echo "Log file          : $$LOG"; \
			echo ""; \
			echo "RESULT            : BUILD FAILED"; \
			echo ""; \
			echo "---------------- Final 100 Lines --------------------"; \
			tail -100 "$$LOG" || true; \
			echo "===================================================="; \
		} > "$$REPORT"; \
		echo "=> Report : $$REPORT"; \
		exit "$$BUILD_RESULT"; \
	fi; \
	test -f $(COREMARK_ELF) || { echo "Missing $(COREMARK_ELF)" | tee -a "$$LOG"; exit 1; }; \
	test -f $(COREMARK_IROM_HEX) || { echo "Missing $(COREMARK_IROM_HEX)" | tee -a "$$LOG"; exit 1; }; \
	test -f $(COREMARK_DRAM_HEX) || { echo "Missing $(COREMARK_DRAM_HEX)" | tee -a "$$LOG"; exit 1; }; \
	echo "=> CoreMark self-test image:" | tee -a "$$LOG"; \
	echo "   ELF      : $(COREMARK_ELF)" | tee -a "$$LOG"; \
	echo "   IROM HEX : $(COREMARK_IROM_HEX)" | tee -a "$$LOG"; \
	echo "   DRAM HEX : $(COREMARK_DRAM_HEX)" | tee -a "$$LOG"; \
	echo "=> Running CoreMark on RTL..." | tee -a "$$LOG"; \
	./$(SIM_EXEC) $(COREMARK_ELF) \
		+hex_file=$(COREMARK_IROM_HEX) \
		+dram_file=$(COREMARK_DRAM_HEX) \
		+no_difftest \
		+ecall_exit \
		+dataset_mode \
		+dataset_flat_mmio \
		+quiet_commit \
		+quiet_mmio \
		+no_wave \
		+max_cycles=1000000000 \
		+progress_interval=1000000 \
		+history_size=200 \
		2>&1 | tee -a "$$LOG"; \
	RUN_RESULT=$$?; \
	if grep -q -E "Reached max_cycles|without explicit PASS/FAIL" "$$LOG"; then \
		RUN_RESULT=1; \
	fi; \
	END_TIME=$$(date +%s); \
	ELAPSED=$$((END_TIME - START_TIME)); \
	{ \
		echo "===================================================="; \
		echo " CoreMark Report"; \
		echo "===================================================="; \
		echo "Date              : $$(date)"; \
		echo "Mode              : coremark"; \
		echo "Spike difftest    : disabled"; \
		echo "Flat MMIO         : enabled"; \
		echo "Elapsed seconds   : $$ELAPSED"; \
		echo "Build exit code   : $$BUILD_RESULT"; \
		echo "Run exit code     : $$RUN_RESULT"; \
		echo "ELF file          : $(COREMARK_ELF)"; \
		echo "IROM hex          : $(COREMARK_IROM_HEX)"; \
		echo "DRAM hex          : $(COREMARK_DRAM_HEX)"; \
		echo "Progress interval : 1000000 cycles"; \
		echo "History size      : 200 commits"; \
		echo "Log file          : $$LOG"; \
		echo ""; \
		echo "-------------------- Result ------------------------"; \
		if grep -q -E "Reached max_cycles|without explicit PASS/FAIL" "$$LOG"; then \
			echo "RESULT            : FAILED"; \
			echo "Reason            : CoreMark reached max_cycles without explicit PASS/FAIL"; \
		elif [ "$$RUN_RESULT" -eq 0 ]; then \
			echo "RESULT            : PASSED"; \
			echo "Reason            : CoreMark simulation exited normally"; \
		else \
			echo "RESULT            : FAILED"; \
			echo "Reason            : CoreMark simulation returned non-zero exit code"; \
		fi; \
		echo ""; \
		echo "---------------- Performance / Stats ---------------"; \
		grep -E '^\[SIM-STATS\]|^\[BP-STATS|^\[STALL-STATS\]|^\[RAW-STATS\]|^\[LOAD-POT-STATS\]|^\[DCACHE-STATS\]|Iterations/Sec|CoreMark|Correct operation' "$$LOG" | tail -60 || true; \
		echo ""; \
		echo "---------------- Last Progress Lines ---------------"; \
		grep -E "DATASET-PROGRESS|cycle=" "$$LOG" | tail -20 || true; \
		echo ""; \
		echo "---------------- Final 100 Lines --------------------"; \
		tail -100 "$$LOG" || true; \
		echo "===================================================="; \
	} > "$$REPORT"; \
	echo "=> Log    : $$LOG"; \
	echo "=> Report : $$REPORT"; \
	exit $$RUN_RESULT

clean:
	@echo "=> Cleaning common generated files..."
	rm -rf $(OBJ_DIR)
	rm -f wave.vcd dcache_tb.vvp mem_dcache_tb.vvp mul_tb.vvp
	rm -f tests/logs/*
	rm -f tests/hex/*.hex
	rm -f tests/hex_ram/*.hex
	rm -f tests/vcd/*.vcd

clean_dataset:
	@echo "=> Cleaning dataset generated files and reports..."
	rm -f $(DATASET_IROM_HEX) $(DATASET_DRAM_HEX)
	rm -f $(DATASET_IROM_BIN) $(DATASET_DRAM_BIN)
	rm -f $(DATASET_DIR)/irom_image.S $(DATASET_DIR)/irom_link.ld $(DATASET_ELF)
	rm -rf $(DATASET_REPORT_DIR)

clean_coremark:
	@echo "=> Cleaning CoreMark generated files..."
	rm -rf $(COREMARK_DIR)/build
	rm -rf $(COREMARK_REPORT_DIR)
