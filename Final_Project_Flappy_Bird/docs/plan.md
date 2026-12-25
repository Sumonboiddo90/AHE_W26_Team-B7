# Team B7 progress and schedule

The initial check on 25 December 2026 found main at 9ec0a1e and sumon-fft at eaeadea. [PR 1](https://github.com/Sumonboiddo90/AHE_W26_Team-B7/pull/1) was open at inspection. The [original interface](interface_contract.md) preserves the historical team and the unconfirmed sign-off boxes. Sumon Boiddo and Md.Tawhidur Rahman Tuhin are the proposed active pair. Confirm the change with the supervisor. These are responsibilities, not an attribution of computer-generated work to students.

## Sumon

- [x] Original FFT and testbench matched the upload. The screenshot records three C-simulation passes.
- [x] Display, all 256 heights, button handling, gates, scoring and the adapter have host tests.
- [ ] Obtain AMD synthesis and timing logs, verify VGA on the board, inspect HLS latency and resource use, and export the IP after RTL co-simulation.
- [ ] Review Tuhin's proposed changes and coordinate the report.

## Md.Tawhidur Rahman Tuhin

- [x] Synthetic PDM, frozen memory, C FFT, golden inputs and height mapping were exercised locally.
- [x] The host compiled the same C polling loop with model GPIO. It read actual simulated PCM samples.
- [ ] Validate the MicroBlaze platform and ELF, measure microphone timing and real noise, and collect ten trials.
- [ ] Check the matched benchmark on the board and review Sumon's proposed changes.

## Shared

- [x] System simulation, software reference checks, initial resource estimates and the English build guide are available.
- [ ] Confirm board access and responsibility changes. Rebuild the AMD projects from a clean copy. Verify both modes and store hardware evidence.
- [ ] Replace pending report entries with measured data, confirm actual contributions, comply with the course AI rules, rehearse and record a board demo.

The original local branches remain separate. team-release-checks extends team-board-checks, which follows team-integration. The individual feature branches include overlapping snapshots, so avoid opening duplicate PRs. Get permission before a push and complete cross-review before merging. Hold a short meeting on Mondays and Thursdays. Share a blocker and its first error after one day.

| Day | Sumon | Tuhin |
|---|---|---|
| Dec 25 | Check original sources | Arrange board access |
| Dec 26 | LED and color bars | Quiet and active levels |
| Dec 27 | Buttons and reset | Microphone clock and channel |
| Dec 28 | Game and scoring | PCM rate and clipping |
| Dec 29 | Collision recording | Buffer ownership |
| Dec 30 | HLS vectors | Block design and addresses |
| Dec 31 | Synthesis report | XSA and BSP |
| Jan 1 | Timing review | ELF and timer |
| Jan 2 | RTL co-simulation and IP | Peak and noise floor |
| Jan 3 | Preserve game bitstream | Freeze threshold and band |
| Jan 4 | Mode and reset | Read frames over GPIO |
| Jan 5 | Verify display heights | Rehearse target zones |
| Jan 6 | Record ten outcomes | Run physical trials and decide |
| Jan 7 | Integrate IP | Driver and timeout |
| Jan 8 | Resource reports | Matched timing |
| Jan 9 | Timing and CDC | Mismatches and dropped samples |
| Jan 10 | Select stable build | Validate evidence |
| Jan 11 | Clean Vivado rebuild | Clean Vitis rebuild |
| Jan 12 | Assemble report | Audio results and references |
| Jan 13 | Check submission archive | Follow README independently |
| Jan 14 | Submit and retain receipt | Verify submitted copy |
| Jan 15 | Design slides | Results slides |
| Jan 16 | Button rehearsal | Audio rehearsal |
| Jan 17 | Board demo video | Check sound and picture |
| Jan 18 | Timed rehearsal | Prepare questions |
| Jan 19 | Resolve outstanding issues | Check units |
| Jan 20 | Offline backup | Cables and board |
| Jan 21 | Presentation | Demonstration |

If fewer than 8 of 10 attempts qualify or the evidence is missing, use buttons as the primary demonstration. Retain the microphone results. Defer optional optimization before sacrificing the stable build and discuss major scope changes with the supervisor.

The [local checklist](local.md) records the latest build evidence and supersedes earlier pending entries.
