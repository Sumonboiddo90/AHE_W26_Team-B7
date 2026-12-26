"""Verify a completed lite.sv run against the golden header and packed memory files."""
from pathlib import Path
import csv, re, struct

log = Path("poll.log").read_text(errors="replace")
header = re.sub(r"//.*", "", Path("vectors.h").read_text())
def values(marker):
    return list(map(int, re.findall(r"-?\d+", header.split(marker)[1].split(";")[0])))
peaks = values("golden_peaks[] =")
samples = values("golden_samples[][1024] =")
words = b"".join(int(w,16).to_bytes(4,"little") for w in Path("words.hex").read_text().split())
if len(peaks)!=19 or words != struct.pack("<19456h",*samples):
    raise SystemExit("Input mismatch")
if peaks != [int(w,16) for w in Path("peaks.hex").read_text().split()]:
    raise SystemExit("Reference mismatch")
rows = re.findall(r"^case (\d+) expected (\d+) got (\d+)$",log,re.M)
times = re.findall(r"^case (\d+) start response to AXI completion poll cycles (\d+)$",log,re.M)
print("Packed samples verified. Results recorded:",len(rows))
for i,(idx,ref,got) in enumerate(rows):
    if (int(idx),int(ref),int(got)) != (i,peaks[i],peaks[i]):
        raise SystemExit(f"Mismatch at {i}")
if len(rows)!=19 or len(times)!=19 or "PASS 19/19" not in log or re.search("Fatal:|ERROR:|Out of memory",log,re.I):
    raise SystemExit("No complete pass")
cycles = [int(c) for _,c in times]
if [int(i) for i,_ in times]!=list(range(19)) or min(cycles)<=0:
    raise SystemExit("Invalid timing")
with open("rtl_results.csv","w",newline="") as f:
    w=csv.writer(f)
    w.writerow(["case","expected_bin","rtl_bin","poll_cycles","simulated_us_at_100MHz"])
    for row,c in zip(rows,cycles):
        w.writerow([*row,c,c/100])
print("Verified 19/19. Min and max cycles",min(cycles),max(cycles))
