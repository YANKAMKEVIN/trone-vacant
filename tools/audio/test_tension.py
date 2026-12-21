"""Contrôle par l'analyse de la couche de tension de la discrétion 2D (python3 -m unittest discover
tools/audio -p "test_tension.py") : personne ne peut l'écouter, on vérifie le fichier livré (durée,
bouclage sans couture, cœur à 24 battements, grave dominant, pas de trou), son entrée au catalogue,
sa mesure de mixage et ses droits. Prérequis : numpy et ffmpeg."""
import json
import os
import shutil
import sys
import unittest

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from importer import RATE  # noqa: E402
from synth_tension import BATTEMENTS, DUREE, tension_discretion  # noqa: E402

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
RES = "res://assets/audio/sons/monde/tension_discretion.ogg"
FICHIER = os.path.join(ROOT, RES[6:])


def charger(*chemin):
    with open(os.path.join(ROOT, *chemin), encoding="utf-8") as f:
        return json.load(f)


@unittest.skipUnless(shutil.which("ffmpeg"), "ffmpeg absent")
class TensionTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.x = cls._lire()
        cls.brut = tension_discretion()

    @staticmethod
    def _lire():
        import subprocess
        sortie = subprocess.run(["ffmpeg", "-v", "error", "-i", FICHIER, "-f", "f32le", "-ac", "1", "-ar", str(RATE), "-"],
                                capture_output=True, check=True).stdout
        return np.frombuffer(sortie, dtype=np.float32).astype(float)

    def test_duree(self):
        self.assertAlmostEqual(len(self.x) / RATE, DUREE, delta=.1)

    def test_boucle_sans_couture(self):
        for nom, y in (("livré", self.x), ("brut", self.brut)):
            pas_normal = np.percentile(np.abs(np.diff(y)), 99.9)
            self.assertLess(abs(float(y[0] - y[-1])), 1.5 * pas_normal, f"{nom} : saut à la couture")

    def test_grave_dominant_et_pas_de_trou(self):
        spectre = np.abs(np.fft.rfft(self.x)) ** 2
        freqs = np.fft.rfftfreq(len(self.x), 1 / RATE)
        self.assertGreater(spectre[freqs < 300].sum() / spectre.sum(), .8, "bourdon et cœur : le grave porte la couche")
        fen = RATE
        env = np.sqrt(np.convolve(self.x ** 2, np.ones(fen) / fen, "valid"))
        self.assertGreater(env.min(), .2 * env.max(), "un trou de silence")

    def test_le_coeur_bat_24_fois_en_une_boucle(self):
        """L'enveloppe du grave (30 à 100 Hz) se répète à la période d'un battement."""
        n = len(self.brut)
        spectre = np.fft.rfft(self.brut)
        freqs = np.fft.rfftfreq(n, 1 / RATE)
        spectre[(freqs < 30) | (freqs > 100)] = 0
        grave = np.fft.irfft(spectre, n)
        fen = int(.03 * RATE)
        env = np.sqrt(np.convolve(grave ** 2, np.ones(fen) / fen, "same"))
        env = env - env.mean()
        auto = np.fft.irfft(np.abs(np.fft.rfft(env)) ** 2, n)
        auto /= auto[0]
        battement = int(DUREE / BATTEMENTS * RATE)
        autres = [int(battement * k) for k in (.4, .6, 1.4)]
        self.assertGreater(auto[battement], max(auto[a] for a in autres), "la période du cœur domine")

    def test_catalogue_mesure_et_droits(self):
        entree = charger("data", "audio", "audio.json")["sons"]["tension_discretion"]
        self.assertEqual(entree["fichiers"], [RES])
        self.assertTrue(entree["boucle"])
        self.assertEqual(entree["bus"], "musique", "le réglage Musique la commande")
        mesure = charger("data", "audio", "niveaux.json")["fichiers"][RES]
        self.assertLessEqual(mesure["crete_dbtp"], -1.0)
        self.assertAlmostEqual(mesure["duree_s"], DUREE, delta=.1)
        with open(os.path.join(ROOT, "docs", "droits", "registre.md"), encoding="utf-8") as f:
            self.assertIn("tension_discretion.ogg", f.read())

    def test_reglages_de_tension_coherents(self):
        d = charger("data", "audio", "tension.json")
        self.assertGreater(d["debut_x_vue"], d["plein_x_vue"])
        self.assertGreater(d["descente_s"], d["montee_s"])
        self.assertLess(d["pas_gain_db"], 0)


if __name__ == "__main__":
    unittest.main()
