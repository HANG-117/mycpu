RTTHREAD_ROOT := ../..
ROOT := ../../../..
OUT_DIR := build

RTTHREAD_APP ?= smoke
TARGET_BASENAME := rtthread_mycpu
ifeq ($(RTTHREAD_APP),coremark)
TARGET_BASENAME := rtthread_coremark
endif

ifeq ($(filter $(RTTHREAD_APP),smoke coremark),)
$(error Unsupported RTTHREAD_APP=$(RTTHREAD_APP), use smoke or coremark)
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

ARCH_FLAGS_RV32IM_ZICSR := -march=rv32im_zicsr -mabi=ilp32
ARCH_FLAGS_RV32IM := -march=rv32im -mabi=ilp32
ARCH_FLAGS := $(ARCH_FLAGS_RV32IM_ZICSR)
ifneq ($(shell printf '' | $(CC) $(ARCH_FLAGS_RV32IM_ZICSR) -x c - -c -o /tmp/mycpu_rtthread_arch_probe.o >/dev/null 2>&1; echo $$?),0)
ARCH_FLAGS := $(ARCH_FLAGS_RV32IM)
endif

MYCPU_CPU_FREQ_HZ ?= 300000000
RTTHREAD_UART_BAUD ?= 9600
RTTHREAD_COREMARK_ITERATIONS ?= 0
RTTHREAD_COREMARK_AUTORUN ?= 0
RTTHREAD_COREMARK_TICKS_PER_SECOND ?= $(MYCPU_CPU_FREQ_HZ)
OPT_FLAGS ?= -O2
COREMARK_HOT_UNROLL ?= 1

BSP_SRCS := startup.S trap_entry.S board.c tick.c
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
	$(RTTHREAD_ROOT)/src/mempool.c \
	$(RTTHREAD_ROOT)/src/object.c \
	$(RTTHREAD_ROOT)/src/scheduler.c \
	$(RTTHREAD_ROOT)/src/slab.c \
	$(RTTHREAD_ROOT)/src/thread.c \
	$(RTTHREAD_ROOT)/src/timer.c

APP_SRCS := main.c
APP_INCLUDES :=
APP_DEFS :=

COREMARK_DIR := $(RTTHREAD_ROOT)/applications/coremark
ifeq ($(RTTHREAD_APP),coremark)
APP_SRCS := \
	coremark_app.c \
	uart_console.c \
	libc_compat.c \
	coremark_port_rtthread.c \
	coremark_main_wrap.c \
	coremark_list_join_wrap.c \
	coremark_matrix_wrap.c \
	coremark_state_wrap.c \
	coremark_util_wrap.c \
	$(RTTHREAD_ROOT)/components/finsh/shell.c \
	$(RTTHREAD_ROOT)/components/finsh/msh.c
APP_INCLUDES := -I$(COREMARK_DIR) -I$(RTTHREAD_ROOT)/components/finsh
APP_DEFS := \
	-DRTTHREAD_APP_COREMARK=1 \
	-DRTTHREAD_COREMARK_ITERATIONS=$(RTTHREAD_COREMARK_ITERATIONS) \
	-DRTTHREAD_COREMARK_AUTORUN=$(RTTHREAD_COREMARK_AUTORUN) \
	-DCOREMARK_HOT_UNROLL=$(COREMARK_HOT_UNROLL) \
	-DCOREMARK_TICKS_PER_SECOND=$(RTTHREAD_COREMARK_TICKS_PER_SECOND) \
	-DMYCPU_UART_BAUD=$(RTTHREAD_UART_BAUD) \
	-DTOTAL_DATA_SIZE=2000 \
	-DMEM_METHOD=MEM_STATIC \
	-DSEED_METHOD=SEED_VOLATILE \
	-DMULTITHREAD=1 \
	-DHAS_FLOAT=0 \
	-DHAS_STDIO=0 \
	-DHAS_PRINTF=0 \
	-DMAIN_HAS_NOARGC=1 \
	-DMAIN_HAS_NORETURN=0 \
	-DVALIDATION_RUN=1 \
	-DFINSH_DISABLE_DEFAULT_MSH_COMMANDS=1
endif

SRCS := $(BSP_SRCS) $(APP_SRCS) $(LIBCPU_SRCS) $(KERNEL_SRCS)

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
	-DMYCPU_CPU_FREQ_HZ=$(MYCPU_CPU_FREQ_HZ) \
	$(APP_DEFS) \
	-I. \
	-I$(RTTHREAD_ROOT)/include \
	-I$(RTTHREAD_ROOT)/libcpu/risc-v/common \
	$(APP_INCLUDES)

CFLAGS := $(COMMON_FLAGS)
ASFLAGS := $(COMMON_FLAGS)
LDFLAGS := $(ARCH_FLAGS) -mcmodel=medany -nostdlib -T linker.ld -Wl,--gc-sections -Wl,-Map=$(MAP)
LDLIBS := -lgcc

.PHONY: all build clean size dump check_toolchain FORCE

FORCE:

all: build

check_toolchain:
	@command -v $(CC) >/dev/null 2>&1 || { echo "Missing $(CC). Please install riscv64-unknown-elf-gcc."; exit 1; }

build: check_toolchain $(TARGET) $(IROM_HEX) $(DRAM_HEX) $(DUMP)
	@$(READELF) -S $(TARGET) | grep -E '(\.text|\.rodata|\.data|\.bss|\.heap)' || true
	@echo "RT-Thread BSP app=$(RTTHREAD_APP) opt='$(OPT_FLAGS)' freq=$(MYCPU_CPU_FREQ_HZ)Hz target=$(TARGET)"
	@if [ "$(RTTHREAD_APP)" = "coremark" ]; then \
		echo "CoreMark iterations=$(RTTHREAD_COREMARK_ITERATIONS) autorun=$(RTTHREAD_COREMARK_AUTORUN) ticks_per_second=$(RTTHREAD_COREMARK_TICKS_PER_SECOND)"; \
	fi

$(OUT_DIR)/.dir:
	@mkdir -p $(OUT_DIR)
	@touch $@

$(TARGET): FORCE $(SRCS) linker.ld $(wildcard *.h) | $(OUT_DIR)/.dir
	$(CC) $(CFLAGS) $(SRCS) $(LDFLAGS) -o $@ $(LDLIBS)

$(IROM_BIN): $(TARGET)
	$(OBJCOPY) -O binary -j .text.init -j .text -j .rodata -j .data $< $@

$(DRAM_BIN): $(TARGET)
	$(OBJCOPY) -O binary -j .data $< $@

$(IROM_HEX): $(IROM_BIN)
	xxd -p -c 4 $< | awk '{ if (length($$0) == 8) print substr($$0,7,2) substr($$0,5,2) substr($$0,3,2) substr($$0,1,2); }' > $@

$(DRAM_HEX): $(DRAM_BIN)
	xxd -p -c 4 $< | awk '{ if (length($$0) == 8) print substr($$0,7,2) substr($$0,5,2) substr($$0,3,2) substr($$0,1,2); }' > $@

$(DUMP): $(TARGET)
	$(OBJDUMP) -d -S $< > $@

size: $(TARGET)
	$(READELF) -S $(TARGET)

dump: $(DUMP)
	@sed -n '1,160p' $(DUMP)

clean:
	rm -rf $(OUT_DIR)
