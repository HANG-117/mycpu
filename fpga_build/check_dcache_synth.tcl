# Re-run synthesis and emit the reports needed to validate DCache inference.
# Usage:
#   vivado -mode batch -source fpga_build/check_dcache_synth.tcl

set script_dir [file dirname [file normalize [info script]]]
set repo_root  [file normalize [file join $script_dir ..]]
set project    [file join $repo_root vivado_project myCPU myCPU.xpr]
set report_dir [file join $repo_root vivado_project myCPU myCPU.runs synth_1]

open_project $project
reset_run synth_1
launch_runs synth_1 -jobs 8
wait_on_run synth_1

set synth_status [get_property STATUS [get_runs synth_1]]
puts "SYNTH_STATUS=$synth_status"
if {![string match "*Complete*" $synth_status]} {
    error "Synthesis did not complete successfully"
}

open_run synth_1
set dcache_bram_cells [get_cells -hier -quiet -filter {
    (NAME =~ *u_dcache*) &&
    ((REF_NAME =~ RAMB18*) || (REF_NAME =~ RAMB36*))
}]
puts "DCACHE_BRAM_COUNT=[llength $dcache_bram_cells]"
foreach cell $dcache_bram_cells {
    puts "DCACHE_BRAM_CELL=$cell REF_NAME=[get_property REF_NAME $cell]"
}
if {[llength $dcache_bram_cells] == 0} {
    error "No block RAM primitive was found below u_dcache"
}

report_utilization -hierarchical -file [file join $report_dir dcache_utilization_hier.rpt]
check_timing -verbose -file [file join $report_dir dcache_check_timing.rpt]
report_timing_summary -file [file join $report_dir dcache_timing_summary.rpt]
close_project
