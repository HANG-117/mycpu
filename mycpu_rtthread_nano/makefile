# RT-Thread Nano build for MyCPU RV32IM_Zicsr.
#
# Common commands (run from WSL):
#   make build                         Build the default smoke image.
#   make RTTHREAD_APP=coremark build   Build the MSH + CoreMark image.
#   make RTTHREAD_APP=coremark coremark_coe
#                                      Build and package FPGA COE files.
#   make clean                         Remove local build products.
#
# CoreMark reads the standard time/timeh CSRs driven by the board's fixed
# 50 MHz reference clock.  Do not change its tick frequency when clk2 changes.

RTTHREAD_APP ?= smoke

ifeq ($(filter $(RTTHREAD_APP),smoke coremark),)
$(error Unsupported RTTHREAD_APP=$(RTTHREAD_APP); use smoke or coremark)
endif

OUT_DIR := build
TARGET_BASENAME := rtthread_mycpu
ifeq ($(RTTHREAD_APP),coremark)
TARGET_BASENAME := rtthread_coremark
endif

TARGET := $(OUT_DIR)/$(TARGET_BASENAME).elf
IROM_BIN := $(OUT_DIR)/$(TARGET_BASENAME).irom.bin
DRAM_BIN := $(OUT_DIR)/$(TARGET_BASENAME).dram.bin
IROM_HEX := $(OUT_DIR)/$(TARGET_BASENAME).irom.hex
DRAM_HEX := $(OUT_DIR)/$(TARGET_BASENAME).dram.hex
DUMP := $(OUT_DIR)/$(TARGET_BASENAME).dump
MAP := $(OUT_DIR)/$(TARGET_BASENAME).map

CROSS_COMPILE ?= riscv64-unknown-elf-
CC := $(CROSS_COMPILE)gcc
OBJCOPY := $(CROSS_COMPILE)objcopy
OBJDUMP := $(CROSS_COMPILE)objdump
READELF := $(CROSS_COMPILE)readelf

ARCH_FLAGS_ZICSR := -march=rv32im_zicsr -mabi=ilp32
ARCH_FLAGS_LEGACY := -march=rv32im -mabi=ilp32
ARCH_FLAGS ?= $(shell if printf '' | $(CC) $(ARCH_FLAGS_ZICSR) -x c - -S -o /dev/null >/dev/null 2>&1; then echo '$(ARCH_FLAGS_ZICSR)'; else echo '$(ARCH_FLAGS_LEGACY)'; fi)
OPT_FLAGS ?= -O2
MYCPU_SIM_DIFFTEST ?= 0
RTTHREAD_COREMARK_ITERATIONS ?= 15000
RTTHREAD_COREMARK_USE_SCRC16 ?= 0
RTTHREAD_COREMARK_TICKS_PER_SECOND := 50000000

COREMARK_COE_DIR ?= ../coe/rtthread_dataset
COREMARK_IROM_COE := $(COREMARK_COE_DIR)/rtthread_coremark.irom.coe
COREMARK_DRAM_COE := $(COREMARK_COE_DIR)/rtthread_coremark.dram.coe
COREMARK_MANIFEST := $(COREMARK_COE_DIR)/rtthread_coremark.manifest.txt

BSP_SRCS := \
	arch/startup.S \
	arch/trap_entry.S \
	bsp/board.c \
	bsp/tick.c

ARCH_SRCS := \
	arch/cpuport.c \
	arch/context_gcc.S

KERNEL_SRCS := \
	kernel/src/clock.c \
	kernel/src/components.c \
	kernel/src/cpu.c \
	kernel/src/idle.c \
	kernel/src/ipc.c \
	kernel/src/irq.c \
	kernel/src/kservice.c \
	kernel/src/mem.c \
	kernel/src/mempool.c \
	kernel/src/object.c \
	kernel/src/scheduler.c \
	kernel/src/slab.c \
	kernel/src/thread.c \
	kernel/src/timer.c

APP_SRCS := app/main.c
APP_INCLUDES :=
APP_DEFS :=

ifeq ($(RTTHREAD_APP),coremark)
APP_SRCS := \
	bsp/uart_console.c \
	compat/libc_compat.c \
	app/fan_shell.c \
	app/coremark/coremark_shell.c \
	app/coremark/core_portme.c \
	app/coremark/core_main_rtthread.c \
	app/coremark/core_list_join.c \
	app/coremark/core_matrix.c \
	app/coremark/core_state.c \
	app/coremark/core_util.c \
	components/finsh/shell.c \
	components/finsh/msh.c \
	components/finsh/cmd_small.c
ifeq ($(RTTHREAD_COREMARK_USE_SCRC16),1)
APP_SRCS += app/coremark/coremark_scrc16_wrap.c
COREMARK_WRAP_LDFLAGS := -Wl,--wrap=crcu16 -Wl,--wrap=crc16 -Wl,--wrap=crcu32
endif
APP_INCLUDES := -Iapp/coremark -Icomponents/finsh -Icompat/include
APP_DEFS := \
	-DRTTHREAD_APP_COREMARK=1 \
	-DRTTHREAD_COREMARK_ITERATIONS=$(RTTHREAD_COREMARK_ITERATIONS) \
	-DCOREMARK_TICKS_PER_SECOND=$(RTTHREAD_COREMARK_TICKS_PER_SECOND) \
	-DTOTAL_DATA_SIZE=2000 \
	-DMEM_METHOD=MEM_STATIC \
	-DSEED_METHOD=SEED_VOLATILE \
	-DMULTITHREAD=1 \
	-DHAS_FLOAT=1 \
	-DHAS_STDIO=0 \
	-DHAS_PRINTF=0 \
	-DMAIN_HAS_NOARGC=1 \
	-DMAIN_HAS_NORETURN=0 \
	-DVALIDATION_RUN=1 \
	-DFINSH_DISABLE_DEFAULT_MSH_COMMANDS=1
endif

SRCS := $(BSP_SRCS) $(ARCH_SRCS) $(KERNEL_SRCS) $(APP_SRCS)

COMMON_FLAGS := \
	$(ARCH_FLAGS) \
	-mcmodel=medany \
	-ffunction-sections \
	-fdata-sections \
	-fno-builtin \
	-fno-common \
	$(OPT_FLAGS) \
	-Wall \
	-Wextra \
	-D__riscv_xlen=32 \
	-DMYCPU_SIM_DIFFTEST=$(MYCPU_SIM_DIFFTEST) \
	$(APP_DEFS) \
	-I. \
	-Ikernel/include \
	-Iarch \
	-Ibsp \
	$(APP_INCLUDES)

CFLAGS := $(COMMON_FLAGS)
LDFLAGS := $(ARCH_FLAGS) -mcmodel=medany -nostdlib -T linker.ld \
	-Wl,--gc-sections -Wl,-Map=$(MAP) $(COREMARK_WRAP_LDFLAGS)
LDLIBS := -lgcc

.PHONY: all build coremark_coe check_toolchain clean size dump FORCE

all: build

FORCE:

check_toolchain:
	@command -v $(CC) >/dev/null 2>&1 || { \
		echo "Missing $(CC). Run this build in WSL with the RISC-V toolchain on PATH."; \
		exit 1; \
	}

build: check_toolchain $(TARGET) $(IROM_HEX) $(DRAM_HEX) $(DUMP)
	@$(READELF) -S $(TARGET) | grep -E '(\.text|\.rodata|\.data|\.bss)' || true
	@echo "RT-Thread app=$(RTTHREAD_APP) opt='$(OPT_FLAGS)' timebase=50000000Hz sim_difftest=$(MYCPU_SIM_DIFFTEST) scrc16=$(RTTHREAD_COREMARK_USE_SCRC16)"
	@if [ "$(RTTHREAD_APP)" = "coremark" ]; then \
		echo "CoreMark iterations=$(RTTHREAD_COREMARK_ITERATIONS), MSH autorun=disabled"; \
	fi

$(OUT_DIR)/.dir:
	@mkdir -p $(OUT_DIR)
	@touch $@

$(TARGET): FORCE $(SRCS) linker.ld rtconfig.h $(wildcard arch/*.h bsp/*.h components/finsh/*.h app/coremark/*.h compat/include/*.h) | $(OUT_DIR)/.dir
	$(CC) $(CFLAGS) $(SRCS) $(LDFLAGS) -o $@ $(LDLIBS)

$(IROM_BIN): $(TARGET)
	$(OBJCOPY) -O binary -j .text.init -j .text $< $@

$(DRAM_BIN): $(TARGET)
	$(OBJCOPY) -O binary -j .rodata -j .data $< $@

$(IROM_HEX): $(IROM_BIN)
	xxd -p -c 4 $< | awk '{ if (length($$0) == 8) print substr($$0,7,2) substr($$0,5,2) substr($$0,3,2) substr($$0,1,2); }' > $@

$(DRAM_HEX): $(DRAM_BIN)
	xxd -p -c 4 $< | awk '{ if (length($$0) == 8) print substr($$0,7,2) substr($$0,5,2) substr($$0,3,2) substr($$0,1,2); }' > $@

$(DUMP): $(TARGET)
	$(OBJDUMP) -d -S $< > $@

coremark_coe: build
	@if [ "$(RTTHREAD_APP)" != "coremark" ]; then \
		echo "coremark_coe requires RTTHREAD_APP=coremark"; \
		exit 1; \
	fi
	@mkdir -p $(COREMARK_COE_DIR)
	@cp $(TARGET) $(COREMARK_COE_DIR)/rtthread_coremark.elf
	@cp $(IROM_HEX) $(COREMARK_COE_DIR)/rtthread_coremark.irom.hex
	@cp $(DRAM_HEX) $(COREMARK_COE_DIR)/rtthread_coremark.dram.hex
	python3 ../tools/hex_to_coe.py $(IROM_HEX) $(COREMARK_IROM_COE) --depth 16384
	python3 ../tools/hex_to_coe.py $(DRAM_HEX) $(COREMARK_DRAM_COE) --depth 65536
	@IROM_WORDS=$$(grep -cv '^[[:space:]]*$$' $(IROM_HEX)); \
	DRAM_WORDS=$$(grep -cv '^[[:space:]]*$$' $(DRAM_HEX)); \
	{ \
		echo "image=rtthread_coremark_msh"; \
		echo "elf=coe/rtthread_dataset/rtthread_coremark.elf"; \
		echo "irom_hex=coe/rtthread_dataset/rtthread_coremark.irom.hex"; \
		echo "dram_hex=coe/rtthread_dataset/rtthread_coremark.dram.hex"; \
		echo "irom_coe=coe/rtthread_dataset/rtthread_coremark.irom.coe"; \
		echo "dram_coe=coe/rtthread_dataset/rtthread_coremark.dram.coe"; \
		echo "irom_words=$$IROM_WORDS/16384"; \
		echo "dram_words=$$DRAM_WORDS/65536"; \
		echo "timebase_hz=50000000"; \
		echo "coremark_timer=csr_time_50mhz"; \
		echo "coremark_float=software_libgcc_f32"; \
		echo "coremark_scrc16=$(RTTHREAD_COREMARK_USE_SCRC16)"; \
		echo "coremark_ticks_per_second=$(RTTHREAD_COREMARK_TICKS_PER_SECOND)"; \
		echo "coremark_iterations=$(RTTHREAD_COREMARK_ITERATIONS)"; \
		echo "coremark_autorun=0"; \
		echo "shell_command=coremark"; \
		echo "reset_pc=0x80000000"; \
	} > $(COREMARK_MANIFEST)
	@cat $(COREMARK_MANIFEST)

size: $(TARGET)
	$(READELF) -S $(TARGET)

dump: $(DUMP)
	@sed -n '1,160p' $(DUMP)

clean:
	rm -rf $(OUT_DIR)
