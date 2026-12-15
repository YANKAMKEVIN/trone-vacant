#!/usr/bin/env python3
"""Pose un fond de combat peint sur un lieu 2D.

usage : fond_combat.py <lieu> <peinture.png> [--brume RRGGBB] [--lueur x,y,r] ...
- enregistre assets/deux_d/combat/<lieu>.webp (2048 de large)
- ajoute « fond_combat » dans data/deux_d/lieux/<lieu>.json (mêmes réglages que la cour d'armes)
- crée data/deux_d/ambiances/<lieu>_combat.json (brume au sol + souffle dans les arbres/bannières) [D]
"""
import argparse, json, os
from PIL import Image

ap = argparse.ArgumentParser()
ap.add_argument("lieu"); ap.add_argument("image")
ap.add_argument("--brume", default="f2d9a8")
ap.add_argument("--densite", type=float, default=0.2)
ap.add_argument("--flamme", action="append", default=[], help="x,y,rayon en px de la peinture")
ap.add_argument("--bande", type=float, default=None, help="découpe en bandeau 2048 × 869 (comme les fonds du jeu) à partir de cette fraction de la hauteur (0 = haut)")
ap.add_argument("--chute", default="", help="genre (poussiere, feuilles, braises...)")
a = ap.parse_args()
im = Image.open(a.image).convert("RGB")
if a.bande is not None:
    bh = round(im.width * 869 / 2048); top = min(round(im.height * a.bande), im.height - bh)
    im = im.crop((0, top, im.width, top + bh))
w = 2048; h = round(im.height * w / im.width)
os.makedirs("assets/deux_d/combat", exist_ok=True)
out = f"assets/deux_d/combat/{a.lieu}.webp"
im.resize((w, h), Image.LANCZOS).save(out, quality=80, method=6)
print(out, os.path.getsize(out) // 1024, "Ko", w, h)
p = f"data/deux_d/lieux/{a.lieu}.json"
d = json.load(open(p))
d["fond_combat"] = {"image": f"res://{out}", "camera": [0.0, 0.8, 10.0], "regard": [0.0, 1.2, 0.0], "champ": 25.0, "decalage": 0.5}
json.dump(d, open(p, "w"), ensure_ascii=False, indent=1)
amb = {"_doc": f"Vie du fond de combat ({a.lieu}) : brume au sol, souffle dans le décor. Positions en px de la peinture ({w} × {h}). [D] : valeurs à juger à l'œil.",
       "brumes": [{"id": "sol", "zone": [0, int(h * 0.45), w, int(h * 0.55)], "couleur": a.brume, "densite": a.densite, "vent": [26, 0]}],
       "souffles": [{"zone": [0, 0, int(w * 0.3), int(h * 0.45)], "ampleur": 2.5}, {"zone": [int(w * 0.7), 0, int(w * 0.3), int(h * 0.45)], "ampleur": 2.5}]}
if a.flamme:
    amb["flammes"] = []
    for f in a.flamme:
        x, y, r = (int(v) for v in f.split(","))
        amb["flammes"].append({"position": [x, y], "rayon": r, "couleur": "ffb347", "intensite": 0.5, "braises": False, "feu": [10, 22]})
if a.chute:
    amb["chutes"] = [{"zone": [0, int(h * 0.05), w, int(h * 0.2)], "genre": a.chute, "couleurs": ["f0d9a6", "cfa96c"], "taille": 60, "nombre": 12}]
json.dump(amb, open(f"data/deux_d/ambiances/{a.lieu}_combat.json", "w"), ensure_ascii=False, indent=1)
