"""Test branching, diagnostics and Vitis workspace setup without claiming a vendor run."""
import contextlib
import io
import os
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch
import zipfile

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"scripts"))
import run_all as runner
import build_embedded as apps


class TestBuild(unittest.TestCase):
    def setUp(self):
        tmp=tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root=Path(tmp.name)
        (self.root/"logs").mkdir()

    def test_hls_recovery(self):
        calls=[]
        def record(root, stage, tools):
            calls.append(runner.job(stage)[0])
            return "OK"
        self.assertTrue(runner.pipeline(self.root,{},record,("week2","export")))
        self.assertEqual(calls,["hls","hls"])

    def test_isolation(self):
        visited=[]
        def emulate(root,stage,tools):
            visited.append(stage)
            if stage in ("week2","export","system"):
                return "FAILED"
            return "OK"
        with contextlib.redirect_stdout(io.StringIO()):
            self.assertFalse(runner.pipeline(self.root,{},emulate))
        self.assertIn("game",visited)
        self.assertIn("mic",visited)
        self.assertNotIn("system_apps",visited)
        self.assertNotIn("accelerated",visited)
        self.assertNotIn("accelerated_apps",visited)
        (self.root/"logs/game.log").write_text("test data")
        (self.root/"personal.ini").write_text("skip")
        runner.package(self.root)
        with zipfile.ZipFile(self.root/"B7_results.zip") as z:
            self.assertEqual(set(z.namelist()),{"summary.txt","logs/game.log"})

    @patch("run_all.subprocess.run")
    def test_exit_zero_is_insufficient(self,run):
        run.return_value.returncode=0
        tools={kind:"mock" for kind in runner.TOOLS}
        for stage in runner.STAGES:
            self.assertTrue(runner.launch(self.root,stage,tools).startswith("FAILED no"))
            for pattern in runner.expected(stage):
                file=self.root/pattern.replace("*","1")
                file.parent.mkdir(parents=True,exist_ok=True)
                file.write_text("Pass")
            self.assertEqual(runner.launch(self.root,stage,tools),"OK")
        run.return_value.returncode=1
        self.assertTrue(runner.launch(self.root,"game",tools).startswith("FAILED exit"))

    def test_apps(self):
        class FakeVitis:
            def set_workspace(self,folder):
                self.ws=Path(folder)
            def create_platform_component(self,**kwargs):
                assert kwargs["cpu"]=="mb_test"
                self.name="b7"
                return self
            def create_app_component(self,**kwargs):
                self.name=kwargs["name"]
                self.src=self.ws/self.name/"src"
                self.src.mkdir(parents=True)
                (self.src/"UserConfig.cmake").write_text("")
                return self
            def import_files(self,from_loc,files,dest_dir_in_cmp):
                assert dest_dir_in_cmp=="src"
                for src in files:
                    (self.src/src).touch()
            def build(self):
                if self.name=="b7":
                    path=self.ws/"b7/export/b7/b7.xpfm"
                else:
                    path=self.ws/self.name/"build/mock.elf"
                path.parent.mkdir(parents=True)
                path.write_bytes(b"fixture")
        for stage in ("system","accelerated"):
            folder=self.root/"build"/stage
            folder.mkdir(parents=True)
            with zipfile.ZipFile(folder/(stage+".xsa"),"w") as archive:
                archive.writestr("system.hwh",'<MODULE MODTYPE="microblaze" INSTANCE="mb_test"/>')
            with patch.dict(os.environ,{"B7_CPU":""}):
                apps.build(FakeVitis(),self.root,stage)
            out=folder.parent/(stage+"_apps")
            for name in ("flight","measure"):
                self.assertTrue((out/(name+".elf")).exists())
                cfg=(out/"ws"/name/"src/UserConfig.cmake").read_text()
                self.assertIn("USER_LINK_LIBRARIES m",cfg)
                self.assertEqual("USE_HLS" in cfg,stage=="accelerated")

if __name__=="__main__":
    unittest.main()
