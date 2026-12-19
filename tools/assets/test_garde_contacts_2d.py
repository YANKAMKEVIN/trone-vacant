import json
import unittest
from PIL import Image, ImageOps
from garde_contacts_2d import ROOT, ART, assemble


class CompactGuardTest(unittest.TestCase):
    def test_art_is_reproducible_mirrored_and_supports_are_on_boots(self):
        spec = json.loads((ART/'calibrage.json').read_text())
        atlas, points = assemble(spec)
        actual = Image.open(ROOT/'assets/deux_d/figures/garde_lance_contacts.webp').convert('RGBA')
        self.assertEqual(actual.tobytes(), atlas.tobytes())
        self.assertEqual(actual.size, (1360, 1280))
        for i, pose in enumerate(spec['poses']):
            right = actual.crop((i*680, 0, (i+1)*680, 640))
            left = actual.crop((i*680, 640, (i+1)*680, 1280))
            self.assertEqual(right.tobytes(), ImageOps.mirror(left).tobytes())
            for key in ['appui', 'pied_avant']:
                x, y = map(round, points[pose['pose']][key])
                self.assertGreater(max(right.getpixel((xx, yy))[3]
                    for xx in range(x-3, x+4) for yy in range(y-3, y+4)), 100)
            self.assertLess(abs(points[pose['pose']]['appui'][0] - points[pose['pose']]['pied_avant'][0]), 330)


if __name__ == '__main__':
    unittest.main()
