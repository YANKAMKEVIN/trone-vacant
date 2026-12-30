"""L’isolation précède les autoloads, même pour une simple compilation."""
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch

import compile_probe


class IsolatedCompileTest(unittest.TestCase):
    def setUp(self):
        self.folder = tempfile.TemporaryDirectory()
        self.addCleanup(self.folder.cleanup)
        self.root = Path(self.folder.name)
        (self.root / "project.godot").write_text("config_version=5\n")
        (self.root / "probe.gd").write_text("extends RefCounted\n")

    def run_probe(self):
        return compile_probe.compile_probe(self.root, "res://probe.gd", engine="godot")

    def test_autoloads_start_only_after_the_isolated_profile_is_written(self):
        def engine(args, **kwargs):
            profile = (self.root / "override.cfg").read_text()
            self.assertIn("config/use_custom_user_dir=true", profile)
            self.assertIn("CodexCampaignQA_", profile)
            self.assertIn("--headless", args)
            self.assertEqual(args[args.index("--audio-driver") + 1], "Dummy")
            self.assertTrue(list((self.root / "build").glob("qa_compile_*.gd")))
            return subprocess.CompletedProcess(args, 0, compile_probe.MARKER, "")
        with patch.object(compile_probe.subprocess, "run", side_effect=engine):
            self.assertTrue(self.run_probe()["ok"])
        self.assertFalse((self.root / "override.cfg").exists())
        self.assertEqual(list((self.root / "build").iterdir()), [])

    def test_a_zero_exit_code_with_a_script_error_is_rejected_and_cleaned(self):
        result = subprocess.CompletedProcess([], 0, compile_probe.MARKER, "SCRIPT ERROR: bad probe")
        with patch.object(compile_probe.subprocess, "run", return_value=result):
            with self.assertRaises(RuntimeError):
                self.run_probe()
        self.assertFalse((self.root / "override.cfg").exists())
        self.assertEqual(list((self.root / "build").iterdir()), [])

    def test_an_existing_configuration_is_never_overwritten(self):
        profile = self.root / "override.cfg"
        profile.write_text("configuration d’un autre travail\n")
        with patch.object(compile_probe.subprocess, "run") as engine:
            with self.assertRaises(FileExistsError):
                self.run_probe()
            engine.assert_not_called()
        self.assertEqual(profile.read_text(), "configuration d’un autre travail\n")
        self.assertEqual(list((self.root / "build").iterdir()), [])


if __name__ == "__main__":
    unittest.main()
