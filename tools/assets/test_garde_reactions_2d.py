import json
import tempfile
import shutil
import unittest
from pathlib import Path
from unittest.mock import patch
from PIL import Image,ImageOps
from garde_reactions_2d import ROOT,ART,assemble


class ReactionAtlasTest(unittest.TestCase):
    def test_three_drawings_are_reproduced_with_exact_mirrors(self):
        spec=json.loads((ART/'calibrage.json').read_text())
        expected,points=assemble(spec)
        actual=Image.open(ROOT/'assets/deux_d/figures/garde_lance_reactions.webp').convert('RGBA')
        self.assertEqual(actual.size,(2040,1024))
        self.assertEqual(actual.tobytes(),expected.tobytes())
        self.assertEqual(len(points),3)
        for i in range(3):
            right=actual.crop((i*680,0,(i+1)*680,512))
            left=actual.crop((i*680,512,(i+1)*680,1024))
            self.assertEqual(ImageOps.mirror(left).tobytes(),right.tobytes())
            box=right.getchannel('A').getbbox()
            self.assertGreater(box[0],5)
            self.assertLess(box[2],675)
            self.assertGreater(box[1],5)

    def test_support_points_touch_real_boot_soles(self):
        spec=json.loads((ART/'calibrage.json').read_text())
        atlas,points=assemble(spec)
        refs=json.loads((ROOT/'data/deux_d/lance_reference.json').read_text())['porteurs']['garde_essomba']['appuis']
        for i,p in enumerate(spec['poses']):
            foot=points[p['pose']]
            self.assertEqual(foot,refs[p['pose']])
            # Les repères droite sont réfléchis vers le dessin source gauche.
            x,y=round(680-foot[0])+i*680,round(foot[1])+512
            alpha=atlas.getchannel('A')
            self.assertGreater(max(alpha.getpixel((xx,yy)) for xx in range(x-2,x+3)
                for yy in range(y-2,min(1024,y+3))),100)

    def test_repacking_the_original_guard_preserves_reactions(self):
        import garde_lance_2d as base
        with tempfile.TemporaryDirectory() as folder:
            root=Path(folder)
            (root/'data/deux_d').mkdir(parents=True)
            (root/'assets/deux_d/figures').mkdir(parents=True)
            for name in ['figures.json','lance_reference.json']:
                shutil.copyfile(ROOT/'data/deux_d'/name,root/'data/deux_d'/name)
            art=root/'art';art.mkdir()
            shutil.copytree(base.ART/'sources',art/'sources')
            shutil.copyfile(base.ART/'calibrage.json',art/'calibrage.json')
            before=json.loads((root/'data/deux_d/figures.json').read_text())['figures']['garde_essomba']['combat']['*']
            with patch.object(base,'ROOT',root),patch.object(base,'ART',art):
                base.main()
            after=json.loads((root/'data/deux_d/figures.json').read_text())['figures']['garde_essomba']['combat']['*']
            self.assertEqual(before['poses_complementaires'],after['poses_complementaires'])
            self.assertIn('impact_balayage',json.loads((root/'data/deux_d/lance_reference.json').read_text())['porteurs']['garde_essomba']['appuis'])


if __name__=='__main__':
    unittest.main()
