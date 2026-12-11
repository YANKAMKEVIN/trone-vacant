#!/usr/bin/env python3
"""Dessine le guide de composition de la carte peinte (docs/tech/cinematiques.md).

Usage : tools/assets/guide_carte.py <sortie.png>

Le repère de `data/monde/carte.json` (1000 × 680, nord en haut) est posé dans une image 16:9
de 2752 × 1536 selon `CADRE` (mêmes fractions que `carte.cadre` de
`data/cinematiques/chapitres.json`) : le fleuve, l'affluent de la Source, la mer au sud et une
tache par région, pour que le modèle d'image peigne la carte au bon endroit. Le tableau peint
est ensuite recalé par le moteur avec ce même cadre.
"""
import json
import os
import sys

from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
W, H = 2752, 1536
# x0, y0, x1, y1 en fractions de l'image : le repère 1000 × 680 y tient en gardant ses proportions.
CADRE = (0.1166, 0.04, 0.8834, 0.96)
# Couleur de chaque région sur le guide (aide au modèle, jamais montrée au joueur).
TEINTES = {
    "capitale": (196, 120, 70), "monts_voiles": (150, 160, 175), "source": (90, 170, 160),
    "hautes_savanes": (215, 185, 95), "lacs_de_brume": (140, 175, 190),
    "collines_de_fer": (165, 75, 50), "foret_des_racines": (40, 95, 50),
    "grand_fleuve": (90, 140, 80), "hautes_terres": (175, 165, 140), "gue_et_camp": (190, 170, 120),
}


def to_px(p):
    x0, y0, x1, y1 = CADRE
    return (W * (x0 + (x1 - x0) * p[0] / 1000.0), H * (y0 + (y1 - y0) * p[1] / 680.0))


def main(argv):
    if len(argv) != 2:
        print(__doc__, file=sys.stderr)
        return 2
    data = json.load(open(os.path.join(ROOT, "data", "monde", "carte.json"), encoding="utf-8"))
    im = Image.new("RGB", (W, H), (205, 180, 135))
    blobs = Image.new("RGB", (W, H), (205, 180, 135))
    d = ImageDraw.Draw(blobs)
    for rid, r in data["regions"].items():
        x, y = to_px(r["position"])
        d.ellipse((x - 190, y - 140, x + 190, y + 140), fill=TEINTES.get(rid, (180, 160, 120)))
    blobs = blobs.filter(ImageFilter.GaussianBlur(60))
    im.paste(blobs)
    d = ImageDraw.Draw(im)
    # La mer au sud, sous l'embouchure.
    d.rectangle((0, to_px((0, 668))[1], W, H), fill=(40, 90, 120))
    river = [to_px(p) for p in data["fleuve"]["trace"]]
    d.line(river, fill=(30, 80, 130), width=34, joint="curve")
    d.line([to_px(p) for p in data["fleuve"]["affluent_de_la_source"]], fill=(30, 80, 130), width=18, joint="curve")
    cx, cy = to_px(data["regions"]["capitale"]["position"])
    d.ellipse((cx - 40, cy - 40, cx + 40, cy + 40), fill=(120, 50, 30))
    im.save(argv[1])
    print(argv[1])
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
