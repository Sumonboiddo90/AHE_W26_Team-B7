# Whistle-controlled flight on Nexys A7

Whistle-Controlled Flappy Bird on Nexys A7 is the B7 course project at Hochschule Hamm-Lippstadt, supervised by Prof. Dr.-Ing. Ali Hayek. The prototype uses an original paper glider and moving gates.

Simulated VGA evidence in B7_simulation.mp4. First gate at the center height. Higher pitch moves the glider upward.

### Research question

Can whistle pitch steer a live FPGA game while the display stays responsive? The second goal is to compare a software FFT on MicroBlaze with a hardware accelerator using identical samples and the same peak search.

### What the current evidence supports

In simulation the C application processed 126 audio blocks across 485 VGA frames. Synthetic whistles guided the glider through two gates. Switching to buttons, colliding and restarting also passed. The program ran on a host with a model of the register connection.

The uploaded Week 2 C++ code passed three original tests. Both the C and C++ paths matched NumPy on 19 reference frames. These tests establish functional agreement on those inputs. The actual board response and speedup still require measurements.

### Release status

Vivado produced five standalone bitstreams, including the button game. Physical tests, HLS verification and team review remain open.

## One clock drives the display and game

The Digilent Nexys A7-100T carries an Artix-7 XC7A100T. The Vivado target is xc7a100tcsg324-1. The design uses a 100 MHz system clock and enables one pixel every four cycles. RGB has four bits per channel and is zero during blanking.

| Scan direction | Visible | Front porch | Negative sync | Back porch | Total |
| --- | --- | --- | --- | --- | --- |
| Horizontal | 640 | 16 | 96 | 48 | 800 |
| Vertical | 480 | 10 | 2 | 33 | 525 |

At 25 MHz the line rate is 31.25 kHz and the frame rate is 25,000,000 / 420,000 = 59.52 Hz. The final pixel enables one game update per frame. The monitor must accept this timing. Restart keeps the sync counters running.

### Buttons and coordinates

Two registers synchronize each button. The input must stay stable for 5 ms. Up or down changes height by four units per frame, both together hold it, and limits saturate. Height 0 puts the glider at y = 464 and height 255 puts it at y = 0. A 256-entry table implements the rounded coordinate conversion.

### Scoring and collisions

The glider collision box spans 24 by 16 pixels. A gate moves left four pixels per frame and leaves a 144-pixel opening. The next glider and gate positions determine a hit. Passing the trailing edge earns one point. Eight lamps display the score up to 255. A collision freezes the score and adds a red border.

Simulated VGA evidence in B7_simulation.mp4. Third gate collision with the score held at two. Center-button restart and upward motion.

## How a whistle becomes a height

The FPGA sends a 2 MHz clock to the microphone, drives channel select low and captures the data on rising clock events. Internal logic stays on the 100 MHz clock. The microphone clock, data and channel select use J5, H5 and F5 respectively.

### From a one-bit stream to a frozen frame

Three integrators accumulate signed +1 and −1 values. After decimation by 125, three comb stages form the low-pass output. Gain is 125 cubed, or 1,953,125. The 24-bit arithmetic wraps consistently. A shift by six and saturation produce signed 16-bit PCM.

The nominal rate is 2,000,000 / 125 = 16,000 samples per second. Collecting 1,024 samples takes 64 ms and uses 2 KiB. When the buffer fills, the FPGA stops writing. The CPU reads it, asserts ACK and releases ACK to allow refill. Samples lost during this interval set an overrun flag.

### Frequency selection

A radix-2 transform uses ten butterfly stages. Its 15.625 Hz bin spacing follows from 16,000 / 1,024. Both implementations search bins 1 through 511 for the global peak. The C program also searches the whistle band from 1,000 to 3,500 Hz.

To qualify, a peak needs at least 500 equivalent PCM counts and 25% of the search power. A valid tone maps to round((Hz − 1000) × 255 / 2500). Invalid input leaves the last accepted position in place. A strong in-band musical tone could still be accepted.

| Synthetic input | Expected bin | C peak | HLS C++ peak | Height |
| --- | --- | --- | --- | --- |
| 1,000 Hz | 64 | 64 | 64 | 0 |
| 2,000 Hz | 128 | 128 | 128 | 102 |
| 3,000 Hz | 192 | 192 | 192 | 204 |

These three end-to-end audio tests start with a synthetic one-bit microphone stream. The simulated filter and sample buffer supply the same PCM frame to both host functions.

## Processor and accelerator interfaces

SW0 selects the control source. The game word reserves bit 0 for the synchronized switch and bits 15 through 8 for unsigned height. The other bits remain zero. The GPIO transport includes extra address and handshake fields outside this word.

| Address | Owner | Purpose |
| --- | --- | --- |
| 0x00000000 | MicroBlaze | 128 KiB local instruction and data memory |
| 0x40000000 | CPU writes | Sample index, ACK, height and write enable |
| 0x40000008 | CPU reads | PCM, ready, overrun and mode |
| 0x41C00000 | AXI Timer | Elapsed ticks for the benchmark |
| 0x44A00000 | Optional HLS IP | AXI-Lite input, start, done and peak result |

Vivado validated the local memory, GPIO and timer addresses. The optional HLS address remains provisional. BTNC resets the game and audio path. CPU_RESETN resets the processor and bus. The software waits for ready and allows a synchronous read before using each sample.

### Matched computation

The software version loads samples in bit-reversed order and uses precomputed sine and cosine tables. The original C++ kernel calculates the coefficients inside its butterfly loops. The wrapper transfers samples over AXI-Lite. These implementation choices make a measured comparison necessary.

The global peak alone cannot identify a valid whistle. In the mixed hum and whistle test, a 125 Hz hum produced global bin 8. The software correctly selected the 2,250 Hz whistle at bin 144 and mapped it to height 128. Firmware therefore retains the final control decision.

### Test boundary

The integrated Verilator run uses the production C polling function, RTL buffer and registered RGB output. It substitutes host register calls for a physical MicroBlaze and the AXI bus. It verifies data flow, frame behavior and pixel values. It cannot establish CPU speed, bus latency or electrical performance.

## Evidence and open measurements

| Check | Observed result |
| --- | --- |
| Original Vitis HLS screenshot | Three tones passed with zero C-simulation errors |
| Icarus regression | 12 RTL testbenches passed, including all 256 heights |
| Independent NumPy reference | 19 of 19 global peaks matched both implementations |
| Integrated simulation | 485 frames, 126 audio blocks, two gates and restart |
| Host benchmark model | 100 paired repetitions plus six fault cases passed |

### Preliminary 7-series mapping

The standalone game initially mapped to 4,522 LUT cells in Yosys. A precomputed height table reduced the earlier revision to 354. The pre-pipeline version mapped to 412. These counts sum LUT1 through LUT6, before placement and routing.

| Design | LUT cells | FD cells | CARRY4 | DSP48E1 | RAMB18E1 |
| --- | --- | --- | --- | --- | --- |
| Button game | 412 | 142 | 67 | 1 | 0 |
| Audio front end | 190 | 239 | 45 | 0 | 1 |
| System shell | 526 | 391 | 112 | 1 | 1 |

The system shell excludes the processor, AXI fabric, local CPU memory and HLS IP. Yosys reported BRAM port width adjustments. Check the implemented memory and full-system resources in Vivado before drawing conclusions about area.

### Measurement protocol

Use the same 2 kHz block and 100 measured repetitions after one warm-up. Record software mean and maximum ticks, transfer time, start-to-done polling and total hardware call time. Check both peak results on every run. Compare the total call against the software global peak, excluding microphone collection and game decisions.

Board execution times, update rate and incremental accelerator resources remain unmeasured. No speedup is claimed.

## Windows implementation results

Vivado 2025.2.1 targeted xc7a100tcsg324-1 at 100 MHz. The table shows routed results for the five standalone bitstreams. All five had zero total negative slack and zero unconstrained internal endpoints.

| Design | LUTs | Registers | Setup (ns) | Hold (ns) |
| --- | --- | --- | --- | --- |
| Heartbeat | 1 | 27 | 7.202 | 0.324 |
| Color bars | 30 | 37 | 6.159 | 0.236 |
| Controls | 18 | 68 | 5.891 | 0.122 |
| Button game | 283 | 162 | 2.389 | 0.139 |
| Microphone LEDs | 73 | 48 | 2.853 | 0.073 |

### Closing the VGA timing path

The first route missed setup by 0.745 ns at 12 endpoints. The longest path ran from the scan line counter to the blue output. The revised renderer registers the glider offsets and then registers the shape decision. Coordinates remain stable for four clocks per pixel, so the two stages settle before the output enable. No timing exception was added.

The original and revised shape predicates agreed for all 1,048,576 offset pairs in a Python arithmetic test. XSim could not execute the generated C compiler. The earlier integrated simulation therefore covers the original renderer only.

### Interpretation and limits

Vivado flagged CFGBVS-1 on each standalone design. Configuration bank voltage properties need confirmation. External I/O delays are incomplete, including the microphone input. The microphone LED test measures density variations. It does not establish PCM accuracy, whistle recognition or electrical timing.

### FFT and processor verification

Native Windows builds matched all 19 reference cases. AMD C simulation stopped before testing when MSYS failed to create a named object. Separate synthesis attempts for both FFT tops terminated during hardware transformation. Latency, initiation interval and accelerator area remain unknown.

Vivado validated the MicroBlaze block design with 128 KiB of shared memory. The initial integrated route missed setup by 0.927 ns in the original renderer.

## Integrated MicroBlaze build

The revised renderer closed the failing VGA path. Vivado generated system.bit and system.xsa on 25 December 2026. The configuration packets match from the synchronization word onward. The file headers differ.

| Routed metric | Result |
| --- | --- |
| Worst setup and hold slack | +1.804 ns and +0.106 ns |
| Total negative setup and hold slack | 0 ns |
| LUTs and flip-flops | 2,560 and 2,632 |
| Block RAM and DSP | 32 RAMB36, 1 RAMB18 and 3 DSP blocks |
| Internal unconstrained endpoints | 0 |

### Application builds

Vitis rejected the workspace as unwritable even after a successful file write. The local build therefore used AMD's MicroBlaze GCC 13.3.0 with the GNU standalone runtime and no console. These polling applications use the software FFT. Neither depends on an exported accelerator driver.

The XSA specifies a shared 128 KiB region starting at zero. Both little-endian executables enter at zero. The load spans include a 16 KiB stack and a 4 KiB heap. Load one application at a time.

| Image | Span in bytes | Purpose |
| --- | --- | --- |
| flight.elf | 59,632 | GPIO audio capture and pitch updates |
| measure.elf | 63,736 | Software FFT timing baseline |

### Remaining checks

Vivado classified all ten reported clock crossings as safe. Six input ports and fifteen output ports lack external delays. DRC flagged configuration voltage properties and fifteen SmartConnect nets with no routable loads. Confirm board configuration, microphone timing and reset behavior before relying on physical results. The board has not been programmed.

## Board demonstration and sign-off

### Physical acceptance

After authorization, program LED, color bars, individual controls, the game and the microphone in sequence. Check button response and a collision before connecting pitch control. Measure the microphone clock and PCM sample rate, then verify matched XSA and ELF files. Save the timing summary, resource reports and hardware photos.

For the 6 January decision, use ten preassigned low, middle and high targets. An invalid frame counts as a miss. Select whistle control for the main demonstration if at least eight trials succeed. Otherwise present the button game and disclose the microphone findings. The trial sheet is still empty.

### Team record

The proposed remaining roles are Sumon Boiddo for display, HLS and coordination, and Md.Tawhidur Rahman Tuhin for audio, MicroBlaze and testing. The historical four-person agreement remains on file. The proposed change requires confirmation. Attach actual commit, test and review evidence before crediting individual work.

The team supplied the original FFT and its C-simulation evidence. Codex assisted with prototype code, automation, host testing and this report. Confirm the course rules for AI assistance and document any required disclosures before submission.

### Conclusion

The combined simulation demonstrates pitch control, silent hold, scoring, button takeover and restart. Whether the real microphone is reliable enough for the demo and whether acceleration improves frame throughput remain open questions.

### References and evidence

[Digilent   /   Nexys A7 reference manual, section 14.2](https://digilent.com/reference/_media/reference/programmable-logic/nexys-a7/nexys-a7_rm.pdf)

[Digilent   /   Nexys A7-100T master constraints](https://github.com/Digilent/digilent-xdc/blob/master/Nexys-A7-100T-Master.xdc)

[AMD   /   UG1399 Vitis HLS](https://docs.amd.com/r/en-US/ug1399-vitis-hls)

[AMD   /   UG984 MicroBlaze processor](https://docs.amd.com/r/en-US/ug984-vivado-microblaze-ref)

[AMD   /   UG994 IP Integrator](https://docs.amd.com/r/en-US/ug994-vivado-ip-subsystems)

The project archive includes the host log, full-path log, vector table, mapping estimates and board data sheets. Submission is scheduled for 14 January 2027, followed by the presentation on 21 January.
