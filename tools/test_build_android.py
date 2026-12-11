"""L'export échoué ne doit jamais annoncer ni remplacer un APK valide."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


class AndroidExportTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        (self.root / "tools").mkdir()
        shutil.copyfile(Path(__file__).with_name("build_android.sh"), self.root / "tools/build_android.sh")
        (self.root / "tools/version.py").write_text("raise SystemExit(0)\n")
        self.fake = self.root / "godot"
        self.fake.write_text('''#!/usr/bin/env python3
import os, pathlib, sys
if '--import' in sys.argv:
    raise SystemExit(int(os.environ.get('IMPORT_STATUS', '0')))
p = pathlib.Path(sys.argv[-1])
p.write_bytes(b'new-apk')
raise SystemExit(int(os.environ.get('EXPORT_STATUS', '0')))
''')
        self.fake.chmod(0o755)
        (self.root / "build").mkdir()
        self.apk = self.root / "build/game.apk"
        self.apk.write_bytes(b'old-apk')

    def run_export(self, **settings):
        env = dict(os.environ, GODOT=str(self.fake), **settings)
        return subprocess.run(['bash', 'tools/build_android.sh', 'build/game.apk'],
                              cwd=self.root, env=env, capture_output=True, text=True)

    def test_failed_export_keeps_old_apk_and_returns_failure(self):
        result = self.run_export(EXPORT_STATUS='1')
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(self.apk.read_bytes(), b'old-apk')
        self.assertNotIn('APK :', result.stdout)
        self.assertEqual(list(self.apk.parent.glob('.export-*')), [])

    def test_success_replaces_old_apk(self):
        result = self.run_export()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(self.apk.read_bytes(), b'new-apk')
        self.assertIn('APK :', result.stdout)

    def test_import_failure_stops_before_export(self):
        result = self.run_export(IMPORT_STATUS='1')
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(self.apk.read_bytes(), b'old-apk')


if __name__ == '__main__':
    unittest.main()
