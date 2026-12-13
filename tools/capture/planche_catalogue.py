#!/usr/bin/env python3
"""Planches de relecture : huit techniques et leurs trois phases, bancs explicitement marqués."""
import json
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
FOLDER = ROOT / 'build/captures/catalogue_qualite'
FONT = ROOT / 'assets/fonts/BarlowSemiCondensed-Medium.ttf'


def main():
    rows = json.loads((FOLDER / 'mouvements.json').read_text())
    out = FOLDER / 'planches'
    out.mkdir(exist_ok=True)
    for start in range(0, len(rows), 8):
        page = Image.new('RGB', (960, 8 * 210), '#121724')
        draw = ImageDraw.Draw(page)
        font = ImageFont.truetype(str(FONT), 18)
        for i, row in enumerate(rows[start:start+8]):
            bench = ' — BANC SQUELETTE, personnage absent' if row['preuve'] != 'personnage' else ''
            title = row['technique'] + ' · ' + row['acteur'] + bench
            draw.text((8, i*210+3), title, font=font, fill='#e2c27a' if not bench else '#ffad7a')
            for n in range(3):
                image = Image.open(FOLDER / (row['technique']+'_'+str(n)+'.png')).convert('RGB')
                image.thumbnail((320, 180))
                page.paste(image, (n*320, i*210+30))
        page.save(out / ('page_%02d.png' % (start // 8 + 1)), optimize=True)
    print(len(rows), 'fiches,', (len(rows)+7)//8, 'planches')


if __name__ == '__main__':
    main()
