"""Garde-fous : isolation des sauvegardes et limites des preuves de campagne."""
from pathlib import Path
import tempfile
import unittest

import campaign_audit as campaign


class CampaignAuditTest(unittest.TestCase):
    def test_existing_profile_is_never_overwritten(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            config = root / "override.cfg"
            config.write_text("configuration du joueur")
            with self.assertRaises(FileExistsError):
                with campaign.isolated_profile(root):
                    self.fail("Un profil existant doit bloquer le lancement")
            self.assertEqual(config.read_text(), "configuration du joueur")

    def test_owned_profile_is_removed_after_failure(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            with self.assertRaises(RuntimeError):
                with campaign.isolated_profile(root):
                    self.assertIn("CodexCampaignQA_", (root / "override.cfg").read_text())
                    raise RuntimeError("moteur interrompu")
            self.assertFalse((root / "override.cfg").exists())

    def test_manifest_covers_prologue_fourteen_chapters_and_palace(self):
        campaign.manifest(campaign.audit.ROOT, campaign.MAIN + campaign.BRANCHES)
        self.assertEqual(len(campaign.MAIN), 16)
        self.assertEqual(len(set(campaign.MAIN + campaign.BRANCHES)), 24)

    def test_partial_or_failed_run_cannot_validate_campaign_or_art(self):
        routes = ("prologue", "chapitre1_region")
        self.assertFalse(campaign.summary("source", routes, [{"ok": True}])["ok"])
        self.assertFalse(campaign.summary("source", routes, [{"ok": True}, {"ok": False}])["ok"])
        result = campaign.summary("source", routes, [{"ok": True}, {"ok": True}])
        self.assertTrue(result["ok"])
        self.assertIsNone(result["note_artistique"])
        self.assertFalse(result["enchainement_sans_reinitialisation"])
        self.assertEqual(result["revue_visuelle"], "a_faire")


if __name__ == "__main__":
    unittest.main()
