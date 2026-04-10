# =============================================================================
# test_pipeline.ps1 — 五级流水线 CPU 测试脚本
#
# 使用方法：
#   cd e:/2026source/model/mycpu/sim_mem
#   ../sim/run_sim_soc.ps1
#
# 或者直接编译运行：
#   iverilog -g2012 -o tb_soc soc_top_tb.v soc_top.v IROM.v DRAM.v riscv_xilinx_2r1w_sim.v ../rtl/core/*.sv ../top/myCPU.sv
#   vvp tb_soc
# =============================================================================

$ErrorActionPreference = "Stop"

$SCRIPT_DIR = $PSScriptRoot
$ROOT = Split-Path -Parent $SCRIPT_DIR

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  5-Stage Pipeline CPU Test" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# 编译所有 RTL 文件
$SOURCES = @(
    "$SCRIPT_DIR\soc_top.v",
    "$SCRIPT_DIR\IROM.v",
    "$SCRIPT_DIR\DRAM.v",
    "$SCRIPT_DIR\riscv_xilinx_2r1w_sim.v",
    "$ROOT\rtl\core\pc_reg.sv",
    "$ROOT\rtl\core\if_stage.sv",
    "$ROOT\rtl\core\if_id_regfile.sv",
    "$ROOT\rtl\core\id_stage.sv",
    "$ROOT\rtl\core\decoder.sv",
    "$ROOT\rtl\core\imm_gen.sv",
    "$ROOT\rtl\core\id_ex_reg.sv",
    "$ROOT\rtl\core\ex_stage.sv",
    "$ROOT\rtl\core\alu.sv",
    "$ROOT\rtl\core\ex_mem.sv",
    "$ROOT\rtl\core\mem_stage.sv",
    "$ROOT\rtl\core\mem_wb_reg.sv",
    "$ROOT\rtl\core\wbu.sv",
    "$ROOT\rtl\core\control.sv",
    "$ROOT\rtl\core\regfile.sv",
    "$ROOT\top\myCPU.sv"
)

$OUTPUT = "$SCRIPT_DIR\tb_soc"
$TB_TOP = "$SCRIPT_DIR\soc_top_tb.v"

# 检查 testbench 是否存在
if (-not (Test-Path $TB_TOP)) {
    Write-Host "[ERROR] Testbench not found: $TB_TOP" -ForegroundColor Red
    Write-Host "Please create soc_top_tb.v first" -ForegroundColor Yellow
    exit 1
}

$compile_str = $SOURCES -join " "
Write-Host ""
Write-Host "[COMPILE] iverilog -g2012 -o $OUTPUT $compile_str $TB_TOP" -ForegroundColor Yellow

iverilog -g2012 -I "$ROOT\rtl\core" -o $OUTPUT $compile_str $TB_TOP

if ($LASTEXITCODE -ne 0) {
    Write-Host "[FAIL] Compile failed" -ForegroundColor Red
    exit 1
}

Write-Host "[OK] Compile success" -ForegroundColor Green

# 运行
Write-Host ""
Write-Host "[RUN] vvp $OUTPUT" -ForegroundColor Yellow
vvp $OUTPUT

if ($LASTEXITCODE -ne 0) {
    Write-Host "[FAIL] Simulation failed" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Test Complete" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
