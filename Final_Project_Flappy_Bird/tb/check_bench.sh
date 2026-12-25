#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -f "$work"/{fft.o,bench.o,bench}; rmdir "$work"' EXIT
opts=(-Wall -Wextra -Werror -O2 -Isw)
gcc -std=c11 "${opts[@]}" -fsyntax-only bench/fft_benchmark.c
gcc -std=c11 "${opts[@]}" -c sw/fft_software.c -o "$work/fft.o"
gcc -std=c11 "${opts[@]}" -Itb/mock -c tb/bench_test.c -o "$work/bench.o"
g++ -std=c++11 "${opts[@]}" -Wno-unknown-pragmas tb/host_adapter.cpp hls/fft.cpp \
    hls/accelerator.cpp "$work/bench.o" "$work/fft.o" -lm -o "$work/bench"
"$work/bench"
