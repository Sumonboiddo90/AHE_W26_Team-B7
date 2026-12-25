#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -f "$work"/{test,base,adapter,tone,tone.o,fft.o,frame1000,frame2000,frame3000}; rmdir "$work"' EXIT
for bench in tb/tb_*.v; do
    echo "$bench"
    iverilog -g2012 -s "$(basename "$bench" .v)" -o "$work/test" hdl/*.v "$bench"
    if [[ "$bench" == tb/tb_tone.v ]]; then
        gcc -Isw -c tb/tone.c -o "$work/tone.o"
        gcc -c sw/fft_software.c -o "$work/fft.o"
        g++ hls/fft.cpp hls/accelerator.cpp tb/host_adapter.cpp "$work/tone.o" "$work/fft.o" -lm -o "$work/tone"
        pids=()
        for hz in 1000 2000 3000; do
            vvp "$work/test" +HZ=$hz > "$work/frame$hz" &
            pids+=("$!")
        done
        failed=0
        for pid in "${pids[@]}"; do wait "$pid" || failed=1; done
        if ((failed)); then echo 'PDM simulation failed'; exit 1; fi
        for hz in 1000 2000 3000; do
            "$work/tone" "$hz" < "$work/frame$hz"
        done
    else
        vvp "$work/test"
    fi
done
gcc -std=c11 -Wall -Wextra -Werror -fsyntax-only sw/*.c
g++ hls/fft.cpp hls/fft_tb.cpp -o "$work/base"
"$work/base"
g++ hls/fft.cpp hls/accelerator.cpp tb/accelerator_tb.cpp -o "$work/adapter"
"$work/adapter"
python3 tb/test_fft_results.py
bash tb/check_bench.sh
tclsh tb/test_week2.tcl | tail -n 1
