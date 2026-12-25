# Team B7 viva practice

**Why does 2 kHz give bin 128?** At 16,000 samples per second, 1,024 samples span 64 ms. The bin spacing is 15.625 Hz. Dividing 2,000 by that spacing gives 128. A clock error shifts the inferred frequency proportionally.

**Why might the two reported bins differ?** A loud low-frequency component can dominate the full spectrum. In the mixed case the global peak was bin 8, but the game accepted bin 144, or 2,250 Hz. Compare accelerators on the global peak and test pitch selection separately.

**What happens in silence?** The amplitude check fails. The controller retains its previous height. A noise peak can also fail the concentration test even when the signal is loud.

**Why freeze the sample buffer?** It prevents the CPU from reading a mixture of two frames. Samples arriving before acknowledgement can be lost. Measure overrun and consider ping-pong buffers if throughput is insufficient.

**Does a 64 ms window imply a 64 ms response?** No. Tone onset, filter delay, data transfer, computation and the next video update also affect response. Timestamp each boundary and measure end to end.

**Why can an accelerator be slower?** AXI-Lite transfers, polling and reading the result all take time. Compare total hardware ticks against software ticks for identical input and include the timer overhead.

**How does the game keep moving while the CPU works?** The FPGA generates video timing continuously and applies game updates once per frame. A stale pitch holds the last accepted height. Buttons remain available through SW0.

**What does positive slack prove?** The analyzed paths meet their specified constraints for that timing model. External microphone timing and actual monitor compatibility require separate checks.

**What evidence would justify a live whistle demo?** Record ten predetermined trials, including misses, with the same setup. The team target is at least eight hits. Keep a button demo ready and label all recorded simulations.
