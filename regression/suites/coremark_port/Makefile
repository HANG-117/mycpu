ROOT := ../../..
COREMARK_DIR := $(ROOT)/cpu_tests/03_coremark/coremark-main
PORT_DIR := .
OUT_DIR := out

CROSS ?= riscv64-unknown-elf-
# Keep explicit environment/command-line overrides, while replacing make's
# built-in default CC=cc with the RV32 cross compiler found through PATH.
ifeq ($(origin CC), default)
CC := $(CROSS)gcc
endif
CC ?= $(CROSS)gcc
OBJCOPY ?= $(CROSS)objcopy
OBJDUMP ?= $(CROSS)objdump
PYTHON ?= python3
SIM := $(ROOT)/obj_dir/Vstudent_top

ITERATIONS ?= 10
COREMARK_TICKS_PER_SECOND ?= 1
COREMARK_MAX_CYCLES ?= 20000000
COREMARK_DIFFTEST ?= 0
COREMARK_DIFFTEST_CONTEXT ?= 20

ifeq ($(COREMARK_DIFFTEST),1)
COREMARK_DIFFTEST_ARG :=
COREMARK_DIFFTEST_CONTEXT_ARG := +difftest_context=$(COREMARK_DIFFTEST_CONTEXT)
else
COREMARK_DIFFTEST_ARG := +no_difftest
COREMARK_DIFFTEST_CONTEXT_ARG :=
endif

ELF := $(OUT_DIR)/coremark.elf
IROM_BIN := $(OUT_DIR)/coremark.irom.bin
DRAM_BIN := $(OUT_DIR)/coremark.dram.bin
IROM_HEX := $(OUT_DIR)/coremark.irom.hex
DRAM_HEX := $(OUT_DIR)/coremark.dram.hex
DUMP := $(OUT_DIR)/coremark.dump

CORE_SRCS := $(addprefix $(COREMARK_DIR)/,core_list_join.c core_main.c core_matrix.c core_state.c core_util.c)
PORT_SRCS := core_portme.c

CFLAGS := -march=rv32im_zicsr -mabi=ilp32 -mcmodel=medany -ffreestanding -fno-builtin \
          -nostdlib -nostartfiles -O0 -I$(COREMARK_DIR) -I$(PORT_DIR) \
          -DTOTAL_DATA_SIZE=2000 -DMEM_METHOD=MEM_STATIC -DMAIN_HAS_NOARGC=1 \
          -DVALIDATION_RUN=1 -DHAS_FLOAT=0 -DHAS_STDIO=0 -DHAS_PRINTF=0 \
          -DITERATIONS=$(ITERATIONS) -DCOREMARK_TICKS_PER_SECOND=$(COREMARK_TICKS_PER_SECOND)
LDFLAGS := -Wl,--no-relax -T coremark.ld

.PHONY: all build run clean preflight

all: build

$(OUT_DIR):
	mkdir -p $(OUT_DIR)

$(ELF): start.S coremark.ld core_portme.h core_portme.c $(CORE_SRCS) | $(OUT_DIR)
	$(CC) $(CFLAGS) start.S $(CORE_SRCS) $(PORT_SRCS) $(LDFLAGS) -o $@

$(DUMP): $(ELF)
	$(OBJDUMP) -d $< > $@

$(IROM_BIN): $(ELF)
	$(OBJCOPY) --only-section=.text.init --only-section=.text --only-section=.text.* -O binary $< $@

$(DRAM_BIN): $(ELF)
	$(OBJCOPY) --only-section=.rodata --only-section=.srodata --only-section=.data --only-section=.sdata -O binary $< $@

$(IROM_HEX): $(IROM_BIN) $(ROOT)/tests/bin2hex.py
	$(PYTHON) $(ROOT)/tests/bin2hex.py $< $@

$(DRAM_HEX): $(DRAM_BIN) $(ROOT)/tests/bin2hex.py
	$(PYTHON) $(ROOT)/tests/bin2hex.py $< $@

preflight:
	@echo "[COREMARK-INFRA] PATH=$$PATH"
	@echo "[COREMARK-INFRA] CC=$(CC)"; command -v "$(CC)" || exit 127
	@echo "[COREMARK-INFRA] OBJCOPY=$(OBJCOPY)"; command -v "$(OBJCOPY)" || exit 127
	@echo "[COREMARK-INFRA] OBJDUMP=$(OBJDUMP)"; command -v "$(OBJDUMP)" || exit 127
	@echo "[COREMARK-INFRA] PYTHON=$(PYTHON)"; command -v "$(PYTHON)" || exit 127

build: preflight $(ELF) $(DUMP) $(IROM_HEX) $(DRAM_HEX)

run: build
	$(MAKE) -C $(ROOT) sim
	$(SIM) $(ELF) +hex_file=$(IROM_HEX) +dram_file=$(DRAM_HEX) $(COREMARK_DIFFTEST_ARG) $(COREMARK_DIFFTEST_CONTEXT_ARG) +ecall_exit +no_wave +max_cycles=$(COREMARK_MAX_CYCLES)

clean:
	rm -rf $(OUT_DIR)
