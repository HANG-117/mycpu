# ==============================================================================
# Makefile for RT-Thread Nano (RISC-V 32 - RV32IM)
# ==============================================================================

CROSS_COMPILE ?= /opt/homebrew/bin/riscv64-unknown-elf-

CC      := $(CROSS_COMPILE)gcc
OBJCOPY := $(CROSS_COMPILE)objcopy
OBJDUMP := $(CROSS_COMPILE)objdump
SIZE    := $(CROSS_COMPILE)size

MARCH   := -march=rv32im_zicsr
MABI    := -mabi=ilp32

CFLAGS  := $(MARCH) $(MABI) -O2 -g -Wall
CFLAGS  += -I. \
           -Iapp \
           -Ibsp \
           -Iarch \
           -Ikernel/include \
           -Ikernel/include/libc \
           -Icomponents/finsh

SRCS_C  := $(wildcard app/*.c) \
           $(wildcard bsp/*.c) \
           $(wildcard arch/*.c) \
           $(wildcard kernel/src/*.c) \
           $(wildcard components/finsh/*.c)

SRCS_S  := $(wildcard arch/*.S)

OBJS    := $(SRCS_C:.c=.o) $(SRCS_S:.S=.o)

BUILD_DIR := build
TARGET    := $(BUILD_DIR)/rtthread_mycpu

# ==============================================================================
# 构建规则 (在默认目标中追加 $(TARGET).coe)
# ==============================================================================

all: $(TARGET).elf $(TARGET).bin $(TARGET).coe $(TARGET).dump
	@echo "=========================================="
	@echo " Build Successful!"
	@echo " Output COE File: $(TARGET).coe"
	@echo "=========================================="
	@$(SIZE) $(TARGET).elf

%.o: %.c
	@echo "CC $<"
	@$(CC) $(CFLAGS) -c $< -o $@

%.o: %.S
	@echo "AS $<"
	@$(CC) $(CFLAGS) -c $< -o $@

$(TARGET).elf: $(OBJS) | $(BUILD_DIR)
	@echo "LINK $@"
	@$(CC) $(CFLAGS) -T linker.ld $(OBJS) -o $@ -nostartfiles -Wl,-Map=$(TARGET).map

$(TARGET).bin: $(TARGET).elf
	@echo "OBJCOPY $@"
	@$(OBJCOPY) -O binary $< $@

# 增加自动生成 COE 规则
$(TARGET).coe: $(TARGET).bin
	@echo "GEN COE $@"
	@python3 bin2coe.py $< $@

$(TARGET).dump: $(TARGET).elf
	@echo "OBJDUMP $@"
	@$(OBJDUMP) -d $< > $@

$(BUILD_DIR):
	@mkdir -p $(BUILD_DIR)

clean:
	@echo "Cleaning project..."
	@rm -rf $(OBJS) $(BUILD_DIR)

.PHONY: all clean