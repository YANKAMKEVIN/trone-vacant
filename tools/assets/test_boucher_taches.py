"""Tests de boucher_taches.py (lot A13) : la robe de Sœur Ahou montrait des taches noires (doublure
sombre qui perce le tablier clair). La texture du jeu doit rester bouchée, et l'outil doit repeindre
une tache posée sur un triangle clair sans toucher un triangle sombre voulu.

Lancer : python3 -m unittest discover tools/assets -p "test_*.py"
"""
from __future__ import annotations

import os
import sys
import unittest
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))
import boucher_taches  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
AHOU = ROOT / "assets/personnages/ahou"
ZONE = [0.3, 0.95, 0.5]  # même boîte que docs/tech/combat_rendu.md (lot A13)


class AhouTest(unittest.TestCase):
    def test_robe_d_ahou_sans_triangle_sombre(self) -> None:
        texture = Image.open(AHOU / "ahou_0.jpg")
        _, restants = boucher_taches.zone(AHOU / "ahou.glb", texture, ZONE)
        self.assertEqual(restants, 0, "des taches sombres sont revenues sur la robe d'Ahou")

    def test_la_retouche_est_aussi_dans_le_modele(self) -> None:
        """Texture extraite seule retouchée : le premier outil qui repart du .glb perdait la correction."""
        import io
        gltf, blob = boucher_taches.lire_glb(AHOU / "ahou.glb")
        view = gltf["bufferViews"][gltf["images"][0]["bufferView"]]
        start = view.get("byteOffset", 0)
        dedans = Image.open(io.BytesIO(bytes(blob[start:start + view["byteLength"]]))).convert("RGB")
        dehors = Image.open(AHOU / "ahou_0.jpg").convert("RGB")
        ecart = np.abs(np.asarray(dedans).astype(int) - np.asarray(dehors).astype(int)).mean()
        self.assertLess(ecart, 1.0)

    def test_tache_sur_triangle_clair_repeinte(self) -> None:
        texture = Image.open(AHOU / "ahou_0.jpg").convert("RGB")
        pixels = np.asarray(texture).copy()
        lum = boucher_taches.luminance(pixels.astype(np.float64))
        y, x = np.argwhere(lum > 0.85)[len(np.argwhere(lum > 0.85)) // 2]
        pixels[y - 1:y + 2, x - 1:x + 2] = 0
        image, count = boucher_taches.boucher(AHOU / "ahou.glb", Image.fromarray(pixels))
        self.assertGreater(count, 0)
        self.assertGreater(boucher_taches.luminance(np.asarray(image)[y, x].astype(np.float64)), 0.4)


if __name__ == "__main__":
    unittest.main()
