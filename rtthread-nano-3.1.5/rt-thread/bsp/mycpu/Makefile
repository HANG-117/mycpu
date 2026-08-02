RTTHREAD_ROOT := ../..
ROOT := ../../../..
OUT_DIR := build

CROSS ?= riscv64-unknown-elf-
ifeq ($(origin CC), default)
CC := $(CROSS)gcc
endif
CC ?= $(CROSS)gcc
OBJCOPY ?= $(CROSS)objcopy
OBJDUMP ?= $(CROSS)objdump
PYTHON ?= python3

TARGET := $(OUT_DIR)/rtthread_mycpu.elf
DUMP := $(OUT_DIR)/rtthread_mycpu.dump
MAP := $(OUT_DIR)/rtthread_mycpu.map
IROM_BIN := $(OUT_DIR)/rtthread_mycpu.irom.bin
DRAM_BIN := $(OUT_DIR)/rtthread_mycpu.dram.bin
IROM_HEX := $(OUT_DIR)/rtthread_mycpu.irom.hex
DRAM_HEX := $(OUT_DIR)/rtthread_mycpu.dram.hex

TOOLCHAIN_MARCH := $(shell if printf '' | $(CC) -x c - -c -march=rv32im_zicsr -mabi=ilp32 -o /tmp/mycpu_march_probe.o >/dev/null 2>&1; then echo rv32im_zicsr; else echo rv32im; fi)
MARCH ?= $(TOOLCHAIN_MARCH)

BSP_SRCS := startup.S trap_entry.S board.c tick.c main.c
LIBCPU_SRCS := \
	$(RTTHREAD_ROOT)/libcpu/risc-v/common/cpuport.c \
	$(RTTHREAD_ROOT)/libcpu/risc-v/common/context_gcc.S
KERNEL_SRCS := \
	$(RTTHREAD_ROOT)/src/clock.c \
	$(RTTHREAD_ROOT)/src/components.c \
	$(RTTHREAD_ROOT)/src/cpu.c \
	$(RTTHREAD_ROOT)/src/idle.c \
	$(RTTHREAD_ROOT)/src/ipc.c \
	$(RTTHREAD_ROOT)/src/irq.c \
	$(RTTHREAD_ROOT)/src/kservice.c \
	$(RTTHREAD_ROOT)/src/mem.c \
	$(RTTHREAD_ROOT)/src/object.c \
	$(RTTHREAD_ROOT)/src/scheduler.c \
	$(RTTHREAD_ROOT)/src/thread.c \
	$(RTTHREAD_ROOT)/src/timer.c

SRCS := $(BSP_SRCS) $(LIBCPU_SRCS) $(KERNEL_SRCS)

COMMON_FLAGS := -march=$(MARCH) -mabi=ilp32 -mcmodel=medany \
	-ffreestanding -fno-builtin -ffunction-sections -fdata-sections \
	-fno-common -fno-pic -msmall-data-limit=0 -mno-relax \
	-Wall -Wextra -Wno-unused-parameter -Wno-missing-field-initializers \
	-I. -I$(RTTHREAD_ROOT)/include -I$(RTTHREAD_ROOT)/libcpu/risc-v/common
CFLAGS := $(COMMON_FLAGS) -Os
ASFLAGS := $(COMMON_FLAGS)
LDFLAGS := -nostdlib -nostartfiles -Wl,--gc-sections -Wl,--no-relax \
	-Wl,-Map=$(MAP) -T linker.ld
LDLIBS := -lgcc

.PHONY: all build clean preflight

all: build

$(OUT_DIR)/.dir:
	mkdir -p $(OUT_DIR)
	touch $@

preflight:
	@echo "[RTTHREAD] CC=$(CC)"; command -v "$(CC)" >/dev/null
	@echo "[RTTHREAD] OBJCOPY=$(OBJCOPY)"; command -v "$(OBJCOPY)" >/dev/null
	@echo "[RTTHREAD] OBJDUMP=$(OBJDUMP)"; command -v "$(OBJDUMP)" >/dev/null
	@echo "[RTTHREAD] PYTHON=$(PYTHON)"; command -v "$(PYTHON)" >/dev/null

$(TARGET): $(SRCS) linker.ld rtconfig.h board.h | $(OUT_DIR)/.dir
	$(CC) $(CFLAGS) $(SRCS) $(LDFLAGS) $(LDLIBS) -o $@

$(DUMP): $(TARGET)
	$(OBJDUMP) -d -S $< > $@

$(IROM_BIN): $(TARGET)
	$(OBJCOPY) \
		--only-section=.text.init \
		--only-section=.text \
		--only-section=.rodata \
		--only-section=.data \
		-O binary $< $@

$(DRAM_BIN): $(TARGET)
	$(OBJCOPY) \
		--only-section=.data \
		-O binary $< $@

$(IROM_HEX): $(IROM_BIN) $(ROOT)/tests/bin2hex.py
	$(PYTHON) $(ROOT)/tests/bin2hex.py $< $@

$(DRAM_HEX): $(DRAM_BIN) $(ROOT)/tests/bin2hex.py
	$(PYTHON) $(ROOT)/tests/bin2hex.py $< $@

build: preflight $(TARGET) $(DUMP) $(IROM_HEX) $(DRAM_HEX)
	@echo "[RTTHREAD] ELF  $(TARGET)"
	@echo "[RTTHREAD] IROM $(IROM_HEX)"
	@echo "[RTTHREAD] DRAM $(DRAM_HEX)"

clean:
	rm -rf $(OUT_DIR)
