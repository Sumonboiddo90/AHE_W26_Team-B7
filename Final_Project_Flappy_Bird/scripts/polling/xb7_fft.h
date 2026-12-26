/* Standalone polling shim for the B7 AXI-Lite map. No BSP required. */
#pragma once
#include <stdint.h>
typedef struct { volatile uint32_t *reg; } XB7_fft;
static inline int XB7_fft_Initialize(XB7_fft *p, uintptr_t base) {
    if (base != 0x44a00000u) return 1;
    p->reg = (volatile uint32_t *)base;
    return 0;
}
static inline int XB7_fft_Write_samples_Bytes(XB7_fft *p, int off, const char *src, int len) {
    if (off || len != 2048) return 0;
    const unsigned char *b = (const unsigned char *)src;
    for (unsigned i=0; i<512; ++i, b+=4)
        p->reg[512+i] = b[0] | ((uint32_t)b[1]<<8) | ((uint32_t)b[2]<<16) | ((uint32_t)b[3]<<24);
    return len;
}
static inline void XB7_fft_Start(XB7_fft *p) { p->reg[0]=1; }
static inline unsigned XB7_fft_IsDone(XB7_fft *p) { return (p->reg[0]>>1)&1; }
static inline uint32_t XB7_fft_Get_return(XB7_fft *p) { return p->reg[4]; }
