#ifndef B7_FFT_SOFTWARE_H
#define B7_FFT_SOFTWARE_H
#include <stdint.h>
#ifdef __cplusplus
extern "C" {
#endif
#define FFT_LENGTH 1024
#ifndef WHISTLE_LOW_HZ
#define WHISTLE_LOW_HZ 1000.0f
#endif
#ifndef WHISTLE_HIGH_HZ
#define WHISTLE_HIGH_HZ 3500.0f
#endif
#ifndef WHISTLE_MIN_AMPLITUDE
#define WHISTLE_MIN_AMPLITUDE 500.0f
#endif
typedef struct {
    unsigned peak_bin, band_bin;
    float frequency_hz;
    uint8_t valid, height;
} fft_result;

// Call once at startup. The workspace is shared, so never call from an ISR.
void fft_init(void);
unsigned fft_peak(const int16_t samples[FFT_LENGTH]);
fft_result fft_analyze(const int16_t samples[FFT_LENGTH], float fs, uint8_t previous);
#ifdef __cplusplus
}
#endif
#endif
