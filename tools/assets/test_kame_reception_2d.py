import json,shutil,tempfile,unittest
from pathlib import Path
from unittest.mock import patch
from PIL import Image,ImageOps
from kame_reception_2d import ROOT,ART,SHEET,assemble


class KameReceptionAtlasTest(unittest.TestCase):
    def test_three_drawings_and_exact_mirrors_are_reproducible(self):
        spec=json.loads((ART/'calibrage.json').read_text());atlas,points=assemble(spec)
        actual=Image.open(ROOT/SHEET.removeprefix('res://')).convert('RGBA')
        self.assertEqual(actual.size,(1734,840));self.assertEqual(actual.tobytes(),atlas.tobytes())
        tops=[]
        for i in range(3):
            right=atlas.crop((i*578,0,(i+1)*578,420));left=atlas.crop((i*578,420,(i+1)*578,840))
            self.assertEqual(ImageOps.mirror(right).tobytes(),left.tobytes())
            box=right.getchannel('A').getbbox();tops.append(box[1]);self.assertGreater(box[0],5);self.assertLess(box[2],573)
        self.assertGreater(tops[0],tops[1]);self.assertGreater(tops[1],tops[2])

    def test_both_sandals_are_real_sole_pixels_near_the_floor(self):
        spec=json.loads((ART/'calibrage.json').read_text());atlas,points=assemble(spec)
        ref=json.loads((ROOT/'data/deux_d/lance_reference.json').read_text())
        alpha=atlas.getchannel('A')
        for i,p in enumerate(spec['poses']):
            feet=points[p['pose']]
            self.assertEqual(feet,ref['reception_kame']['pieds'][p['pose']])
            self.assertEqual(feet['arriere'],ref['porteurs']['kame']['appuis'][p['pose']])
            self.assertLessEqual(abs(feet['arriere'][1]-feet['avant'][1]),7)
            self.assertGreater(feet['avant'][0]-feet['arriere'][0],100)
            for point in feet.values():
                x,y=round(point[0])+i*578,round(point[1])
                self.assertGreater(max(alpha.getpixel((xx,yy)) for xx in range(x-2,x+3)
                    for yy in range(y-2,min(420,y+3))),100)

    def test_repacking_attack_intermediates_preserves_reception(self):
        import kame_lance_intermediaires_2d as old
        with tempfile.TemporaryDirectory() as folder:
            root=Path(folder);(root/'data/deux_d').mkdir(parents=True);(root/'assets/deux_d/figures').mkdir(parents=True)
            for name in ['figures.json','lance_reference.json']:shutil.copyfile(ROOT/'data/deux_d'/name,root/'data/deux_d'/name)
            art=root/'art';art.mkdir();shutil.copytree(old.ART/'sources',art/'sources');shutil.copyfile(old.ART/'calibrage.json',art/'calibrage.json')
            before=json.loads((root/'data/deux_d/figures.json').read_text())['figures']['kame']['combat']['lance']
            with patch.object(old,'ROOT',root),patch.object(old,'ART',art):old.main()
            after=json.loads((root/'data/deux_d/figures.json').read_text())['figures']['kame']['combat']['lance']
            self.assertEqual(before,after)
            self.assertIn('reception_absorbe',json.loads((root/'data/deux_d/lance_reference.json').read_text())['porteurs']['kame']['appuis'])


if __name__=='__main__':unittest.main()
