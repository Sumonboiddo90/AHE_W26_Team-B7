cd [file dirname [file dirname [file normalize [info script]]]]
set target [lindex $argv 0]
set accel [expr {$target eq "accelerated"}]
switch -- $target {
    led {set top heartbeat; set pins heartbeat}
    controls {set top controls_test; set pins controls}
    bars - game {set top flappy_bird_top; set pins display}
    mic {set top mic_led_test; set pins {mic_led_test mic_pins}}
    system - accelerated {set top team_top; set pins {display team mic_pins}}
    default {error "Choose led, bars, controls, game, mic, system or accelerated"}
}
set out [file normalize build/$target]
file mkdir $out
set direct 1
create_project -in_memory -part xc7a100tcsg324-1
foreach src [glob hdl/*.v] {
    if {$top ne "team_top" && [file tail $src] eq "team_top.v"} continue
    read_verilog $src
}
foreach x $pins {read_xdc hdl/$x.xdc}
if {$accel} {
    set_property ip_repo_paths [file normalize build/fft/solution1/impl/ip] [current_project]
    update_ip_catalog
}
if {$top eq "team_top"} {source tcl/create_microblaze_system.tcl}
if {$target eq "bars"} {synth_design -top $top -generic PATTERN=1} else {synth_design -top $top}
opt_design
place_design
route_design
report_drc -file $out/drc.rpt
report_timing_summary -report_unconstrained -file $out/timing.rpt
report_utilization -hierarchical -file $out/resources.rpt
report_cdc -file $out/cdc.rpt
foreach kind {max min} {
    set path [get_timing_paths -delay_type $kind -max_paths 1]
    if {![llength $path] || [get_property SLACK $path]<0} {error "Check $kind timing"}
}
write_bitstream -force $out/$target.bit
if {$top eq "team_top"} {write_hw_platform -fixed -include_bit -force -file $out/$target.xsa}
