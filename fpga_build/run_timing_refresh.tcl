# Refresh synthesis and the primary implementation run after an RTL timing
# change.  Reports are kept in vivado_project/myCPU/timing_refresh.

set script_dir [file dirname [file normalize [info script]]]
set repo_root  [file normalize [file join $script_dir ..]]
set project    [file join $repo_root vivado_project myCPU myCPU.xpr]
set report_dir [file join $repo_root vivado_project myCPU timing_refresh]

file mkdir $report_dir
open_project $project

reset_run synth_1
launch_runs synth_1 -jobs 8
wait_on_run synth_1
if {![string match "*Complete*" [get_property STATUS [get_runs synth_1]]]} {
    error "synth_1 failed: [get_property STATUS [get_runs synth_1]]"
}

launch_runs impl_1 -to_step route_design -jobs 8
wait_on_run impl_1
if {![string match "*Complete*" [get_property STATUS [get_runs impl_1]]]} {
    error "impl_1 failed: [get_property STATUS [get_runs impl_1]]"
}

open_run impl_1
report_timing_summary -delay_type min_max -max_paths 20 -report_unconstrained \
    -file [file join $report_dir impl_1_timing_summary.rpt]
report_timing -delay_type max -max_paths 50 -nworst 10 \
    -file [file join $report_dir impl_1_top50_setup.rpt]
report_design_analysis -congestion \
    -file [file join $report_dir impl_1_congestion.rpt]
report_utilization -hierarchical \
    -file [file join $report_dir impl_1_utilization_hier.rpt]

set summary [open [file join $report_dir impl_1_summary.txt] w]
set run_obj [get_runs impl_1]
puts $summary [format "STATUS=%s\nWNS=%s\nTNS=%s" \
    [get_property STATUS $run_obj] \
    [get_property STATS.WNS $run_obj] \
    [get_property STATS.TNS $run_obj]]
close $summary

close_project
