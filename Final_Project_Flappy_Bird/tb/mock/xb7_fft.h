#ifndef BENCH_TEST
#error Test stub only. Use the generated Vitis header for board builds.
#endif
// This stub tests the application sequence only. It cannot verify the AXI bus.
typedef struct { short samples[1024]; unsigned peak; } XB7_fft;
int XB7_fft_Initialize(XB7_fft *, unsigned);
int XB7_fft_Write_samples_Bytes(XB7_fft *, int, char *, int);
void XB7_fft_Start(XB7_fft *);
int XB7_fft_IsDone(XB7_fft *);
unsigned XB7_fft_Get_return(XB7_fft *);
