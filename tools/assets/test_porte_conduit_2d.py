import json
import unittest
from PIL import Image, ImageOps
from porte_conduit_2d import ROOT, ART, assemble


class ConduitArtTest(unittest.TestCase):
    def test_eight_drawings_are_reproducible_mirrors_with_planted_supports(self):
        spec = json.loads((ART/'calibrage.json').read_text())
        atlases, points = assemble(spec)
        self.assertEqual(len(points), 8)
        for sheet in spec['planches']:
            im = Image.open(ROOT/'assets/deux_d/figures'/('porte_conduit_'+sheet['id']+'.webp')).convert('RGBA')
            self.assertEqual(im.tobytes(), atlases[sheet['id']].tobytes())
            self.assertLessEqual(max(im.size), 2048)
            w, h = sheet['cellule']
            cols, lines = sheet['colonnes'], sheet['lignes']
            for i, pose in enumerate(sheet['poses']):
                x, y = (i % cols)*w, (i // cols)*h
                right = im.crop((x,y,x+w,y+h))
                left = im.crop((x,y+h*lines,x+w,y+h*(lines+1)))
                self.assertEqual(right.tobytes(), ImageOps.mirror(left).tobytes())
                px, py = map(round, points[pose['pose']]['appui'])
                self.assertGreater(max(right.getpixel((xx, yy))[3]
                    for xx in range(px-4, px+5) for yy in range(py-4, py+5)), 100, pose['pose'])


if __name__ == '__main__':
    unittest.main()
