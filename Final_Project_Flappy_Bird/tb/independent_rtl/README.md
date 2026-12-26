# Independent FFT RTL check

From the project root in a Windows command window with Vivado 2025.2.1 and Python on PATH, run the following after Vitis has generated the Verilog co-simulation project. Use a fresh short output path outside the repository.

    tb\independent_rtl\run.cmd build\fft\solution1\sim\verilog C:\temp\b7rtl01

This wrapper is for replay. The recorded test used the same design files and testbench with a local launcher. File names and floating-point libraries in lite.prj and run.cmd depend on the AMD version.

The test writes 512 packed sample words per frame over AXI-Lite, starts the FFT, polls the completion bit and reads the returned peak bin. The 10 ns clock models 100 MHz. The reported interval runs from the start write response to the successful status poll. It excludes sample transfer and reading the result, and includes polling delay. It does not measure board performance, continuous throughput or the HLS initiation interval.

The independent test uses the generated RTL and floating-point models. It does not change the result of the separate Vitis co-simulation flow.

## Recorded result on 26 December 2026

XSim 2025.2.1 returned the expected global peak bin on all 19 frames, including noise, silence, DC and clipping. Each completion poll occurred 338,674 cycles after the start write response (3.38674 ms at 100 MHz). See rtl_results.csv. This verifies peak selection only. The original Vitis co-simulation stopped after four frames due to memory exhaustion. Physical board validation remains pending.
