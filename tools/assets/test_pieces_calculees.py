"""Pièces de décor calculées (piece_glb.py) : torchère, étendoir."""
import json
import struct
import sys
import tempfile
import unittest
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE)]
import etendoir  # noqa: E402
import torchere  # noqa: E402
from piece_glb import Piece, exporter  # noqa: E402

DECOR = HERE.parent.parent / "assets/decor"


def recalcul(module, nom: str) -> tuple[dict, dict]:
    """(triangles, fichiers) de la pièce refaite à côté du dépôt."""
    with tempfile.TemporaryDirectory() as d:
        compte = exporter(nom, Path(d), module.batir)
        return compte, {f.name: f.read_bytes() for f in Path(d).iterdir()}


class Pieces(unittest.TestCase):
    def test_faces_and_normals_agree(self) -> None:
        # Le moteur retourne la lumière d'une face vue de dos : un sens inversé rend la face noire.
        for module in (torchere, etendoir):
            p = Piece()
            module.batir(p, 2)
            pos, nrm, tri = np.concatenate(p.pos), np.concatenate(p.nrm), np.concatenate(p.tri)
            face = np.cross(pos[tri[:, 1]] - pos[tri[:, 0]], pos[tri[:, 2]] - pos[tri[:, 0]])
            self.assertGreater((face * nrm[tri].sum(1)).sum(1).min(), 0, module.__name__)

    def test_torch_file_matches_its_script_and_stays_light(self) -> None:
        compte, fichiers = recalcul(torchere, "torchere")
        for nom, octets in fichiers.items():
            self.assertEqual(octets, (DECOR / "monts" / nom).read_bytes(), nom)
        self.assertLessEqual(compte["torchere"], 220)
        self.assertLessEqual(compte["torchere_loin"], 98)  # pas plus que l'ancienne, de loin

    def test_cloth_file_matches_its_script_and_stays_light(self) -> None:
        compte, fichiers = recalcul(etendoir, "etendoir")
        for nom, octets in fichiers.items():
            self.assertEqual(octets, (DECOR / "capitale" / nom).read_bytes(), nom)
        self.assertLessEqual(compte["etendoir"], 720)
        self.assertLessEqual(compte["etendoir_loin"], 328)  # pas plus que l'ancien, de loin

    def test_cloth_patterns_are_crisp(self) -> None:
        # Les anciennes toiles mêlaient deux couleurs dans un triangle : aplats flous. Ici, une teinte par triangle.
        p = Piece()
        etendoir.batir(p, 1)
        col, tri = np.concatenate(p.col), np.concatenate(p.tri)
        teinte = col / np.maximum(col.max(1, keepdims=True), 1e-6)
        self.assertLess(np.ptp(teinte[tri], axis=1).max(), 1e-6)

    def test_torch_has_no_solid_flame(self) -> None:
        # L'ancienne flamme était un losange jaune modelé : rien ne luit plus haut que le panier.
        octets = (DECOR / "monts/torchere_haut.glb").read_bytes()
        n = struct.unpack("<I", octets[12:16])[0]
        self.assertLess(json.loads(octets[20:20 + n])["accessors"][0]["max"][1], torchere.RIM + 0.12)


if __name__ == "__main__":
    unittest.main()
