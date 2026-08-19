# ==============================================================================
# MyCPU Makefile 使用说明
# ==============================================================================
#
# 1. 基础编译与单项仿真
#   make help
#       显示常用目标。
#   make all
#       等价于 make run，默认运行 pipeline 差分测试。
#   make prepare_tests
#       编译 tests/src 下的 C 测试，并生成 IROM/DRAM HEX。
#   make build
#       准备测试镜像并编译 Verilator 仿真器。
#   make sim
#       只编译 Verilator 仿真器，不重新生成普通测试镜像。
#   make run [TEST=pipeline] [DIFFTEST=0|1]
#       运行一个测试；DIFFTEST=1 使用 Spike，DIFFTEST=0 为 RTL-only。
#       示例：make run TEST=branch
#
# 2. 指令与回归测试
#   make run_all [REGRESSION_LIMIT=N]
#       运行全部 C 测试和 RV32UI 测试，生成 regression/reports 报告。
#   make run_rv32ui [REGRESSION_LIMIT=N]
#       只运行已经导入的 rv32ui-p-* 测试。
#   make import_rv32ui
#       导入 RV32UI 镜像后运行 RV32UI 回归。
#   make run_csr
#       运行 csr_test 中的全部 CSR 定向测试。
#   make regression [REGRESSION_LIMIT=N]
#       运行 C、RV32UI 和 CSR 统一回归。
# 3. 官方数据集
#   make prepare_dataset
#       把 coe/test_dataset 中的 COE 转成仿真镜像。
#   make run_core_diff
#       使用 Spike 和 shadow MMIO 运行当前官方数据集核心差分。
#   make run_dataset
#       使用真实板级 MMIO 运行官方数据集，不启用 Spike。
#   make prune_dataset_reports
#       保留最近的官方数据集报告。
#
# 4. RT-Thread / CoreMark
#   make rtthread_nano_build
#       编译 RT-Thread Nano smoke 镜像。
#   make rtthread_nano_run
#       在 Verilator 中运行 RT-Thread Nano smoke 镜像。
#   make rtthread_coremark_build
#       编译 RT-Thread + MSH + CoreMark 镜像。
#   make rtthread_coremark_coe
#       生成 FPGA 使用的 RT-Thread CoreMark COE 文件。
#       默认生成软件 CRC、18000 次迭代的镜像：
#       make rtthread_coremark_coe RTTHREAD_COREMARK_ITERATIONS=18000
#       生成使用 SCRC16 自定义指令的镜像：
#       make rtthread_coremark_coe RTTHREAD_COREMARK_USE_SCRC16=1 RTTHREAD_COREMARK_ITERATIONS=18000
#       上板必须同时使用以下两个文件（每次生成都覆盖同名文件）：
#         IROM BRAM : coe/rtthread_dataset/rtthread_coremark.irom.coe
#         DRAM BRAM : coe/rtthread_dataset/rtthread_coremark.dram.coe
#       生成后检查 coe/rtthread_dataset/rtthread_coremark.manifest.txt，
#       确认 coremark_iterations 和 coremark_scrc16 与本次配置一致。
#       Vivado 中更换 COE 后需重新生成 BRAM IP 输出产物和 bitstream。
#       SCRC16 镜像必须配合包含 SCRC16 指令的最新 CPU RTL 重新综合，
#       不能只更换 COE 而沿用不支持该指令的旧 bitstream。
#   make rtthread_coremark_fpga_help
#       随时显示上述 CoreMark COE 生成和上板说明。
#   make rtthread_coremark_run
#   make rtthread_coremark_shell_run
#       在可交互终端启动 RT-Thread CoreMark MSH；输入命令后按回车。
#       无交互终端可用：
#       make rtthread_coremark_run RTTHREAD_COREMARK_COMMAND=coremark
#       rtthread_coremark_shell_run 是兼容别名。
#   make rtos_import
#       把 RT-Thread smoke 镜像导入 coe/rtthread_dataset。
#   make rtos_core_diff
#       使用 Spike 差分运行 RT-Thread 数据集。
#   make rtos_board_trace
#       使用真实 timer/MMIO 运行 RT-Thread RTL trace。
#
# 5. RTL 模块测试
#   make test_uart_fifo_wrapper     UART 异步 FIFO 收发测试。
#   make test_dcache                DCache 与 MEM 级测试。
#   make test_board_uart_probe      板级 UART 探测模块测试。
#   make test_twin_controller       数字孪生控制器测试。
#   make test_twin_uart_link        数字孪生 UART 链路测试。
#
# 6. 综合检查
#   make yosys_module [YOSYS_TOP=myCPU]
#       使用 Yosys 综合指定模块。
#
# 7. 清理
#   make clean                      清理普通仿真产物和回归报告。
#   make clean_reports              只清理 regression/reports。
#   make clean_csr                  清理 CSR 测试产物。
#   make clean_dataset              清理官方数据集产物。
#   make rtthread_nano_clean
#   make rtthread_coremark_clean    清理 RT-Thread 构建产物。
#   make rtos_clean                 清理导入的 RT-Thread 数据集与报告。
#
# 8. 统计数据汇总（输出到 data/ 目录）
#   make stats                      从现有回归/日志聚合全部性能统计到 data/。
#   make stats_run_all              先跑快速回归套件（c_tests+rv32ui+csr）再聚合到 data/。
#   make clean_data                 清空 data/ 目录。
#
# 9. 裸机 CoreMark 基准测试
#   make coremark_baremetal         构建并运行裸机 CoreMark（RTL-only），
#                                   解析并报告 CoreMark/MHz 与 @350MHz 分数。
#   make coremark_baremetal_build   只构建裸机 CoreMark 镜像。
#   make coremark_baremetal_run     构建并运行（等价 coremark_baremetal）。
#   make clean_coremark             清理 coremark-test/out。
#
# 常用可覆盖参数：
#   TEST=pipeline                    普通单测名称。
#   DIFFTEST=0|1                     是否启用 Spike 差分。
#   REGRESSION_LIMIT=N               每个普通回归测试组最多运行 N 项。
#   RTTHREAD_MAX_CYCLES=N            RT-Thread smoke 最大仿真周期。
#   RTTHREAD_COREMARK_ITERATIONS=N    覆盖 CoreMark 迭代次数；默认 18000，0 表示自动标定。
#   RTTHREAD_COREMARK_USE_SCRC16=0|1  0=官方软件 CRC，1=SCRC16 自定义指令。
#   RTTHREAD_COREMARK_MAX_CYCLES=N    CoreMark 最大仿真周期。
#   DATASET_MAX_CYCLES=N             官方数据集最大仿真周期。
#   COREMARK_ITERATIONS=N            裸机 CoreMark 迭代次数（默认 10）。
#   COREMARK_MAX_CYCLES=N            裸机 CoreMark 最大仿真周期。
#   SIM_CPU_MHZ=N                    性能数据换算频率（默认 350 MHz）。
# CoreMark 计时固定读取 50 MHz time/timeh CSR；调整 clk2 时不要改计时编译宏。
# ==============================================================================

SHELL := /bin/bash

TOP_MODULE = student_top
RTL_DIR    = ./rtl
SIM_DIR    = ./sim
OBJ_DIR    = ./obj_dir
SIM_EXEC   = $(OBJ_DIR)/V$(TOP_MODULE)

TEST ?= pipeline
DIFFTEST ?= 1
SIM_CPU_MHZ ?= 350
SIM_CPU_FREQ_ARG = +cpu_freq_mhz=$(SIM_CPU_MHZ)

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
DATASET_IROM_COE   = $(DATASET_DIR)/irom.coe
DATASET_DRAM_COE   = $(DATASET_DIR)/dram.coe
DATASET_IROM_HEX   = $(DATASET_DIR)/irom.hex
DATASET_DRAM_HEX   = $(DATASET_DIR)/dram.hex
DATASET_IROM_BIN   = $(DATASET_DIR)/irom.bin
DATASET_DRAM_BIN   = $(DATASET_DIR)/dram.bin
DATASET_ELF        = $(DATASET_DIR)/irom.elf
DATASET_PREPARE    = $(DATASET_DIR)/prepare.py

DATASET_MAX_CYCLES ?= 5000000000
DATASET_PROGRESS_INTERVAL ?= 10000000
DATASET_HISTORY_SIZE ?= 200
REGRESSION_REPORT_ROOT ?= regression/reports
DATASET_REPORT_DIR ?= regression/reports/dataset
LEGACY_DATASET_REPORT_DIR = $(DATASET_DIR)/reports
DATASET_REPORT_KEEP ?= 2
DATASET_REPORT_PRUNE = $(SIM_DIR)/prune_dataset_reports.py
COLLECT_STATS_SCRIPT = tools/collect_stats.py
DATA_DIR ?= data
STATS_CATEGORIES ?=

# --- RT-Thread Nano（带操作系统）差分数据集配置 ---
# 由 mycpu_rtthread_nano 工程构建，经 tools/import_rtthread_dataset.py 导入。
RTOS_DATA_DIR       = coe/rtthread_dataset
RTOS_IMPORT_SCRIPT  = tools/import_rtthread_dataset.py
RTOS_ELF            = $(RTOS_DATA_DIR)/nanokernel.elf
RTOS_IROM_HEX       = $(RTOS_DATA_DIR)/nanokernel.irom.hex
RTOS_DRAM_HEX       = $(RTOS_DATA_DIR)/nanokernel.dram.hex
RTOS_IROM_COE       = $(RTOS_DATA_DIR)/nanokernel.coe
RTOS_DRAM_COE       = $(RTOS_DATA_DIR)/nanokernel.dram.coe
RTOS_MANIFEST       = $(RTOS_DATA_DIR)/manifest.txt
RTOS_MAX_CYCLES ?= 3000000000
RTOS_PROGRESS_INTERVAL ?= 10000000
RTOS_REPORT_DIR ?= regression/reports/rtos
RTOS_REPORT_KEEP ?= 3

RTTHREAD_BSP_DIR      = mycpu_rtthread_nano
RTTHREAD_ELF          = $(RTTHREAD_BSP_DIR)/build/rtthread_mycpu.elf
RTTHREAD_IROM_HEX     = $(RTTHREAD_BSP_DIR)/build/rtthread_mycpu.irom.hex
RTTHREAD_DRAM_HEX     = $(RTTHREAD_BSP_DIR)/build/rtthread_mycpu.dram.hex
MYCPU_SIM_DIFFTEST ?= 0
RTTHREAD_MAX_CYCLES ?= 12000000
RTTHREAD_REPORT_DIR ?= regression/reports/rtthread
RTTHREAD_COREMARK_ELF      = $(RTTHREAD_BSP_DIR)/build/rtthread_coremark.elf
RTTHREAD_COREMARK_IROM_HEX = $(RTTHREAD_BSP_DIR)/build/rtthread_coremark.irom.hex
RTTHREAD_COREMARK_DRAM_HEX = $(RTTHREAD_BSP_DIR)/build/rtthread_coremark.dram.hex
# 留空时使用 RT-Thread 子工程中的默认值；仅在命令行明确指定时向下传递。
RTTHREAD_COREMARK_ITERATIONS ?=
RTTHREAD_COREMARK_ITERATIONS_ARG = $(if $(strip $(RTTHREAD_COREMARK_ITERATIONS)),RTTHREAD_COREMARK_ITERATIONS=$(RTTHREAD_COREMARK_ITERATIONS),)
RTTHREAD_COREMARK_USE_SCRC16 ?= 0
RTTHREAD_COREMARK_MAX_CYCLES ?= 5000000000
RTTHREAD_COREMARK_COMMAND ?=
RTTHREAD_OPT_FLAGS ?= -O2
RTTHREAD_COREMARK_IMAGE_DIR = coe/rtthread_dataset
RTTHREAD_COREMARK_IROM_COE = $(RTTHREAD_COREMARK_IMAGE_DIR)/rtthread_coremark.irom.coe
RTTHREAD_COREMARK_DRAM_COE = $(RTTHREAD_COREMARK_IMAGE_DIR)/rtthread_coremark.dram.coe
RTTHREAD_COREMARK_MANIFEST = $(RTTHREAD_COREMARK_IMAGE_DIR)/rtthread_coremark.manifest.txt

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

C_SRC = $(SIM_DIR)/sim_main.cpp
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

.PHONY: help all build sim run run_case run_all run_rv32ui run_csr clean_csr clean clean_reports prepare_tests import_rv32ui \
        prepare_dataset run_core_diff run_dataset clean_dataset test_dcache regression \
        rtos_import rtos_core_diff rtos_board_trace rtos_clean \
        rtthread_nano_build rtthread_nano_run rtthread_nano_clean \
        rtthread_coremark_build rtthread_coremark_run rtthread_coremark_shell_run rtthread_coremark_coe rtthread_coremark_fpga_help rtthread_coremark_clean \
        test_board_uart_probe test_twin_controller test_twin_uart_link test_uart_fifo_wrapper \
        test_if_frontend test_clint_timer \
        prune_dataset_reports yosys_module stats stats_run_all clean_data collect_stats \
        coremark_baremetal_build coremark_baremetal_run coremark_baremetal coremark_scrc16 clean_coremark

help:
	@echo "Common simulation targets:"
	@echo "  make run [TEST=pipeline] [DIFFTEST=0|1]"
	@echo "  make run_all [REGRESSION_LIMIT=N]"
	@echo "  make run_rv32ui [REGRESSION_LIMIT=N]"
	@echo "  make run_csr"
	@echo "  make regression [REGRESSION_LIMIT=N]"
	@echo "Dataset targets: run_core_diff, run_dataset, clean_dataset"
	@echo "RT-Thread targets: rtthread_nano_run, rtthread_coremark_run, rtthread_coremark_coe"
	@echo "FPGA CoreMark COE guide: make rtthread_coremark_fpga_help"
	@echo "Bare-metal CoreMark: coremark_baremetal, coremark_scrc16"
	@echo "Stats aggregation: stats (see data/), stats_run_all"
	@echo "Hardware tests: test_uart_fifo_wrapper, test_dcache"
	@echo "Core timing tests: test_if_frontend, test_clint_timer"

prune_dataset_reports:
	@mkdir -p $(DATASET_REPORT_DIR)
	@python3 $(DATASET_REPORT_PRUNE) $(DATASET_REPORT_DIR) \
		--keep $(DATASET_REPORT_KEEP)

# ==============================================================================
# Statistics aggregation (data/ directory)
#   make collect_stats             aggregate stats from existing logs into data/
#   make stats                     alias of collect_stats (no rerun)
#   make stats_run_all             run the fast regression suites, then aggregate
#   make clean_data                remove data/
# ==============================================================================
STATS_CATEGORIES_ARG = $(if $(strip $(STATS_CATEGORIES)),--categories $(STATS_CATEGORIES),)

collect_stats:
	@echo "-------------------------------------------------------"
	@echo "=> [STATS] Aggregating performance statistics into $(DATA_DIR)/ ..."
	@echo "-------------------------------------------------------"
	@mkdir -p $(DATA_DIR)
	@python3 $(COLLECT_STATS_SCRIPT) --allow-missing-logs \
		--sim-cpu-mhz $(SIM_CPU_MHZ) $(STATS_CATEGORIES_ARG)

# Aggregate only from logs already produced by prior runs (fast).
stats: collect_stats

# Run the fast deterministic regression suites first, then aggregate.
# Long-running suites (dataset / rtos / coremark) are intentionally NOT
# re-run here; their existing logs under regression/reports are aggregated.
stats_run_all: regression
	@$(MAKE) --no-print-directory collect_stats

clean_data:
	@echo "=> Cleaning data/ statistics directory..."
	rm -rf $(DATA_DIR)

test_board_uart_probe:
	verilator --binary --timing --assert -Wno-fatal -Wno-TIMESCALEMOD \
		--top-module tb_board_uart_probe --Mdir /tmp/mycpu_board_uart_probe_obj \
		$(RTL_DIR)/soc/board_uart_probe.sv tests/tb_board_uart_probe.sv
	/tmp/mycpu_board_uart_probe_obj/Vtb_board_uart_probe

test_twin_controller:
	verilator --binary --timing --assert -Wno-fatal -Wno-TIMESCALEMOD \
		--top-module tb_twin_controller --Mdir /tmp/mycpu_twin_controller_obj \
		$(RTL_DIR)/soc/twin_controller.sv tests/tb_twin_controller.sv
	/tmp/mycpu_twin_controller_obj/Vtb_twin_controller

test_twin_uart_link:
	verilator --binary --timing --assert -Wno-fatal -Wno-TIMESCALEMOD \
		--top-module tb_twin_uart_link --Mdir /tmp/mycpu_twin_uart_link_obj \
		$(RTL_DIR)/soc/uart.sv $(RTL_DIR)/soc/twin_controller.sv tests/tb_twin_uart_link.sv
	/tmp/mycpu_twin_uart_link_obj/Vtb_twin_uart_link

test_uart_fifo_wrapper:
	verilator --binary --timing --assert -Wno-fatal -Wno-TIMESCALEMOD \
		--top-module tb_uart_fifo_wrapper --Mdir /tmp/mycpu_uart_fifo_wrapper_obj \
		$(RTL_DIR)/soc/uart.sv $(RTL_DIR)/soc/uart_fifo_wrapper.sv tests/tb_uart_fifo_wrapper.sv
	/tmp/mycpu_uart_fifo_wrapper_obj/Vtb_uart_fifo_wrapper

test_if_frontend:
	verilator --binary --timing --assert -Wno-fatal -Wno-TIMESCALEMOD \
		--top-module tb_if_id_fifo --Mdir /tmp/mycpu_if_id_fifo_obj \
		$(RTL_DIR)/package/cpu_if_pkg.sv $(RTL_DIR)/core/if_id_reg.sv \
		tests/tb_if_id_fifo.sv
	/tmp/mycpu_if_id_fifo_obj/Vtb_if_id_fifo
	verilator --binary --timing --assert -Wno-fatal -Wno-TIMESCALEMOD \
		--top-module tb_if_stage_l1 --Mdir /tmp/mycpu_if_stage_l1_obj \
		$(RTL_DIR)/package/cpu_if_pkg.sv $(RTL_DIR)/core/if_stage.sv \
		tests/tb_if_stage_l1.sv
	/tmp/mycpu_if_stage_l1_obj/Vtb_if_stage_l1

test_clint_timer:
	verilator --binary --timing --assert -Wno-fatal -Wno-TIMESCALEMOD \
		--top-module tb_clint_timer --Mdir /tmp/mycpu_clint_timer_obj \
		$(RTL_DIR)/soc/clint_timer.sv tests/tb_clint_timer.sv
	/tmp/mycpu_clint_timer_obj/Vtb_clint_timer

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
		$(RTL_DIR)/package/cpu_csr_pkg.sv $(RTL_DIR)/package/cpu_ex_pkg.sv \
		$(RTL_DIR)/package/cpu_mem_pkg.sv \
		$(RTL_DIR)/core/dcache.sv $(RTL_DIR)/core/mem_stage.sv \
		$(RTL_DIR)/ram/BRAM.sv $(RTL_DIR)/soc/dram_backend.sv \
		tests/tb_mem_stage_dcache.sv
	/tmp/mycpu_mem_dcache_obj/Vtb_mem_stage_dcache

all: run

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

run: build
	@$(MAKE) --no-print-directory run_case TEST=$(TEST) DIFFTEST=$(DIFFTEST)

# Internal single-case entry used by the regression runner. Images are prepared
# once by the public batch target instead of being rebuilt for every case.
run_case: sim
	@echo "-------------------------------------------------------"
	@echo "=> [2/2] Running difftest for $(TEST)..."
	@echo "-------------------------------------------------------"
	./$(SIM_EXEC) $(ELF_FILE) +hex_file=$(HEX_FILE) +dram_file=$(DRAM_HEX_FILE) \
		$(SIM_CPU_FREQ_ARG) $(DIFF_ARG) +ecall_exit

rtthread_nano_build:
	$(MAKE) -C $(RTTHREAD_BSP_DIR) RTTHREAD_APP=smoke \
		OPT_FLAGS="$(RTTHREAD_OPT_FLAGS)" \
		MYCPU_SIM_DIFFTEST=$(MYCPU_SIM_DIFFTEST) \
		build

rtthread_nano_run: sim rtthread_nano_build
	@mkdir -p $(RTTHREAD_REPORT_DIR)
	@echo "-------------------------------------------------------"
	@echo "=> [RT-Thread Nano] Running MyCPU smoke image..."
	@echo "-------------------------------------------------------"
	@TS=$$(date +%Y%m%d_%H%M%S); \
	LOG="$(RTTHREAD_REPORT_DIR)/rtthread_nano_$${TS}.log"; \
	REPORT="$(RTTHREAD_REPORT_DIR)/rtthread_nano_$${TS}.summary.txt"; \
	./$(SIM_EXEC) $(RTTHREAD_ELF) \
		+hex_file=$(RTTHREAD_IROM_HEX) \
		+dram_file=$(RTTHREAD_DRAM_HEX) \
		$(SIM_CPU_FREQ_ARG) \
		+no_difftest \
		+quiet_commit \
		+no_wave \
		+max_cycles=$(RTTHREAD_MAX_CYCLES) > "$$LOG" 2>&1; \
	RUN_RESULT=$$?; \
	cat "$$LOG"; \
	START_MARK=$$(grep -c "BRIDGE-WR-LED-REAL.*wdata=0x52540001" "$$LOG" || true); \
	HEAP_MARK=$$(grep -c "BRIDGE-WR-LED-REAL.*wdata=0x48454150" "$$LOG" || true); \
	BAD_MARKS=$$(grep -c "BRIDGE-WR-LED-REAL.*wdata=0xbad0" "$$LOG" || true); \
	PROD_MARKS=$$(grep -Ec "BRIDGE-WR-LED-REAL.*wdata=0xa500000[1-9a-f]" "$$LOG" || true); \
	CONS_MARKS=$$(grep -Ec "BRIDGE-WR-SEG-REAL.*wdata=0x0000000[1-9a-f]" "$$LOG" || true); \
	TRAP_FLUSH=$$(grep -Eo "trap_flush=[0-9]+" "$$LOG" | tail -1 | cut -d= -f2); \
	TRAP_FLUSH=$${TRAP_FLUSH:-0}; \
	{ \
		echo "RT-Thread Nano smoke summary"; \
		echo "Log          : $$LOG"; \
		echo "Exit code    : $$RUN_RESULT"; \
		echo "Start marker : $$START_MARK"; \
		echo "Heap marker  : $$HEAP_MARK"; \
		echo "Bad markers  : $$BAD_MARKS"; \
		echo "Producer LED : $$PROD_MARKS"; \
		echo "Consumer SEG : $$CONS_MARKS"; \
		echo "Timer traps  : $$TRAP_FLUSH"; \
		if [ "$$RUN_RESULT" -eq 0 ] && [ "$$START_MARK" -ge 1 ] && [ "$$HEAP_MARK" -ge 1 ] && [ "$$BAD_MARKS" -eq 0 ] && [ "$$PROD_MARKS" -ge 1 ] && [ "$$CONS_MARKS" -ge 1 ] && [ "$$TRAP_FLUSH" -gt 0 ]; then \
			echo "RESULT       : PASSED"; \
		else \
			echo "RESULT       : FAILED"; \
		fi; \
	} > "$$REPORT"; \
	echo "-------------------------------------------------------"; \
	echo "=> RT-Thread Nano smoke report: $$REPORT"; \
	echo "-------------------------------------------------------"; \
	if grep -q "RESULT       : PASSED" "$$REPORT"; then exit 0; else exit 1; fi

rtthread_nano_clean:
	$(MAKE) -C $(RTTHREAD_BSP_DIR) clean

rtthread_coremark_build:
	$(MAKE) -C $(RTTHREAD_BSP_DIR) RTTHREAD_APP=coremark $(RTTHREAD_COREMARK_ITERATIONS_ARG) \
		RTTHREAD_COREMARK_USE_SCRC16=$(RTTHREAD_COREMARK_USE_SCRC16) \
		OPT_FLAGS="$(RTTHREAD_OPT_FLAGS)" \
		MYCPU_SIM_DIFFTEST=0 \
		build

rtthread_coremark_coe:
	$(MAKE) -C $(RTTHREAD_BSP_DIR) RTTHREAD_APP=coremark $(RTTHREAD_COREMARK_ITERATIONS_ARG) \
		RTTHREAD_COREMARK_USE_SCRC16=$(RTTHREAD_COREMARK_USE_SCRC16) \
		OPT_FLAGS="$(RTTHREAD_OPT_FLAGS)" \
		MYCPU_SIM_DIFFTEST=0 \
		coremark_coe
	@$(MAKE) --no-print-directory rtthread_coremark_fpga_help

rtthread_coremark_fpga_help:
	@echo "-------------------------------------------------------"
	@echo "=> [RT-Thread CoreMark FPGA COE 上板说明]"
	@echo "生成软件 CRC 镜像（默认 18000 次迭代）："
	@echo "  make rtthread_coremark_coe RTTHREAD_COREMARK_ITERATIONS=18000"
	@echo "生成 SCRC16 自定义指令镜像："
	@echo "  make rtthread_coremark_coe RTTHREAD_COREMARK_USE_SCRC16=1 RTTHREAD_COREMARK_ITERATIONS=18000"
	@echo "Vivado 中必须同时配置两块存储器："
	@echo "  IROM BRAM <- $(RTTHREAD_COREMARK_IROM_COE)"
	@echo "  DRAM BRAM <- $(RTTHREAD_COREMARK_DRAM_COE)"
	@echo "在以下文件中核对生成配置："
	@echo "  $(RTTHREAD_COREMARK_MANIFEST)"
	@echo "其中 coremark_iterations 和 coremark_scrc16 必须与本次配置一致。"
	@echo "更换 COE 后，需要重新生成 BRAM IP 输出产物和 bitstream。"
	@echo "SCRC16=1 还必须使用包含 SCRC16 RTL 的新 CPU bitstream。"
	@echo "上板后打开串口终端，输入：coremark"
	@echo "随后按提示输入比赛号（Team ID）并回车。"
	@echo "也可一次输入：coremark --id TEAM_ID"
	@echo "-------------------------------------------------------"

rtthread_coremark_run: sim rtthread_coremark_coe
	@echo "-------------------------------------------------------"
	@echo "=> [RT-Thread CoreMark] Interactive MSH simulation"
	@echo "=> When 'msh >' appears, type: coremark, then enter the Team ID"
	@echo "=> Non-interactive: RTTHREAD_COREMARK_COMMAND='coremark --id SIM_ID'"
	@echo "=> Use Ctrl-C to stop the simulation."
	@echo "-------------------------------------------------------"
	./$(SIM_EXEC) $(RTTHREAD_COREMARK_ELF) \
		+hex_file=$(RTTHREAD_COREMARK_IROM_HEX) \
		+dram_file=$(RTTHREAD_COREMARK_DRAM_HEX) \
		$(SIM_CPU_FREQ_ARG) \
		+no_difftest \
		+uart_console \
		$(if $(strip $(RTTHREAD_COREMARK_COMMAND)),'+uart_command=$(RTTHREAD_COREMARK_COMMAND)',) \
		+rtthread_coremark_exit \
		+quiet_commit \
		+quiet_uart_mmio \
		+no_wave \
		+max_cycles=$(RTTHREAD_COREMARK_MAX_CYCLES)

rtthread_coremark_shell_run: rtthread_coremark_run

rtthread_coremark_clean: rtthread_nano_clean

# ==============================================================================
# Bare-metal CoreMark (own RTL + sim, see coremark-test/)
#   make coremark_baremetal_build        build the bare-metal CoreMark image
#   make coremark_baremetal_run          build + run bare-metal CoreMark (RTL-only)
#   make coremark_baremetal              alias of coremark_baremetal_run
#   make clean_coremark                  remove coremark-test/out
# Build/Run variables (see coremark-test/Makefile):
#   COREMARK_ITERATIONS, COREMARK_MAX_CYCLES, COREMARK_DIFFTEST,
#   COREMARK_USE_SCRC16 (0=official software CRC, 1=custom instruction)
# ==============================================================================
COREMARK_BM_DIR  := coremark-test
COREMARK_USE_SCRC16 ?= 0
COREMARK_BM_VARIANT = $(if $(filter 1,$(COREMARK_USE_SCRC16)),scrc16,software)
COREMARK_BM_OUT  = $(COREMARK_BM_DIR)/$(if $(filter 1,$(COREMARK_USE_SCRC16)),out_scrc16,out)
COREMARK_BM_LOG  = $(COREMARK_BM_OUT)/$(if $(filter 1,$(COREMARK_DIFFTEST)),coremark_difftest.log,coremark_rtl.log)
COREMARK_BM_REPORT_DIR ?= regression/reports/coremark
COREMARK_ITERATIONS ?= 10
COREMARK_MAX_CYCLES ?= 20000000
COREMARK_DIFFTEST_MAKE = $(if $(filter 1,$(COREMARK_DIFFTEST)),,run_rtl)

coremark_baremetal_build:
	@$(MAKE) -C $(COREMARK_BM_DIR) build \
		ITERATIONS=$(COREMARK_ITERATIONS) \
		COREMARK_USE_SCRC16=$(COREMARK_USE_SCRC16)

coremark_baremetal_run:
	@mkdir -p $(COREMARK_BM_OUT)
	@echo "-------------------------------------------------------"
	@echo "=> [BARE-METAL COREMARK] Building + running bare-metal CoreMark..."
	@echo "   ITERATIONS  = $(COREMARK_ITERATIONS)"
	@echo "   MAX_CYCLES  = $(COREMARK_MAX_CYCLES)"
	@echo "   SIM CPU MHz = $(SIM_CPU_MHZ)"
	@echo "   CRC ENGINE  = $(COREMARK_BM_VARIANT)"
	@echo "-------------------------------------------------------"
	@$(MAKE) -C $(COREMARK_BM_DIR) $(COREMARK_DIFFTEST_MAKE) \
		ITERATIONS=$(COREMARK_ITERATIONS) \
		SIM_CPU_MHZ=$(SIM_CPU_MHZ) \
		COREMARK_USE_SCRC16=$(COREMARK_USE_SCRC16) \
		COREMARK_MAX_CYCLES=$(COREMARK_MAX_CYCLES)
	@echo "-------------------------------------------------------"
	@echo "=> [BARE-METAL COREMARK] Finished. Parsing score..."
	@echo "-------------------------------------------------------"
	@mkdir -p $(COREMARK_BM_REPORT_DIR)
	@TS=$$(date +%Y%m%d_%H%M%S); \
	LOG="$(COREMARK_BM_REPORT_DIR)/coremark_baremetal_$(COREMARK_BM_VARIANT)_$${TS}.log"; \
	cp "$(COREMARK_BM_LOG)" "$$LOG"; \
	python3 tools/report_coremark.py "$$LOG" --iterations $(COREMARK_ITERATIONS) \
		--ref-mhz $(SIM_CPU_MHZ)
	@echo "-------------------------------------------------------"
	@echo "=> Bare-metal CoreMark report: $(COREMARK_BM_REPORT_DIR)"
	@echo "   Next: run 'make stats' to fold it into data/."
	@echo "-------------------------------------------------------"

coremark_baremetal: coremark_baremetal_run

coremark_scrc16: COREMARK_USE_SCRC16=1
coremark_scrc16: coremark_baremetal_run

clean_coremark:
	@$(MAKE) -C $(COREMARK_BM_DIR) clean

REGRESSION_LIMIT ?=
REGRESSION_LIMIT_ARG = $(if $(strip $(REGRESSION_LIMIT)),--limit $(REGRESSION_LIMIT),)

run_all: prepare_tests sim
	@python3 regression/scripts/run_regression.py --suites c_tests,rv32ui $(REGRESSION_LIMIT_ARG)

run_rv32ui: prepare_tests sim
	@python3 regression/scripts/run_regression.py --suites rv32ui $(REGRESSION_LIMIT_ARG)

import_rv32ui:
	@python3 tests/import_rv32ui.py
	@$(MAKE) run_rv32ui

run_csr: sim
	@$(MAKE) -C csr_test run_all

# Full maintained regression: C, RV32UI and CSR.
regression: prepare_tests sim
	@python3 regression/scripts/run_regression.py --suites c_tests,rv32ui,csr $(REGRESSION_LIMIT_ARG)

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
		$(SIM_CPU_FREQ_ARG) \
		+dataset_mode \
		+dataset_patch_jal \
		+dataset_flat_mmio \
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
		$(SIM_CPU_FREQ_ARG) \
		+dataset_mode \
		+dataset_patch_jal \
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

rtos_import: rtthread_nano_build
	@echo "=> [RT-OS] Importing RT-Thread Nano images into $(RTOS_DATA_DIR) ..."
	python3 $(RTOS_IMPORT_SCRIPT)

rtos_core_diff: MYCPU_SIM_DIFFTEST=1
rtos_core_diff: sim rtos_import
	@mkdir -p $(RTOS_REPORT_DIR)
	@python3 tools/prune_rtos_reports.py $(RTOS_REPORT_DIR) --keep $(RTOS_REPORT_KEEP) 2>/dev/null || true
	@TS=$$(date +%Y%m%d_%H%M%S); \
	LOG="$(RTOS_REPORT_DIR)/rtos_core_diff_$${TS}.log"; \
	REPORT="$(RTOS_REPORT_DIR)/rtos_core_diff_$${TS}.summary.txt"; \
	echo "-------------------------------------------------------"; \
	echo "=> [RT-OS CORE DIFF] RT-Thread OS core difftest..."; \
	echo "-------------------------------------------------------"; \
	echo "MODE              = rtos_core_diff"; \
	echo "SPIKE_DIFF        = enabled"; \
	echo "OS                = rt-thread-nano (nanokernel)"; \
	echo "MAX_CYCLES        = $(RTOS_MAX_CYCLES)"; \
	echo "-------------------------------------------------------"; \
	set -o pipefail; \
	./$(SIM_EXEC) $(RTOS_ELF) \
		+hex_file=$(RTOS_IROM_HEX) \
		+dram_file=$(RTOS_DRAM_HEX) \
		$(SIM_CPU_FREQ_ARG) \
		+rtos_mode \
		+dataset_flat_mmio \
		+quiet_commit \
		+no_wave \
		+max_cycles=$(RTOS_MAX_CYCLES) \
		+progress_interval=$(RTOS_PROGRESS_INTERVAL) \
		2>&1 | tee "$$LOG"; \
	RUN_RESULT=$$?; \
	{ \
		echo "===================================================="; \
		echo " RT-Thread OS Core Difftest Report"; \
		echo "===================================================="; \
		echo "Date              : $$(date)"; \
		echo "Mode              : rtos_core_diff"; \
		echo "Spike difftest    : enabled"; \
		echo "OS                : rt-thread-nano (nanokernel)"; \
		echo "Exit code         : $$RUN_RESULT"; \
		echo "Max cycles        : $(RTOS_MAX_CYCLES)"; \
		echo "Log file          : $$LOG"; \
		echo ""; \
		echo "------------ Result (banner/tick/LED/SEG) ----------"; \
		echo "Boot banner lines : $$(grep -c -e 'Thread Operating System' -e 'Copyright by rt-thread' "$$LOG" || true)"; \
		echo "Timer MTIMECMP wr : $$(grep -c -e 'BRIDGE-WR' -e 'MTIMECMP' "$$LOG" || true)"; \
		echo "Producer LED 0xa5 : $$(grep -c '0xa500000' "$$LOG" || true)"; \
		echo "SEG writes        : $$(grep -c '0x80200020' "$$LOG" || true)"; \
		echo "Bad markers       : $$(grep -c -e '0xbad0' -e '0xBAD0' "$$LOG" || true)"; \
		echo "SPIKE mismatch    : $$(grep -c -e 'Difftest Error' -e 'mismatch' "$$LOG" || true)"; \
		echo ""; \
		echo "---------------- Final 60 Lines --------------------"; \
		tail -60 "$$LOG" || true; \
		echo "===================================================="; \
	} > "$$REPORT"; \
	echo "=> RT-OS core diff finished. Report: $$REPORT"; \
	exit 0

rtos_board_trace: MYCPU_SIM_DIFFTEST=0
rtos_board_trace: sim rtos_import
	@mkdir -p $(RTOS_REPORT_DIR)
	@python3 tools/prune_rtos_reports.py $(RTOS_REPORT_DIR) --keep $(RTOS_REPORT_KEEP) 2>/dev/null || true
	@TS=$$(date +%Y%m%d_%H%M%S); \
	LOG="$(RTOS_REPORT_DIR)/rtos_board_trace_$${TS}.log"; \
	REPORT="$(RTOS_REPORT_DIR)/rtos_board_trace_$${TS}.summary.txt"; \
	echo "-------------------------------------------------------"; \
	echo "=> [RT-OS BOARD TRACE] RT-Thread OS real-MMIO trace..."; \
	echo "-------------------------------------------------------"; \
	echo "MODE              = rtos_board_trace"; \
	echo "SPIKE_DIFF        = disabled"; \
	echo "REAL_MMIO         = enabled"; \
	echo "OS                = rt-thread-nano (nanokernel)"; \
	echo "MAX_CYCLES        = $(RTOS_MAX_CYCLES)"; \
	echo "-------------------------------------------------------"; \
	set -o pipefail; \
	./$(SIM_EXEC) $(RTOS_ELF) \
		+hex_file=$(RTOS_IROM_HEX) \
		+dram_file=$(RTOS_DRAM_HEX) \
		$(SIM_CPU_FREQ_ARG) \
		+rtos_mode \
		+no_difftest \
		+quiet_commit \
		+no_wave \
		+max_cycles=$(RTOS_MAX_CYCLES) \
		+progress_interval=$(RTOS_PROGRESS_INTERVAL) \
		2>&1 | tee "$$LOG"; \
	RUN_RESULT=$$?; \
	{ \
		echo "===================================================="; \
		echo " RT-Thread OS Board MMIO Trace Report"; \
		echo "===================================================="; \
		echo "Date              : $$(date)"; \
		echo "Mode              : rtos_board_trace"; \
		echo "Spike difftest    : disabled"; \
		echo "Real MMIO         : enabled"; \
		echo "Exit code         : $$RUN_RESULT"; \
		echo "Max cycles        : $(RTOS_MAX_CYCLES)"; \
		echo "Log file          : $$LOG"; \
		echo ""; \
		echo "-------------- Board-MMIO Results ----------------"; \
		echo "UART banner bytes : $$(grep -c 'addr=0x80200060' "$$LOG" || true)"; \
		echo "Producer LED 0xa5 : $$(grep -c '0xa500000' "$$LOG" || true)"; \
		echo "SEG writes        : $$(grep -c 'addr=0x80200020' "$$LOG" || true)"; \
		echo "HEAP marker       : $$(grep -c '0x48454150' "$$LOG" || true)"; \
		echo "Bad markers       : $$(grep -c -e '0xbad0' -e '0xBAD0' "$$LOG" || true)"; \
		echo ""; \
		echo "---------------- Final 60 Lines --------------------"; \
		tail -60 "$$LOG" || true; \
		echo "===================================================="; \
	} > "$$REPORT"; \
	echo "=> RT-OS board trace finished. Report: $$REPORT"; \
	exit 0

rtos_clean:
	@echo "=> Cleaning RT-Thread OS dataset artifacts and reports..."
	rm -rf $(RTOS_DATA_DIR)
	rm -rf $(RTOS_REPORT_DIR)
