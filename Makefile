# ==============================================================================
# MyCPU —— RV32IM_Zicsr 六级流水线 CPU
#   Verilator 仿真 + Spike 差分验证 + 裸机 C / 官方 RV32UI / CSR 测试 + RT-Thread
#   常用命令见 `make help`，参数都可以在命令行覆盖，例如 `make run TEST=sort`。
# ==============================================================================
# 规则按用途拆在 mk/ 目录：
#   mk/config.mk   工具链、路径、公共参数
#   mk/sim.mk      Verilator 仿真器编译与 lint
#   mk/sw.mk       裸机测试程序编译
#   mk/test.mk     运行与回归
#   mk/rtos.mk     RT-Thread Nano 镜像
# ==============================================================================

.DEFAULT_GOAL := help

include mk/config.mk
include mk/sim.mk
include mk/sw.mk
include mk/test.mk
include mk/rtos.mk

.PHONY: help clean

# ================================================================ 帮助
help:
	@echo "MyCPU 常用命令"
	@echo ""
	@echo "  编译"
	@echo "    make sim                 编译 Verilator 仿真器到 $(OBJ_DIR)"
	@echo "    make lint                Verilator lint 全部 RTL"
	@echo "    make sw                  编译 tests/src 的 C 测例并生成 HEX"
	@echo ""
	@echo "  运行"
	@echo "    make run TEST=smoke      编译并运行单个测例（默认开 Spike 差分）"
	@echo "    make test                跑 C + CSR 回归（SUITES 可换套件）"
	@echo "    make csr                 只跑 CSR / 异常 / 中断定向测试"
	@echo "    make rtos                编译并运行 RT-Thread Nano 镜像"
	@echo ""
	@echo "  参数"
	@echo "    DIFFTEST=0|1             是否用 Spike 做参考模型（默认 $(strip $(DIFFTEST))）"
	@echo "    TEST=<名字>              测例名，对应 tests/elf/<名字>（默认 $(strip $(TEST))）"
	@echo "    MAX_CYCLES=N             单测最大周期（默认 $(strip $(MAX_CYCLES))）"
	@echo "    WAVE=1                   输出 VCD 波形到 $(BUILD_DIR)/wave/"
	@echo "    RTOS_APP=smoke|coremark  RT-Thread 镜像类型（默认 $(strip $(RTOS_APP))）"
	@echo "    SUITES=c_tests,csr       make test 的回归套件（默认 $(strip $(SUITES))）"
	@echo "    JOBS=N                   verilator 并行度（默认 $(strip $(JOBS))）"
	@echo ""
	@echo "  清理"
	@echo "    make clean               删除 $(BUILD_DIR)/ 与测例产物"

# ================================================================ 清理
clean:
	rm -rf $(BUILD_DIR) obj_dir
	rm -rf tests/elf tests/bin tests/hex tests/hex_ram tests/dump tests/logs
	rm -rf regression/reports
	-$(MAKE) -C mycpu_rtthread_nano clean
	-$(MAKE) -C csr_test clean
