# Fast out-of-context synthesis used to verify synchronous BRAM inference without
# touching the open Vivado project or its synthesis run directory.

set script_dir [file dirname [file normalize [info script]]]
set repo_root  [file normalize [file join $script_dir ..]]
set report_dir [file join $repo_root fpga_build reports]
file mkdir $report_dir

read_verilog -sv [file join $repo_root rtl core dcache.sv]
synth_design -top dcache -part xc7k325tffg900-2 -flatten_hierarchy none
create_clock -name clk -period 4.000 [get_ports clk]

set bram_cells [get_cells -hier -quiet -filter {
    (REF_NAME =~ RAMB18*) || (REF_NAME =~ RAMB36*)
}]
puts "DCACHE_OOC_BRAM_COUNT=[llength $bram_cells]"
foreach cell $bram_cells {
    puts "DCACHE_OOC_BRAM_CELL=$cell REF_NAME=[get_property REF_NAME $cell]"
}
if {[llength $bram_cells] == 0} {
    error "DCache did not infer any block RAM"
}

report_utilization -hierarchical -file [file join $report_dir dcache_ooc_utilization.rpt]
check_timing -verbose -file [file join $report_dir dcache_ooc_check_timing.rpt]
report_timing_summary -file [file join $report_dir dcache_ooc_timing_summary.rpt]
