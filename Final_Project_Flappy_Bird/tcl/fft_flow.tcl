set root [file dirname [file dirname [file normalize [info script]]]]
cd $root
source [file join $root tcl stage_hls.tcl]
open_project -reset fft
set_top b7_fft
add_files fft.cpp
add_files accelerator.cpp
add_files -tb accelerator_tb.cpp
open_solution -reset solution1 -flow_target vivado
set_part xc7a100tcsg324-1
create_clock -period 10 -name default
csim_design
if {$stage ne "csim"} {csynth_design}
if {$stage eq "export"} {
    cosim_design -rtl verilog
    export_design -format ip_catalog
}
exit
