# Configure the Vivado project for the RT-Thread CoreMark FPGA image.
#
# Usage from repo root:
#   vivado -mode batch -source fpga_build/rtthread_coremark_os_mode.tcl -tclargs 9600
#   vivado -mode batch -source fpga_build/rtthread_coremark_os_mode.tcl -tclargs 115200

set uart_baud "9600"
if {[llength $argv] > 0} {
    set first_arg [lindex $argv 0]
    if {$first_arg eq "setup"} {
        if {[llength $argv] > 1} {
            set uart_baud [lindex $argv 1]
        }
    } elseif {$first_arg eq "build"} {
        puts "ERROR: automatic Vivado build flow has been removed; use setup, then run synthesis/implementation/bitstream in the Vivado GUI"
        exit 1
    } else {
        set uart_baud $first_arg
    }
}
if {[llength $argv] > 1} {
    if {[lindex $argv 0] ne "setup"} {
        puts "ERROR: usage is: rtthread_coremark_os_mode.tcl ?setup? ?uart_baud?"
        exit 1
    }
}
if {[llength $argv] > 2} {
    puts "ERROR: usage is: rtthread_coremark_os_mode.tcl ?setup? ?uart_baud?"
    exit 1
}

if {![regexp {^[0-9]+$} $uart_baud] || $uart_baud <= 0} {
    puts "ERROR: uart_baud must be a positive decimal integer"
    exit 1
}

proc read_text_file {path} {
    set fd [open $path r]
    set data [read $fd]
    close $fd
    return $data
}

proc write_text_file {path data} {
    set fd [open $path w]
    puts -nonewline $fd $data
    close $fd
}

proc rewrite_project_defines {project_file uart_baud} {
    set text [read_text_file $project_file]
    set filtered_lines [list]

    foreach line [split $text "\n"] {
        if {[regexp {<Verilog_Define Name="(CPU_UART_CONSOLE|BOARD_DIAG_LED|CPU_UART_BAUD_RATE|USE_TWIN_CONTROLLER_CONSOLE)"} $line]} {
            continue
        }
        lappend filtered_lines $line
    }

    set text [join $filtered_lines "\n"]
    set defines_xml "        <Verilog_Define Name=\"CPU_UART_CONSOLE\"/>\n"
    append defines_xml "        <Verilog_Define Name=\"BOARD_DIAG_LED\"/>\n"
    append defines_xml "        <Verilog_Define Name=\"CPU_UART_BAUD_RATE\" Val=\"$uart_baud\"/>\n"

    if {![regsub {(<Option Name="TopModule" Val="top"/>\r?\n)} $text "\\1$defines_xml" text]} {
        puts "ERROR: could not locate sources_1 TopModule=top in $project_file"
        exit 1
    }

    write_text_file $project_file $text
}

proc validate_project_defines {project_file uart_baud} {
    set text [read_text_file $project_file]

    if {![regexp {<Verilog_Define Name="CPU_UART_CONSOLE"\s*/>} $text]} {
        puts "ERROR: CPU_UART_CONSOLE was not written into $project_file"
        exit 1
    }
    if {![regexp {<Verilog_Define Name="BOARD_DIAG_LED"\s*/>} $text]} {
        puts "ERROR: BOARD_DIAG_LED was not written into $project_file"
        exit 1
    }
    if {![regexp "<Verilog_Define Name=\"CPU_UART_BAUD_RATE\" Val=\"$uart_baud\"\\s*/>" $text]} {
        puts "ERROR: CPU_UART_BAUD_RATE=$uart_baud was not written into $project_file"
        exit 1
    }
    if {[regexp {<Verilog_Define Name="USE_TWIN_CONTROLLER_CONSOLE"} $text]} {
        puts "ERROR: USE_TWIN_CONTROLLER_CONSOLE is set; this would select the legacy non-CPU UART path"
        exit 1
    }
}

set script_dir [file dirname [file normalize [info script]]]
set repo_root [file normalize [file join $script_dir ".."]]
set project_file [file join $repo_root "vivado" "mycpu" "mycpu.xpr"]
set fpga_image_dir [file join $repo_root "rtthread-nano-3.1.5" "rt-thread" "bsp" "mycpu" "build" "fpga"]
set irom_coe [file join $fpga_image_dir "rtthread_coremark.irom.coe"]
set dram_coe [file join $fpga_image_dir "rtthread_coremark.dram.coe"]

foreach required_file [list $project_file $irom_coe $dram_coe] {
    if {![file exists $required_file]} {
        puts "ERROR: missing required file: $required_file"
        exit 1
    }
}

open_project $project_file

set srcset [get_filesets sources_1]
set rtl_defines [list CPU_UART_CONSOLE BOARD_DIAG_LED CPU_UART_BAUD_RATE=$uart_baud]
set_property verilog_define $rtl_defines $srcset

set irom_ip [get_ips IROM]
set bram_ip [get_ips BRAM]

if {[llength $irom_ip] != 1} {
    puts "ERROR: expected exactly one IROM IP"
    exit 1
}

if {[llength $bram_ip] != 1} {
    puts "ERROR: expected exactly one BRAM IP"
    exit 1
}

set_property -dict [list \
    CONFIG.depth 16384 \
    CONFIG.data_width 32 \
    CONFIG.coefficient_file $irom_coe \
] $irom_ip

set_property -dict [list \
    CONFIG.Memory_Type Single_Port_RAM \
    CONFIG.Write_Width_A 32 \
    CONFIG.Read_Width_A 32 \
    CONFIG.Write_Depth_A 65536 \
    CONFIG.Use_Byte_Write_Enable true \
    CONFIG.Byte_Size 8 \
    CONFIG.Coe_File $dram_coe \
] $bram_ip

generate_target all [list $irom_ip $bram_ip]
catch {export_ip_user_files -of_objects [list $irom_ip $bram_ip] -no_script -sync -force -quiet}

foreach run_name {impl_1 synth_1} {
    if {[llength [get_runs $run_name -quiet]] > 0} {
        if {[catch {reset_run $run_name} msg]} {
            puts "WARNING: could not reset $run_name: $msg"
        } else {
            puts "Reset Vivado run $run_name; rerun it manually in the GUI."
        }
    }
}

close_project

rewrite_project_defines $project_file $uart_baud
validate_project_defines $project_file $uart_baud

puts "RT-Thread CoreMark OS mode configured:"
puts "  project       = $project_file"
puts "  defines       = CPU_UART_CONSOLE BOARD_DIAG_LED CPU_UART_BAUD_RATE=$uart_baud"
puts "  uart_baud     = $uart_baud"
puts "  image         = rtthread_coremark"
puts "  irom_coe      = $irom_coe"
puts "  dram_coe      = $dram_coe"
puts "  runs          = synth_1/impl_1 reset; run synthesis, implementation, and bitstream manually"
