// Memory-mapped adapter. Preserve the baseline algorithm for comparison.
void whistle_fft(const short samples[1024], int &peak_bin);
int b7_fft(short samples[1024]) {
#pragma HLS INTERFACE s_axilite port=samples bundle=control
#pragma HLS INTERFACE s_axilite port=return bundle=control
    int peak;
    whistle_fft(samples, peak);
    return peak;
}
