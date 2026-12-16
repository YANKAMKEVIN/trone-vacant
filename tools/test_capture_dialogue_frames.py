"""Le banc ne valide plus un moteur qui quitte à zéro sans produire ses neuf images."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]


class DialogueCaptureTest(unittest.TestCase):
    def run_capture(self, engine_body):
        with tempfile.TemporaryDirectory() as folder:
            repo = Path(folder)
            (repo / "tools").mkdir()
            shutil.copyfile(ROOT / "tools/capture_dialogue_frames.sh", repo / "tools/capture_dialogue_frames.sh")
            screen = repo / "virtual-screen"
            screen.write_text('#!/bin/sh\nshift\nexec "$@"\n')
            engine = repo / "fake-engine"
            engine.write_text('#!/usr/bin/env python3\n' + engine_body)
            for executable in [screen, engine]:
                executable.chmod(0o755)
            return subprocess.run(["bash", "tools/capture_dialogue_frames.sh"], cwd=repo,
                env=dict(os.environ, GODOT=str(engine), XVFB=str(screen)),
                capture_output=True, timeout=10).returncode

    def test_script_error_with_zero_exit_is_rejected(self):
        self.assertNotEqual(self.run_capture('print("SCRIPT ERROR: capture interrompue")\n'), 0)

    def test_success_marker_without_images_is_rejected(self):
        self.assertNotEqual(self.run_capture('print("CADRAGES NATIFS : neuf visages contrôlés")\n'), 0)

    def test_complete_capture_can_pass(self):
        self.assertEqual(self.run_capture(
            'from pathlib import Path\n'
            'p=Path("build/captures/dialogue_frames")\n'
            'for n in ["sekou_rapproche", "sekou_gros_plan", "sekou_epaule", "tidiane_rapproche", "tidiane_gros_plan", "tidiane_epaule", "tidiane_adulte_rapproche", "tidiane_adulte_gros_plan", "tidiane_adulte_epaule"]:\n'
            ' (p/(n+".png")).write_bytes(b"image")\n'
            'print("CADRAGES NATIFS : neuf visages contrôlés")\n'), 0)


if __name__ == "__main__":
    unittest.main()
