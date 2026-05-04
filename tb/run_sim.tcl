# ============================================================
# run_sim.tcl  —  Vivado batch 模式仿真脚本
# 使用方法：
#   vivado -mode batch -source tb/run_sim.tcl
# 可通过参数切换测试用例（默认 TEST_CASE=0, IROM_MODE=0）：
#   vivado -mode batch -source tb/run_sim.tcl -tclargs 0 0
# ============================================================

# --- 解析参数（TEST_CASE  IROM_MODE）---
set test_case 0
set irom_mode 0
if { [llength $argv] >= 1 } { set test_case [lindex $argv 0] }
if { [llength $argv] >= 2 } { set irom_mode [lindex $argv 1] }

puts "============================================================"
puts " Run Simulation: TEST_CASE=$test_case  IROM_MODE=$irom_mode"
puts "============================================================"

# --- 工作目录（工程根目录）---
set ROOT [file normalize [file join [file dirname [info script]] ..]]
puts " Project root: $ROOT"

# --- 创建内存工程（不保存到磁盘）---
create_project -in_memory -part xc7k325tffg900-2

# --- 设置仿真工作目录 ---
set SIM_DIR [file join $ROOT tb sim_out]
file mkdir $SIM_DIR

# --- 收集所有源文件 ---
# 1. Package 文件（必须最先编译）
set pkg_files [glob -nocomplain [file join $ROOT rtl package *.sv]]
# 2. RTL core 文件
set core_files [glob -nocomplain [file join $ROOT rtl core *.sv]]
# 3. core_top
set top_files  [glob -nocomplain [file join $ROOT rtl core_top *.sv]]
# 4. Testbench
set tb_files   [list [file join $ROOT tb tb_cpu_bram.sv]]

# 合并文件列表（package 最先）
set all_sv [concat $pkg_files $core_files $top_files $tb_files]

puts "\n--- Source files to compile ---"
foreach f $all_sv { puts "  $f" }
puts "-------------------------------\n"

# --- 添加仿真源文件 ---
foreach f $all_sv {
    add_files -fileset sim_1 -norecurse $f
}
set_property file_type {SystemVerilog} [get_files -filter {FILE_TYPE == SystemVerilog} -of_objects [get_filesets sim_1]]

# --- 设置仿真顶层和参数 ---
set_property top tb_cpu_bram [get_filesets sim_1]
set_property -name {xsim.simulate.runtime} -value {5ms} -objects [get_filesets sim_1]

# 通过 generic 传入参数
set_property generic "TEST_CASE=$test_case IROM_MODE=$irom_mode" [get_filesets sim_1]

# --- 运行仿真 ---
puts "\n[Tcl] Launching behavioral simulation..."
launch_simulation -simset sim_1 -mode behavioral

puts "\n[Tcl] Running simulation..."
run all

puts "\n[Tcl] Simulation complete."
close_sim
