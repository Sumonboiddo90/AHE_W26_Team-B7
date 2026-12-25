#include "Vsystem_model.h"
#include <cstdint>
#include <cstdio>
#include <cmath>
#include <cstdlib>
#include <cstring>
#include "fft_software.h"
extern "C" {
    void b7_start(void);
    void b7_poll(void);
    extern volatile fft_result result;
    extern volatile uint32_t frames;
}

static Vsystem_model top;
static uint32_t cycles, raster;
static double phase, residual;
static bool record, extended;
static int tone=2000;
static unsigned char pixels[480][640][3];

static void require(bool ok, const char* message) {
    if(!ok) {
        std::fprintf(stderr,"FAIL at frame %u, clock %u: %s\n",raster,cycles,message);
        std::exit(1);
    }
}

static void end_frame() {
    ++raster;
    if(record)
        require(std::fwrite(pixels,1,sizeof pixels,stdout)==sizeof pixels,"video output");
    if(raster==8) {
        require(frames>=2 && result.valid && result.band_bin==128 &&
                result.height==102 && top.bird==278,"2 kHz to height");
        require(pixels[280][110][0]==255 && pixels[280][110][1]==255 &&
                pixels[280][110][2]==255,"glider not present at expected VGA pixel");
        std::fprintf(stderr,"PASS 2000 Hz PDM -> BRAM -> firmware bin 128 -> height 102 -> VGA y=278\n");
        tone=0;
    }
    if(raster==16) {
        require(!result.valid && top.bird==278,"silence must hold");
        std::fprintf(stderr,"PASS silent input holds the last accepted height\n");
        tone=2250;
    }
    if(raster==26) {
        require(result.valid && result.band_bin==144 && top.bird==231,"pitch transition");
        std::fprintf(stderr,"PASS 2250 Hz moves glider to VGA y=231\n");
    }
    if(raster==173) {
        require(!top.lost && top.score==1,"first gate");
        tone=2750;
    }
    if(raster==334) {
        require(!top.lost && top.score==2 && result.band_bin==176,"second gate");
        std::fprintf(stderr,"PASS two gates using simulated whistles, score 2\n");
        top.sw=0;
        top.down=1;
    }
    if(raster==349) {
        require(top.bird>230,"button takeover");
        top.down=0;
    }
    if(raster==457) {
        require(top.lost && top.score==2,"collision freeze");
        std::fprintf(stderr,"PASS SW0 changes to buttons, third gate collision freezes score\n");
        top.center=1;
    }
    if(raster==460) {
        require(!top.lost && top.score==0 && top.bird==231,"reset");
        top.center=0;
        top.up=1;
    }
    if(raster==475) {
        require(top.bird<180 && !top.lost,"restart and up");
        top.up=0;
        std::fprintf(stderr,"PASS reset, score clear and button flight after restart\n");
    }
}

static inline void step() {
    top.clk=0;
    top.eval();
    const unsigned x=top.x,y=top.y;
    const bool ce=top.ce, tick=top.tick, prev=top.mic_clk;
    top.clk=1;
    top.eval();
    ++cycles;
    if(prev && !top.mic_clk) {
        residual+=0.5+(tone ? 0.25*std::sin(phase) : 0.0);
        top.pdm=residual>=1;
        residual-=top.pdm;
        phase+=6.283185307179586*tone/2000000.0;
        if(phase>=6.283185307179586) phase-=6.283185307179586;
    }
    if(ce && x<640 && y<480) {
        for(int c=0;c<3;c++)
            pixels[y][x][c]=((top.rgb>>(8-4*c))&15)*17;
    }
    if(tick) end_frame();
}

extern "C" void write_command(uint32_t word) { top.command=word; step(); }
extern "C" uint32_t read_status() { step(); return top.status; }
extern "C" uint32_t model_clock() { return cycles; }

int main(int argc, char **argv) {
    extended=argc>1;
    record=extended && !std::strcmp(argv[1],"--video");
    top.sw=1;
    top.pdm=0;
    top.command=top.up=top.down=top.center=0;
    b7_start();
    const unsigned target=extended ? 485 : 26;
    while(raster<target) {
        step();
        if(top.status & 65536) b7_poll();
        require(cycles<=(target+1)*1680000u,"lost frame tick");
    }
    std::fprintf(stderr,"PASS %u VGA frames, %u processed audio blocks. CPU and AXI timing excluded.\n",
                 raster,frames);
    top.final();
}
