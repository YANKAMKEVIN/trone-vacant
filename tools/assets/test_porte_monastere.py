"""Porte du monastère : défauts vus à la revue du lot 3 (boîte crème, éclats de crépi, jour entre les battants)."""
import json
import sys
import unittest
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE)]
import porte_monastere as pm  # noqa: E402
from glb_alleger import read_glb  # noqa: E402


class Porte(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        gltf, blob = read_glb(str(pm.PORTE))
        prim = gltf["meshes"][0]["primitives"][0]
        a = prim["attributes"]
        tri = pm.lire(gltf, blob, prim["indices"]).astype(int).reshape(-1, 3)
        image = np.asarray(Image.open(pm.PORTE.with_name("porte_monastere_Image_0.jpg")).convert("RGB"), float) / 255
        cls.p, cls.n = pm.tris(pm.metres(pm.lire(gltf, blob, a["POSITION"])), tri)
        cls.clair = pm.clarte(pm.lire(gltf, blob, a["TEXCOORD_0"]), tri, image)

    def test_the_room_behind_is_dark(self) -> None:
        murs, sol = pm.dedans(self.p, self.n)
        self.assertGreater(murs.sum(), 15)
        self.assertLess(self.clair[murs].max(), 0.2)
        self.assertLess(self.clair[sol].max(), 0.36)  # joints clairs du dallage

    def test_no_plaster_chip_on_the_leaves(self) -> None:
        _, sol = pm.dedans(self.p, self.n)
        self.assertEqual(int((pm.eclats(self.p, self.n, self.clair) & ~sol).sum()), 0)

    def test_no_light_between_the_closed_leaves(self) -> None:
        bas, haut = self.p.min(1), self.p.max(1)
        joint = (bas[:, 0] < -0.06) & (haut[:, 0] > 0.02) & (haut[:, 0] < 0.05) & (haut[:, 1] - bas[:, 1] > 2.4)
        self.assertEqual(int(joint.sum()), 2)

    def test_every_flame_of_the_gate_has_a_bowl(self) -> None:
        lieu = json.loads((HERE.parent.parent / "data/lieux/sentier_brumes.json").read_text(encoding="utf-8"))
        for torche in lieu["torches"]:
            if torche["position"][2] < -26:
                self.assertGreater(abs(torche["position"][0]), 1.5, "flamme sans support au milieu de la baie")


if __name__ == "__main__":
    unittest.main()
