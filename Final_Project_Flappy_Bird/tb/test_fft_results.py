"""Host C/C++ comparison. Run as a script or through pytest."""
import csv
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
from generate_golden_vectors import generate

ROOT = Path(__file__).resolve().parents[1]


def test_fft_results():
    generate()
    with TemporaryDirectory() as d:
        obj, exe = Path(d) / "fft.o", Path(d) / "fft"
        opts = ["-O2", "-Wall", "-Wextra", "-Werror"]
        subprocess.run(["gcc", "-std=c99", *opts, "-c", "sw/fft_software.c",
                        "-o", obj], check=True, cwd=ROOT)
        subprocess.run(["g++", "-std=c++11", *opts, "-DHOST_COMPARE", "-Isw",
                        "tb/fft_golden_tb.cpp", "hls/fft.cpp", obj, "-lm",
                        "-o", exe], cwd=ROOT, check=True)
        run = subprocess.run([exe], capture_output=True, text=True)
    with (ROOT / "tb/golden_vectors/expected.csv").open() as stream:
        expected = list(csv.reader(stream))[1:]
    actual = list(csv.reader(run.stdout.splitlines()))
    if len(actual) != len(expected):
        raise RuntimeError(run.stderr or "Unexpected result count")
    rows = ["# FFT verification", "",
            "Host GCC/G++ and NumPy. 1024 samples at 16 kHz. Board verification pending.", "",
            "| Signal | NumPy peak | HLS C++ | C peak | Expected bin | C bin | Expected height | C height | Result |",
            "|---|---:|---:|---:|---:|---:|---:|---:|---|"]
    failures = []
    for (name, peak, b, valid, height), result in zip(expected, actual):
        hw, sw, accepted, _, h = result
        match = result == [peak, peak, b, valid, height]
        if not match:
            failures.append(name)
        rows.append(f"| {name} | {peak} | {hw} | {sw} | {b} | {accepted} | "
                    f"{height} | {h} | {'PASS' if match else 'FAIL'} |")
    (ROOT / "docs/fft_results.md").write_text("\n".join(rows) + "\n", encoding="utf-8")
    if failures or run.returncode:
        raise AssertionError((failures, run.returncode, run.stderr))
    print(f"PASS: {len(expected)} host vectors, C and HLS C++ vs NumPy")


if __name__ == "__main__":
    test_fft_results()
