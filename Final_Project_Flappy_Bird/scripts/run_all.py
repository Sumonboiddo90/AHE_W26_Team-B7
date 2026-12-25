"""Noninteractive, isolated build. No downloads, programming or remote actions."""
import argparse
import datetime
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[1]
TOOLS = {"hls": "vitis-run", "fpga": "vivado", "app": "vitis"}
STAGES = ("week2", "led", "bars", "controls", "game", "mic", "system",
          "system_apps", "export", "accelerated", "accelerated_apps")


def find_tool(kind):
    name = TOOLS[kind]
    override = os.getenv("B7_" + kind.upper())
    if override:
        return str(Path(override).resolve()) if Path(override).is_file() else None
    if os.name == "nt":
        for v in ("2025.2.1", "2025.2"):
            folder = "Vivado" if kind == "fpga" else "Vitis"
            path = Path("C:/AMDDesignTools") / v / folder / "bin" / (name+".bat")
            if path.is_file():
                return str(path)
    return shutil.which(name)


def job(stage):
    if stage in ("week2", "export"):
        script = "week2_verify" if stage=="week2" else "export_hls_ip"
        return "hls", ["--mode", "hls", "--tcl", "tcl/"+script+".tcl"]
    if stage.endswith("_apps"):
        return "app", ["-s", "scripts/build_embedded.py"]
    flow = "direct" if os.environ.get("B7_DIRECT")=="1" else "build_project"
    return "fpga", ["-mode", "batch", "-source", "tcl/"+flow+".tcl", "-tclargs", stage]


def expected(stage):
    if stage=="week2":
        return ["build/week2_*/solution1/syn/report/whistle_fft_csynth.rpt"]
    if stage=="export":
        return ["build/fft/solution1/impl/ip/component.xml",
                "build/fft/solution1/sim/report/*cosim.rpt",
                "build/fft/solution1/syn/report/b7_fft_csynth.rpt"]
    if stage.endswith("_apps"):
        return ["build/"+stage+"/"+name+".elf" for name in ("flight","measure")]
    base = "build/"+stage+"/"
    files = [stage+".bit","timing.rpt","resources.rpt"]
    if stage in ("system","accelerated"):
        files.append(stage+".xsa")
    return [base+f for f in files]


def launch(root, stage, tools):
    kind, args = job(stage)
    if not tools[kind]:
        return "MISSING "+TOOLS[kind]
    env = dict(os.environ, B7_ROOT=str(root), B7_TARGET=stage.split("_")[0])
    if os.name == "nt":
        profile=root/"profile"
        profile.mkdir(exist_ok=True)
        env.update(APPDATA=str(profile), XILINX_LOCAL_USER_DATA=str(profile))
    path = root/"logs"/(stage+".log")
    with path.open("wb") as stream:
        try:
            rc = subprocess.run([tools[kind]]+args, cwd=root, env=env,
                                stdout=stream, stderr=subprocess.STDOUT).returncode
        except OSError as exc:
            return f"FAILED {exc}"
    if rc:
        return f"FAILED exit {rc}, see logs/{stage}.log"
    for pattern in expected(stage):
        files=[f for f in root.glob(pattern) if f.is_file() and f.stat().st_size]
        if not files:
            return "FAILED no "+pattern
        if pattern.endswith("cosim.rpt") and not any("Pass" in f.read_text(errors="replace") for f in files):
            return "FAILED check co-simulation report"
    return "OK"


def pipeline(root, tools, run=launch, stages=STAGES):
    states = {}
    report = root/"summary.txt"
    for stage in stages:
        parents = {"system_apps": ("system",), "accelerated": ("export",),
                   "accelerated_apps": ("accelerated",)}.get(stage, ())
        blocked = [p for p in parents if states[p]!="OK"]
        print("Starting",stage,flush=True)
        status = "SKIPPED after "+",".join(blocked) if blocked else run(root,stage,tools)
        states[stage]=status
        line = stage+"  "+status
        print(line,flush=True)
        with report.open("a",encoding="utf-8") as f:
            f.write(line+"\n")
    return all(v=="OK" for v in states.values())


def package(root):
    # Collect diagnostics only. Never include a Vitis workspace, credentials or binaries.
    patterns = ["summary.txt","logs/*.log","build/*/*.rpt",
                "build/*/solution1/syn/report/*_csynth.rpt",
                "build/*/solution1/sim/report/*cosim.rpt",
                "build/*/b7.runs/*/runme.log"]
    with zipfile.ZipFile(root/"B7_results.zip","w",zipfile.ZIP_DEFLATED) as z:
        for pattern in patterns:
            for file in sorted(root.glob(pattern)):
                if file.is_file():
                    z.write(file,file.relative_to(root))


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check",action="store_true",help="Report dependencies only")
    parser.add_argument("--hls-only",action="store_true",help="Run only baseline and AXI FFT stages")
    opt=parser.parse_args()
    tools = {kind:find_tool(kind) for kind in TOOLS}
    if opt.hls_only: tools={"hls":tools["hls"]}
    for key,path in tools.items():
        print(TOOLS[key],path or "unavailable")
    if opt.check:
        return 0 if all(tools.values()) else 2
    parent=Path(os.environ.get("B7_RUNS",ROOT/"build"))
    parent.mkdir(parents=True,exist_ok=True)
    root=Path(tempfile.mkdtemp(prefix="run_",dir=parent)).resolve()
    print("New isolated run:",root,flush=True)
    for folder in ("tcl","sw","bench","hls","hdl","tb","scripts"):
        shutil.copytree(ROOT/folder,root/folder,ignore=shutil.ignore_patterns("__pycache__", "*.o"))
    (root/"logs").mkdir()
    (root/"summary.txt").write_text("B7 tool run "+datetime.datetime.now().isoformat()+"\n",encoding="utf-8")
    try:
        ok=pipeline(root,tools,stages=("week2","export") if opt.hls_only else STAGES)
    finally:
        package(root)
        print("Diagnostics:",root/"B7_results.zip")
    return 0 if ok else 1


if __name__=="__main__":
    sys.exit(main())
