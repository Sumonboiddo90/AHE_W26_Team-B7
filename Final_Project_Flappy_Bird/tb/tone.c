#include <stdio.h>
#include <stdlib.h>
#include "fft_software.h"
extern int run_adapter(short *samples);

int main(int argc, char **argv)
{
    const int hz=argc==2 ? atoi(argv[1]) : 2000;
    if(hz!=1000 && hz!=2000 && hz!=3000) return 2;
    const unsigned bin=hz*1024/16000;
    const unsigned height=(hz-1000)*255/2500;
    int16_t samples[1024];
    for(int i=0;i<1024;i++)
        if(scanf(" PCM %hd",&samples[i])!=1) return 1;
    fft_init();
    fft_result r=fft_analyze(samples,16000,128);
    int hls=run_adapter(samples);
    printf("Synthetic PDM %d Hz: C peak %u, HLS C++ peak %d, height %u, valid %u\n",
           hz,r.peak_bin,hls,(unsigned)r.height,(unsigned)r.valid);
    return !(r.valid && r.band_bin==bin && r.peak_bin==bin && hls==(int)bin &&
             r.frequency_hz==hz && r.height==height);
}
