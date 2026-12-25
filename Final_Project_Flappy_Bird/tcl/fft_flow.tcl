set root [file dirname [file dirname [file normalize [info script]]]]
cd $root
file mkdir build
open_project -reset build/fft
set_top b7_fft
add_files hls/fft.cpp
add_files hls/accelerator.cpp
add_files -tb tb/accelerator_tb.cpp -cflags "-I\"$root/tb\""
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
