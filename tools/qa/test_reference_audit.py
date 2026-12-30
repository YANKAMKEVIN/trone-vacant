"""Garde-fous du banc : aucun vrai moteur, aucune fenêtre et aucun audio."""
import importlib.util
import os
from pathlib import Path
import sys
import tempfile
import unittest

SPEC = importlib.util.spec_from_file_location("reference_audit", Path(__file__).with_name("reference_audit.py"))
AUDIT = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(AUDIT)


class ReferenceAuditTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.engine = self.root / "moteur"
        self.screen = self.root / "ecran"
        self.screen.write_text('#!/bin/sh\nshift\nexec "$@"\n')
        self.screen.chmod(0o755)
        self.env = dict(os.environ, GODOT=str(self.engine), XVFB=str(self.screen))

    def fake(self, body):
        self.engine.write_text(f"#!{sys.executable}\n" + body)
        self.engine.chmod(0o755)

    def test_native_capture_refuses_to_launch_without_virtual_screen(self):
        self.fake('raise RuntimeError("ne doit jamais démarrer")\n')
        self.env["XVFB"] = str(self.root / "absent")
        with self.assertRaisesRegex(RuntimeError, "Xvfb requis"):
            AUDIT.run(self.root, "2d", "prologue", env=self.env)
        self.assertFalse((self.root / "build").exists())

    def test_control_uses_headless_dummy_and_can_never_claim_visual_review(self):
        self.fake('import sys\nassert "--headless" in sys.argv\n'
                  'assert sys.argv[sys.argv.index("--audio-driver")+1] == "Dummy"\n'
                  'print("BOT RÉUSSI : prologue")\n')
        report = AUDIT.run(self.root, "2d", "prologue", True, env=self.env)
        self.assertTrue(report["ok"])
        self.assertEqual(report["revue_visuelle"], "non_applicable")
        self.assertFalse(report["essai_humain"])

    def test_images_or_zero_exit_do_not_replace_a_successful_bot(self):
        self.fake('from pathlib import Path\nimport sys\n'
                  'p=Path(next(a.split("=",1)[1] for a in sys.argv if a.startswith("--sortie=")))\n'
                  'for i in range(3): (p/f"{i}.png").write_bytes(b"image factice")\n')
        report = AUDIT.run(self.root, "3d", "chapitre1", env=self.env)
        self.assertFalse(report["ok"])
        self.assertFalse(report["progression_reussie"])

    def test_script_error_fails_even_with_a_success_marker(self):
        self.fake('print("BOT RÉUSSI : prologue")\nprint("SCRIPT ERROR: exemple")\n')
        report = AUDIT.run(self.root, "2d", "prologue", True, env=self.env)
        self.assertFalse(report["ok"])
        self.assertEqual(len(report["erreurs"]), 1)

    def test_a_missing_story_fight_rejects_an_otherwise_green_bot(self):
        self.fake('print("BOT RÉUSSI : chapitre14")\n'
                  'print("WARNING: Combat « kouassi » introuvable dans ce lieu : la scène reprend.")\n')
        report = AUDIT.run(self.root, "3d", "chapitre14_palais", True, env=self.env)
        self.assertTrue(report["progression_reussie"])
        self.assertFalse(report["ok"])
        self.assertEqual(len(report["erreurs"]), 1)

    def test_engine_material_error_rejects_a_successful_progression(self):
        self.fake('print("BOT RÉUSSI : chapitre4")\n'
                  'print(\'ERROR: Parameter "material" is null.\')\n')
        report = AUDIT.run(self.root, "2d", "chapitre4", True, env=self.env)
        self.assertTrue(report["progression_reussie"])
        self.assertFalse(report["ok"])
        self.assertEqual(report["erreurs"], ['ERROR: Parameter "material" is null.'])

    def test_stale_images_cannot_validate_a_new_empty_render(self):
        out = self.root / "build/audit_reference/natif/2d/prologue"
        out.mkdir(parents=True)
        for i in range(3): (out / f"ancien{i}.png").write_bytes(b"ancien")
        self.fake('print("BOT RÉUSSI : prologue")\n')
        report = AUDIT.run(self.root, "2d", "prologue", env=self.env)
        self.assertFalse(report["ok"])
        self.assertEqual(report["captures"], [])


    def test_native_reference_uses_the_same_clock_as_the_progression_control(self):
        self.fake('print("BOT RÉUSSI : prologue")\n')
        cmd = AUDIT.command(self.root, "2d", "prologue", False, self.root, self.env)
        self.assertIn("--vitesse=1", cmd)
        self.assertEqual(cmd[cmd.index("--fixed-fps") + 1], "60")
        self.assertIn("--dialogues", cmd)

    def test_extended_routes_exist_in_both_dimensions_and_keep_the_requested_start(self):
        root = Path(__file__).resolve().parents[2]
        self.fake('print("BOT RÉUSSI : exemple")\n')
        for route in AUDIT.ROUTES:
            dimensions = (("3d", "bot"),) if route in AUDIT.THREE_D_ROUTES else (("2d", "deux_d/bot"), ("3d", "bot"))
            for dimension, folder in dimensions:
                with self.subTest(route=route, dimension=dimension):
                    self.assertTrue((root / "data" / folder / f"{route}.json").is_file())
                    for control in (False, True):
                        cmd = AUDIT.command(root, dimension, route, control, self.root, self.env)
                        self.assertIn(f"--bot={route}", cmd)
                        self.assertIn(f"--depart={route}", cmd)

    def test_explicit_capture_cadence_is_shared_by_the_control_and_recorded(self):
        self.fake('print("BOT RÉUSSI : prologue")\n')
        for fps in (15, 30):
            for control in (False, True):
                cmd = AUDIT.command(self.root, "3d", "prologue", control, self.root, self.env, fps)
                self.assertEqual(cmd[cmd.index("--fixed-fps") + 1], str(fps))
            report = AUDIT.run(self.root, "3d", "prologue", True, env=self.env, fps=fps)
            self.assertEqual(report["cadence_fixe"], fps)
            self.assertTrue(report["ok"])

    def test_timeout_marks_the_route_incomplete(self):
        self.fake('import time\ntime.sleep(10)\n')
        report = AUDIT.run(self.root, "2d", "prologue", True, timeout=0.1, env=self.env)
        self.assertTrue(report["delai_depasse"])
        self.assertEqual(report["code"], 124)
        self.assertFalse(report["ok"])


if __name__ == "__main__":
    unittest.main()
