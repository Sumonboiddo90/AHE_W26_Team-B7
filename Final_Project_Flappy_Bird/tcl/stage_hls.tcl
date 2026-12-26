# Windows Vitis 2025.2.1 omitted nested design sources from csim.mk.
# Keep the C++ files beside the HLS projects, with the original include layout.
file mkdir [file join $root build golden_vectors]
cd [file join $root build]
foreach src {hls/fft.cpp hls/accelerator.cpp tb/fft_golden_tb.cpp tb/accelerator_tb.cpp tb/golden_vectors/vectors.h} {
    set dest [file tail $src]
    if {$dest eq "vectors.h"} {set dest [file join golden_vectors $dest]}
    set original [file join $root $src]
    if {![file exists $dest]} {
        file copy $original $dest
    } else {
        set a [open $original rb]
        set b [open $dest rb]
        set same [string equal [read $a] [read $b]]
        close $a
        close $b
        if {!$same} {error "Staged $dest differs. Use a fresh run directory."}
    }
}
