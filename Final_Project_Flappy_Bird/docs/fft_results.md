# FFT verification

Host GCC/G++ and NumPy. 1024 samples at 16 kHz. Board verification pending.

| Signal | NumPy peak | HLS C++ | C peak | Expected bin | C bin | Expected height | C height | Result |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| tone_1000 | 64 | 64 | 64 | 64 | 64 | 0 | 0 | PASS |
| tone_2000 | 128 | 128 | 128 | 128 | 128 | 102 | 102 | PASS |
| tone_3000 | 192 | 192 | 192 | 192 | 192 | 204 | 204 | PASS |
| tone_3500 | 224 | 224 | 224 | 224 | 224 | 255 | 255 | PASS |
| tone_984.375 | 63 | 63 | 63 | -1 | -1 | 123 | 123 | PASS |
| tone_3515.625 | 225 | 225 | 225 | -1 | -1 | 123 | 123 | PASS |
| tone_500 | 32 | 32 | 32 | -1 | -1 | 123 | 123 | PASS |
| tone_1771 | 113 | 113 | 113 | 113 | 113 | 78 | 78 | PASS |
| tone_2577 | 165 | 165 | 165 | 165 | 165 | 161 | 161 | PASS |
| tone_6200 | 397 | 397 | 397 | -1 | -1 | 123 | 123 | PASS |
| weak | 128 | 128 | 128 | -1 | -1 | 123 | 123 | PASS |
| quiet | 128 | 128 | 128 | 128 | 128 | 102 | 102 | PASS |
| two_tones | 128 | 128 | 128 | 128 | 128 | 102 | 102 | PASS |
| hum_whistle | 8 | 8 | 8 | 144 | 144 | 128 | 128 | PASS |
| silence | 0 | 0 | 0 | -1 | -1 | 123 | 123 | PASS |
| dc | 0 | 0 | 0 | -1 | -1 | 123 | 123 | PASS |
| noise | 84 | 84 | 84 | -1 | -1 | 123 | 123 | PASS |
| noisy_whistle | 176 | 176 | 176 | 176 | 176 | 179 | 179 | PASS |
| clipped | 160 | 160 | 160 | 160 | 160 | 153 | 153 | PASS |
