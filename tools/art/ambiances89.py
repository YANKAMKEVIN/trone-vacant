#!/usr/bin/env python3
"""Écrit data/deux_d/ambiances/<lieu>.json des lieux peints des chapitres 8 et 9 (la vie du décor).

Les coordonnées ci-dessous sont celles de l'aperçu quadrillé (tools/art/nouveau_lieu.py --grille,
5/3 de la peinture) ; `K` les ramène aux px de la peinture. Valeurs [D] à juger à l'œil."""
import json, os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
K = 1 / 0.6
SIZES = {}  # lieu -> (W, H)


def size_of(lieu):
    d = json.load(open(os.path.join(ROOT, f"data/deux_d/lieux/{lieu}.json")))
    return d["taille"]


def clampxy(p, W, H):
    return [int(min(max(p[0] * K, 0), W)), int(min(max(p[1] * K, 0), H))]


def rect(r, W, H):
    x0, y0, x1, y1 = [v * K for v in r]
    x0 = max(0, x0); y0 = max(0, y0); x1 = min(W, x1); y1 = min(H, y1)
    return [int(x0), int(y0), int(x1 - x0), int(y1 - y0)]


def water(id, poly, W, H, amp=0.0011, vit=0.8, ecl=0.45):
    return {"id": id, "polygone": [clampxy(p, W, H) for p in poly], "amplitude": amp, "vitesse": vit, "eclats": ecl}


def mist(id, r, W, H, col, dens=0.14, vent=(14, -2)):
    return {"id": id, "zone": rect(r, W, H), "couleur": col, "densite": dens, "vent": list(vent)}


def sway(r, W, H, amp=3.0, plis=0):
    e = {"zone": rect(r, W, H), "ampleur": amp}
    if plis:
        e["plis"] = min(plis, 0.16)  # force des plis de lumière, pas leur nombre
    return e


def motes(id, r, W, H, n, taille, col):
    return {"id": id, "zone": rect(r, W, H), "nombre": n, "taille": taille, "couleur": col}


def flame(p, W, H, ray, col="ffb347", inten=0.7, feu=None, braises=True):
    x, y = clampxy(p, W, H)
    e = {"position": [x, y], "rayon": ray, "couleur": col, "intensite": inten, "braises": braises}
    if feu:
        e["feu"] = feu
    return e


FULL = lambda W, H: (0, 0, W / K, H / K)  # toute la peinture, en coordonnées d'aperçu


def build(lieu):
    W, H = size_of(lieu)
    full = FULL(W, H)
    A = {}
    if lieu == "lisiere":
        A = {"brumes": [mist("sous_bois", (0, 500, 685, 1100), W, H, "cfe0b0", 0.11, (10, 3))],
             "souffles": [sway((0, 380, 250, 560), W, H), sway((400, 520, 685, 760), W, H), sway((0, 900, 300, 1100), W, H, 3.5)],
             "lucioles": [motes("lumiere", (0, 0, 685, 1228), W, H, 22, 9, "f6e7a0")]}
    elif lieu == "ekok":
        A = {"flammes": [flame((860, 590), W, H, 150, inten=0.55, feu=[14, 28])],
             "souffles": [sway((405, 190, 845, 380), W, H, 2.5), sway((870, 255, 1030, 350), W, H, 3.5, 4), sway((0, 700, 200, 921), W, H), sway((1000, 700, 1228, 921), W, H)],
             "brumes": [mist("fumee", (700, 380, 1000, 640), W, H, "d8d0c0", 0.07, (8, -6))],
             "lucioles": [motes("lumiere", (0, 0, 1228, 921), W, H, 18, 9, "f6e7a0")]}
    elif lieu == "couvert":
        A = {"brumes": [mist("sol", (0, 560, 1228, 921), W, H, "cfe0b8", 0.12, (12, 2)), mist("haut", (0, 0, 1228, 320), W, H, "d9e8c8", 0.1, (-8, 1))],
             "souffles": [sway((0, 500, 300, 921), W, H, 3.5), sway((800, 650, 1228, 921), W, H, 3.5), sway((250, 0, 700, 140), W, H)],
             "lucioles": [motes("lumiere", (0, 0, 1228, 921), W, H, 20, 9, "f6e7a0")]}
    elif lieu == "camp_rebelle":
        A = {"flammes": [flame((605, 370), W, H, 260, inten=0.85, feu=[26, 52]), flame((838, 610), W, H, 210, inten=0.8, feu=[20, 42])],
             "brumes": [mist("fumee", (450, 0, 800, 420), W, H, "d6c8b8", 0.09, (6, -8))],
             "souffles": [sway((300, 150, 560, 330), W, H, 3.0, 4), sway((200, 520, 480, 700), W, H, 3.0, 4), sway((860, 480, 1150, 640), W, H, 3.0, 4)],
             "lucioles": [motes("braises", (330, 150, 1000, 700), W, H, 16, 7, "ffb25a")]}
    elif lieu == "vieux_fromager":
        A = {"lucioles": [motes("spores", (0, 0, 1228, 921), W, H, 34, 10, "d8f0a0")],
             "brumes": [mist("sol", (0, 560, 1228, 921), W, H, "d4e8c0", 0.1, (10, 1))],
             "souffles": [sway((420, 0, 780, 300), W, H, 3.0), sway((0, 700, 330, 921), W, H, 3.5), sway((900, 700, 1228, 921), W, H, 3.5)]}
    elif lieu == "ravin_rouge":
        A = {"cascades": [{"id": "barrage", "haut": [int(370 * K), int(960 * K), int(1100 * K)], "bas": [int(470 * K), int(940 * K), int(1110 * K)], "bassin": [int(1030 * K), int(500 * K), int(150 * K), int(60 * K)]}],
             "eaux": [water("bief", [(970, 140), (1228, 140), (1228, 290), (1000, 290)], W, H),
                      water("aval", [(920, 520), (1090, 520), (1120, 640), (980, 700), (900, 620)], W, H)],
             "brumes": [mist("ravin", (0, 500, 1228, 900), W, H, "e8d0b8", 0.1, (10, -2))],
             "souffles": [sway((0, 560, 300, 921), W, H, 3.5), sway((800, 700, 1228, 921), W, H, 3.5), sway((50, 0, 400, 200), W, H)],
             "lucioles": [motes("poussiere", (0, 200, 1228, 700), W, H, 14, 8, "f2c08c")]}
    elif lieu == "montee":
        A = {"lucioles": [motes("lumiere", (0, 0, 685, 1228), W, H, 22, 9, "f6e7a0")],
             "brumes": [mist("sous_bois", (0, 400, 685, 1228), W, H, "cfe0b8", 0.1, (10, 2))],
             "souffles": [sway((0, 300, 250, 560), W, H, 3.5), sway((450, 700, 685, 1000), W, H, 3.5), sway((0, 900, 280, 1228), W, H, 3.5)]}
    elif lieu == "bois_sacre":
        A = {"lucioles": [motes("spores", (0, 0, 1228, 921), W, H, 36, 10, "ffe9a0")],
             "brumes": [mist("rayons", (400, 0, 900, 500), W, H, "fff0c8", 0.1, (6, 1))],
             "souffles": [sway((130, 150, 300, 320), W, H, 4.0, 5), sway((880, 130, 1100, 300), W, H, 4.0, 5), sway((400, 70, 900, 200), W, H, 3.0, 4)]}
    elif lieu == "clairiere_armes":
        A = {"souffles": [sway((0, 380, 400, 780), W, H, 3.0), sway((780, 430, 1228, 800), W, H, 3.0), sway((0, 0, 500, 250), W, H)],
             "lucioles": [motes("pollen", (0, 100, 1228, 800), W, H, 20, 8, "f8f0a8")],
             "brumes": [mist("sol", (0, 600, 1228, 921), W, H, "e8f0c8", 0.07, (8, 0))]}
    elif lieu == "lisiere_brulee":
        embers = [(700, 130), (760, 235), (1020, 485), (680, 685), (430, 880), (1100, 270), (210, 600)]
        A = {"flammes": [flame(p, W, H, 120, "ff7a2a", 0.6, [10, 18]) for p in embers],
             "brumes": [mist("fumee", (0, 0, 1228, 700), W, H, "c8b8b0", 0.13, (14, -6))],
             "lucioles": [motes("cendres", (0, 0, 1228, 921), W, H, 26, 7, "ff9a4a")]}
    elif lieu == "piste_limon":
        A = {"eaux": [water("fleuve", [(0, 960), (685, 940), (685, 1228), (0, 1228)], W, H, 0.0013, 0.7, 0.5)],
             "brumes": [mist("chaleur", (0, 300, 685, 900), W, H, "f0d8b0", 0.09, (12, -1))],
             "souffles": [sway((0, 0, 240, 300), W, H, 3.5), sway((400, 0, 685, 140), W, H, 3.5), sway((470, 440, 685, 680), W, H, 3.5), sway((0, 820, 250, 1000), W, H, 3.0)],
             "lucioles": [motes("poussiere", (0, 100, 685, 900), W, H, 16, 8, "f2dca0")]}
    elif lieu == "itondo":
        A = {"eaux": [water("sous_pilotis", [(540, 620), (760, 600), (1000, 640), (1100, 720), (1000, 800), (800, 830), (620, 800)], W, H, 0.0009, 0.7, 0.4)],
             "brumes": [mist("fleuve", (0, 500, 1228, 921), W, H, "e0d8c8", 0.08, (10, 0))],
             "souffles": [sway((230, 0, 560, 380), W, H, 3.0), sway((1000, 580, 1228, 921), W, H, 3.5), sway((850, 160, 1010, 350), W, H, 3.0, 4)],
             "lucioles": [motes("poussiere", (0, 0, 1228, 921), W, H, 14, 8, "f8e0a8")]}
    elif lieu == "mangrove":
        A = {"eaux": [water("chenal_haut", [(300, 300), (480, 300), (500, 420), (480, 540), (360, 560), (340, 420)], W, H, 0.0010, 0.8, 0.5),
                      water("chenal_bas", [(380, 860), (520, 860), (540, 1000), (470, 1100), (360, 1000)], W, H, 0.0010, 0.8, 0.5)],
             "brumes": [mist("moiteur", (0, 300, 685, 1000), W, H, "d8f0e0", 0.1, (8, 0))],
             "souffles": [sway((0, 800, 300, 1228), W, H, 3.5), sway((400, 0, 685, 200), W, H, 3.0), sway((480, 540, 685, 800), W, H, 3.5)],
             "lucioles": [motes("insectes", (0, 0, 685, 1228), W, H, 18, 8, "e8f8a8")]}
    elif lieu == "iles_basses":
        A = {"eaux": [water("etang", [(0, 330), (300, 330), (340, 460), (240, 560), (0, 560)], W, H),
                      water("bras", [(500, 620), (685, 620), (685, 900), (520, 880), (440, 760)], W, H),
                      water("bas", [(0, 1000), (180, 1000), (200, 1228), (0, 1228)], W, H)],
             "souffles": [sway((0, 120, 120, 460), W, H, 3.5), sway((520, 640, 685, 900), W, H, 3.5), sway((180, 0, 685, 250), W, H, 2.5)],
             "brumes": [mist("fleuve", (0, 0, 685, 1228), W, H, "e8e0d0", 0.07, (10, 0))],
             "lucioles": [motes("libellules", (0, 100, 685, 1100), W, H, 14, 8, "f4f0b0")]}
    elif lieu == "gue_hippopotames":
        A = {"eaux": [water("gue", [(0, 340), (685, 330), (685, 770), (0, 780)], W, H, 0.0009, 0.9, 0.55)],
             "souffles": [sway((0, 250, 130, 420), W, H, 3.5), sway((0, 580, 140, 760), W, H, 3.5), sway((540, 830, 685, 1000), W, H, 3.5)],
             "brumes": [mist("vapeur", (0, 300, 685, 800), W, H, "f4e0b8", 0.08, (12, 0))],
             "lucioles": [motes("insectes", (0, 0, 685, 1228), W, H, 14, 8, "f8e8a8")]}
    elif lieu == "ile_paletuviers":
        A = {"flammes": [flame((340, 38), W, H, 130, "ffc060", 0.6, [8, 14], False), flame((515, 105), W, H, 150, "ffb040", 0.65, [9, 16], False)],
             "eaux": [water("gauche", [(0, 640), (150, 640), (140, 790), (0, 780)], W, H, 0.0010, 0.7, 0.5),
                      water("droite", [(400, 650), (685, 610), (685, 900), (510, 880)], W, H, 0.0010, 0.7, 0.5)],
             "brumes": [mist("nuit", (0, 400, 685, 1228), W, H, "9fb0d8", 0.1, (8, 1))],
             "lucioles": [motes("lucioles", (0, 0, 685, 1228), W, H, 34, 10, "d8ff8a")]}
    elif lieu == "salines":
        A = {"eaux": [water("bassin_a", [(440, 170), (740, 165), (690, 285), (470, 260)], W, H, 0.0008, 0.6, 0.6),
                      water("bassin_b", [(330, 360), (600, 345), (520, 450), (320, 400)], W, H, 0.0008, 0.6, 0.6),
                      water("bassin_c", [(470, 620), (780, 600), (750, 780), (470, 760)], W, H, 0.0008, 0.6, 0.6),
                      water("bassin_d", [(820, 200), (1090, 230), (1000, 320), (780, 300)], W, H, 0.0008, 0.6, 0.6),
                      water("canal", [(0, 420), (420, 520), (430, 580), (0, 600)], W, H, 0.0010, 0.7, 0.5)],
             "brumes": [mist("chaleur", (0, 0, 1228, 921), W, H, "f8ecd0", 0.07, (14, -1))],
             "souffles": [sway((0, 30, 420, 190), W, H, 2.0, 4), sway((980, 20, 1228, 120), W, H, 2.0, 4)],
             "lucioles": [motes("sel", (0, 0, 1228, 921), W, H, 16, 7, "fffbe8")]}
    elif lieu == "peage_pointe":
        torches = [(105, 115), (280, 105), (328, 155), (370, 225), (415, 335), (590, 420), (570, 295), (260, 590), (368, 692), (110, 1020), (298, 1040), (645, 15)]
        A = {"flammes": [flame(p, W, H, 110, "ffa840", 0.55, [9, 16], False) for p in torches],
             "eaux": [water("gauche", [(0, 330), (300, 330), (330, 470), (0, 620)], W, H, 0.0012, 0.8, 0.6),
                      water("droite", [(480, 330), (685, 320), (685, 600), (560, 560)], W, H, 0.0012, 0.8, 0.6),
                      water("bas", [(430, 900), (685, 880), (685, 1228), (400, 1228)], W, H, 0.0012, 0.8, 0.6)],
             "brumes": [mist("nuit", (0, 300, 685, 1000), W, H, "8f9cc8", 0.09, (8, 0))],
             "lucioles": [motes("braises", (0, 0, 685, 1228), W, H, 14, 7, "ffb86a")]}
    elif lieu == "tour_chaine":
        A = {"flammes": [flame(p, W, H, 200, "ffa840", 0.75, [18, 36]) for p in [(120, 130), (240, 420), (970, 70), (1150, 330)]],
             "lucioles": [motes("braises", (0, 0, 1228, 921), W, H, 18, 8, "ffb86a")],
             "brumes": [mist("nuit", (0, 0, 1228, 200), W, H, "6a6a98", 0.08, (8, 0))]}
    elif lieu == "salle_peage":
        A = {"flammes": [flame((225, 205), W, H, 160, inten=0.6, feu=[12, 24]), flame((1045, 235), W, H, 160, inten=0.6, feu=[12, 24]),
                         flame((305, 105), W, H, 130, "ffc060", 0.55, None, False), flame((1020, 105), W, H, 130, "ffc060", 0.55, None, False),
                         flame((440, 760), W, H, 130, "ffc060", 0.55, None, False), flame((775, 760), W, H, 130, "ffc060", 0.55, None, False)],
             "brumes": [mist("fumee", (0, 0, 1228, 450), W, H, "d8c0a0", 0.06, (6, -4))],
             "lucioles": [motes("poussiere", (0, 0, 1228, 921), W, H, 16, 7, "ffd9a0")],
             "souffles": [sway((70, 70, 160, 330), W, H, 3.0, 4), sway((1090, 70, 1170, 330), W, H, 3.0, 4)]}
    elif lieu == "vannes":
        A = {"eaux": [water("ouest", [(0, 0), (330, 0), (300, 300), (200, 560), (100, 900), (0, 1100)], W, H, 0.0011, 0.7, 0.5),
                      water("est", [(520, 230), (685, 230), (685, 1228), (480, 1228), (450, 800), (500, 500)], W, H, 0.0011, 0.7, 0.5)],
             "cascades": [{"id": "vanne_basse", "haut": [int(985 * K), int(450 * K), int(560 * K)], "bas": [int(1020 * K), int(450 * K), int(560 * K)], "bassin": [int(520 * K), int(1050 * K), int(70 * K), int(30 * K)]}],
             "brumes": [mist("nuit", (0, 0, 685, 1228), W, H, "a8b4d8", 0.14, (10, 1))],
             "souffles": [sway((0, 400, 120, 700), W, H, 3.5), sway((520, 530, 685, 800), W, H, 3.5), sway((0, 1000, 130, 1228), W, H, 3.5)],
             "lucioles": [motes("lucioles", (0, 0, 685, 1228), W, H, 14, 8, "d8ff9a")]}
    doc = {"_doc": f"Vie du lieu {lieu} (chapitres 8 et 9) : positions en px de la peinture ({W} × {H}), valeurs [D] d'essai à juger à l'œil. Générée par tools/art/ambiances89.py."}
    doc.update(A)
    json.dump(doc, open(os.path.join(ROOT, f"data/deux_d/ambiances/{lieu}.json"), "w"), ensure_ascii=False, indent=1)


if __name__ == "__main__":
    import sys
    for lieu in (sys.argv[1:] or ["lisiere", "ekok", "couvert", "camp_rebelle", "vieux_fromager", "ravin_rouge", "montee", "bois_sacre", "clairiere_armes", "lisiere_brulee", "piste_limon", "itondo", "mangrove", "iles_basses", "gue_hippopotames", "ile_paletuviers", "salines", "peage_pointe", "tour_chaine", "salle_peage", "vannes"]):
        build(lieu)
        print("ok", lieu)
