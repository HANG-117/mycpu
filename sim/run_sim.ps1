# =============================================================================
# run_sim.ps1 — 一键运行所有仿真测试 (Windows PowerShell + iverilog/vvp)
#
# 前提：已安装 Icarus Verilog (iverilog/vvp 在 PATH 中)
# 运行：在 mycpu/sim 目录下执行:  .\run_sim.ps1
# =============================================================================

$ErrorActionPreference = "Stop"

# 路径设置
$ROOT    = Split-Path -Parent $MyInvocation.MyCommand.Path | Split-Path -Parent
$RTL     = "$ROOT\rtl\core"
$TOP     = "$ROOT\top"
$TB      = "$ROOT\sim\tb"
$OUT     = "$ROOT\sim\out"

# 创建输出目录
New-Item -ItemType Directory -Force -Path $OUT | Out-Null

$pass_all = $true

function Run-Test {
    param(
        [string]$Name,
        [string[]]$Sources
    )
    Write-Host ""
    Write-Host "========================================"  -ForegroundColor Cyan
    Write-Host "  Running: $Name"                         -ForegroundColor Cyan
    Write-Host "========================================"  -ForegroundColor Cyan

    $exe = "$OUT\$Name"
    $src = $Sources -join " "

    # 编译
    $compile_cmd = "iverilog -g2012 -I `"$RTL`" -o `"$exe`" $src"
    Write-Host "Compile: $compile_cmd"
    Invoke-Expression $compile_cmd
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[COMPILE FAILED] $Name" -ForegroundColor Red
        $global:pass_all = $false
        return
    }

    # 运行
    & vvp $exe
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[SIM FAILED] $Name" -ForegroundColor Red
        $global:pass_all = $false
    } else {
        Write-Host "[SIM OK] $Name" -ForegroundColor Green
    }
}

# ─────────────────────────────────────────────
# 1. ALU 单元测试
# ─────────────────────────────────────────────
Run-Test "tb_alu" @(
    "$TB\tb_alu.sv",
    "$RTL\alu.sv"
)

# ─────────────────────────────────────────────
# 2. Decoder 单元测试
# ─────────────────────────────────────────────
Run-Test "tb_decoder" @(
    "$TB\tb_decoder.sv",
    "$RTL\decoder.sv"
)

# ─────────────────────────────────────────────
# 3. ImmGen 单元测试
# ─────────────────────────────────────────────
Run-Test "tb_imm_gen" @(
    "$TB\tb_imm_gen.sv",
    "$RTL\imm_gen.sv"
)

# ─────────────────────────────────────────────
# 4. 流水线 IF->ID->EX 集成测试
# ─────────────────────────────────────────────
Run-Test "tb_pipeline_if_id_ex" @(
    "$TB\tb_pipeline_if_id_ex.sv",
    "$RTL\pc_reg.sv",
    "$RTL\if_stage.sv",
    "$RTL\if_id_regfile.sv",
    "$RTL\id_stage.sv",
    "$RTL\decoder.sv",
    "$RTL\imm_gen.sv",
    "$RTL\id_ex_reg.sv",
    "$RTL\ex_stage.sv",
    "$RTL\alu.sv"
)

# ─────────────────────────────────────────────
# 5. myCPU 全流水线集成测试
# ─────────────────────────────────────────────
Run-Test "tb_myCPU" @(
    "$TB\tb_myCPU.sv",
    "$TOP\myCPU.sv",
    "$RTL\pc_reg.sv",
    "$RTL\if_stage.sv",
    "$RTL\if_id_regfile.sv",
    "$RTL\id_stage.sv",
    "$RTL\decoder.sv",
    "$RTL\imm_gen.sv",
    "$RTL\id_ex_reg.sv",
    "$RTL\ex_stage.sv",
    "$RTL\alu.sv",
    "$RTL\ex_mem.sv",
    "$RTL\mem_stage.sv",
    "$RTL\mem_wb_reg.sv",
    "$RTL\wbu.sv",
    "$RTL\control.sv",
    "$RTL\regfile.sv"
)

# ─────────────────────────────────────────────
# 汇总
# ─────────────────────────────────────────────
Write-Host ""
Write-Host "========================================"
if ($pass_all) {
    Write-Host "  ALL SIMULATIONS PASSED" -ForegroundColor Green
} else {
    Write-Host "  SOME SIMULATIONS FAILED - see above" -ForegroundColor Red
}
Write-Host "========================================"
