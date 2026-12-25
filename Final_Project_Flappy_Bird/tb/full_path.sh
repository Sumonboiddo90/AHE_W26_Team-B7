#!/usr/bin/env bash
# No FPGA tools required. With --video, stdout is RGB24 640x480 at 1250/21 fps.
set -euo pipefail
cd "$(dirname "$0")/.."
dest="$PWD/build/rtl_model"
mkdir -p "$dest"
gcc -std=c11 -O2 -Wall -Wextra -Werror -DB7_COSIM -c sw/main.c -o "$dest/app.o"
gcc -std=c11 -O2 -Wall -Wextra -Werror -c sw/fft_software.c -o "$dest/fft.o"
verilator --cc --exe --build -j 2 --top-module system_model --timescale 1ns/1ps \
    --Mdir "$dest" -CFLAGS "-I$PWD/sw -O2" hdl/*.v tb/system_model.sv \
    "$PWD/tb/full_path.cpp" "$dest/app.o" "$dest/fft.o" >"$dest/compile.txt" 2>&1 ||
    { tail -50 "$dest/compile.txt" >&2; exit 1; }
"$dest/Vsystem_model" "$@"
