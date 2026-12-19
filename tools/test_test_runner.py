"""Le lanceur doit exporter son rapport sur une copie neuve, sans build/ préexistant."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest
import re


class TestReportExport(unittest.TestCase):
    def test_ci_imports_also_use_the_muted_audio_driver(self):
        workflow = Path(__file__).resolve().parents[1] / '.github/workflows/ci.yml'
        calls = re.findall(r'godot --headless[^\n]*', workflow.read_text())
        self.assertGreater(len(calls), 1)
        for call in calls:
            self.assertIn('--audio-driver Dummy', call)

    def test_fresh_checkout_creates_default_and_custom_report_folders(self):
        runner = Path(__file__).with_name('test.sh')
        for report in [None, 'rapports de test/imbrique/resultat.xml']:
            with self.subTest(report=report), tempfile.TemporaryDirectory() as tmp:
                root = Path(tmp)
                (root / 'tools').mkdir()
                shutil.copy2(runner, root / 'tools/test.sh')
                engine = root / 'godot-temoin'
                engine.write_text('''#!/usr/bin/env python3
import pathlib, sys
assert '--headless' in sys.argv
assert sys.argv[sys.argv.index('--audio-driver') + 1] == 'Dummy'
if '--import' in sys.argv:
    sys.exit(0)
arg = next(x for x in sys.argv if x.startswith('-gjunit_xml_file='))
pathlib.Path(arg.split('=', 1)[1]).write_text('<testsuites/>')
''')
                engine.chmod(0o755)
                env = dict(os.environ, GODOT=str(engine))
                env.pop('JUNIT', None)
                if report:
                    env['JUNIT'] = report
                result = subprocess.run(['bash', 'tools/test.sh'], cwd=root, env=env,
                                        capture_output=True, text=True, timeout=10)
                self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
                self.assertEqual((root / (report or 'build/junit.xml')).read_text(),
                                 '<testsuites/>')


if __name__ == '__main__':
    unittest.main()
