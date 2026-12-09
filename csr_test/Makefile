CROSS ?= riscv64-unknown-elf-
ARCH  ?= rv32im_zicsr
ABI   ?= ilp32

CC      := $(CROSS)gcc
OBJDUMP := $(CROSS)objdump
OBJCOPY := $(CROSS)objcopy

OUT_DIR := out
SRC_DIR := tests
LOG_DIR := logs
SIM ?= ../build/obj/Vstudent_top

TESTS := \
	t01_mscratch_rw \
	t02_csr_bypass \
	t03_csr_ops \
	t04_ecall_mret \
	t05_illegal_csr \
	t06_mstatus_mret \
	t07_clint_timer_irq \
	t08_forward_mux \
	t09_illegal_instr_tval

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

RUN_TIMEOUT ?= 30s
CSR_MAX_CYCLES ?= 20000
T08_MAX_CYCLES ?= 8000
# GNU timeout is present on most Linux hosts but not on macOS.  Every test
# already has a simulator cycle limit, so falling back to a direct invocation
# remains bounded and makes the same regression target portable.
TIMEOUT_BIN ?= $(shell command -v timeout 2>/dev/null)
RUN_PREFIX = $(if $(TIMEOUT_BIN),$(TIMEOUT_BIN) $(RUN_TIMEOUT),)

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

run_all: all
	@$(MAKE) -C .. sim
	@mkdir -p $(LOG_DIR)
	@rm -f $(LOG_DIR)/run_*.log $(LOG_DIR)/csr_summary.txt
	@PASS_COUNT=0; \
	FAIL_COUNT=0; \
	{ \
		echo "========================================"; \
		echo "CSR TEST SUMMARY"; \
		echo "========================================"; \
		echo "SIM: $(SIM)"; \
		echo "TESTS: $(TESTS)"; \
		echo ""; \
	} > $(LOG_DIR)/csr_summary.txt; \
	for T in $(TESTS); do \
		LOG="$(LOG_DIR)/run_$${T}.log"; \
		ELF="$(OUT_DIR)/$${T}.elf"; \
		HEX="$(OUT_DIR)/$${T}.hex"; \
		MAX_CYCLES="$(CSR_MAX_CYCLES)"; \
		if [ "$${T}" = "t08_forward_mux" ]; then \
			MAX_CYCLES="$(T08_MAX_CYCLES)"; \
		fi; \
		echo "----------------------------------------"; \
		echo "Running $${T}"; \
		echo "ELF: $${ELF}"; \
		echo "HEX: $${HEX}"; \
		echo "LOG: $${LOG}"; \
		echo "MAX_CYCLES: $${MAX_CYCLES}"; \
		echo "----------------------------------------"; \
		$(RUN_PREFIX) $(SIM) "$${ELF}" +hex_file="$${HEX}" +no_difftest +no_wave +trace +max_cycles="$${MAX_CYCLES}" > "$${LOG}" 2>&1 || true; \
		if [ "$${T}" = "t08_forward_mux" ]; then \
			VALUE=$$(grep -E "Write x10 = 0x[0-9a-fA-F]+" "$${LOG}" | tail -1 | sed -E 's/.*Write x10 = (0x[0-9a-fA-F]+).*/\1/'); \
			PASS_VALUE="0x00000000"; \
			REG_NAME="x10"; \
		else \
			VALUE=$$(grep -E "Write x31 = 0x[0-9a-fA-F]+" "$${LOG}" | tail -1 | sed -E 's/.*Write x31 = (0x[0-9a-fA-F]+).*/\1/'); \
			PASS_VALUE="0x00000001"; \
			REG_NAME="x31"; \
		fi; \
		if [ "$${VALUE}" = "$${PASS_VALUE}" ]; then \
			echo "[PASS] $${T} ($${REG_NAME}=$${VALUE})"; \
			echo "PASS,$${T},$${REG_NAME},$${VALUE},$${LOG}" >> $(LOG_DIR)/csr_summary.txt; \
			PASS_COUNT=$$((PASS_COUNT + 1)); \
		else \
			echo "[FAIL] $${T} ($${REG_NAME}=$${VALUE:-N/A}, expected $${PASS_VALUE})"; \
			echo "FAIL,$${T},$${REG_NAME},$${VALUE:-N/A},$${LOG}" >> $(LOG_DIR)/csr_summary.txt; \
			echo "Important lines:"; \
			grep -n -iE "RTL-ONLY|PASSED|FAILED|Write x10|Write x31|ecall|mret|trap|mcause|mepc|Mismatch|Difftest|fail" "$${LOG}" | tail -80 || true; \
			echo "Last 40 lines:"; \
			tail -40 "$${LOG}" || true; \
			FAIL_COUNT=$$((FAIL_COUNT + 1)); \
		fi; \
		echo ""; \
	done; \
	{ \
		echo ""; \
		echo "PASS: $${PASS_COUNT}"; \
		echo "FAIL: $${FAIL_COUNT}"; \
		if [ "$${FAIL_COUNT}" -eq 0 ]; then \
			echo "ALL CSR TESTS PASSED"; \
		else \
			echo "SOME CSR TESTS FAILED"; \
		fi; \
	} | tee -a $(LOG_DIR)/csr_summary.txt; \
	if [ "$${FAIL_COUNT}" -ne 0 ]; then \
		exit 1; \
	fi


run_t08:
	@$(MAKE) one TEST=t08_forward_mux ARCH=$(ARCH) ABI=$(ABI) CROSS=$(CROSS)
	@$(MAKE) -C .. sim
	@mkdir -p $(LOG_DIR)
	@$(RUN_PREFIX) $(SIM) out/t08_forward_mux.elf +hex_file=out/t08_forward_mux.hex +no_difftest +trace +max_cycles=5000 > $(LOG_DIR)/t08_forward_mux.log 2>&1 || true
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
