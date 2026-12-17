# Whistle-Controlled Flappy Bird on Nexys A7

## 1. Project Information

- University: Hochschule Hamm-Lippstadt (HSHL)
- Course: Advanced Hardware Engineering
- Supervisor: Prof. Dr.-Ing. Ali Hayek
- Team: B7
- Platform: Nexys A7-100T FPGA
- Status: Week 1 - In Progress

## 2. Project Overview

This project aims to implement a whistle-controlled Flappy Bird game on an FPGA using VGA display, an onboard PDM microphone, MicroBlaze and an HLS FFT hardware accelerator.

The game supports two control modes:

- Microphone-based whistle control
- Button-based fallback control

## 3. Team Members and Responsibilities

| Member | Responsibility |
|---|---|
| Sumon Boiddo | HLS FFT, integration, GitHub and coordination |
| Md Ratul Ahmed Alvi | VGA controller and game logic |
| Md Wasib Kamal Nirjon | Microphone, PDM filter and MicroBlaze FFT |
| Md. Tawhidur Tuhin | Testing and performance measurements |

## 4. Project Objectives

- Develop a Flappy Bird game using FPGA hardware.
- Display the game on a VGA monitor.
- Implement button-based game control.
- Capture audio using the onboard PDM microphone.
- Detect whistle frequency using a 1024-point FFT.
- Develop an HLS FFT hardware accelerator.
- Compare software and hardware FFT performance.
- Demonstrate the integrated system.

## 5. Hardware Requirements

- Nexys A7-100T FPGA board
- VGA monitor
- VGA cable
- USB programming cable
- Laptop or desktop computer
- Active VGA-to-HDMI adapter (if required)

## 6. Software Requirements

- AMD Vivado
- AMD Vitis
- Vitis HLS
- VHDL
- C/C++
- GitHub

## 7. Proposed System Architecture

Microphone -> PDM-to-PCM Filter -> Sample Buffer
-> FFT -> Peak Detection -> Control Register
-> Game Logic -> VGA Display

Button control provides an alternative input to the
same game logic.

## 8. Repository Structure

| Folder | Purpose |
|---|---|
| hdl/ | Hardware design sources |
| sw/ | MicroBlaze software |
| hls/ | HLS FFT accelerator |
| tb/ | Testbenches and test vectors |
| tcl/ | Reproducible build scripts |
| docs/ | Documentation and reports |

## 9. Weekly Workplan

| Week | Date | Main Milestone |
|---|---|---|
| Week 1 | 17-23 Dec | Repository, interfaces and initial hardware tests |
| Week 2 | 24-30 Dec | Simulation and FFT verification |
| Week 3 | 31 Dec-6 Jan | HLS synthesis and audio-game integration |
| Week 4 | 7-13 Jan | Final integration and performance comparison |
| Week 5 | 14-20 Jan | Submission and presentation preparation |

## 10. Week 1 Progress

- [ ] Repository setup
- [ ] Project folder structure
- [ ] Interface contract agreement
- [ ] Supervisor approval follow-up
- [ ] VGA and button-controlled game test
- [ ] Microphone bit-count test
- [ ] Test plan and button debounce testbench

## 11. Performance Evaluation

The software FFT and HLS FFT accelerator will be
compared using the same reference sample buffer.

| Measurement | Software FFT | HLS FFT |
|---|---|---|
| Time per frame | Pending | Pending |
| Maximum update rate | Pending | Pending |
| LUT | Pending | Pending |
| FF | Pending | Pending |
| DSP | Pending | Pending |
| BRAM | Pending | Pending |

## 12. Important Dates

- Microphone decision gate: 6 January 2027
- Project submission: 14 January 2027
- Final presentation: 21 January 2027

## 13. Current Status

The project is currently in Week 1.

The repository, interface contract and initial
hardware development are being prepared.

Implementation and performance results will be
updated after successful testing.
