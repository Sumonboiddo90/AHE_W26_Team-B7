# Pitch recognition and field test

From the project directory run python3 tb/test_fft_results.py using NumPy, GCC and G++. The script generates 19 signed 16-bit frames with a fixed seed, runs C and C++ on identical input and records [expected versus actual](fft_results.md). Regeneration writes tb/golden_vectors/vectors.h and expected.csv. The large header is test data only. Host tests require exact integer peak, acceptance and height matches for these specific vectors.

sw/fft_software.c initializes a 12 KiB workspace including twiddle tables. Each input frame adds 2 KiB. The ten FFT stages combine pairs in bit-reversed input order. Search bins 1–511 for the common peak, excluding DC and Nyquist. A separate band search in fft_analyze accepts a whistle from 1,000 to 3,500 Hz inclusive. A 125 Hz hum can dominate the global spectrum while the band still contains an acceptable 2,250 Hz whistle. The original C++ output alone cannot make the game decision.

At nominal 16 kHz, the FFT resolution is 15.625 Hz per bin. A clean isolated tone can lie up to half a bin from its nearest center. A 1,771 Hz input gives bin 113 at 1,765.625 Hz. Boundary decisions use bin centers. The unwindowed transform can leak power into adjacent bins. Recalibrate frequency calculations, band limits and vectors together if the actual rate differs.

The band peak must correspond to a sine amplitude of at least 500 PCM counts and have at least 25% of search power. Adjust constants in sw/fft_software.h before field tests. A valid input yields round((Hz − 1000) × 255 / 2500). Invalid samples leave the last height unchanged. A rejected frame appears as accepted bin −1 in the table. The height 123 is the intentionally supplied prior value for that test.

## Decision on 6 January

Use the ten preassigned targets in [whistle_trials.csv](whistle_trials.csv). Hold each whistle for one second at a fixed distance. Score the first complete frame beginning at least half a second into the whistle. Capture frequency, bin, validity, height and ambient noise. A held invalid value is a failure even if its height falls inside the target.

The three zones are low 0–84, middle 85–169 and high 170–255. At least eight correct attempts out of ten qualify the whistle for the main demonstration. Otherwise use buttons and report microphone limitations. Do not mix synthetic tones or extra practice trials with the ten physical results.
