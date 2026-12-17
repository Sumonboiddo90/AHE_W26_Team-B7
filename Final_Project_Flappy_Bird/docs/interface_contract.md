# Interface Contract

## Project: Whistle-Controlled Flappy Bird
## Version: 1.0 (Proposed)
## Team: B7
## Date: 17 December 2026

## 1. Purpose

This document defines the common interfaces between
the microphone, FFT accelerator, MicroBlaze software
and VGA game logic.

## 2. Control Register

| Bits | Function |
|---|---|
| Bit 0 | Control mode |
| Bits 15:8 | Bird height |

Control modes:

- 0 = Button control
- 1 = Microphone control

## 3. Bird Height

- Data width: 8 bits
- Range: 0 to 255
- 0 = Bottom of the screen
- 255 = Top of the screen

Buttons increase or decrease the height value.
The microphone path maps the FFT peak bin to height.

## 4. Audio Sample Buffer

| Parameter | Proposed Value |
|---|---|
| Number of samples | 1024 |
| Sample format | Signed 16-bit |
| Sampling frequency | Approximately 16 kHz |
| Storage | BRAM |

The sampling frequency must be confirmed.

## 5. FFT Interface

- Input: 1024 signed 16-bit audio samples
- Output: Peak frequency bin index
- Peak bin range: 0 to 511
- Whistle frequency band: To be tuned in Week 3

The software FFT and HLS FFT will use the same
reference input samples for comparison.

## 6. VGA Display Interface

- Resolution: 640 x 480 pixels
- Refresh rate: 60 Hz
- Proposed pixel clock: 25 MHz
- Game state update: Once per frame

## 7. Team Responsibilities

| Member | Interface Responsibility |
|---|---|
| Nirjon | Audio sample buffer and software FFT |
| Sumon | HLS FFT accelerator and integration |
| Alvi | Game control and VGA display |
| Tuhin | Test vectors and interface verification |

## 8. Integration Workflow

Microphone -> PDM Filter -> BRAM Sample Buffer
-> FFT -> Peak Detection -> Height Mapping
-> Control Register -> Game Logic -> VGA Display

## 9. Agreement Status

- [ ] Sumon
- [ ] Alvi
- [ ] Nirjon
- [ ] Tuhin

This interface contract is proposed and requires
agreement from all team members before implementation.
