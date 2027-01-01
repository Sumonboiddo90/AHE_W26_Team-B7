# Whistle-Controlled Flappy Bird on Nexys A7

Team B7 · Hochschule Hamm-Lippstadt · Advanced Hardware Engineering
Team members: Sumon Boiddo and Md.Tawhidur Rahman Tuhin  
Supervisor: Prof. Dr.-Ing. Ali Hayek

**Vivado generated five standalone bitstreams. Physical tests are pending.** See [local verification](docs/local.md) for HLS and MicroBlaze status. A short [VGA recording](docs/B7_simulation.mp4) comes from registered RTL outputs, with the C application running on a host. No physical whistle or board recording is claimed.

## Windows build

Extract the entire project to a short new folder such as C:\B7. Run **Run_B7.cmd** from Final_Project_Flappy_Bird. This requires Python 3.9+ and AMD 2025.2 tools with Artix-7 support. The driver creates a fresh run directory, checks for outputs, and saves logs in B7_results.zip. It does not program the board, upload data or edit previous projects. Some stages can take hours. The old Week2_check.cmd remains a separate, smaller test of only the original FFT.

See the [build guide](docs/build.md) for directory names and recovery. Main design choices are in the [technical report](docs/B7_report.pdf) and [editable text](docs/final_report.md). Use the [plan](docs/plan.md) for the proposed two-person split, dates and approval status. The original interface proposal and its four-person history are preserved [here](docs/interface_contract.md).

## Play

Control a paper glider through moving gates. BTNU raises the glider, BTND lowers it, and BTNC restarts. Eight indicators at the top left show the score in binary, with the least significant bit on the right. A red border means game over. The standalone game works without a processor. In the integrated design SW0 selects buttons (0) or whistle input (1). The whistle path needs running firmware.

## Evidence and tools

| Topic | Files |
|---|---|
| Original FFT | [Week 2 evidence](docs/week2.md), [original screenshot](docs/Week2_FFT_CSimulation_PASS.png) |
| Host tests | [Icarus and FFT log](docs/simulation.txt), [integrated test](docs/full_path.txt), [reference table](docs/fft_results.md) |
| Display and audio | [Display](docs/display.md), [microphone](docs/audio.md), [detection](docs/fft_testing.md) |
| Resource estimates | [Yosys scope and commands](docs/xc7.md), [cell counts](docs/xc7_estimates.csv) |
| Board measurements | [Benchmark](docs/benchmark.md), [hardware record](docs/hardware.csv), [whistle trials](docs/whistle_trials.csv) |
| Presentation | [Demo and speaker outline](docs/demo.md) |

On Linux or WSL, from this directory, run the following checks separately.

~~~bash
bash tb/check.sh
python3 tb/test_build.py
bash tb/full_path.sh --extended
python3 tb/check_xc7.py
~~~

The first two use Icarus Verilog 12, GCC/G++, Tcl 8.6, Python 3 and NumPy. The full path also needs Verilator 5, Make and a C++ compiler. The final check uses Yosys and Berkeley ABC. See docs/build.md for optional video rendering. The source folders hdl, sw, hls, bench, tb, scripts and tcl contain RTL and XDC, firmware, the accelerator, a measurement app, tests, build automation and AMD Tcl respectively.

See [Windows results and remaining checks](docs/local.md) and [viva practice](docs/viva.md).
