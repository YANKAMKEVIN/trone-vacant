"""Régression sans moteur ni écran : le film s'ouvre aussi dans une copie sans build/."""
from __future__ import annotations

import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]


class CaptureReferenceTest(unittest.TestCase):
    def test_creates_movie_parent_before_starting_the_engine(self) -> None:
        with tempfile.TemporaryDirectory() as folder:
            repo = Path(folder)
            (repo / "tools").mkdir()
            script = repo / "tools/capture_reference_2d.sh"
            shutil.copyfile(ROOT / "tools/capture_reference_2d.sh", script)
            xvfb = repo / "virtual-screen"
            xvfb.write_text('#!/bin/sh\nshift\nexec "$@"\n')
            godot = repo / "fake-engine"
            godot.write_text(
                '#!/usr/bin/env python3\nimport sys\nfrom pathlib import Path\n'
                'p=Path(sys.argv[sys.argv.index("--write-movie")+1])\n'
                'assert p.parent.is_dir(), "dossier de film absent"\n'
                'p.write_text("movie-opened")\nsys.exit(7)\n'
            )
            for executable in (xvfb, godot):
                executable.chmod(0o755)
            env = dict(os.environ, GODOT=str(godot), XVFB=str(xvfb))
            result = subprocess.run(["bash", str(script)], env=env, capture_output=True, timeout=15)
            self.assertEqual(result.returncode, 7, result.stderr.decode())
            self.assertEqual((repo / "build/reference-2d.avi").read_text(), "movie-opened")


if __name__ == "__main__":
    unittest.main()
