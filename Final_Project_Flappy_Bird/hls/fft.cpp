#include <cmath>

#define N 1024
#define PI 3.14159265358979323846f

void whistle_fft(const short samples[N], int &peak_bin)
{
    float real[N];
    float imag[N];

    // Load input samples
    for (int i = 0; i < N; i++) {
        real[i] = (float)samples[i];
        imag[i] = 0.0f;
    }

    // Bit-reversal permutation
    int j = 0;

    for (int i = 1; i < N; i++) {
        int bit = N >> 1;

        while (j & bit) {
            j ^= bit;
            bit >>= 1;
        }

        j ^= bit;

        if (i < j) {
            float temp = real[i];
            real[i] = real[j];
            real[j] = temp;
        }
    }

    // Radix-2 FFT
    for (int len = 2; len <= N; len <<= 1) {
        float angle = -2.0f * PI / len;

        for (int i = 0; i < N; i += len) {
            for (int k = 0; k < len / 2; k++) {

                float wr = cosf(angle * k);
                float wi = sinf(angle * k);

                int a = i + k;
                int b = a + len / 2;

                float tr = wr * real[b] - wi * imag[b];
                float ti = wr * imag[b] + wi * real[b];

                real[b] = real[a] - tr;
                imag[b] = imag[a] - ti;

                real[a] += tr;
                imag[a] += ti;
            }
        }
    }

    // Find dominant frequency bin
    float max_power = 0.0f;
    peak_bin = 0;

    for (int i = 1; i < N / 2; i++) {
        float power = real[i] * real[i]
                    + imag[i] * imag[i];

        if (power > max_power) {
            max_power = power;
            peak_bin = i;
        }
    }
}