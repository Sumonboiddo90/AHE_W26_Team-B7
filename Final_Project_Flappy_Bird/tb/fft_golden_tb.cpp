#include <cstdio>
#include "golden_vectors/vectors.h"
#ifdef HOST_COMPARE
#include "fft_software.h"
#endif

void whistle_fft(const short samples[1024], int &peak_bin);

int main()
{
#ifdef HOST_COMPARE
    fft_init();
#endif
    int failures = 0;
    for (int i = 0; i < GOLDEN_COUNT; ++i) {
        int peak = -1;
        whistle_fft(golden_samples[i], peak);
        if (peak != golden_peaks[i]) ++failures;
#ifdef HOST_COMPARE
        if (fft_peak(golden_samples[i]) != (unsigned)golden_peaks[i]) ++failures;
        fft_result r = fft_analyze(golden_samples[i], 16000, 123);
        if (r.frequency_hz != r.band_bin * 15.625f) ++failures;
        std::printf("%d,%u,%d,%u,%u\n", peak, r.peak_bin,
                    r.valid ? (int)r.band_bin : -1,
                    (unsigned)r.valid, (unsigned)r.height);
#else
        std::printf("Vector %d: expected %d, got %d\n", i, golden_peaks[i], peak);
#endif
    }
    return failures ? 1 : 0;
}
