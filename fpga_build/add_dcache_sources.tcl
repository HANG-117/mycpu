# Add the DCache and its two-cycle DRAM transaction wrapper to the existing
# Vivado project.  Run once after cloning or after recreating the project:
#   vivado -mode batch -source fpga_build/add_dcache_sources.tcl

set script_dir [file dirname [file normalize [info script]]]
set repo_root  [file normalize [file join $script_dir ..]]
set project    [file join $repo_root vivado_project myCPU myCPU.xpr]

open_project $project

set new_sources [list \
    [file join $repo_root rtl core dcache.sv] \
    [file join $repo_root rtl soc dram_backend.sv]]

foreach source $new_sources {
    if {[llength [get_files -quiet $source]] == 0} {
        add_files -norecurse $source
    }
    set_property file_type SystemVerilog [get_files $source]
}

update_compile_order -fileset sources_1
close_project

puts "DCache sources added to $project"
