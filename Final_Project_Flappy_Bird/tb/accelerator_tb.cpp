#include "golden_vectors/vectors.h"
#include <cstdio>
int b7_fft(short samples[1024]);
int main() {
    short frame[1024];
    int failures=0;
    for(int t=0;t<GOLDEN_COUNT;++t) {
        for(int i=0;i<1024;++i) frame[i]=golden_samples[t][i];
        int peak=b7_fft(frame);
        printf("case %d expected %d actual %d\n", t,golden_peaks[t],peak);
        failures += peak!=golden_peaks[t];
    }
    return failures!=0;
}
