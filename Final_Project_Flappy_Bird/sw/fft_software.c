#include "fft_software.h"
#include <math.h>

enum { N = FFT_LENGTH };
static float re[N], im[N], wr[N/2], wi[N/2];

void fft_init(void)
{
    for (unsigned k = 0; k < N/2; ++k) {
        float a = -6.283185307179586f * k / N;
        wr[k] = cosf(a);
        wi[k] = sinf(a);
    }
}

static void transform(const int16_t samples[N])
{
    // Bit-reversed load, unwindowed to match the HLS reference.
    unsigned j = 0;
    for (unsigned i = 0; i < N; ++i) {
        re[j] = samples[i];
        im[j] = 0.0f;
        unsigned bit = N/2;
        while (j & bit) {
            j ^= bit;
            bit >>= 1;
        }
        j |= bit;
    }
    for (unsigned span = 2; span <= N; span *= 2) {
        unsigned half = span/2;
        for (unsigned start = 0; start < N; start += span) {
            for (unsigned k = 0; k < half; ++k) {
                unsigned a = start + k, b = a + half, t = k*(N/span);
                float x = wr[t]*re[b] - wi[t]*im[b];
                float y = wr[t]*im[b] + wi[t]*re[b];
                re[b] = re[a] - x;
                im[b] = im[a] - y;
                re[a] += x;
                im[a] += y;
            }
        }
    }
}

static float power_at(unsigned k)
{
    return re[k]*re[k] + im[k]*im[k];
}

// Same output and bin search as the Week 2 HLS kernel. Excludes game decisions.
unsigned fft_peak(const int16_t samples[N])
{
    transform(samples);
    unsigned peak = 0;
    float best = 0;
    for (unsigned k = 1; k < N/2; ++k) {
        float p = power_at(k);
        if (p > best) {
            best = p;
            peak = k;
        }
    }
    return peak;
}

fft_result fft_analyze(const int16_t samples[N], float fs, uint8_t previous)
{
    transform(samples);
    fft_result out = {0, 0, 0, 0, previous};
    float total = 0, best = 0, band = 0;
    const float low = WHISTLE_LOW_HZ, high = WHISTLE_HIGH_HZ;
    if (!(fs > 0 && high > low && low > 0 && high < fs/2)) return out;
    for (unsigned k = 1; k < N/2; ++k) {
        float p = power_at(k);
        total += p;
        if (p > best) {
            best = p;
            out.peak_bin = k;
        }
        float hz = k*fs/N;
        if (hz >= low && hz <= high && p > band) {
            band = p;
            out.band_bin = k;
            out.frequency_hz = hz;
        }
    }
    // Require a coherent in-band tone even when a stronger low hum exists.
    const float floor_mag = WHISTLE_MIN_AMPLITUDE * (N/2);
    if (band > 0 && band >= floor_mag*floor_mag && band >= total*0.25f) {
        float height = (out.frequency_hz - low)*255.0f/(high - low);
        out.height = (uint8_t)(height + 0.5f);
        out.valid = 1;
    }
    return out;
}
