#include <iostream>
#include <cmath>

#define N 1024
#define FS 16000
#define PI 3.14159265358979323846

void whistle_fft(const short samples[N], int &peak_bin);

int main()
{
    short samples[N];
    int peak_bin = 0;
    int failures = 0;

    int frequencies[] = {1000, 2000, 3000};

    for (int t = 0; t < 3; t++) {

        int frequency = frequencies[t];

        // Generate artificial audio signal
        for (int i = 0; i < N; i++) {
            samples[i] = (short)(
                10000 * sin(2.0 * PI * frequency * i / FS)
            );
        }

        // Run FFT
        whistle_fft(samples, peak_bin);

        int expected_bin = frequency * N / FS;
        float detected_frequency = (float)peak_bin * FS / N;

        std::cout << "Input frequency: "
                  << frequency << " Hz\n";

        std::cout << "Expected bin: "
                  << expected_bin << "\n";

        std::cout << "Detected bin: "
                  << peak_bin << "\n";

        std::cout << "Detected frequency: "
                  << detected_frequency << " Hz\n";

        if (peak_bin == expected_bin) {
            std::cout << "PASS\n\n";
        } else {
            std::cout << "FAIL\n\n";
            failures++;
        }
    }

    return failures == 0 ? 0 : 1;
}