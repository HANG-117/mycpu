# Build three implementation runs from the same synthesized checkpoint.
#
# Run this only after the RTL regressions and synth_1 have completed:
#   vivado -mode batch -source fpga_build/run_struct_timing_ab.tcl
#
# The runs share sources, constraints and synth_1.  Reports are written below
# vivado_project/myCPU/timing_ab so route variation can be compared without
# changing the RTL between samples.

set script_dir [file dirname [file normalize [info script]]]
set repo_root  [file normalize [file join $script_dir ..]]
set project    [file join $repo_root vivado_project myCPU myCPU.xpr]
set report_dir [file join $repo_root vivado_project myCPU timing_ab]

file mkdir $report_dir
open_project $project

set synth_run [get_runs -quiet synth_1]
if {[llength $synth_run] == 0} {
    error "synth_1 does not exist"
}
if {![string match "*Complete*" [get_property STATUS $synth_run]]} {
    error "synth_1 is not complete; run synthesis after functional regression first"
}

set run_cfgs [list \
    [list impl_struct_default    {Vivado Implementation Defaults}] \
    [list impl_struct_perf       {Performance_ExplorePostRoutePhysOpt}] \
    [list impl_struct_congestion {Congestion_SpreadLogic_high}]]

set run_names {}
foreach cfg $run_cfgs {
    lassign $cfg run_name strategy
    set run_obj [get_runs -quiet $run_name]
    if {[llength $run_obj] == 0} {
        create_run $run_name \
            -flow {Vivado Implementation 2023} \
            -strategy $strategy \
            -constrset constrs_1 \
            -parent_run synth_1
    } else {
        reset_run $run_name
        set_property STRATEGY $strategy [get_runs $run_name]
    }
    lappend run_names $run_name
}

# Let Vivado schedule the independent runs.  Each run stops after route so no
# bitstream is generated during this comparison.
launch_runs $run_names -to_step route_design -jobs 12
foreach run_name $run_names {
    wait_on_run $run_name
    set status [get_property STATUS [get_runs $run_name]]
    if {![string match "*Complete*" $status]} {
        error "$run_name failed: $status"
    }

    open_run $run_name
    report_timing_summary -delay_type min_max -max_paths 20 -report_unconstrained \
        -file [file join $report_dir ${run_name}_timing_summary.rpt]
    report_design_analysis -congestion \
        -file [file join $report_dir ${run_name}_congestion.rpt]
    report_utilization -hierarchical \
        -file [file join $report_dir ${run_name}_utilization_hier.rpt]
    close_design
}

set summary [open [file join $report_dir timing_ab_runs.txt] w]
foreach run_name $run_names {
    set run_obj [get_runs $run_name]
    puts $summary [format "%s\tSTATUS=%s\tWNS=%s\tTNS=%s" \
        $run_name \
        [get_property STATUS $run_obj] \
        [get_property STATS.WNS $run_obj] \
        [get_property STATS.TNS $run_obj]]
}
close $summary
close_project

