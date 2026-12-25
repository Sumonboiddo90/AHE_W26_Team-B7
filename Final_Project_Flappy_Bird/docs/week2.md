# Week 2 evidence

The uploaded fft.cpp and fft_tb.cpp match the two Git blobs on sumon-fft at eaeadea byte for byte. They remain unchanged. The original screenshot dated 24 December 2026 shows Vitis HLS C simulation with zero errors and the target xc7a100tcsg324-1 at a requested 10 ns period. The IDE metadata identifies 2025.2. The workspace journal points to Flappy_Bird_HLS_Workspace. A separate Week 1 report was not present among these uploads.

| Tone | Expected bin | Original HLS C simulation | Repeated host C++ |
|---|---:|---:|---:|
| 1000 Hz | 64 | 64 | 64 |
| 2000 Hz | 128 | 128 | 128 |
| 3000 Hz | 192 | 192 | 192 |

These are six observations of three inputs. The simulator's elapsed wall time and the DFX runtime profile cannot measure FFT kernel latency.

Week2_check.cmd starts just the original whistle_fft function against 19 fixed vectors, followed by C synthesis. Its Tcl creates an isolated project with a timestamp and does not reset the original HLS workspace. Review build/week2_*/solution1/syn/report/whistle_fft_csynth.rpt. Keep any unknown latency or initiation interval marked unknown. The b7_fft adapter is a separate build for AXI-Lite.

The reference guide suggested isolating button tests, driving synthetic PDM and timing an identical frame 100 times. Those checks are included. Its 15,625 Hz example would put a 1 kHz signal at fractional bin 65.536. This design retains the 16 kHz target and bin 64 used in the existing code. The comparison uses unwindowed data on both paths. Noise and spectral leakage still need field tests.

The full Windows workflow is in [build.md](build.md). The additional 19 tests were run on the host. A mock verifies the Tcl command order only. No new AMD synthesis or board performance result is implied.
