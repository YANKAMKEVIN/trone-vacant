import json
import shutil
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from PIL import Image,ImageOps
from garde_suite_2d import ROOT,ART,assemble


class GuardSuiteTest(unittest.TestCase):
    def test_six_drawings_fit_two_reproducible_mirrored_sheets(self):
        spec=json.loads((ART/'calibrage.json').read_text());sheets,points=assemble(spec)
        self.assertEqual(len(points),6)
        for group in spec['planches']:
            actual=Image.open(ROOT/'assets/deux_d/figures'/('garde_lance_'+group['id']+'.webp')).convert('RGBA')
            self.assertEqual(actual.tobytes(),sheets[group['id']].tobytes())
            self.assertLessEqual(max(actual.size),2048)
            for i,_ in enumerate(group['poses']):
                right=actual.crop((i*680,0,(i+1)*680,640))
                left=actual.crop((i*680,640,(i+1)*680,1280))
                self.assertEqual(right.tobytes(),ImageOps.mirror(left).tobytes())
                box=right.getchannel('A').getbbox()
                self.assertGreater(min(box[:2]),5)
                self.assertLess(box[2],675)

    def test_points_lie_on_boots_and_heavy_has_a_real_spear_segment(self):
        spec=json.loads((ART/'calibrage.json').read_text());sheets,points=assemble(spec)
        ref=json.loads((ROOT/'data/deux_d/lance_reference.json').read_text())['porteurs']['garde_essomba']
        for group in spec['planches']:
            alpha=sheets[group['id']].getchannel('A')
            for i,p in enumerate(group['poses']):
                pt=points[p['pose']]['appui'];self.assertEqual(pt,ref['appuis'][p['pose']])
                x,y=round(pt[0])+i*680,round(pt[1])
                self.assertGreater(max(alpha.getpixel((xx,yy)) for xx in range(x-2,x+3)
                    for yy in range(y-2,y+3)),100)
        spear=ref['reperes']['taille_frappe']
        self.assertGreater(abs(spear['pointe'][0]-spear['main'][0]),150)
        self.assertGreater(abs(spear['pointe'][1]-spear['main'][1]),10)

    def test_repacking_approved_guard_and_reactions_preserves_the_suite(self):
        import garde_lance_2d as base
        import garde_reactions_2d as reactions
        with tempfile.TemporaryDirectory() as folder:
            root=Path(folder);(root/'data/deux_d').mkdir(parents=True)
            (root/'assets/deux_d/figures').mkdir(parents=True)
            for name in ['figures.json','lance_reference.json']:
                shutil.copyfile(ROOT/'data/deux_d'/name,root/'data/deux_d'/name)
            for module in [base,reactions]:
                art=root/module.__name__;art.mkdir()
                shutil.copytree(module.ART/'sources',art/'sources')
                shutil.copyfile(module.ART/'calibrage.json',art/'calibrage.json')
                with patch.object(module,'ROOT',root),patch.object(module,'ART',art):module.main()
            ref=json.loads((root/'data/deux_d/lance_reference.json').read_text())
            for k,v in ref['reactions_garde'].items():self.assertTrue(v['retour'].startswith('reprise_'))
            figures=json.loads((root/'data/deux_d/figures.json').read_text())
            self.assertEqual(len(figures['figures']['garde_essomba']['combat']['*']['poses_intermediaires']),3)
            self.assertIn('taille_frappe',ref['porteurs']['garde_essomba']['reperes'])


if __name__=='__main__':unittest.main()
