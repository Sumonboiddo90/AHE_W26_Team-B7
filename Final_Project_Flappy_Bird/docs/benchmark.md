# Comparing the two FFT paths

Use bench/fft_benchmark.c in a standalone app separate from sw/main.c. The input repeats one 8-sample cycle of a 2 kHz tone sampled at nominal 16 kHz to fill 1,024 signed samples. The expected global peak is 128. Each path gets one warm-up and 100 measured repetitions. The C function fft_peak and the HLS wrapper both return the strongest bin in 1–511. Firmware pitch mapping, acquisition and terminal I/O are excluded.

The [build workflow](build.md) produces measure.elf for system and accelerated. Use the same accelerated XSA and ELF for a paired comparison. Check the SDT driver's initialization by base address and its Write_samples_Bytes, Start, IsDone and Get_return functions against the exported xb7_fft.h. Check timer address 0x41C00000 and accelerator address 0x44A00000. TIMER_HZ defaults to 100 MHz. Set the actual timer rate before interpreting intervals. Note processor clock, compiler options, FPU, cache settings and design revision. Timer ticks only equal CPU cycles if their clocks match.

Set a breakpoint at the final return in main. Disable periodic debugger reads during the loop. Check benchmark.finished=1, error=0, mismatches=0, last_sw=128 and software.n=100. An accelerated run must also show with_hls=1, hardware_total.n=100 and last_hw=128. Capture the benchmark structure and matching build reports.

| Measurement | Interval |
|---|---|
| empty | Two consecutive timer reads |
| software | Frame in local memory through C peak result |
| transfer | Writing 2,048 input bytes to the accelerator |
| start_to_done | Start until software observes Done, including polling |
| hardware_total | Start of the write through return-value read, including intermediate timer reads |

Each entry stores n, sum_ticks, avg_ticks, max_ticks, avg_us and max_us. Overhead is reported separately. Never add transfer or start_to_done to hardware_total. For host-observed speedup use software.avg_us divided by hardware_total.avg_us. Kernel-only latency requires a separate ap_start-to-ap_done measurement. A synthesis estimate is different from either measurement. Processing throughput is 1,000,000 divided by mean microseconds per frame. Sustained update rate must also account for the 64 ms nominal acquisition interval, discarded samples and video scheduling.

Error 1 indicates a stuck timer, 2 driver initialization, 3 a short write, 4 a one-second timeout, 5 a bad warm-up peak and 6 a mismatch in the 100 runs. Discard timing claims for failed measurements. The host mock tests these errors and timer wrap using a synthetic counter. It supplies no board timings.
