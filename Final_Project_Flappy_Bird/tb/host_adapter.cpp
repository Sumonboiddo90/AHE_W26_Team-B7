// Expose the actual C++ adapter to the C host test.
int b7_fft(short samples[1024]);
extern "C" int run_adapter(short *samples) { return b7_fft(samples); }
