# ==============================================================================
# Verilator 仿真器
# ==============================================================================

$(SIM): $(RTL_SRCS) $(CXX_SRC) $(CXX_HDRS)
	@mkdir -p $(OBJ_DIR)
	verilator $(VFLAGS) --Mdir $(OBJ_DIR) $(RTL_SRCS) $(CXX_SRC) \
		-CFLAGS "$(CFLAGS)" -LDFLAGS "$(LDFLAGS)"

sim: $(SIM)

lint:
	verilator --lint-only -Wno-fatal --top-module $(TOP) \
		$(addprefix -I,$(INC_DIRS)) $(RTL_SRCS)
