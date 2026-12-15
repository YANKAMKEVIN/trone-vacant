#!/usr/bin/env python3
"""Écrit data/deux_d/ambiances/<lieu>.json des lieux peints des chapitres 10 et 11 (la vie du décor).

Mêmes outils et mêmes unités que ambiances89.py : les coordonnées sont celles de l'aperçu quadrillé
(LOT=1011 tools/art/nouveau_lieu.py <lieu> --grille, 3/5 de la peinture de 2048 px). Valeurs [D]."""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ambiances89 import K, size_of, clampxy, rect, water, mist, sway, motes, flame, FULL, ROOT

HAZE = "dfe8f5"


def spec(lieu, W, H):
    full = FULL(W, H)
    if lieu == "sentier_falaises":
        return {"brumes": [mist("vallee", (330, 500, 685, 1228), W, H, HAZE, 0.12, (-10, -2))],
                "souffles": [sway((120, 1000, 340, 1190), W, H, 3.0), sway((20, 790, 130, 900), W, H, 3.0), sway((240, 590, 360, 680), W, H, 3.0), sway((350, 430, 430, 500), W, H, 3.0)],
                "lucioles": [motes("poussiere", (0, 100, 685, 1228), W, H, 14, 8, "f2dca0")]}
    if lieu == "mbehla":
        return {"flammes": [flame((655, 462), W, H, 170, inten=0.7, feu=[18, 34])],
                "brumes": [mist("fumee", (560, 330, 760, 470), W, H, "d8d0c0", 0.06, (8, -6))],
                "souffles": [sway((265, 480, 395, 600), W, H, 3.0, 4), sway((660, 240, 730, 320), W, H, 3.0, 4), sway((830, 650, 880, 760), W, H, 3.0, 4), sway((0, 760, 220, 917), W, H, 3.0)],
                "lucioles": [motes("poussiere", (0, 0, 1228, 917), W, H, 14, 8, "f6e7b0")]}
    if lieu == "vallee":
        return {"eaux": [water("ruisseau_ouest", [(0, 660), (230, 665), (200, 725), (0, 725)], W, H, 0.0010, 0.7, 0.5),
                         water("ruisseau_sud", [(330, 790), (430, 800), (580, 917), (450, 917), (350, 850)], W, H, 0.0010, 0.7, 0.5)],
                "brumes": [mist("soir", (0, 200, 1228, 420), W, H, "f0d0b0", 0.07, (10, 0)), mist("fumee", (1030, 40, 1170, 280), W, H, "d8d8e0", 0.09, (6, -8))],
                "souffles": [sway((30, 60, 410, 210), W, H, 3.0), sway((0, 330, 120, 560), W, H, 3.0), sway((1000, 360, 1228, 480), W, H, 3.0), sway((1060, 640, 1228, 917), W, H, 3.0)],
                "lucioles": [motes("poussiere", (0, 150, 1228, 917), W, H, 16, 8, "f8d8a0")]}
    if lieu == "falaises_aigles":
        return {"brumes": [mist("vallee", (0, 300, 320, 1228), W, H, HAZE, 0.13, (8, -1))],
                "souffles": [sway((90, 190, 250, 290), W, H, 3.0), sway((90, 690, 330, 810), W, H, 3.0), sway((420, 790, 480, 860), W, H, 3.0)],
                "lucioles": [motes("plumes", (0, 100, 685, 1228), W, H, 10, 8, "f2e6d0")]}
    if lieu == "pierre_serment":
        return {"brumes": [mist("haut", (0, 120, 1228, 340), W, H, "e8f0f8", 0.07, (-8, 0))],
                "souffles": [sway((0, 480, 420, 917), W, H, 3.5), sway((700, 560, 1228, 917), W, H, 3.5), sway((860, 240, 1130, 400), W, H, 3.0)],
                "lucioles": [motes("poussiere_or", (520, 100, 780, 400), W, H, 14, 7, "ffe08a")]}
    if lieu == "bergeries":
        return {"flammes": [flame((650, 815), W, H, 230, inten=0.85, feu=[22, 44])],
                "brumes": [mist("givre", (0, 420, 1228, 917), W, H, "b8c8e8", 0.08, (-8, 0)), mist("fumee", (980, 330, 1060, 420), W, H, "c8d0e0", 0.09, (6, -8))],
                "souffles": [sway((0, 560, 240, 760), W, H, 3.0), sway((820, 220, 1010, 380), W, H, 3.5), sway((300, 440, 600, 560), W, H, 2.5)],
                "lucioles": [motes("braises", (480, 600, 820, 900), W, H, 14, 7, "ffb45a")]}
    if lieu == "cretes_feux":
        return {"brumes": [mist("vallee", (0, 250, 685, 1228), W, H, HAZE, 0.12, (-10, -2))],
                "souffles": [sway((55, 415, 130, 520), W, H, 4.0, 5), sway((330, 295, 395, 410), W, H, 4.0, 5), sway((380, 350, 430, 460), W, H, 4.0, 5), sway((100, 800, 330, 1000), W, H, 3.0), sway((380, 760, 560, 900), W, H, 3.0)],
                "lucioles": [motes("poussiere", (0, 100, 685, 1228), W, H, 14, 8, "f2dca0")]}
    if lieu == "fort_col":
        return {"flammes": [flame((548, 596), W, H, 190, inten=0.75, feu=[16, 30])],
                "brumes": [mist("gorge", (0, 100, 685, 900), W, H, HAZE, 0.12, (-8, -1)), mist("fumee", (500, 440, 640, 580), W, H, "d8d8e0", 0.07, (8, -6))],
                "souffles": [sway((330, 245, 385, 380), W, H, 4.0, 5), sway((405, 410, 440, 465), W, H, 4.0, 5), sway((625, 465, 665, 530), W, H, 4.0, 5), sway((245, 680, 290, 780), W, H, 4.0, 5), sway((505, 780, 565, 890), W, H, 4.0, 5)],
                "lucioles": [motes("poussiere", (0, 100, 685, 1228), W, H, 12, 8, "f2dca0")]}
    if lieu == "tour_feu_signal":
        return {"brumes": [mist("givre", (0, 380, 1228, 917), W, H, "c8d4ec", 0.07, (-12, 0))],
                "souffles": [sway((10, 110, 330, 300), W, H, 4.5, 6), sway((1050, 90, 1228, 360), W, H, 4.5, 6)],
                "lucioles": [motes("neige", (0, 200, 1228, 917), W, H, 16, 7, "e8f0ff")]}
    if lieu == "tour_mvondo":
        return {"flammes": [flame((375, 330), W, H, 150, inten=0.8, feu=[10, 22]), flame((700, 770), W, H, 170, inten=0.85, feu=[16, 30])],
                "brumes": [mist("fumee", (640, 560, 770, 760), W, H, "d8d0c0", 0.05, (6, -6))],
                "souffles": [sway((610, 40, 740, 360), W, H, 2.5, 5)],
                "lucioles": [motes("poussiere", (560, 300, 1000, 760), W, H, 14, 6, "ffe0a0")]}
    if lieu == "rive_est":
        return {"eaux": [water("fleuve", [(0, 400), (200, 400), (250, 520), (210, 650), (120, 700), (240, 880), (150, 1060), (0, 1229)], W, H, 0.0012, 0.9, 0.5)],
                "brumes": [mist("orage", (0, 230, 685, 700), W, H, "d8c8d0", 0.08, (-12, 0))],
                "souffles": [sway((120, 550, 400, 760), W, H, 3.5), sway((280, 800, 470, 1100), W, H, 3.5), sway((230, 340, 420, 540), W, H, 3.5), sway((500, 230, 680, 470), W, H, 3.0)],
                "lucioles": [motes("poussiere", (0, 200, 685, 1229), W, H, 14, 8, "e0c8a0")]}
    if lieu == "rive_ouest":
        return {"brumes": [mist("orage", (0, 300, 685, 800), W, H, "d8c8d4", 0.08, (-12, 0))],
                "souffles": [sway((10, 300, 220, 420), W, H, 4.0, 5), sway((280, 410, 420, 470), W, H, 3.5), sway((40, 520, 180, 640), W, H, 3.5), sway((520, 840, 680, 960), W, H, 3.0), sway((300, 1100, 520, 1229), W, H, 3.0)],
                "lucioles": [motes("poussiere", (0, 300, 685, 1229), W, H, 14, 8, "e0c8b0")]}
    if lieu == "gue_deux_rives":
        return {"eaux": [water("amont", [(110, 440), (685, 400), (685, 480), (540, 545), (300, 590), (130, 640), (110, 520)], W, H, 0.0011, 0.8, 0.5),
                         water("aval", [(0, 800), (130, 780), (300, 720), (470, 640), (600, 600), (685, 590), (685, 820), (500, 850), (300, 930), (0, 1000)], W, H, 0.0011, 0.8, 0.5)],
                "brumes": [mist("fleuve", (0, 380, 685, 900), W, H, "d8d0dc", 0.1, (-10, 0))],
                "souffles": [sway((260, 330, 480, 420), W, H, 3.5), sway((0, 380, 130, 520), W, H, 3.5), sway((0, 1000, 280, 1229), W, H, 3.0), sway((500, 280, 685, 330), W, H, 3.0)],
                "lucioles": [motes("poussiere", (0, 250, 685, 1229), W, H, 14, 8, "e0c8a8")]}
    return None


def build(lieu):
    W, H = size_of(lieu)
    A = spec(lieu, W, H)
    if A is None:
        print("pas de vie écrite pour", lieu); return
    doc = {"_doc": f"Vie du lieu {lieu} (chapitres 10 et 11) : positions en px de la peinture ({W} × {H}), valeurs [D] d'essai à juger à l'œil. Générée par tools/art/ambiances1011.py."}
    doc.update(A)
    json.dump(doc, open(os.path.join(ROOT, f"data/deux_d/ambiances/{lieu}.json"), "w"), ensure_ascii=False, indent=1)
    print("ok", lieu)


if __name__ == "__main__":
    for lieu in sys.argv[1:]:
        build(lieu)
