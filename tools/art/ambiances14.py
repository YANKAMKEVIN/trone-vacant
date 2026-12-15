#!/usr/bin/env python3
"""Vie des lieux peints du chapitre 14 (data/deux_d/ambiances/<lieu>.json), sons et lumière.

Mêmes aides et mêmes coordonnées que ambiances89.py : celles de l'aperçu quadrillé
(`nouveau_lieu.py --grille`, 3/5 de la peinture). Valeurs [D] à juger à l'œil."""
import json, os, sys
from ambiances89 import K, ROOT, size_of, water, mist, sway, motes, flame

TORCHES_PLAINE = [(85, 695), (185, 725), (327, 745), (536, 765), (705, 855), (909, 785), (1024, 760), (1145, 730)]


def build(lieu):
    W, H = size_of(lieu)
    if lieu == "plaine_siege":
        A = {"flammes": [flame(p, W, H, 110, "ffb347", 0.6, [6, 14]) for p in TORCHES_PLAINE],
             "brumes": [mist("poussiere", (0, 300, 1228, 760), W, H, "d9b98a", 0.10, (16, -2)),
                        mist("fumees", (0, 560, 1228, 917), W, H, "bfae98", 0.08, (10, -6))],
             "souffles": [sway((400, 255, 450, 345), W, H, 3.0, 4), sway((505, 270, 545, 340), W, H, 3.0, 4),
                          sway((690, 270, 730, 340), W, H, 3.0, 4), sway((790, 255, 830, 340), W, H, 3.0, 4),
                          sway((400, 790, 460, 860), W, H, 3.0, 4), sway((0, 380, 300, 640), W, H, 3.0)],
             "lucioles": [motes("braises", (0, 560, 1228, 917), W, H, 18, 7, "ffb25a")]}
    elif lieu == "breche_sud":
        near = [(105, 465), (62, 648), (437, 410), (790, 408), (1140, 465), (1170, 650), (372, 778), (860, 775)]
        far = [(528, 245), (706, 245), (566, 188), (676, 172)]
        A = {"flammes": [flame(p, W, H, 150, "ffa733", 0.75, [14, 30]) for p in near] + [flame(p, W, H, 90, "ffa733", 0.6, [8, 16]) for p in far],
             "brumes": [mist("fumee", (0, 250, 1228, 700), W, H, "b8a090", 0.12, (12, -8)),
                        mist("poussiere", (0, 600, 1228, 917), W, H, "d8a070", 0.07, (14, 0))],
             "souffles": [sway((0, 80, 120, 330), W, H, 2.5)],
             "lucioles": [motes("braises", (0, 150, 1228, 917), W, H, 26, 7, "ff9a3a")]}
    elif lieu == "porte_fleuve":
        A = {"flammes": [flame(p, W, H, 130, "ffa733", 0.7, [12, 26]) for p in [(295, 412), (592, 312), (958, 482), (684, 628)]],
             "eaux": [water("gauche", [(10, 280), (240, 240), (260, 330), (100, 380), (10, 560)], W, H, 0.0010, 0.7, 0.5),
                      water("droite", [(1120, 560), (1228, 560), (1228, 780), (1125, 780)], W, H, 0.0010, 0.7, 0.5)],
             "brumes": [mist("fleuve", (0, 100, 780, 330), W, H, "8fa3cf", 0.10, (10, 0))],
             "souffles": [sway((165, 480, 225, 650), W, H, 3.0, 4), sway((535, 700, 590, 900), W, H, 3.0, 4)],
             "lucioles": [motes("braises", (250, 300, 1100, 700), W, H, 16, 7, "ff9a3a")]}
    elif lieu == "antichambre_trone":
        stands = [(88, 712), (200, 572), (350, 408), (460, 328), (770, 328), (878, 408), (1028, 578), (1140, 708)]
        A = {"flammes": [flame(p, W, H, 140, "ffb347", 0.7, [10, 22]) for p in stands] +
                        [flame(p, W, H, 90, "ffc860", 0.5, [5, 10], False) for p in [(437, 215), (475, 190), (752, 190), (793, 220)]],
             "souffles": [sway((20, 380, 110, 650), W, H, 2.5, 4), sway((415, 170, 465, 310), W, H, 2.5, 4),
                          sway((770, 170, 820, 310), W, H, 2.5, 4), sway((1135, 370, 1210, 650), W, H, 2.5, 4)],
             "lucioles": [motes("poussiere", (0, 0, 1228, 917), W, H, 22, 8, "ffd890")]}
    else:
        raise SystemExit("lieu inconnu : " + lieu)
    doc = {"_doc": f"Vie du lieu {lieu} (chapitre 14) : positions en px de la peinture ({W} × {H}), valeurs [D] d'essai à juger à l'œil. Générée par tools/art/ambiances14.py."}
    doc.update(A)
    json.dump(doc, open(os.path.join(ROOT, f"data/deux_d/ambiances/{lieu}.json"), "w"), ensure_ascii=False, indent=1)


if __name__ == "__main__":
    for lieu in sys.argv[1:] or ["plaine_siege", "breche_sud", "porte_fleuve", "antichambre_trone"]:
        build(lieu)
        print("ok", lieu)
