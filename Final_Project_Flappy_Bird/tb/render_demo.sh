#!/usr/bin/env bash
# The upper 640x480 pixels come directly from the registered VGA outputs.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
font=/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf
bash tb/full_path.sh --video 2>build/full_path.txt | ffmpeg -y -v error -f rawvideo \
   -pixel_format rgb24 -video_size 640x480 -framerate 1250/21 -i pipe:0 -vf "\
pad=640:568:0:0:color=0x101932,\
drawtext=fontfile=$font:text='B7   /   RTL SIMULATION     +     HOST C':fontsize=15:x=22:y=497:fontcolor=0x79e8df,\
drawtext=fontfile=$font:text='Synthetic microphone input    /    First gate':fontsize=20:x=22:y=526:fontcolor=white:enable='lt(n,173)',\
drawtext=fontfile=$font:text='Higher pitch    /    Second gate':fontsize=20:x=22:y=526:fontcolor=white:enable='between(n,173,333)',\
drawtext=fontfile=$font:text='Switch to buttons    /    Move down':fontsize=20:x=22:y=526:fontcolor=white:enable='between(n,334,449)',\
drawtext=fontfile=$font:text='Collision    /    Score held at two':fontsize=20:x=22:y=526:fontcolor=white:enable='between(n,450,456)',\
drawtext=fontfile=$font:text='Restart    /    Move up':fontsize=20:x=22:y=526:fontcolor=white:enable='gte(n,457)'\
" -an -c:v libx264 -threads 2 -crf 15 -pix_fmt yuv420p -movflags +faststart build/B7_simulation.mp4
cat build/full_path.txt
