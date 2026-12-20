"""Le rapport de plantage des bots (tools/ci/bot_journal.sh) avec un faux Godot."""
import os
import stat
import subprocess
import tempfile
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def run(script: str, fake_body: str, *args: str) -> tuple[int, str, str]:
    with tempfile.TemporaryDirectory() as tmp:
        fake = os.path.join(tmp, "godot")
        with open(fake, "w") as f:
            f.write("#!/usr/bin/env bash\n" + fake_body + "\n")
        os.chmod(fake, os.stat(fake).st_mode | stat.S_IEXEC)
        logs = os.path.join(tmp, "logs")
        env = dict(os.environ, GODOT=fake, BOT_LOG_DIR=logs, BOT_TIMEOUT="20")
        res = subprocess.run(["bash", os.path.join(ROOT, "tools", script), *args], cwd=ROOT,
                             env=env, capture_output=True, text=True)
        report = os.path.join(logs, "RAPPORT.md")
        text = ""
        if os.path.exists(report):
            with open(report, encoding="utf-8") as f:
                text = f.read()
        return res.returncode, text, os.listdir(logs).__repr__()


class BotJournalTest(unittest.TestCase):
    def test_success_leaves_a_log_and_no_report(self) -> None:
        code, report, files = run("bot2d.sh", 'echo "BOT RÉUSSI"', "essai")
        self.assertEqual(code, 0)
        self.assertEqual(report, "")
        self.assertIn("2d-essai.log", files)

    def test_script_error_is_reported_with_its_lines(self) -> None:
        code, report, _ = run("bot2d.sh", 'echo "SCRIPT ERROR: boum"; echo "BOT RÉUSSI"', "essai")
        self.assertEqual(code, 1)
        self.assertIn("erreur de script", report)
        self.assertIn("SCRIPT ERROR: boum", report)

    def test_engine_crash_is_named_a_crash(self) -> None:
        code, report, _ = run("bot2d.sh", 'echo "handle_crash: Program crashed with signal 11"; exit 139', "essai")
        self.assertNotEqual(code, 0)
        self.assertIn("plantage du moteur", report)
        self.assertIn("Code de sortie du jeu : 139", report)

    def test_unfinished_route_is_reported(self) -> None:
        code, report, _ = run("bot.sh", 'echo "rien"', "essai")
        self.assertEqual(code, 1)
        self.assertIn("parcours non fini", report)


if __name__ == "__main__":
    unittest.main()
