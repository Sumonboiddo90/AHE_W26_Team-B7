"""Optional Yosys check for 7-series RTL and top-level constraints, without AMD IP."""
import argparse
from collections import Counter
import json
from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]
TARGETS = {
    "led": ("heartbeat", ["heartbeat"]),
    "bars": ("flappy_bird_top", ["display"]),
    "controls": ("controls_test", ["controls"]),
    "game": ("flappy_bird_top", ["display"]),
    "mic": ("mic_led_test", ["mic_led_test", "mic_pins"]),
    "audio": ("audio_frontend", []),
    "system_shell": ("team_top", ["display", "team", "mic_pins"]),
}
PIN = re.compile(r"PACKAGE_PIN\s+(\w+)\s+IOSTANDARD\s+(\w+).*?get_ports\s+\{\s*([^\s}]+)")
ALIASES = {"LED0": "LED[0]", "SW0": "SW[0]"}


def pins(paths, master=False):
    result = {}
    locations = set()
    for path in paths:
        for line in path.read_text().splitlines():
            if line.lstrip().startswith("#") and not master:
                continue
            match = PIN.search(line)
            if not match:
                continue
            pin, voltage, name = match.groups()
            if not master and (name in result or pin in locations):
                raise ValueError(f"{path}: conflicting assignment on {name} or {pin}")
            result[name] = (pin, voltage)
            locations.add(pin)
    return result


def check_ports(ports, constraints, master):
    actual = pins([ROOT / f"hdl/{name}.xdc" for name in constraints])
    expected = set()
    for name, port in ports.items():
        width = len(port["bits"])
        if width == 1:
            expected.add(name)
        else:
            expected.update(f"{name}[{n}]" for n in range(width))
    if actual.keys() != expected:
        raise ValueError(f"XDC/RTL mismatch: {actual.keys() ^ expected}")
    for port, assignment in actual.items():
        if master is not None and master.get(ALIASES.get(port, port)) != assignment:
            raise ValueError(f"Master mismatch on {port} {assignment}")
    return len(expected)


def run(target, master):
    top, constraints = TARGETS[target]
    with TemporaryDirectory() as work:
        work = Path(work)
        cmds = ["read_verilog hdl/*.v"]
        if target == "system_shell":
            stub = work / "blackbox.v"
            stub.write_text("(* blackbox *) module processor(input clk,resetn,"
                            "output [31:0] command,input [31:0] status); endmodule\n")
            cmds.append(f'read_verilog "{stub}"')
        if target == "bars":
            cmds.append(f"chparam -set PATTERN 1 {top}")
        netlist = work / "net.json"
        cmds += [f"synth_xilinx -family xc7 -top {top} -flatten", "check -assert",
                 f'write_json "{netlist}"']
        subprocess.run(["yosys", "-q", "-p", "; ".join(cmds)], cwd=ROOT, check=True)
        module = json.loads(netlist.read_text())["modules"][top]
        count = Counter(cell["type"] for cell in module["cells"].values())
        io = check_ports(module["ports"], constraints, master) if constraints else "-"
        lut = sum(count[f"LUT{i}"] for i in range(1, 7))
        ff = sum(n for k, n in count.items() if k.startswith("FD"))
        if target in ("audio", "system_shell") and count["RAMB18E1"]+count["RAMB36E1"] == 0:
            raise RuntimeError("buffer was not mapped to block RAM")
        print(target, io, lut, ff, count["CARRY4"], count["DSP48E1"],
              count["RAMB18E1"], count["RAMB36E1"], sep=",", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--master", type=Path, help="Original Digilent Nexys-A7-100T-Master.xdc")
    parser.add_argument("--target", choices=TARGETS)
    args = parser.parse_args()
    ref = pins([args.master], master=True) if args.master else None
    print("target,constrained_bits,LUT1_to_6,FD_cells,CARRY4,DSP48E1,RAMB18E1,RAMB36E1", flush=True)
    for name in [args.target] if args.target else TARGETS:
        run(name, ref)
