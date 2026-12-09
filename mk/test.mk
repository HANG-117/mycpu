# ==============================================================================
# 运行与回归
# ==============================================================================

REGRESSION_LIMIT_ARG := $(if $(strip $(REGRESSION_LIMIT)),--limit $(REGRESSION_LIMIT),)

# 编译 + 运行单个测例（默认开差分）。
run: $(SIM) sw
	@$(MAKE) --no-print-directory run_case \
		TEST=$(TEST) DIFFTEST=$(DIFFTEST) WAVE=$(WAVE) MAX_CYCLES=$(MAX_CYCLES)

# 只运行已编译好的测例，回归脚本内部调这个，避免重复编译软件。
run_case: $(SIM)
	@echo "==> run $(TEST) (difftest=$(strip $(DIFFTEST)))"
	@$(SIM) $(ELF_FILE) +hex_file=$(HEX_FILE) +dram_file=$(DRAM_HEX) \
		$(RUN_FLAGS) +ecall_exit +max_cycles=$(MAX_CYCLES)

test: $(SIM) sw
	python3 regression/scripts/run_regression.py \
		--suites $(SUITES) $(REGRESSION_LIMIT_ARG)

# CSR / 异常 / 中断定向测试（run_csr 为回归脚本使用的旧名字）
run_csr csr:
	@$(MAKE) -C csr_test run_all
