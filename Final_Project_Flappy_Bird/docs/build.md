# Building and running the B7 design

## Automatic Windows run

Keep the original Week 1 and Week 2 directories intact. Extract the new archive to a separate short path, for example C:\B7. Double-click Run_B7.cmd. It invokes scripts/run_all.py, which copies only the source and build scripts into a fresh run directory. Unless B7_RUNS is set, that directory is build\run_<unique> inside the project. Python 3.9 or later is required. The launcher checks the Python launcher, the AMD bundled interpreter and Python on PATH. Set B7_PYTHON to an absolute python.exe path if needed.

The driver looks for 2025.2.1, then 2025.2, under C:\AMDDesignTools, then tries PATH. Optional variables B7_HLS, B7_FPGA and B7_APP override the path to vitis-run.bat, vivado.bat and vitis.bat respectively. B7_CPU overrides the MicroBlaze instance discovered in the XSA. The driver keeps stage logs, preserves earlier runs and collects reports in B7_results.zip in the run directory. No files are sent anywhere. Logs can contain local paths. Review them before sharing.

| Stage | Expected file in the run directory |
|---|---|
| week2 | build/week2_*/solution1/syn/report/whistle_fft_csynth.rpt |
| led, bars, controls, game, mic | build/NAME/NAME.bit with timing.rpt and resources.rpt |
| system | build/system/system.bit and system.xsa |
| system_apps | build/system_apps/flight.elf and measure.elf |
| export | build/fft/solution1/impl/ip/component.xml and HLS reports |
| accelerated | build/accelerated/accelerated.bit and accelerated.xsa |
| accelerated_apps | build/accelerated_apps/flight.elf and measure.elf |

A failed audio, HLS or CPU stage leaves the button game available if its own implementation succeeds. Only dependent jobs are skipped. The summary records OK when a tool exits successfully and expected outputs exist. Review timing, constraints, DRC, CDC, synthesis and co-simulation reports before accepting a build. A successful build alone cannot verify the board.

## Manual recovery

From PowerShell inside an extracted source folder, use one relevant command at a time. Adjust the tool version in the paths. These direct commands reuse their individual build folders, unlike Run_B7.cmd. Save outstanding reports first.

~~~powershell
$V = 'C:\AMDDesignTools\2025.2\Vivado\bin\vivado.bat'
$H = 'C:\AMDDesignTools\2025.2.1\Vitis\bin\vitis-run.bat'
$A = 'C:\AMDDesignTools\2025.2.1\Vitis\bin\vitis.bat'
& $H --mode hls --tcl tcl/week2_verify.tcl
& $V -mode batch -source tcl/build_project.tcl -tclargs game
& $V -mode batch -source tcl/build_project.tcl -tclargs system
& $H --mode hls --tcl tcl/export_hls_ip.tcl
& $V -mode batch -source tcl/build_project.tcl -tclargs accelerated
$env:B7_ROOT = (Get-Location).Path
$env:B7_TARGET = 'system'
& $A -s scripts/build_embedded.py
~~~

Replace game with led, bars, controls or mic for the separate bitstreams. For the other platform use B7_TARGET=accelerated. The app builder expects a fresh target_apps directory. For an interactive HLS fallback, run the HLS launcher with --mode hls --itcl, change to the extracted project directory, and enter source tcl/week2_verify.tcl.

If the Vitis API or generated driver differs, first identify the failing stage in summary.txt. In Vitis Unified IDE create a platform from the corresponding XSA, choose the MicroBlaze CPU and standalone domain, and build. Make two Empty Applications. Both take sw/fft_software.c and sw/fft_software.h and link libm. The game uses sw/main.c. The measurement program uses bench/fft_benchmark.c. Keep their two main functions separate. Enable USE_HLS only on the accelerated platform after checking the generated SDT driver and memory map. Check that the linker map fits 128 KiB. Never include tb/mock in a board build.

## Physical verification

1. Switch off the Nexys A7-100T. Put JP3 on USB and use a data-capable Micro USB cable from the PC to J6 PROG. Connect the monitor's VGA cable, select VGA and power up the board.
2. Open Vivado Hardware Manager, Open Target, Auto Connect. Select the xc7a100t and Program Device. Use the led bitstream first. LED0 should complete a cycle about every 1.34 seconds.
3. Program bars, then controls, then game. Check eight bars, button indicators and a full game as described in [display.md](display.md).
4. Program mic and test [audio activity](audio.md). Save a photo and a record of quiet and active levels.
5. Program system.bit. Confirm buttons with SW0 down. In Vitis use Hardware Debug on the matching XSA and download flight.elf to mb. Resume execution. Inspect frames, samples, last_status and result. Halting the CPU can cause dropped samples.
6. Confirm the PCM rate with an ILA or oscilloscope, verify bins and accepted heights, then switch SW0 up for the ten trials. Return to button control if the microphone path cannot be validated.
7. For hardware comparison load the matching accelerated.bit and measure.elf. Use the [benchmark procedure](benchmark.md). Never use a mismatched XSA and bitstream.

## Simulated video

bash tb/render_demo.sh uses Verilator, GCC, FFmpeg with libx264 and drawtext, and the DejaVu Sans font. It writes build/B7_simulation.mp4 and build/full_path.txt. The top 640 × 480 pixels are captured from registered RGB outputs. The caption strip is added after simulation. The recording is silent. It cannot replace a physical board video.

## Local Windows recovery

The driver now isolates AMD settings in the run directory on Windows. Set B7_DIRECT=1 in the build shell to select tcl/direct.tcl. This uses in-memory synthesis and avoids project-mode CScript launches. Keep both modes available for comparison. Run in a fresh directory, particularly for the generated block design. The direct flow checks routed setup and hold before bitstream generation. Confirm external timing and configuration bank properties independently.

Use python tb/test_glider.py for the arithmetic comparison. It does not simulate the register pipeline.

## Polling firmware and HLS recovery

Run python scripts/build_polling.py PATH_TO_SYSTEM to rebuild the software-only firmware in a fresh sibling directory. The supplied archive places system.bit and system.xsa in evidence/system. Add --verify to check the packaged ELFs there instead. The script uses the installed 2025.2.1 mb-gcc, libgloss startup support and libnosys for unused console services. There is no console device. This is a separate build path from the Vitis BSP. Use flight.elf or measure.elf individually, never both at once.

Retry_HLS.cmd starts only the two HLS stages. The isolated Windows session could not start the AMD MSYS utility. Run the launcher from a regular Windows terminal in an extracted short project path to establish whether that failure is environment-specific. No programming or network actions are included.
