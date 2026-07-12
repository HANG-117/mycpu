# Fast out-of-context synthesis used to verify LUTRAM inference without
# touching the open Vivado project or its synthesis run directory.

set script_dir [file dirname [file normalize [info script]]]
set repo_root  [file normalize [file join $script_dir ..]]
set report_dir [file join $repo_root fpga_build reports]
file mkdir $report_dir

read_verilog -sv [file join $repo_root rtl core dcache.sv]
synth_design -top dcache -part xc7k325tffg900-2 -flatten_hierarchy none
report_utilization -hierarchical -file [file join $report_dir dcache_ooc_utilization.rpt]
check_timing -verbose -file [file join $report_dir dcache_ooc_check_timing.rpt]
