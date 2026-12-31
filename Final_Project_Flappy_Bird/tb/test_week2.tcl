# Host orchestration test only. Use mock HLS commands to exercise the failure path.
set flow [file join [file dirname [file normalize [info script]]] .. tcl week2_verify.tcl]
set saved [pwd]
proc open_project {path} {
    if {![string match "week2_*" $path]} {error "unsafe project path"}
}
proc set_top {name} {if {$name ne "whistle_fft"} {error "wrong top"}}
proc add_files {args} {
    set src [lindex $args [expr {[lindex $args 0] eq "-tb"}]]
    if {![file exists $src]} {error "missing $src"}
    lappend ::steps $src
}
proc open_solution {args} {}
proc set_part {name} {if {$name ne "xc7a100tcsg324-1"} {error "wrong device"}}
proc create_clock {args} {if {[lindex $args 1] != 10} {error "wrong clock"}}
proc csim_design {} {
    lappend ::steps csim
    if {$::inject} {error "test failure"}
}
proc csynth_design {} {lappend ::steps synth}
proc close_project {} {lappend ::steps close}
foreach inject {0 1} {
    set steps {}
    set failed [catch {source $flow} message]
    if {$failed != $inject || ($inject && $message ne "test failure")} {error "Unexpected result: $message"}
    set expected {fft.cpp fft_golden_tb.cpp csim}
    if {!$inject} {lappend expected synth close}
    if {$steps ne $expected} {error "Unexpected steps: $steps"}
}
cd $saved
puts "PASS Week 2 Tcl command order and stop on C simulation error (mock commands only)"
