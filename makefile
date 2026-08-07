# ==============================================================================
# MyCPU Verilator + Spike 差分测试构建脚本
# ==============================================================================
#   make run                          运行单个测试，默认 TEST=pipeline，默认开启 Spike 差分
#   make run TEST=branch              运行 tests/elf/branch 对应测试
#   make run TEST=branch DIFFTEST=0   运行单测但关闭 Spike 差分
#   make run_all                      运行清单中的 C + RV32UI 测试并生成统一报告
#
#   make import_rv32ui                编译/导入并运行当前启用的 40 个 rv32ui 测试点
#   make run_rv32ui                   只运行已导入的 rv32ui-p-* 测试点
#
#   make run_csr                      运行 CSR 清单；签名出现即结束，失败才保留完整日志
#   make clean_csr                    清理 csr_test 生成物和日志
#   make test_rob                     运行自主 16 项双宽 ROB 模块定向测试
#   make test_regfile_commit          运行双退休/中断桥接寄存器堆写口测试
#   make test_csr_retire_counter      运行ROB双退休minstret计数测试
#   make test_dual_fetch              运行双取指顺序、容量和slot1修正测试
#   make test_pair_decode             运行双译码同包依赖与候选分类测试
#   make test_dcache                  运行DCache与ROB-head store授权测试
#   make ooo_smoke                    运行退休协议、ROB、寄存器堆、双取指和 pipeline 冒烟
#
#   make prepare_dataset              从 coe/test_dataset 生成仿真所需 hex/bin/elf
#   make run_core_diff                官方数据集核心差分模式，启用 Spike 和 flat MMIO
#   make run_dataset                  官方数据集真实板级 MMIO trace 模式，仅 RTL
#   make clean_dataset                清理官方数据集生成物和 reports
#
#   仿真顺序：
#     make rtthread_coremark_shell_run      交互路径：仿真注入 coremark 命令
#     make rtthread_coremark_run            自动运行路径：CoreMark smoke
#
#   上板手动流程：
#     make rtthread_coremark_fpga_setup RTTHREAD_UART_BAUD=9600    官方板串口
#     make rtthread_coremark_fpga_setup RTTHREAD_UART_BAUD=115200  正点原子板串口
#     setup 会重置旧 synth/impl runs；然后在 Vivado GUI 中手动运行综合、实现、生成 bitstream
#
#   清理：
#     make rtthread_coremark_clean
#
#   make clean                        清理通用仿真生成物、普通测试 hex/log/vcd
# ==============================================================================

SHELL := /bin/bash

TOP_MODULE = student_top
RTL_DIR    = ./rtl
SIM_DIR    = ./sim
OBJ_DIR    = ./obj_dir
SIM_EXEC   = $(OBJ_DIR)/V$(TOP_MODULE)

TEST ?= pipeline
DIFFTEST ?= 1

ifeq ($(DIFFTEST),0)
DIFF_ARG = +no_difftest
else
DIFF_ARG =
endif

ELF_FILE      = tests/elf/$(TEST)
HEX_FILE      = tests/hex/$(TEST).irom.hex
DRAM_HEX_FILE = tests/hex_ram/$(TEST).dram.hex

# --- 官方 v2 数据集配置 ---
DATASET_DIR        = coe/test_dataset
DATASET_IROM_COE   = $(DATASET_DIR)/irom-v2.coe
DATASET_DRAM_COE   = $(DATASET_DIR)/dram-v2.coe
DATASET_IROM_HEX   = $(DATASET_DIR)/irom-v2.hex
DATASET_DRAM_HEX   = $(DATASET_DIR)/dram-v2.hex
DATASET_IROM_BIN   = $(DATASET_DIR)/irom-v2.bin
DATASET_DRAM_BIN   = $(DATASET_DIR)/dram-v2.bin
DATASET_ELF        = $(DATASET_DIR)/v2.elf
DATASET_PREPARE    = $(DATASET_DIR)/prepare_v2.py

DATASET_MAX_CYCLES ?= 5000000000
DATASET_PROGRESS_INTERVAL ?= 10000000
DATASET_HISTORY_SIZE ?= 200
REGRESSION_REPORT_ROOT ?= regression/reports
DATASET_REPORT_DIR ?= regression/reports/dataset
LEGACY_DATASET_REPORT_DIR = $(DATASET_DIR)/reports
DATASET_REPORT_KEEP ?= 2
DATASET_REPORT_PRUNE = $(SIM_DIR)/prune_dataset_reports.py

RTTHREAD_BSP_DIR      = rtthread-nano-3.1.5/rt-thread/bsp/mycpu
MYCPU_CPU_FREQ_HZ ?= 200000000
RTTHREAD_UART_BAUD ?= 9600
RTTHREAD_COREMARK_ELF      = $(RTTHREAD_BSP_DIR)/build/rtthread_coremark.elf
RTTHREAD_COREMARK_IROM_HEX = $(RTTHREAD_BSP_DIR)/build/rtthread_coremark.irom.hex
RTTHREAD_COREMARK_DRAM_HEX = $(RTTHREAD_BSP_DIR)/build/rtthread_coremark.dram.hex
RTTHREAD_COREMARK_ITERATIONS ?= 0
RTTHREAD_COREMARK_RUN_ITERATIONS ?= $(if $(filter 0,$(RTTHREAD_COREMARK_ITERATIONS)),10,$(RTTHREAD_COREMARK_ITERATIONS))
RTTHREAD_COREMARK_MAX_CYCLES ?= 80000000
RTTHREAD_UART_COMMAND ?= coremark
RTTHREAD_COREMARK_REPORT_DIR ?= regression/reports/rtthread_coremark
RTTHREAD_COREMARK_IMAGE_DIR ?= $(RTTHREAD_BSP_DIR)/build/fpga
RTTHREAD_COREMARK_FPGA_IROM_HEX = $(RTTHREAD_COREMARK_IMAGE_DIR)/rtthread_coremark.irom.hex
RTTHREAD_COREMARK_FPGA_DRAM_HEX = $(RTTHREAD_COREMARK_IMAGE_DIR)/rtthread_coremark.dram.hex
RTTHREAD_COREMARK_IROM_COE = $(RTTHREAD_COREMARK_IMAGE_DIR)/rtthread_coremark.irom.coe
RTTHREAD_COREMARK_DRAM_COE = $(RTTHREAD_COREMARK_IMAGE_DIR)/rtthread_coremark.dram.coe
RTTHREAD_COREMARK_MANIFEST = $(RTTHREAD_COREMARK_IMAGE_DIR)/rtthread_coremark.manifest.txt
RTTHREAD_FPGA_CHECK = tools/check_rtthread_fpga.py
RTTHREAD_FPGA_TCL = fpga_build/rtthread_coremark_os_mode.tcl
RTTHREAD_RTCONFIG ?= $(RTTHREAD_BSP_DIR)/rtconfig.h
RTTHREAD_BSP_MAKEFILE ?= $(RTTHREAD_BSP_DIR)/Makefile
RTTHREAD_LINKER_SCRIPT ?= $(RTTHREAD_BSP_DIR)/linker.ld
RTTHREAD_BOARD_C ?= $(RTTHREAD_BSP_DIR)/board.c
RTTHREAD_TICK_C ?= $(RTTHREAD_BSP_DIR)/tick.c
RTTHREAD_STARTUP_S ?= $(RTTHREAD_BSP_DIR)/startup.S
RTTHREAD_TRAP_ENTRY_S ?= $(RTTHREAD_BSP_DIR)/trap_entry.S
RTTHREAD_UART_CONSOLE_C ?= $(RTTHREAD_BSP_DIR)/uart_console.c
RTTHREAD_COREMARK_APP_C ?= $(RTTHREAD_BSP_DIR)/coremark_app.c
RTTHREAD_VIVADO_PROJECT ?= vivado/mycpu/mycpu.xpr
RTTHREAD_VIVADO_IROM_XCI ?= vivado/mycpu/mycpu.srcs/sources_1/ip/IROM/IROM.xci
RTTHREAD_VIVADO_BRAM_XCI ?= vivado/mycpu/mycpu.srcs/sources_1/ip/BRAM/BRAM.xci
RTTHREAD_VIVADO_UTIL_RPT ?= vivado/mycpu/mycpu.runs/impl_1/top_utilization_placed.rpt
RTTHREAD_VIVADO_TIMING_RPT ?= vivado/mycpu/mycpu.runs/impl_1/top_timing_summary_routed.rpt
RTTHREAD_VIVADO_CLOCK_RPT ?= vivado/mycpu/mycpu.runs/impl_1/top_clock_utilization_routed.rpt
VIVADO ?= vivado
VIVADO_WIN ?= vivado.bat
IS_WSL := $(shell grep -qi microsoft /proc/version 2>/dev/null && echo 1 || echo 0)
ifeq ($(IS_WSL),1)
WIN_CURDIR := $(shell wslpath -m "$(CURDIR)")
VIVADO_BATCH = cmd.exe /C cd /D $(WIN_CURDIR) \&\& $(VIVADO_WIN)
else
VIVADO_BATCH = $(VIVADO)
endif

# --- RTL 与 C 源文件查找 ---
V_INC_DIRS = $(RTL_DIR)/package $(RTL_DIR)/core $(RTL_DIR)/core_top $(RTL_DIR)/soc $(RTL_DIR)/ram

V_TOP_FILE    = $(RTL_DIR)/soc/student_top.sv
V_EXTRA_FILES = $(RTL_DIR)/soc/clint_timer.sv
V_PKG_FILES   = $(sort $(wildcard $(RTL_DIR)/package/*.sv))

V_RTL_DEPS = \
	$(sort $(wildcard $(RTL_DIR)/package/*.sv)) \
	$(sort $(wildcard $(RTL_DIR)/core/*.sv)) \
	$(sort $(wildcard $(RTL_DIR)/core_top/*.sv)) \
	$(sort $(wildcard $(RTL_DIR)/soc/*.sv)) \
	$(sort $(wildcard $(RTL_DIR)/ram/*.sv))

# Keep package order explicit for sv2v. The generated Verilog is a disposable
# synthesis artifact under fpga_build/reports, never a source of truth.
YOSYS_CORE_DEFS = $(wildcard $(RTL_DIR)/core/core_defs.sv)
YOSYS_SV_SRCS = \
	$(V_PKG_FILES) \
	$(YOSYS_CORE_DEFS) \
	$(sort $(filter-out $(YOSYS_CORE_DEFS),$(wildcard $(RTL_DIR)/core/*.sv))) \
	$(RTL_DIR)/core_top/myCPU.sv

SIM_CONFIG_SRC = $(wildcard $(SIM_DIR)/sim_config.cpp)
C_SRC = $(SIM_DIR)/sim_main.cpp $(SIM_CONFIG_SRC)
C_HEADERS = $(wildcard $(SIM_DIR)/*.hpp)

# --- Spike 依赖路径 ---
SPIKE_PATH = /usr/local
SPIKE_INC  = $(SPIKE_PATH)/include
SPIKE_LIB  = $(SPIKE_PATH)/lib

# --- 构建参数 ---
VFLAGS  = --cc --exe --build -j 8
VFLAGS += --top-module $(TOP_MODULE)
VFLAGS += $(addprefix -I, $(V_INC_DIRS))
VFLAGS += -Wno-fatal
VFLAGS += --trace
VFLAGS += --assert
VFLAGS += -DENABLE_DIFFTEST -DVIVADO_SIM_DEBUG

CFLAGS  = -std=c++17 -I$(SPIKE_INC) -O2
LDFLAGS = -L$(SPIKE_LIB) -lriscv -lfesvr -Wl,-rpath,$(SPIKE_LIB)

.PHONY: all build sim run run_all run_rv32ui run_csr clean_csr clean clean_reports prepare_tests import_rv32ui \
        prepare_dataset run_core_diff run_dataset clean_dataset test_dcache regression regression_coremark \
        regression_coremark_difftest run_v2 run_v2_core_diff run_v2_board_trace clean_v2 \
        rtthread_coremark_build rtthread_coremark_run rtthread_coremark_shell_run rtthread_coremark_coe rtthread_coremark_clean \
        rtthread_coremark_fpga_check rtthread_coremark_fpga_check_static \
        rtthread_coremark_fpga_setup \
        test_sim_config test_retire_protocol test_rob test_regfile_commit test_csr_retire_counter test_dual_fetch test_pair_decode test_dcache ooo_smoke \
        prune_dataset_reports test_report_prune perf_baseline yosys_core yosys_module

test_report_prune:
	@test -f tests/test_prune_dataset_reports.py || (echo "test_prune_dataset_reports.py not present on this branch; skipping test_report_prune" && exit 0)
	python3 -m unittest tests/test_prune_dataset_reports.py

prune_dataset_reports:
	@mkdir -p $(DATASET_REPORT_DIR)
	@python3 $(DATASET_REPORT_PRUNE) $(DATASET_REPORT_DIR) \
		--keep $(DATASET_REPORT_KEEP)

test_retire_protocol:
	@test -f tests/retire_protocol_test.cpp || (echo "retire_protocol_test.cpp not present on this branch; skipping test_retire_protocol" && exit 0)
	$(CXX) -std=c++17 -Wall -Wextra -Werror -I$(SIM_DIR) \
		tests/retire_protocol_test.cpp -o /tmp/mycpu_retire_protocol_test
	/tmp/mycpu_retire_protocol_test

test_sim_config:
	@test -f $(SIM_DIR)/sim_config.cpp || (echo "sim_config.cpp not present on this branch; skipping test_sim_config" && exit 0)
	@test -f tests/sim_config_test.cpp || (echo "sim_config_test.cpp not present on this branch; skipping test_sim_config" && exit 0)
	$(CXX) -std=c++17 -Wall -Wextra -Werror -I$(SIM_DIR) \
		$(SIM_DIR)/sim_config.cpp tests/sim_config_test.cpp \
		-o /tmp/mycpu_sim_config_test
	/tmp/mycpu_sim_config_test

test_rob:
	@test -f tests/tb_rob.sv || (echo "tb_rob.sv not present on this branch; skipping test_rob" && exit 0)
	@test -f $(RTL_DIR)/package/cpu_rob_pkg.sv || (echo "cpu_rob_pkg.sv not present on this branch; skipping test_rob" && exit 0)
	verilator --binary --timing --assert -Wno-fatal -Wno-TIMESCALEMOD \
		--top-module tb_rob --Mdir /tmp/mycpu_rob_obj \
		$(RTL_DIR)/package/cpu_retire_pkg.sv \
		$(RTL_DIR)/package/cpu_rob_pkg.sv \
		$(RTL_DIR)/core/rob.sv tests/tb_rob.sv
	/tmp/mycpu_rob_obj/Vtb_rob

test_regfile_commit:
	@test -f tests/tb_regfile_commit.sv || (echo "tb_regfile_commit.sv not present on this branch; skipping test_regfile_commit" && exit 0)
	verilator --binary --timing --assert -Wno-fatal -Wno-TIMESCALEMOD \
		--top-module tb_regfile_commit --Mdir /tmp/mycpu_regfile_commit_obj \
		$(RTL_DIR)/core/riscv_regfile.sv \
		$(RTL_DIR)/core/regfile.sv tests/tb_regfile_commit.sv
	/tmp/mycpu_regfile_commit_obj/Vtb_regfile_commit

test_csr_retire_counter:
	@test -f tests/tb_csr_retire_counter.sv || (echo "tb_csr_retire_counter.sv not present on this branch; skipping test_csr_retire_counter" && exit 0)
	verilator --binary --timing --assert -Wno-fatal -Wno-TIMESCALEMOD \
		--top-module tb_csr_retire_counter --Mdir /tmp/mycpu_csr_retire_counter_obj \
		$(RTL_DIR)/package/cpu_csr_pkg.sv \
		$(RTL_DIR)/core/csr_file.sv tests/tb_csr_retire_counter.sv
	/tmp/mycpu_csr_retire_counter_obj/Vtb_csr_retire_counter

test_dual_fetch:
	@test -f tests/tb_dual_fetch_frontend.sv || (echo "tb_dual_fetch_frontend.sv not present on this branch; skipping test_dual_fetch" && exit 0)
	verilator --binary --timing --assert -Wno-fatal -Wno-TIMESCALEMOD \
		--top-module tb_dual_fetch_frontend --Mdir /tmp/mycpu_dual_fetch_obj \
		$(RTL_DIR)/package/cpu_if_pkg.sv \
		$(RTL_DIR)/core/if_stage.sv $(RTL_DIR)/core/if_id_reg.sv \
		tests/tb_dual_fetch_frontend.sv
	/tmp/mycpu_dual_fetch_obj/Vtb_dual_fetch_frontend

test_pair_decode:
	@test -f tests/tb_pair_decode.sv || (echo "tb_pair_decode.sv not present on this branch; skipping test_pair_decode" && exit 0)
	@test -f $(RTL_DIR)/package/cpu_rob_pkg.sv || (echo "cpu_rob_pkg.sv not present on this branch; skipping test_pair_decode" && exit 0)
	verilator --binary --timing --assert -Wno-fatal -Wno-TIMESCALEMOD \
		--top-module tb_pair_decode --Mdir /tmp/mycpu_pair_decode_obj \
		-I$(RTL_DIR)/core \
		$(RTL_DIR)/package/cpu_rob_pkg.sv \
		$(RTL_DIR)/package/cpu_csr_pkg.sv \
		$(RTL_DIR)/package/cpu_if_pkg.sv \
		$(RTL_DIR)/package/cpu_id_pkg.sv \
		$(RTL_DIR)/core/decoder.sv $(RTL_DIR)/core/cpu_pair_decode.sv \
		tests/tb_pair_decode.sv
	/tmp/mycpu_pair_decode_obj/Vtb_pair_decode

ooo_smoke:
	@python3 regression/scripts/run_regression.py --profile smoke

perf_baseline:
	@python3 regression/scripts/run_regression.py --profile performance

yosys_core:
	@test -f fpga_build/yosys_core.ys || (echo "fpga_build/yosys_core.ys not present on this branch; skipping yosys_core" && exit 0)
	@mkdir -p fpga_build/reports
	sv2v --top=myCPU --write=fpga_build/reports/myCPU_sv2v.v -DSYNTHESIS \
		-I$(RTL_DIR)/core $(YOSYS_SV_SRCS)
	yosys -Q -q -q fpga_build/yosys_core.ys

YOSYS_TOP ?= myCPU
yosys_module:
	@mkdir -p fpga_build/reports
	sv2v --top=$(YOSYS_TOP) \
		--write=fpga_build/reports/$(YOSYS_TOP)_sv2v.v -DSYNTHESIS \
		-I$(RTL_DIR)/core $(YOSYS_SV_SRCS)
	yosys -Q -q -q \
		-p "read_verilog fpga_build/reports/$(YOSYS_TOP)_sv2v.v; \
		hierarchy -check -top $(YOSYS_TOP); \
		synth_xilinx -family xc7 -top $(YOSYS_TOP) -noiopad; \
		tee -o fpga_build/reports/yosys_$(YOSYS_TOP)_stat.rpt stat -tech xilinx; \
		check -noinit"

test_dcache:
	verilator --binary --timing --assert -Wno-fatal -Wno-TIMESCALEMOD \
		--top-module tb_dcache --Mdir /tmp/mycpu_dcache_obj \
		$(RTL_DIR)/core/dcache.sv $(RTL_DIR)/ram/BRAM.sv \
		$(RTL_DIR)/soc/dram_backend.sv tests/tb_dcache.sv
	/tmp/mycpu_dcache_obj/Vtb_dcache
	verilator --binary --timing --assert -Wno-fatal -Wno-TIMESCALEMOD \
		--top-module tb_mem_stage_dcache --Mdir /tmp/mycpu_mem_dcache_obj \
		$(RTL_DIR)/package/cpu_ex_pkg.sv $(RTL_DIR)/package/cpu_mem_pkg.sv \
		$(RTL_DIR)/core/dcache.sv $(RTL_DIR)/core/mem_stage.sv \
		$(RTL_DIR)/ram/BRAM.sv $(RTL_DIR)/soc/dram_backend.sv \
		tests/tb_mem_stage_dcache.sv
	/tmp/mycpu_mem_dcache_obj/Vtb_mem_stage_dcache

all: build run

prepare_tests:
	@echo "-------------------------------------------------------"
	@echo "=> [0/2] Preparing C test files..."
	@echo "-------------------------------------------------------"
	@cd tests && bash build_c_tests.sh
	@cd tests && python3 convert_all.py

build: prepare_tests $(SIM_EXEC)

sim: $(SIM_EXEC)

$(SIM_EXEC): $(V_RTL_DEPS) $(C_SRC) $(C_HEADERS)
	@echo "-------------------------------------------------------"
	@echo "=> [1/2] Building Verilator simulation model..."
	@echo "-------------------------------------------------------"
	verilator $(VFLAGS) $(V_PKG_FILES) $(V_TOP_FILE) $(V_EXTRA_FILES) $(C_SRC) -CFLAGS "$(CFLAGS)" -LDFLAGS "$(LDFLAGS)"

run: build $(SIM_EXEC)
	@echo "-------------------------------------------------------"
	@echo "=> [2/2] Running difftest for $(TEST)..."
	@echo "-------------------------------------------------------"
	./$(SIM_EXEC) $(ELF_FILE) +hex_file=$(HEX_FILE) +dram_file=$(DRAM_HEX_FILE) $(DIFF_ARG) +ecall_exit

rtthread_coremark_build:
	$(MAKE) -C $(RTTHREAD_BSP_DIR) RTTHREAD_APP=coremark \
		RTTHREAD_COREMARK_AUTORUN=0 \
		RTTHREAD_COREMARK_ITERATIONS=$(RTTHREAD_COREMARK_ITERATIONS) \
		MYCPU_CPU_FREQ_HZ=$(MYCPU_CPU_FREQ_HZ) \
		build

rtthread_coremark_run: sim
	$(MAKE) -C $(RTTHREAD_BSP_DIR) RTTHREAD_APP=coremark \
		RTTHREAD_COREMARK_AUTORUN=1 \
		RTTHREAD_COREMARK_ITERATIONS=$(RTTHREAD_COREMARK_RUN_ITERATIONS) \
		MYCPU_CPU_FREQ_HZ=$(MYCPU_CPU_FREQ_HZ) \
		build
	@mkdir -p $(RTTHREAD_COREMARK_REPORT_DIR)
	@echo "-------------------------------------------------------"
	@echo "=> [RT-Thread CoreMark] Running autorun smoke image..."
	@echo "-------------------------------------------------------"
	@TS=$$(date +%Y%m%d_%H%M%S); \
	LOG="$(RTTHREAD_COREMARK_REPORT_DIR)/rtthread_coremark_$${TS}.log"; \
	REPORT="$(RTTHREAD_COREMARK_REPORT_DIR)/rtthread_coremark_$${TS}.summary.txt"; \
	set -o pipefail; \
	./$(SIM_EXEC) $(RTTHREAD_COREMARK_ELF) \
		+hex_file=$(RTTHREAD_COREMARK_IROM_HEX) \
		+dram_file=$(RTTHREAD_COREMARK_DRAM_HEX) \
		+no_difftest \
		+quiet_commit \
		+quiet_uart_mmio \
		+ignore_x31_fail \
		+rtthread_coremark_exit \
		+no_wave \
		+max_cycles=$(RTTHREAD_COREMARK_MAX_CYCLES) 2>&1 | tee "$$LOG"; \
	RUN_RESULT=$$?; \
	START_MARK=$$(grep -c "BRIDGE-WR-LED-REAL.*wdata=0xc0de0000" "$$LOG" || true); \
	PASS_MARK=$$(grep -c "BRIDGE-WR-LED-REAL.*wdata=0xc0de0001" "$$LOG" || true); \
	BAD_MARKS=$$(grep -c "BRIDGE-WR-LED-REAL.*wdata=0xbad0" "$$LOG" || true); \
	VALID_TEXT=$$(grep -c "Correct operation validated" "$$LOG" || true); \
	CRC_VALID=$$(grep -c "\[mycpu-coremark\].*crc_valid=1" "$$LOG" || true); \
	CRC_ERROR=$$(grep -c "\[mycpu-coremark\].*crc_error=1" "$$LOG" || true); \
	if [ "$$VALID_TEXT" -ge 1 ] || [ "$$PASS_MARK" -ge 1 ]; then VALID_OK=1; else VALID_OK=0; fi; \
	if [ "$$CRC_VALID" -ge 1 ] && [ "$$CRC_ERROR" -eq 0 ]; then CRC_OK=1; else CRC_OK=0; fi; \
	TRAP_FLUSH=$$(grep -Eo "trap_flush=[0-9]+" "$$LOG" | tail -1 | cut -d= -f2); \
	TRAP_FLUSH=$${TRAP_FLUSH:-0}; \
	{ \
		echo "RT-Thread CoreMark summary"; \
		echo "Log          : $$LOG"; \
		echo "Exit code    : $$RUN_RESULT"; \
		echo "Iterations   : $(RTTHREAD_COREMARK_RUN_ITERATIONS)"; \
		echo "Start marker : $$START_MARK"; \
		echo "Pass marker  : $$PASS_MARK"; \
		echo "Bad markers  : $$BAD_MARKS"; \
		echo "Validation   : $$VALID_TEXT"; \
		echo "Validation OK: $$VALID_OK"; \
		echo "CRC Valid    : $$CRC_VALID"; \
		echo "CRC Error    : $$CRC_ERROR"; \
		echo "CRC OK       : $$CRC_OK"; \
		echo "Timer traps  : $$TRAP_FLUSH"; \
		if [ "$$RUN_RESULT" -eq 0 ] && [ "$$START_MARK" -ge 1 ] && [ "$$PASS_MARK" -ge 1 ] && [ "$$BAD_MARKS" -eq 0 ] && [ "$$VALID_OK" -eq 1 ] && [ "$$CRC_OK" -eq 1 ] && [ "$$TRAP_FLUSH" -gt 0 ]; then \
			echo "RESULT       : PASSED"; \
		else \
			echo "RESULT       : FAILED"; \
		fi; \
	} > "$$REPORT"; \
	echo "-------------------------------------------------------"; \
	echo "=> RT-Thread CoreMark report: $$REPORT"; \
	echo "-------------------------------------------------------"; \
	if grep -q "RESULT       : PASSED" "$$REPORT"; then exit 0; else exit 1; fi

rtthread_coremark_shell_run: sim
	$(MAKE) -C $(RTTHREAD_BSP_DIR) RTTHREAD_APP=coremark \
		RTTHREAD_COREMARK_AUTORUN=0 \
		RTTHREAD_COREMARK_ITERATIONS=$(RTTHREAD_COREMARK_RUN_ITERATIONS) \
		RTTHREAD_COREMARK_TICKS_PER_SECOND=1 \
		MYCPU_CPU_FREQ_HZ=$(MYCPU_CPU_FREQ_HZ) \
		build
	@mkdir -p $(RTTHREAD_COREMARK_REPORT_DIR)
	@echo "-------------------------------------------------------"
	@echo "=> [RT-Thread CoreMark] Running shell command injection image..."
	@echo "-------------------------------------------------------"
	@TS=$$(date +%Y%m%d_%H%M%S); \
	LOG="$(RTTHREAD_COREMARK_REPORT_DIR)/rtthread_coremark_shell_$${TS}.log"; \
	REPORT="$(RTTHREAD_COREMARK_REPORT_DIR)/rtthread_coremark_shell_$${TS}.summary.txt"; \
	set -o pipefail; \
	./$(SIM_EXEC) $(RTTHREAD_COREMARK_ELF) \
		+hex_file=$(RTTHREAD_COREMARK_IROM_HEX) \
		+dram_file=$(RTTHREAD_COREMARK_DRAM_HEX) \
		+no_difftest \
		+quiet_commit \
		+quiet_uart_mmio \
		+ignore_x31_fail \
		+rtthread_coremark_exit \
		+uart_command=$(RTTHREAD_UART_COMMAND) \
		+no_wave \
		+max_cycles=$(RTTHREAD_COREMARK_MAX_CYCLES) 2>&1 | tee "$$LOG"; \
	RUN_RESULT=$$?; \
	READY_TEXT=$$(grep -c "RT-Thread CoreMark shell ready" "$$LOG" || true); \
	UART_INJECT=$$(grep -c "\[UART-INJECT\]" "$$LOG" || true); \
	PASS_MARK=$$(grep -c "BRIDGE-WR-LED-REAL.*wdata=0xc0de0001" "$$LOG" || true); \
	BAD_MARKS=$$(grep -c "BRIDGE-WR-LED-REAL.*wdata=0xbad0" "$$LOG" || true); \
	VALID_TEXT=$$(grep -c "Correct operation validated" "$$LOG" || true); \
	CRC_VALID=$$(grep -c "\[mycpu-coremark\].*crc_valid=1" "$$LOG" || true); \
	CRC_ERROR=$$(grep -c "\[mycpu-coremark\].*crc_error=1" "$$LOG" || true); \
	if [ "$$VALID_TEXT" -ge 1 ] || [ "$$PASS_MARK" -ge 1 ]; then VALID_OK=1; else VALID_OK=0; fi; \
	if [ "$$CRC_VALID" -ge 1 ] && [ "$$CRC_ERROR" -eq 0 ]; then CRC_OK=1; else CRC_OK=0; fi; \
	{ \
		echo "RT-Thread CoreMark shell summary"; \
		echo "Log          : $$LOG"; \
		echo "Exit code    : $$RUN_RESULT"; \
		echo "Command      : $(RTTHREAD_UART_COMMAND)"; \
		echo "Ready text   : $$READY_TEXT"; \
		echo "UART inject  : $$UART_INJECT"; \
		echo "Pass marker  : $$PASS_MARK"; \
		echo "Bad markers  : $$BAD_MARKS"; \
		echo "Validation   : $$VALID_TEXT"; \
		echo "Validation OK: $$VALID_OK"; \
		echo "CRC Valid    : $$CRC_VALID"; \
		echo "CRC Error    : $$CRC_ERROR"; \
		echo "CRC OK       : $$CRC_OK"; \
		if [ "$$RUN_RESULT" -eq 0 ] && [ "$$READY_TEXT" -ge 1 ] && [ "$$UART_INJECT" -ge 1 ] && [ "$$PASS_MARK" -ge 1 ] && [ "$$BAD_MARKS" -eq 0 ] && [ "$$VALID_OK" -eq 1 ] && [ "$$CRC_OK" -eq 1 ]; then \
			echo "RESULT       : PASSED"; \
		else \
			echo "RESULT       : FAILED"; \
		fi; \
	} > "$$REPORT"; \
	echo "-------------------------------------------------------"; \
	echo "=> RT-Thread CoreMark shell report: $$REPORT"; \
	echo "-------------------------------------------------------"; \
	if grep -q "RESULT       : PASSED" "$$REPORT"; then exit 0; else exit 1; fi

rtthread_coremark_coe: rtthread_coremark_build
	@mkdir -p $(RTTHREAD_COREMARK_IMAGE_DIR)
	@rm -f $(RTTHREAD_COREMARK_IMAGE_DIR)/rtthread_coremark_uart*.irom.hex \
		$(RTTHREAD_COREMARK_IMAGE_DIR)/rtthread_coremark_uart*.dram.hex \
		$(RTTHREAD_COREMARK_IMAGE_DIR)/rtthread_coremark_uart*.irom.coe \
		$(RTTHREAD_COREMARK_IMAGE_DIR)/rtthread_coremark_uart*.dram.coe \
		$(RTTHREAD_COREMARK_IMAGE_DIR)/rtthread_coremark_uart*.manifest.txt
	@cp $(RTTHREAD_COREMARK_IROM_HEX) $(RTTHREAD_COREMARK_FPGA_IROM_HEX)
	@cp $(RTTHREAD_COREMARK_DRAM_HEX) $(RTTHREAD_COREMARK_FPGA_DRAM_HEX)
	python3 tools/hex_to_coe.py $(RTTHREAD_COREMARK_IROM_HEX) $(RTTHREAD_COREMARK_IROM_COE) --depth 16384
	python3 tools/hex_to_coe.py $(RTTHREAD_COREMARK_DRAM_HEX) $(RTTHREAD_COREMARK_DRAM_COE) --depth 65536
	@IROM_WORDS=$$(grep -cv '^[[:space:]]*$$' $(RTTHREAD_COREMARK_IROM_HEX)); \
	DRAM_WORDS=$$(grep -cv '^[[:space:]]*$$' $(RTTHREAD_COREMARK_DRAM_HEX)); \
	{ \
		echo "image=rtthread_coremark"; \
		echo "elf=$(RTTHREAD_COREMARK_ELF)"; \
		echo "irom_hex=$(RTTHREAD_COREMARK_FPGA_IROM_HEX)"; \
		echo "dram_hex=$(RTTHREAD_COREMARK_FPGA_DRAM_HEX)"; \
		echo "irom_coe=$(RTTHREAD_COREMARK_IROM_COE)"; \
		echo "dram_coe=$(RTTHREAD_COREMARK_DRAM_COE)"; \
		echo "cpu_freq_hz=$(MYCPU_CPU_FREQ_HZ)"; \
		echo "uart_baud=rtl_define_only"; \
		echo "coremark_iterations=$(RTTHREAD_COREMARK_ITERATIONS)"; \
		echo "coremark_autorun=0"; \
		echo "irom_words=$$IROM_WORDS/16384"; \
		echo "dram_words=$$DRAM_WORDS/65536"; \
		echo "fpga_console=cpu_uart_default"; \
		echo "fpga_top_define=CPU_UART_CONSOLE"; \
		echo "reset_pc=0x80000000"; \
	} > $(RTTHREAD_COREMARK_MANIFEST)
	@cat $(RTTHREAD_COREMARK_MANIFEST)

rtthread_coremark_clean:
	$(MAKE) -C $(RTTHREAD_BSP_DIR) clean
	rm -rf $(RTTHREAD_COREMARK_IMAGE_DIR)

rtthread_coremark_fpga_check_static: rtthread_coremark_coe
	python3 $(RTTHREAD_FPGA_CHECK) \
		--project $(RTTHREAD_VIVADO_PROJECT) \
		--setup-tcl $(RTTHREAD_FPGA_TCL) \
		--irom-xci $(RTTHREAD_VIVADO_IROM_XCI) \
		--bram-xci $(RTTHREAD_VIVADO_BRAM_XCI) \
		--manifest $(RTTHREAD_COREMARK_MANIFEST) \
		--top-rtl rtl/soc/top.sv \
		--rtconfig $(RTTHREAD_RTCONFIG) \
		--bsp-makefile $(RTTHREAD_BSP_MAKEFILE) \
		--linker-script $(RTTHREAD_LINKER_SCRIPT) \
		--board-c $(RTTHREAD_BOARD_C) \
		--tick-c $(RTTHREAD_TICK_C) \
		--startup-s $(RTTHREAD_STARTUP_S) \
		--trap-entry-s $(RTTHREAD_TRAP_ENTRY_S) \
		--uart-console-c $(RTTHREAD_UART_CONSOLE_C) \
		--coremark-app-c $(RTTHREAD_COREMARK_APP_C) \
		--expected-cpu-freq $(MYCPU_CPU_FREQ_HZ) \
		--expected-uart-baud $(RTTHREAD_UART_BAUD) \
		--irom-hex $(RTTHREAD_COREMARK_IROM_HEX) \
		--dram-hex $(RTTHREAD_COREMARK_DRAM_HEX) \
		--fpga-irom-hex $(RTTHREAD_COREMARK_FPGA_IROM_HEX) \
		--fpga-dram-hex $(RTTHREAD_COREMARK_FPGA_DRAM_HEX) \
		--skip-util

rtthread_coremark_fpga_check: rtthread_coremark_coe
	python3 $(RTTHREAD_FPGA_CHECK) \
		--project $(RTTHREAD_VIVADO_PROJECT) \
		--setup-tcl $(RTTHREAD_FPGA_TCL) \
		--irom-xci $(RTTHREAD_VIVADO_IROM_XCI) \
		--bram-xci $(RTTHREAD_VIVADO_BRAM_XCI) \
		--manifest $(RTTHREAD_COREMARK_MANIFEST) \
		--top-rtl rtl/soc/top.sv \
		--util-report $(RTTHREAD_VIVADO_UTIL_RPT) \
		--timing-report $(RTTHREAD_VIVADO_TIMING_RPT) \
		--clock-report $(RTTHREAD_VIVADO_CLOCK_RPT) \
		--rtconfig $(RTTHREAD_RTCONFIG) \
		--bsp-makefile $(RTTHREAD_BSP_MAKEFILE) \
		--linker-script $(RTTHREAD_LINKER_SCRIPT) \
		--board-c $(RTTHREAD_BOARD_C) \
		--tick-c $(RTTHREAD_TICK_C) \
		--startup-s $(RTTHREAD_STARTUP_S) \
		--trap-entry-s $(RTTHREAD_TRAP_ENTRY_S) \
		--uart-console-c $(RTTHREAD_UART_CONSOLE_C) \
		--coremark-app-c $(RTTHREAD_COREMARK_APP_C) \
		--expected-cpu-freq $(MYCPU_CPU_FREQ_HZ) \
		--expected-uart-baud $(RTTHREAD_UART_BAUD) \
		--irom-hex $(RTTHREAD_COREMARK_IROM_HEX) \
		--dram-hex $(RTTHREAD_COREMARK_DRAM_HEX) \
		--fpga-irom-hex $(RTTHREAD_COREMARK_FPGA_IROM_HEX) \
		--fpga-dram-hex $(RTTHREAD_COREMARK_FPGA_DRAM_HEX)

rtthread_coremark_fpga_setup: rtthread_coremark_coe
	$(VIVADO_BATCH) -mode batch -source $(RTTHREAD_FPGA_TCL) -tclargs $(RTTHREAD_UART_BAUD)
	python3 $(RTTHREAD_FPGA_CHECK) \
		--project $(RTTHREAD_VIVADO_PROJECT) \
		--setup-tcl $(RTTHREAD_FPGA_TCL) \
		--irom-xci $(RTTHREAD_VIVADO_IROM_XCI) \
		--bram-xci $(RTTHREAD_VIVADO_BRAM_XCI) \
		--manifest $(RTTHREAD_COREMARK_MANIFEST) \
		--top-rtl rtl/soc/top.sv \
		--rtconfig $(RTTHREAD_RTCONFIG) \
		--bsp-makefile $(RTTHREAD_BSP_MAKEFILE) \
		--linker-script $(RTTHREAD_LINKER_SCRIPT) \
		--board-c $(RTTHREAD_BOARD_C) \
		--tick-c $(RTTHREAD_TICK_C) \
		--startup-s $(RTTHREAD_STARTUP_S) \
		--trap-entry-s $(RTTHREAD_TRAP_ENTRY_S) \
		--uart-console-c $(RTTHREAD_UART_CONSOLE_C) \
		--coremark-app-c $(RTTHREAD_COREMARK_APP_C) \
		--expected-cpu-freq $(MYCPU_CPU_FREQ_HZ) \
		--expected-uart-baud $(RTTHREAD_UART_BAUD) \
		--irom-hex $(RTTHREAD_COREMARK_IROM_HEX) \
		--dram-hex $(RTTHREAD_COREMARK_DRAM_HEX) \
		--fpga-irom-hex $(RTTHREAD_COREMARK_FPGA_IROM_HEX) \
		--fpga-dram-hex $(RTTHREAD_COREMARK_FPGA_DRAM_HEX) \
		--skip-util

run_all:
	@python3 regression/scripts/run_regression.py --profile run_all

run_rv32ui:
	@python3 regression/scripts/run_regression.py --profile rv32ui

import_rv32ui:
	@python3 tests/import_rv32ui.py
	@$(MAKE) run_rv32ui

run_csr:
	@python3 regression/scripts/run_regression.py --profile csr

# Canonical full profile; the other public targets are profile aliases above.
regression:
	@python3 regression/scripts/run_regression.py --profile full

# CoreMark correctness adapter.  It is separately runnable and disabled in the
# default regression configuration because its fixed-iteration run may be long.
regression_coremark:
	@python3 regression/scripts/run_coremark.py $(if $(filter 1,$(COREMARK_DIFFTEST)),--difftest,)

# Debug-only CoreMark entry: enable Spike and stop at the first mismatch.
# The normal regression_coremark target remains RTL-only unless explicitly
# invoked with COREMARK_DIFFTEST=1.
regression_coremark_difftest:
	@python3 regression/scripts/run_coremark.py --difftest

clean_csr:
	@$(MAKE) -C csr_test clean

prepare_dataset:
	@echo "-------------------------------------------------------"
	@echo "=> [DATASET 0/2] Preparing official dataset image..."
	@echo "-------------------------------------------------------"
	@test -f $(DATASET_IROM_COE) || (echo "Missing $(DATASET_IROM_COE)" && exit 1)
	@test -f $(DATASET_DRAM_COE) || (echo "Missing $(DATASET_DRAM_COE)" && exit 1)
	@test -f $(DATASET_PREPARE)  || (echo "Missing $(DATASET_PREPARE)" && exit 1)
	@cd $(DATASET_DIR) && python3 ./$(notdir $(DATASET_PREPARE))

run_core_diff: sim prepare_dataset
	@mkdir -p $(DATASET_REPORT_DIR)
	@python3 $(DATASET_REPORT_PRUNE) $(DATASET_REPORT_DIR) --keep $(DATASET_REPORT_KEEP)
	@TS=$$(date +%Y%m%d_%H%M%S); \
	LOG="$(DATASET_REPORT_DIR)/run_core_diff_$${TS}.log"; \
	REPORT="$(DATASET_REPORT_DIR)/run_core_diff_$${TS}.summary.txt"; \
	START_TIME=$$(date +%s); \
	echo "-------------------------------------------------------"; \
	echo "=> [DATASET CORE DIFF] Running official dataset with Spike difftest..."; \
	echo "-------------------------------------------------------"; \
	echo "MODE              = core_diff"; \
	echo "SPIKE_DIFF        = enabled"; \
	echo "DATASET_FLAT_MMIO = enabled"; \
	echo "MAX_CYCLES        = $(DATASET_MAX_CYCLES)"; \
	echo "PROGRESS_INTERVAL = $(DATASET_PROGRESS_INTERVAL)"; \
	echo "HISTORY_SIZE      = $(DATASET_HISTORY_SIZE)"; \
	echo "LOG               = $$LOG"; \
	echo "REPORT            = $$REPORT"; \
	echo "-------------------------------------------------------"; \
	set -o pipefail; \
	./$(SIM_EXEC) $(DATASET_ELF) \
		+hex_file=$(DATASET_IROM_HEX) \
		+dram_file=$(DATASET_DRAM_HEX) \
		+dataset_mode \
		+dataset_patch_jal \
		+dataset_flat_mmio \
		+v2_mode \
		+v2_flat_mmio \
		+quiet_commit \
		+no_wave \
		+max_cycles=$(DATASET_MAX_CYCLES) \
		+progress_interval=$(DATASET_PROGRESS_INTERVAL) \
		+history_size=$(DATASET_HISTORY_SIZE) \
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
		echo "Max cycles        : $(DATASET_MAX_CYCLES)"; \
		echo "Progress interval : $(DATASET_PROGRESS_INTERVAL)"; \
		echo "History size      : $(DATASET_HISTORY_SIZE)"; \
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
	echo ""; \
	echo "-------------------------------------------------------"; \
	echo "=> Dataset core diff finished."; \
	echo "=> Log    : $$LOG"; \
	echo "=> Report : $$REPORT"; \
	echo "-------------------------------------------------------"; \
	python3 $(DATASET_REPORT_PRUNE) $(DATASET_REPORT_DIR) --keep $(DATASET_REPORT_KEEP) || true; \
	exit $$RUN_RESULT

run_dataset: sim prepare_dataset
	@mkdir -p $(DATASET_REPORT_DIR)
	@python3 $(DATASET_REPORT_PRUNE) $(DATASET_REPORT_DIR) --keep $(DATASET_REPORT_KEEP)
	@TS=$$(date +%Y%m%d_%H%M%S); \
	LOG="$(DATASET_REPORT_DIR)/run_dataset_$${TS}.log"; \
	REPORT="$(DATASET_REPORT_DIR)/run_dataset_$${TS}.summary.txt"; \
	START_TIME=$$(date +%s); \
	echo "-------------------------------------------------------"; \
	echo "=> [DATASET BOARD TRACE] Running official dataset with real MMIO..."; \
	echo "-------------------------------------------------------"; \
	echo "MODE              = dataset"; \
	echo "SPIKE_DIFF        = disabled"; \
	echo "DATASET_FLAT_MMIO = disabled"; \
	echo "REAL_MMIO         = enabled"; \
	echo "MAX_CYCLES        = $(DATASET_MAX_CYCLES)"; \
	echo "PROGRESS_INTERVAL = $(DATASET_PROGRESS_INTERVAL)"; \
	echo "HISTORY_SIZE      = $(DATASET_HISTORY_SIZE)"; \
	echo "LOG               = $$LOG"; \
	echo "REPORT            = $$REPORT"; \
	echo "-------------------------------------------------------"; \
	set -o pipefail; \
	./$(SIM_EXEC) $(DATASET_ELF) \
		+hex_file=$(DATASET_IROM_HEX) \
		+dram_file=$(DATASET_DRAM_HEX) \
		+dataset_mode \
		+dataset_patch_jal \
		+v2_mode \
		+no_difftest \
		+quiet_commit \
		+no_wave \
		+max_cycles=$(DATASET_MAX_CYCLES) \
		+progress_interval=$(DATASET_PROGRESS_INTERVAL) \
		+history_size=$(DATASET_HISTORY_SIZE) \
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
		echo "Max cycles        : $(DATASET_MAX_CYCLES)"; \
		echo "Progress interval : $(DATASET_PROGRESS_INTERVAL)"; \
		echo "History size      : $(DATASET_HISTORY_SIZE)"; \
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
		echo "MMIO-WR total      : $$(grep -F -c -e '[MMIO-WR]' -e '[BRIDGE-WR-MMIO' -e '[BRIDGE-WR-LED' -e '[BRIDGE-WR-SEG' -e '[BRIDGE-WR-CNT' "$$LOG" || true)"; \
		echo "MMIO-RD total      : $$(grep -F -c -e '[MMIO-RD]' -e '[BRIDGE-RD-MMIO' -e '[BRIDGE-RD-CNT' "$$LOG" || true)"; \
		echo "LED writes         : $$(grep -F -c -e '[BRIDGE-WR-LED' -e 'addr=0x80200040' "$$LOG" || true)"; \
		echo "SEG writes         : $$(grep -F -c -e '[BRIDGE-WR-SEG' -e 'addr=0x80200020' "$$LOG" || true)"; \
		echo "CNT writes         : $$(grep -F -c -e '[BRIDGE-WR-CNT' -e 'addr=0x80200050' "$$LOG" || true)"; \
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
	echo ""; \
	echo "-------------------------------------------------------"; \
	echo "=> Dataset board trace finished."; \
	echo "=> Log    : $$LOG"; \
	echo "=> Report : $$REPORT"; \
	echo "-------------------------------------------------------"; \
	python3 $(DATASET_REPORT_PRUNE) $(DATASET_REPORT_DIR) --keep $(DATASET_REPORT_KEEP) || true; \
	exit $$RUN_RESULT

clean:
	@echo "=> Cleaning common generated files..."
	rm -rf $(OBJ_DIR)
	rm -f wave.vcd
	rm -f dcache_tb.vvp
	rm -f mem_dcache_tb.vvp
	rm -f tests/logs/*
	rm -f tests/hex/*.hex
	rm -f tests/hex_ram/*.hex
	rm -f tests/vcd/*.vcd
	$(MAKE) clean_reports

clean_reports:
	@echo "=> Cleaning regression report logs..."
	rm -rf $(REGRESSION_REPORT_ROOT)
	rm -rf $(LEGACY_DATASET_REPORT_DIR)

clean_dataset:
	@echo "=> Cleaning dataset generated files and reports..."
	rm -f $(DATASET_IROM_HEX) $(DATASET_DRAM_HEX)
	rm -f $(DATASET_IROM_BIN) $(DATASET_DRAM_BIN)
	rm -f $(DATASET_DIR)/v2_image.S $(DATASET_DIR)/v2_link.ld $(DATASET_DIR)/v2.dump $(DATASET_ELF)
	rm -rf $(DATASET_REPORT_DIR)
	rm -rf $(LEGACY_DATASET_REPORT_DIR)

# Official-v2 compatibility names.  Keep the established dataset targets as
# the implementation so existing scripts and reports continue to work.
run_v2: run_v2_core_diff

run_v2_core_diff: run_core_diff

run_v2_board_trace: run_dataset

clean_v2: clean_dataset
