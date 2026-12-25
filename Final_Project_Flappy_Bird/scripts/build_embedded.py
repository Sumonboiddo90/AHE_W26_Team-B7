"""Vitis Unified IDE script, started with vitis -s in a new build tree."""
import os
from pathlib import Path
import shutil
import xml.etree.ElementTree as ET
import zipfile


def processor_name(xsa):
    if os.environ.get("B7_CPU"):
        return os.environ["B7_CPU"]
    with zipfile.ZipFile(xsa) as archive:
        for file in archive.namelist():
            if file.endswith(".hwh"):
                for node in ET.fromstring(archive.read(file)).iter():
                    if node.get("MODTYPE")=="microblaze" and node.get("INSTANCE"):
                        return node.get("INSTANCE")
    return "mb"


def build(client, root, target):
    if target not in ("system","accelerated"):
        raise ValueError("Invalid target")
    dest=root/"build"/(target+"_apps")
    dest.mkdir()
    ws=dest/"ws"
    xsa=root/"build"/target/(target+".xsa")
    cpu=processor_name(xsa)
    print("Building standalone platform for",cpu)
    client.set_workspace(str(ws))
    platform=client.create_platform_component(name="b7",hw_design=str(xsa),
                    os="standalone",cpu=cpu,domain_name="standalone_b7")
    platform.build()
    xpfm=ws/"b7/export/b7/b7.xpfm"
    if not xpfm.is_file():
        raise RuntimeError("Platform build produced no XPFM")
    for name,src in (("flight",root/"sw/main.c"),("measure",root/"bench/fft_benchmark.c")):
        app=client.create_app_component(name=name,platform=str(xpfm),
                            domain="standalone_b7",template="empty_application")
        app.import_files(from_loc=str(root/"sw"),files=["fft_software.c","fft_software.h"],
                         dest_dir_in_cmp="src")
        app.import_files(from_loc=str(src.parent),files=[src.name],dest_dir_in_cmp="src")
        config=ws/name/"src/UserConfig.cmake"
        if not config.is_file():
            raise RuntimeError("Missing empty application configuration: "+str(config))
        with config.open("a") as f:
            f.write("\nlist(APPEND USER_LINK_LIBRARIES m)\n")
            if target=="accelerated":
                f.write("list(APPEND USER_COMPILE_DEFINITIONS USE_HLS)\n")
        app.build()
        elfs=[p for p in (ws/name).rglob("*.elf") if p.stat().st_size and "CMakeFiles" not in p.parts]
        if len(elfs)!=1:
            raise RuntimeError(f"Expected a single {name} ELF, got {elfs}")
        shutil.copyfile(elfs[0],dest/(name+".elf"))


if __name__=="__main__":
    import vitis
    client=vitis.create_client()
    try:
        build(client,Path(os.environ["B7_ROOT"]),os.environ["B7_TARGET"])
    finally:
        vitis.dispose()
