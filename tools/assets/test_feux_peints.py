"""Lampes et braseros : plus aucune flamme modelée en losange, dans aucune pièce de région (feux_peints.py)."""
from __future__ import annotations

import sys
import unittest
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE)]
import feux_peints as fp  # noqa: E402
from glb_alleger import read_glb  # noqa: E402

DECOR = fp.ROOT / "assets/decor"
REGIONS = ("monts", "hautes_terres", "capitale", "lacs", "collines", "source", "savanes", "foret", "fleuve", "gue")
# Cristaux de braise tenus par les anneaux de laiton de la science du vent (tools/blender/vent.py, `sphere`) et sous
# le pont : des bijoux voulus, pas des feux.
CRISTAUX = {"atelier_vent", "case_fleur", "case_jumelle", "grand_grenier", "grenier_vent", "pont_vent", "porte_vent",
            "porte_fer", "porte_fleuve", "toit_vent", "tour_guet", "tour_voiles"}


class FeuxTest(unittest.TestCase):
    def test_aucune_flamme_en_losange(self) -> None:
        for region in REGIONS:
            with self.subTest(region=region):
                fichiers, lus = sorted((DECOR / region).glob("*.glb")), 0
                for chemin in fichiers:
                    if chemin.stem.removesuffix("_haut").removesuffix("_loin") in CRISTAUX:
                        continue
                    gltf, blob = read_glb(str(chemin))
                    for prim in (p for m in gltf["meshes"] for p in m["primitives"]):
                        if not set(fp.ATTRIBUTS) <= set(prim["attributes"]):
                            continue
                        pos, _nrm, uv, col = (fp.lire(gltf, blob, prim["attributes"][a]) for a in fp.ATTRIBUTS)
                        uv, col = (x / (np.iinfo(x.dtype).max if x.dtype.kind in "ui" else 1) for x in (uv, col))
                        tri = fp.lire(gltf, blob, prim["indices"]).reshape(-1, 3).astype(int)
                        self.assertFalse(fp.losanges(pos, uv, col, tri).any(), chemin.name)
                        lus += 1
                self.assertGreater(lus, 0, region)

    def test_le_losange_est_reconnu(self) -> None:
        """La garde ci-dessus ne vaut que si l'ancienne forme est bien reconnue ; la turquoise des cristaux reste."""
        p = fp.Piece()
        p.tour([(0.0, 0.0), (0.2, 0.3), (0.0, 0.8)], 12, "ff8a21", lueur=0.7)
        pos, uv, col, tri = (np.concatenate(x) for x in (p.pos, p.uv, p.col, p.tri))
        self.assertTrue(fp.losanges(pos, uv, col, tri).all())
        self.assertFalse(fp.losanges(pos, uv, np.tile([0.0, 0.5, 0.4], (len(pos), 1)), tri).any())


if __name__ == "__main__":
    unittest.main()
