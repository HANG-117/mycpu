CROSS ?= riscv64-unknown-elf-
ABI   ?= ilp32

CC      := $(CROSS)gcc
OBJDUMP := $(CROSS)objdump
OBJCOPY := $(CROSS)objcopy

TOOLCHAIN_ARCH := $(shell if printf '' | $(CC) -x c - -c -march=rv32im_zicsr -mabi=$(ABI) -o /tmp/mycpu_csr_march_probe.o >/dev/null 2>&1; then echo rv32im_zicsr; else echo rv32im; fi)
ARCH  ?= $(TOOLCHAIN_ARCH)

OUT_DIR := out
SRC_DIR := tests
LOG_DIR := logs
SIM ?= ../obj_dir/Vstudent_top

TESTS := \
	t01_mscratch_rw \
	t02_csr_bypass \
	t03_csr_ops \
	t04_ecall_mret \
	t05_illegal_csr \
	t06_mstatus_mret \
	t07_clint_timer_irq \
	t08_forward_mux \
	t09_misaligned_mem \
	t10_removed_zext_illegal \
	t11_irq_gpr_commit

ELFS  := $(addprefix $(OUT_DIR)/,$(addsuffix .elf,$(TESTS)))
DUMPS := $(addprefix $(OUT_DIR)/,$(addsuffix .dump,$(TESTS)))
BINS  := $(addprefix $(OUT_DIR)/,$(addsuffix .bin,$(TESTS)))
HEXS  := $(addprefix $(OUT_DIR)/,$(addsuffix .hex,$(TESTS)))

CFLAGS := \
	-march=$(ARCH) \
	-mabi=$(ABI) \
	-nostdlib \
	-nostartfiles \
	-Wl,--no-relax \
	-T linker.ld

.PHONY: all clean list one run run_all run_t08

all: $(ELFS) $(DUMPS) $(BINS) $(HEXS)

$(OUT_DIR):
	mkdir -p $(OUT_DIR)

$(OUT_DIR)/%.elf: $(SRC_DIR)/%.S linker.ld | $(OUT_DIR)
	$(CC) $(CFLAGS) $< -o $@

$(OUT_DIR)/%.dump: $(OUT_DIR)/%.elf
	$(OBJDUMP) -d $< > $@

$(OUT_DIR)/%.bin: $(OUT_DIR)/%.elf
	$(OBJCOPY) -O binary $< $@

$(OUT_DIR)/%.hex: $(OUT_DIR)/%.bin bin2hex.py
	python3 bin2hex.py $< $@

one:
	@if [ -z "$(TEST)" ]; then \
		echo "Usage: make one TEST=t07_clint_timer_irq ARCH=rv32im_zicsr"; \
		exit 1; \
	fi
	$(MAKE) $(OUT_DIR)/$(TEST).elf $(OUT_DIR)/$(TEST).dump $(OUT_DIR)/$(TEST).bin $(OUT_DIR)/$(TEST).hex ARCH=$(ARCH) ABI=$(ABI) CROSS=$(CROSS)

list:
	@echo $(TESTS)

run: run_all

run_all:
	@cd .. && python3 regression/scripts/run_regression.py --profile csr


run_t08:
	@cd .. && python3 regression/scripts/run_regression.py \
		--profile csr --case t08_forward_mux


clean:
	rm -rf $(OUT_DIR)
	rm -rf $(LOG_DIR)
