CROSS ?= riscv64-unknown-elf-
ARCH  ?= rv32im
ABI   ?= ilp32

CC      := $(CROSS)gcc
OBJDUMP := $(CROSS)objdump
OBJCOPY := $(CROSS)objcopy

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
	t08_forward_mux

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

.PHONY: all clean list one run_t08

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
		echo "Usage: make one TEST=t07_clint_timer_irq ARCH=rv32im"; \
		exit 1; \
	fi
	$(MAKE) $(OUT_DIR)/$(TEST).elf $(OUT_DIR)/$(TEST).dump $(OUT_DIR)/$(TEST).bin $(OUT_DIR)/$(TEST).hex ARCH=$(ARCH) ABI=$(ABI) CROSS=$(CROSS)

list:
	@echo $(TESTS)


run_t08:
	@$(MAKE) one TEST=t08_forward_mux ARCH=$(ARCH) ABI=$(ABI) CROSS=$(CROSS)
	@$(MAKE) -C .. sim
	@mkdir -p $(LOG_DIR)
	@timeout 10s $(SIM) out/t08_forward_mux.elf +hex_file=out/t08_forward_mux.hex +no_difftest +max_cycles=5000 > $(LOG_DIR)/t08_forward_mux.log 2>&1 || true
	@A0=$$(grep -m1 -E "Write x10 = 0x[0-9a-fA-F]+" $(LOG_DIR)/t08_forward_mux.log | sed -E 's/.*Write x10 = (0x[0-9a-fA-F]+).*/\1/'); \
	{ \
		echo "# t08_forward_mux Report"; \
		echo; \
		echo "LOG: $(LOG_DIR)/t08_forward_mux.log"; \
		echo "FINAL_A0: $${A0:-N/A}"; \
		case "$$A0" in \
			0x00000000) echo "VERDICT: PASS"; echo "DETAIL: all forwarding smoke tests passed" ;; \
			0x00000001) echo "VERDICT: FAIL"; echo "DETAIL: FAIL_1 EX/MEM forwarding" ;; \
			0x00000002) echo "VERDICT: FAIL"; echo "DETAIL: FAIL_2 MEM/WB forwarding" ;; \
			0x00000003) echo "VERDICT: FAIL"; echo "DETAIL: FAIL_3 store data forwarding or store/load memory path" ;; \
			0x00000004) echo "VERDICT: FAIL"; echo "DETAIL: FAIL_4 load-use stall or load forwarding" ;; \
			0x00000005) echo "VERDICT: FAIL"; echo "DETAIL: FAIL_5 branch compare forwarding" ;; \
			0x00000006) echo "VERDICT: FAIL"; echo "DETAIL: FAIL_6 CSR rs1 forwarding" ;; \
			0x00000007) echo "VERDICT: FAIL"; echo "DETAIL: FAIL_7 MUL result forwarding" ;; \
			0x00000008) echo "VERDICT: FAIL"; echo "DETAIL: FAIL_8 JAL link / pc_plus4" ;; \
			*) echo "VERDICT: CHECK LOG"; echo "DETAIL: did not find a valid final a0/x10 result" ;; \
		esac; \
		echo; \
		echo "## Important"; \
		grep -n -iE "RTL-ONLY|PASSED|FAILED|Write x10|Write x31|ecall|fail|trap|mepc|mcause|Mismatch|Difftest" $(LOG_DIR)/t08_forward_mux.log | tail -80 || true; \
		echo; \
		echo "## Tail"; \
		tail -60 $(LOG_DIR)/t08_forward_mux.log; \
	} > $(LOG_DIR)/t08_forward_mux_report.md
	@cat $(LOG_DIR)/t08_forward_mux_report.md


clean:
	rm -rf $(OUT_DIR)
	rm -rf $(LOG_DIR)
