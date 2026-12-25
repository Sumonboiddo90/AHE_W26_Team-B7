# Preliminary 7-series mapping

Yosys 0.52 ran synth_xilinx -family xc7 -flatten and check -assert. The [cell counts](xc7_estimates.csv) describe mapping before placement and routing. They do not establish clock closure or actual Vivado utilization.

| Standalone game | LUT1–LUT6 sum | CARRY4 | DSP48E1 | FD registers |
|---|---:|---:|---:|---:|
| Original implementation at 8ad43a6 | 4,522 | 1,358 | 3 | 133 |
| Position table at 725a994 | 354 | 67 | 1 | 142 |
| Current table with explicit coordinate width | 412 | 67 | 1 | 142 |

The earlier solution divided by 255 during gameplay. With only 256 possible input heights, precomputing a constant table avoids the large divider. Every height code was compared with the original formula. Registering the same next coordinate used for collision testing retains the update frame.

The audio front end mapped to one RAMB18E1. The same buffer appears in system_shell. Yosys flagged width resizing for the primitive's data, parity and write-enable ports. Verify the final memory configuration and timing in Vivado. system_shell uses a black box in place of the processor and excludes the MicroBlaze subsystem, its local memory, AXI fabric and HLS accelerator. It cannot provide a full-system area comparison.

Run python3 tb/check_xc7.py --master /path/to/Nexys-A7-100T-Master.xdc to compare the constraints with the original [Digilent file](https://github.com/Digilent/digilent-xdc/blob/master/Nexys-A7-100T-Master.xdc). Without --master the script checks port coverage and duplicate pin assignments only. The audio submodule has no independent board pins.
