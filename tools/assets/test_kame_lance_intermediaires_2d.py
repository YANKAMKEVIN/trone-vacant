import json
import unittest
from PIL import Image,ImageOps
from kame_lance_intermediaires_2d import ROOT,ART,assemble


class IntermediateTest(unittest.TestCase):
    def test_six_delivered_drawings_and_mirrors_match_the_sources(self):
        spec=json.loads((ART/'calibrage.json').read_text())
        sheets,points=assemble(spec)
        self.assertEqual(len(points),6)
        for name,expected in sheets.items():
            actual=Image.open(ROOT/f'assets/deux_d/figures/kame_lance_{name}_intermediaires.webp').convert('RGBA')
            self.assertEqual(actual.size,(1156,840))
            self.assertEqual(actual.tobytes(),expected.tobytes())
            for i in range(2):
                frame=actual.crop((i*578,0,(i+1)*578,420))
                mirror=actual.crop((i*578,420,(i+1)*578,840))
                self.assertEqual(ImageOps.mirror(frame).tobytes(),mirror.tobytes())
                box=frame.getchannel('A').getbbox()
                self.assertGreater(box[0],5)
                self.assertLess(box[2],573)
                self.assertGreater(box[1],5)
                self.assertLessEqual(box[3],420)

    def test_calibrated_rear_feet_are_on_visible_sole_pixels(self):
        spec=json.loads((ART/'calibrage.json').read_text())
        sheets,points=assemble(spec)
        ref=json.loads((ROOT/'data/deux_d/lance_reference.json').read_text())['porteurs']['kame']
        for tech in spec['techniques']:
            for i,pose in enumerate(tech['poses']):
                foot=points[pose['pose']]['appui']
                self.assertEqual(ref['appuis'][pose['pose']],foot)
                alpha=sheets[tech['id']].getchannel('A')
                x,y=round(foot[0])+i*578,round(foot[1])
                self.assertGreater(max(alpha.getpixel((xx,yy)) for xx in range(x-2,x+3)
                                       for yy in range(y-2,min(420,y+3))),100)
                self.assertGreater(foot[1],400)

    def test_repacking_the_base_preserves_intermediate_sheets_and_landmarks(self):
        import tempfile,shutil
        from pathlib import Path
        from unittest.mock import patch
        import kame_lance_duel_2d as base
        with tempfile.TemporaryDirectory() as folder:
            root=Path(folder)
            (root/'data/deux_d').mkdir(parents=True)
            (root/'assets/deux_d/figures').mkdir(parents=True)
            for name in ['figures.json','lance_reference.json']:
                shutil.copyfile(ROOT/'data/deux_d'/name,root/'data/deux_d'/name)
            shutil.copyfile(ROOT/'assets/deux_d/figures/kame_lance.webp',
                            root/'assets/deux_d/figures/kame_lance.webp')
            art=root/'art'
            art.mkdir()
            shutil.copytree(base.ART/'sources',art/'sources')
            shutil.copyfile(base.ART/'calibrage.json',art/'calibrage.json')
            before=json.loads((root/'data/deux_d/figures.json').read_text())['figures']['kame']['combat']['lance']
            with patch.object(base,'ROOT',root),patch.object(base,'ART',art):
                base.main()
            after=json.loads((root/'data/deux_d/figures.json').read_text())['figures']['kame']['combat']['lance']
            self.assertEqual(before['poses_intermediaires'],after['poses_intermediaires'])
            ref=json.loads((root/'data/deux_d/lance_reference.json').read_text())['porteurs']['kame']
            self.assertIn('frapper_extension',ref['reperes'])


if __name__=='__main__':
    unittest.main()
