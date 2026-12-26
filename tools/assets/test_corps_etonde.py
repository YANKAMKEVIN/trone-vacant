"""Corps de Mère Étondè (corps_etonde.py) : étoffe à elle, aucun or, colliers posés sur le corps."""
from __future__ import annotations

import json
import sys
import unittest
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path[:0] = [str(HERE), str(HERE / "coiffure"), str(HERE / "visage")]
import coiffure_hd as hd  # noqa: E402
import corps_etonde as ce  # noqa: E402
from glb_alleger import read_glb  # noqa: E402

DOSSIER = ROOT / "assets/personnages/etonde"


class EtondeTest(unittest.TestCase):
    def test_no_metal_on_the_skin(self) -> None:
        """Bug : l'étoffe dorée de la tenue débordait sur la peau, rendue en métal (bras chromés)."""
        for nom in ("etonde_0", "etonde_visage"):
            image = np.asarray(Image.open(DOSSIER / f"{nom}.jpg").convert("RGB"), float) / 255
            r, v, b = image[..., 0], image[..., 1], image[..., 2]
            dore = (r > 0.55) & (v > 0.6 * r) & (b < 0.55 * r)
            self.assertLess(dore.mean(), 0.0005, nom)

    def test_she_no_longer_shares_the_armed_body(self) -> None:
        fiche = json.loads((ROOT / "data/personnages/modeles.json").read_text(encoding="utf-8"))
        texte = json.dumps(fiche.get("etonde", fiche.get("modeles", {}).get("etonde")))
        self.assertIn("etonde/etonde.glb", texte)
        self.assertNotIn("tenue", texte)

    def test_arms_are_skin_in_the_mask(self) -> None:
        gltf, blob = read_glb(str(DOSSIER / "etonde.glb"))
        corps = ce.lire(gltf, blob, gltf["nodes"][hd.body_index(gltf)])
        masque = np.asarray(Image.open(DOSSIER / "etonde_peau.png").convert("RGB"), float)[..., 0] / 255
        h, w = masque.shape
        x = np.abs(corps["pos"][:, 0])
        main = corps["uv"][(x > 0.68) & (corps["pos"][:, 1] > 1)] % 1
        valeurs = masque[np.minimum((main[:, 1] * h).astype(int), h - 1), np.minimum((main[:, 0] * w).astype(int), w - 1)]
        self.assertGreater((valeurs > 0.5).mean(), 0.95)

    def test_ray_stops_at_the_first_surface(self) -> None:
        pos = np.array([[-1, -1, 0], [1, -1, 0], [0, 1, 0], [-1, -1, 1], [1, -1, 1], [0, 1, 1]], float)
        tri = np.array([[0, 1, 2], [3, 4, 5]])
        p = ce.pose(np.array([0, 0, 5.0]), np.array([0, 0, -1.0]), pos, tri)
        self.assertTrue(np.allclose(p, [0, 0, 1]))
        self.assertTrue(np.isnan(ce.pose(np.array([5.0, 0, 5]), np.array([0, 0, -1.0]), pos, tri)).all())

    def test_hanging_end_keeps_the_cloth(self) -> None:
        """Bug : le bout du foulard partageait la carte de la nuque et sortait couleur de peau."""
        tete = {"pos": np.array([[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, -1], [1, 0, -1.0]]), "nrm": np.ones((5, 3)),
                "uv": np.full((5, 2), 0.7), "w": np.ones((5, 1)), "tri": np.array([[0, 1, 2], [3, 4, 0]])}
        out = ce.pan(tete, -0.5, 0.25)
        self.assertTrue(np.allclose(out["uv"][out["tri"][1], 1], 0.45))
        self.assertTrue(np.allclose(out["uv"][out["tri"][0], 1], 0.7))


if __name__ == "__main__":
    unittest.main()
