# Two-minute demonstration

| Time | Lead | What to show |
|---|---|---|
| 0–15 s | Sumon | Introduce the Nexys A7 and the goal of controlling height with pitch. Identify whether the displayed evidence is simulation or hardware. |
| 15–35 s | Sumon | Show the paper glider, up/down controls, first gate and score. Explain the four-pixel gate step and one update per frame. |
| 35–55 s | Tuhin | Trace 2 MHz PDM through the CIC and the frozen buffer. Derive 16 kHz, a 64 ms block and 15.625 Hz per bin. |
| 55–75 s | Tuhin | Explain how a 2 kHz tone produces bin 128 and height 102. Show why silence holds position. |
| 75–95 s | Both | Show switching, collision, frozen score and restart. Use a physical whistle only after field verification. |
| 95–115 s | Both | Compare the matched FFT tests and identify the measurements still needed for a speed claim. |
| 115–120 s | Both | State the tested operating mode, limitations and next measurement. |

The supplied recording uses synthetic microphone input and a host processor model. Present it as a simulation. The first two crossings produce a binary score of two. After SW0 changes to buttons the glider strikes the next gate, then BTNC resets the score and the glider moves up.

For a real backup recording, keep the board, controls and monitor in view. Include microphone sound, the selected switch position and a visible restart. Retain the original recording and the matching build revision.
