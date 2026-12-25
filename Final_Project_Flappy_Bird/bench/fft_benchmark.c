// Separate standalone application. Do not link this file together with sw/main.c.
// No microphone, UART or debugger traffic is needed inside the timed interval.
#include "fft_software.h"
#include <stdint.h>
#ifdef USE_HLS
#include "xb7_fft.h"
static XB7_fft core;
#endif
#ifndef TIMER_HZ
#define TIMER_HZ 100000000u
#endif
enum { RUNS=100, EXPECTED=128 };
static int16_t frame[FFT_LENGTH];

#ifdef BENCH_TEST
// Host test injects a counter and a C++ adapter. No board time is inferred.
extern uint32_t now(void);
static void timer_init(void) {}
#else
#define TIMER_REG(offset) (*(volatile uint32_t *)(uintptr_t)(0x41C00000u+(offset)))
static void timer_init(void)
{
    TIMER_REG(4)=0;
    TIMER_REG(0)=0x20; // load
    TIMER_REG(0)=0x80; // enable, count up
}
static uint32_t now(void) { return TIMER_REG(8); }
#endif

typedef struct {
    uint32_t n, max_ticks;
    uint64_t sum_ticks;
    float avg_ticks, avg_us, max_us;
} measurement;

typedef struct {
    uint32_t finished, error, timer_hz, mismatches, last_sw, last_hw, with_hls;
    measurement empty, software, transfer, start_to_done, hardware_total;
} report;
volatile report benchmark;

static void record(volatile measurement *m, uint32_t ticks)
{
    ++m->n;
    m->sum_ticks+=ticks;
    if(ticks>m->max_ticks) m->max_ticks=ticks;
}

static void summarize(volatile measurement *m)
{
    if(!m->n) return;
    m->avg_ticks=(float)m->sum_ticks/m->n;
    m->avg_us=m->avg_ticks*(1000000.0f/TIMER_HZ);
    m->max_us=m->max_ticks*(1000000.0f/TIMER_HZ);
}

static unsigned measure(void)
{
    // One period of the 2000 Hz reference, rounded to the nearest PCM count.
    static const int16_t period[8]={0,7071,10000,7071,0,-7071,-10000,-7071};
    for(unsigned i=0;i<FFT_LENGTH;i++) frame[i]=period[i%8];
    fft_init();
    timer_init();
    benchmark.timer_hz=TIMER_HZ;
    uint32_t t=now();
    for(unsigned i=0;i<1024 && now()==t;i++)
        if(i==1023) return 1;
#ifdef USE_HLS
    benchmark.with_hls=1;
    if(XB7_fft_Initialize(&core,0x44A00000u)) return 2;
#endif
    // First pass warms the same paths used by all 100 recorded passes.
    for(unsigned run=0;run<=RUNS;run++) {
        uint32_t before=now();
        uint32_t overhead=now()-before;
        uint32_t begin=now();
        unsigned sw=fft_peak(frame);
        uint32_t sw_ticks=now()-begin;
        unsigned wrong=sw!=EXPECTED;
#ifdef USE_HLS
        uint32_t load=now();
        int copied=XB7_fft_Write_samples_Bytes(&core,0,(char *)frame,sizeof frame);
        if(copied!=(int)sizeof frame) return 3;
        uint32_t launch=now();
        XB7_fft_Start(&core);
        while(!XB7_fft_IsDone(&core)) {
            if(now()-launch>=TIMER_HZ) return 4;
        }
        uint32_t done=now();
        unsigned hw=XB7_fft_Get_return(&core);
        uint32_t end=now();
        benchmark.last_hw=hw;
        if(hw!=EXPECTED || hw!=sw) wrong=1;
        if(run) {
            record(&benchmark.transfer,launch-load);
            record(&benchmark.start_to_done,done-launch);
            record(&benchmark.hardware_total,end-load);
        }
#endif
        benchmark.last_sw=sw;
        if(!run && wrong) return 5;
        if(run) {
            benchmark.mismatches+=wrong;
            record(&benchmark.empty,overhead);
            record(&benchmark.software,sw_ticks);
        }
    }
    return benchmark.mismatches ? 6 : 0;
}

int main(void)
{
    benchmark.error=measure();
    summarize(&benchmark.empty);
    summarize(&benchmark.software);
    summarize(&benchmark.transfer);
    summarize(&benchmark.start_to_done);
    summarize(&benchmark.hardware_total);
    benchmark.finished=1;
    return (int)benchmark.error; // Break here in Vitis and inspect benchmark.
}
