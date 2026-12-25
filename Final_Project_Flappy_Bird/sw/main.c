// Standalone MicroBlaze. Addresses match tcl/create_microblaze_system.tcl.
#include <stdint.h>
#include "fft_software.h"
#ifdef USE_HLS
#include "xb7_fft.h"
static XB7_fft core;
#endif
#ifdef B7_COSIM
// Only the register transport and time source change for the host test.
extern void write_command(uint32_t value);
extern uint32_t read_status(void);
extern uint32_t model_clock(void);
#define NOW model_clock()
#else
#define REG(a) (*(volatile uint32_t *)(uintptr_t)(a))
static inline void write_command(uint32_t value) { REG(0x40000000u)=value; }
static inline uint32_t read_status(void) { return REG(0x40000008u); }
#define TCSR REG(0x41c00000u)
#define TLR  REG(0x41c00004u)
#define NOW  REG(0x41c00008u)
#endif
#define READY (1u<<16)
#define ACK (1u<<26)
#define UPDATE (1u<<27)
static int16_t samples[1024];
// Watch these symbols with the Vitis debugger. Ticks wrap modulo 2^32.
volatile fft_result result;
volatile uint32_t frames, last_status, read_ticks, software_ticks, processing_ticks;
#ifdef USE_HLS
volatile uint32_t transfer_ticks, poll_ticks, hardware_peak, mismatches, hw_error;
#endif
static uint8_t height;

void b7_start(void) {
    write_command(0);
#ifndef B7_COSIM
    TLR=0;
    TCSR=0x20;
    TCSR=0x80;
#endif
    fft_init();
    height=128;
#ifdef USE_HLS
    hw_error=XB7_fft_Initialize(&core,0x44a00000u);
#endif
}

// A single transaction consumes one frozen frame and releases the buffer.
void b7_poll(void) {
    if (!(read_status() & READY)) return;
    uint32_t start=NOW;
    for(unsigned i=0;i<1024;i++) {
        write_command(i<<16);
        (void)read_status(); // allow one synchronous BRAM read
        samples[i]=(int16_t)read_status();
    }
    last_status=read_status();
    if (!(last_status & READY)) return; // restart during copy
    write_command(ACK);
    while(read_status() & READY) {}
    write_command(0);
    uint32_t begin=NOW;
    read_ticks=begin-start;
    fft_result r=fft_analyze(samples,16000.0f,height);
    software_ticks=NOW-begin;
    result=r;
    if(r.valid) {
        height=r.height;
        write_command(UPDATE | ((uint32_t)height<<8));
        write_command(0);
    }
    processing_ticks=NOW-start;
#ifdef USE_HLS
    if(!hw_error) {
        uint32_t load=NOW;
        if(XB7_fft_Write_samples_Bytes(&core,0,(char *)samples,sizeof samples)!=sizeof samples) {
            hw_error=2;
            return;
        }
        uint32_t launch=NOW;
        transfer_ticks=launch-load;
        XB7_fft_Start(&core);
        while(!XB7_fft_IsDone(&core)) {
            if(NOW-launch>100000000u) {hw_error=3; break;}
        }
        poll_ticks=NOW-launch;
        if(!hw_error) {
            hardware_peak=XB7_fft_Get_return(&core);
            mismatches+=(hardware_peak!=r.peak_bin);
        }
    }
#endif
    ++frames;
}

#ifndef B7_COSIM
int main(void) {
    b7_start();
    for (;;) b7_poll();
}
#endif
