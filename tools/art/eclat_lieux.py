#!/usr/bin/env python3
"""Relève la lumière des lieux 2D trop sombres : écrit data/deux_d/eclat.json.

Pour chaque `assets/deux_d/lieux/<id>/fond.webp`, mesure la luminance moyenne ; un fond plus sombre que
la cible reçoit un gain (borné) que le jeu applique par-dessus la lumière du moment ([PlaceLight2D.lift]).
Retour de Kevin (15/12, S24) : « personnages et environnement hyper sombres ». Valeurs [D].
"""
import glob, json, os
import numpy as np
from PIL import Image

CIBLE = 88.0   # luminance moyenne visée (0-255) [D]
GAIN_MAX = 1.6  # au-delà, les noirs d'une peinture de nuit tournent au gris [D]

lieux = {}
for f in sorted(glob.glob("assets/deux_d/lieux/*/fond.webp")):
    im = Image.open(f).convert("L")
    im.thumbnail((256, 256))
    mean = float(np.array(im).astype(float).mean())
    gain = min(GAIN_MAX, CIBLE / max(mean, 1.0))
    if gain > 1.03:
        lieux[f.split("/")[3]] = round(gain, 2)
doc = {
    "_doc": "Gain de lumière par lieu dont la peinture est sombre (tools/art/eclat_lieux.py ; cible de luminance, gain maximal [D]). Appliqué par PlaceLight2D.lift ; les corps ne gardent jamais moins de BODY_FLOOR.",
    "cible": CIBLE,
    "gain_max": GAIN_MAX,
    "lieux": lieux,
}
with open("data/deux_d/eclat.json", "w") as out:
    json.dump(doc, out, ensure_ascii=False, indent=1)
    out.write("\n")
print(len(lieux), "lieux relevés")
