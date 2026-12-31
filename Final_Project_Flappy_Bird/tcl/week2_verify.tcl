# Verify the unmodified sumon-fft function in an isolated HLS project.
# Run from the HLS console with: source tcl/week2_verify.tcl
set root [file dirname [file dirname [file normalize [info script]]]]
cd $root
foreach required {hls/fft.cpp tb/fft_golden_tb.cpp tb/golden_vectors/vectors.h} {
    if {![file isfile $required]} {error "Missing input: $required"}
}
source [file join $root tcl stage_hls.tcl]
set folder [file join week2_[clock format [clock seconds] -format %Y%m%d_%H%M%S]]
if {[file exists $folder]} {error "Existing project at $folder. Retry in a new second."}
puts "B7 project: [file normalize $folder]"
open_project $folder
set_top whistle_fft
add_files fft.cpp
add_files -tb fft_golden_tb.cpp
open_solution solution1 -flow_target vivado
set_part xc7a100tcsg324-1
create_clock -period 10 -name default
csim_design
puts "B7: C simulation completed. Starting baseline synthesis."
csynth_design
puts "B7 reports: [file normalize $folder/solution1/syn/report]"
close_project
