#define BENCH_TEST
#define USE_HLS
#define main run_benchmark
#include "../bench/fft_benchmark.c"
#undef main
#include <assert.h>
#include <stdio.h>
#include <string.h>
#include "golden_vectors/vectors.h"
extern int run_adapter(short *samples);
static unsigned fault, launches;
static uint32_t counter;
uint32_t now(void)
{
    if(fault!=1) counter+=fault==4 ? TIMER_HZ : 1;
    return counter;
}
int XB7_fft_Initialize(XB7_fft *p, unsigned base)
{
    assert(p==&core && base==0x44A00000u);
    return fault==2;
}
int XB7_fft_Write_samples_Bytes(XB7_fft *p, int offset, char *src, int bytes)
{
    assert(!offset && bytes==sizeof p->samples);
    assert(memcmp(src,golden_samples[1],sizeof p->samples)==0);
    memcpy(p->samples,src,bytes);
    return fault==3 ? 0 : bytes;
}
void XB7_fft_Start(XB7_fft *p)
{
    p->peak=run_adapter(p->samples);
    ++launches;
}
int XB7_fft_IsDone(XB7_fft *p)
{
    assert(p==&core);
    return fault!=4;
}
unsigned XB7_fft_Get_return(XB7_fft *p)
{
    if(fault==5 || (fault==6 && launches==51)) return 127;
    return p->peak;
}
int main(void)
{
    for(fault=0;fault<=6;++fault) {
        benchmark=(report){0};
        launches=0;
        counter=UINT32_MAX-37; // timer wraps inside a recorded interval
        assert(run_benchmark()==(int)fault && benchmark.finished);
        if(!fault || fault==6) {
            assert(launches==101 && benchmark.software.n==100);
            assert(benchmark.hardware_total.n==100);
            assert(benchmark.mismatches==(fault==6));
            assert(benchmark.last_hw==128 && benchmark.last_sw==128);
            assert(benchmark.software.sum_ticks==100 && benchmark.transfer.sum_ticks==100);
            assert(benchmark.hardware_total.max_ticks==3);
            assert(benchmark.hardware_total.avg_ticks==3.0f);
            assert(benchmark.software.avg_us>0.0099f && benchmark.software.avg_us<0.0101f);
        }
    }
    puts("PASS 100 paired peak checks plus warm-up, timer wrap and six fault cases (host model only)");
    return 0;
}
