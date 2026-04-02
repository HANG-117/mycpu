# =============================================================================
# Makefile — 仿真测试（Linux/macOS + iverilog）
# 在 mycpu/sim 目录下运行：make all
# =============================================================================

ROOT    := $(shell realpath ..)
RTL     := $(ROOT)/rtl/core
TB      := $(ROOT)/sim/tb
OUT     := $(ROOT)/sim/out

IVERILOG := iverilog
VVP      := vvp
FLAGS    := -g2012 -I $(RTL)

.PHONY: all clean tb_alu tb_decoder tb_imm_gen tb_pipeline tb_mycpu

all: tb_alu tb_decoder tb_imm_gen tb_pipeline tb_mycpu

# ─────────────────────────────────────────────
# 1. ALU 单元测试
# ─────────────────────────────────────────────
tb_alu: $(OUT)/tb_alu
	@echo ""
	@echo "=============================="
	@echo "  Running: tb_alu"
	@echo "=============================="
	$(VVP) $(OUT)/tb_alu

$(OUT)/tb_alu: $(TB)/tb_alu.sv $(RTL)/alu.sv $(RTL)/core_defs.sv | $(OUT)
	$(IVERILOG) $(FLAGS) -o $@ $(TB)/tb_alu.sv $(RTL)/alu.sv

# ─────────────────────────────────────────────
# 2. Decoder 单元测试
# ─────────────────────────────────────────────
tb_decoder: $(OUT)/tb_decoder
	@echo ""
	@echo "=============================="
	@echo "  Running: tb_decoder"
	@echo "=============================="
	$(VVP) $(OUT)/tb_decoder

$(OUT)/tb_decoder: $(TB)/tb_decoder.sv $(RTL)/decoder.sv $(RTL)/core_defs.sv | $(OUT)
	$(IVERILOG) $(FLAGS) -o $@ $(TB)/tb_decoder.sv $(RTL)/decoder.sv

# ─────────────────────────────────────────────
# 3. ImmGen 单元测试
# ─────────────────────────────────────────────
tb_imm_gen: $(OUT)/tb_imm_gen
	@echo ""
	@echo "=============================="
	@echo "  Running: tb_imm_gen"
	@echo "=============================="
	$(VVP) $(OUT)/tb_imm_gen

$(OUT)/tb_imm_gen: $(TB)/tb_imm_gen.sv $(RTL)/imm_gen.sv | $(OUT)
	$(IVERILOG) $(FLAGS) -o $@ $(TB)/tb_imm_gen.sv $(RTL)/imm_gen.sv

# ─────────────────────────────────────────────
# 4. 流水线集成测试
# ─────────────────────────────────────────────
tb_pipeline: $(OUT)/tb_pipeline_if_id_ex
	@echo ""
	@echo "=============================="
	@echo "  Running: tb_pipeline_if_id_ex"
	@echo "=============================="
	$(VVP) $(OUT)/tb_pipeline_if_id_ex

$(OUT)/tb_pipeline_if_id_ex: $(TB)/tb_pipeline_if_id_ex.sv \
    $(RTL)/pc_reg.sv $(RTL)/if_stage.sv $(RTL)/if_id_regfile.sv \
    $(RTL)/id_stage.sv $(RTL)/decoder.sv $(RTL)/imm_gen.sv \
    $(RTL)/id_ex_reg.sv $(RTL)/ex_stage.sv $(RTL)/alu.sv \
    $(RTL)/core_defs.sv | $(OUT)
	$(IVERILOG) $(FLAGS) -o $@ \
	    $(TB)/tb_pipeline_if_id_ex.sv \
	    $(RTL)/pc_reg.sv $(RTL)/if_stage.sv $(RTL)/if_id_regfile.sv \
	    $(RTL)/id_stage.sv $(RTL)/decoder.sv $(RTL)/imm_gen.sv \
	    $(RTL)/id_ex_reg.sv $(RTL)/ex_stage.sv $(RTL)/alu.sv

# ─────────────────────────────────────────────
# 5. myCPU 全流水线集成测试
# ─────────────────────────────────────────────
tb_mycpu: $(OUT)/tb_myCPU
	@echo ""
	@echo "=============================="
	@echo "  Running: tb_myCPU"
	@echo "=============================="
	$(VVP) $(OUT)/tb_myCPU

TOP     := $(ROOT)/top

$(OUT)/tb_myCPU: $(TB)/tb_myCPU.sv \
    $(TOP)/myCPU.sv \
    $(RTL)/pc_reg.sv $(RTL)/if_stage.sv $(RTL)/if_id_regfile.sv \
    $(RTL)/id_stage.sv $(RTL)/decoder.sv $(RTL)/imm_gen.sv \
    $(RTL)/id_ex_reg.sv $(RTL)/ex_stage.sv $(RTL)/alu.sv \
    $(RTL)/ex_mem.sv $(RTL)/mem_stage.sv $(RTL)/mem_wb_reg.sv \
    $(RTL)/wbu.sv $(RTL)/control.sv $(RTL)/regfile.sv \
    $(RTL)/core_defs.sv | $(OUT)
	$(IVERILOG) $(FLAGS) -o $@ \
	    $(TB)/tb_myCPU.sv \
	    $(TOP)/myCPU.sv \
	    $(RTL)/pc_reg.sv $(RTL)/if_stage.sv $(RTL)/if_id_regfile.sv \
	    $(RTL)/id_stage.sv $(RTL)/decoder.sv $(RTL)/imm_gen.sv \
	    $(RTL)/id_ex_reg.sv $(RTL)/ex_stage.sv $(RTL)/alu.sv \
	    $(RTL)/ex_mem.sv $(RTL)/mem_stage.sv $(RTL)/mem_wb_reg.sv \
	    $(RTL)/wbu.sv $(RTL)/control.sv $(RTL)/regfile.sv

# ─────────────────────────────────────────────
# 创建输出目录
# ─────────────────────────────────────────────
$(OUT):
	mkdir -p $(OUT)

clean:
	rm -rf $(OUT)
	rm -f *.vcd
