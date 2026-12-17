"""Régression de découpe : les gestes 3–5 occupent la seconde ligne de chaque côté."""
import json
import unittest
from PIL import Image, ImageChops, ImageOps
from garde_lance_2d import ROOT, ART, prepare, point


class GuardAtlasTest(unittest.TestCase):
    def test_all_twelve_cells_match_their_source_without_clipping(self):
        spec = json.loads((ART / "calibrage.json").read_text())
        atlas = Image.open(ROOT / "assets/deux_d/figures/garde_lance.webp").convert("RGBA")
        w, h = spec["cellule"]
        self.assertEqual(atlas.size, (3 * w, 4 * h))
        ref = json.loads((ROOT / "data/deux_d/lance_reference.json").read_text())["porteurs"]["garde_essomba"]
        for i, pose in enumerate(spec["poses"]):
            source = Image.open(ART / "sources" / pose["source"])
            expected, transform = prepare(source, pose["scale"], (w, h), spec["sol"], spec["seuil_bruit_alpha"])
            for side in range(2):
                x, y = (i % 3) * w, (i // 3 + side * 2) * h
                actual = atlas.crop((x, y, x + w, y + h))
                target = expected if side else ImageOps.mirror(expected)
                self.assertIsNone(ImageChops.difference(actual, target).getbbox(), pose["pose"])
                box = actual.getchannel("A").getbbox()
                self.assertGreaterEqual(min(box), 8)
                self.assertLessEqual(box[2], w - 8)
                self.assertLessEqual(box[3], h - 8)
            support = point(pose["appui_gauche"], transform, w)
            self.assertEqual(support, ref["appuis"][pose["pose"]])
            # Un appui déclaré sur du vide déplacerait le personnage et son ombre à tort.
            px, py = round(w - support[0]), round(support[1])
            self.assertGreater(expected.getpixel((px, py))[3], 100, pose["pose"])


if __name__ == "__main__":
    unittest.main()
