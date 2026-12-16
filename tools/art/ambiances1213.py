#!/usr/bin/env python3
"""Écrit data/deux_d/ambiances/<lieu>.json, sons.json et lumiere.json des lieux peints des chapitres 12 et 13.
Coordonnées en px de la peinture (fond.webp). Valeurs [D] à juger à l'œil. Usage : ambiances1213.py [lieu...]"""
import json, os, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
R = lambda x0, y0, x1, y1: [int(x0), int(y0), int(x1 - x0), int(y1 - y0)]
P = lambda *pts: [[int(x), int(y)] for x, y in pts]


def water(id, poly, amp=0.0011, vit=0.8, ecl=0.45):
    return {"id": id, "polygone": P(*poly), "amplitude": amp, "vitesse": vit, "eclats": ecl}


def mist(id, r, col, dens=0.14, vent=(14, -2)):
    return {"id": id, "zone": R(*r), "couleur": col, "densite": dens, "vent": list(vent)}


def sway(r, amp=3.0, plis=0):
    e = {"zone": R(*r), "ampleur": amp}
    if plis:
        e["plis"] = min(plis, 0.16)  # force des plis de lumière, pas leur nombre
    return e


def motes(id, r, n, taille, col):
    return {"id": id, "zone": R(*r), "nombre": n, "taille": taille, "couleur": col}


def flame(p, ray, col="ffb347", inten=0.7, feu=None, braises=True):
    e = {"position": [int(p[0]), int(p[1])], "rayon": ray, "couleur": col, "intensite": inten, "braises": braises}
    if feu:
        e["feu"] = feu
    return e


# lieu -> (ambiance, son, lumiere)
LIEUX = {
    "camp_aube": (
        {"brumes": [mist("matin", (0, 0, 2048, 520), "f4e3b8", 0.13, (12, 0))],
         "souffles": [sway((1040, 900, 1360, 1340), 3.0, 6), sway((1560, 720, 1900, 1010), 3.0, 6),
                      sway((120, 640, 660, 1200), 2.0, 4), sway((580, 940, 990, 1360), 2.0, 4),
                      sway((1060, 300, 1700, 760), 2.0, 4), sway((1500, 0, 2048, 400), 3.0), sway((0, 0, 700, 420), 3.0),
                      sway((0, 1250, 700, 1529), 3.0), sway((1500, 1100, 2048, 1529), 3.0)],
         "lucioles": [motes("poussiere", (0, 300, 2048, 1300), 26, 8, "f6dfa0")],
         "flammes": [flame((1070, 830), 130, "ffb347", 0.75, [16, 34])]},
        {"pas": "pas_terre", "climat": {"region": "gue_et_camp", "moment": "matin"}},
        {"peint": "matin"}),
    "toits_ekondo": (
        {"flammes": [flame((600, 790), 110, "ffb347", 0.8, [12, 28]), flame((1458, 790), 110, "ffb347", 0.8, [12, 28])],
         "brumes": [mist("fumees_ville", (0, 260, 2048, 640), "8a7aa8", 0.07, (8, 0))],
         "lucioles": [motes("braises", (400, 500, 1700, 1100), 18, 7, "ffc46a")]},
        {"pas": "pas_marbre", "climat": {"region": "capitale", "moment": "nuit"}},
        {"peint": "nuit"}),
    "geoles_palais": (
        {"flammes": [flame((567, 460), 95, "ffb347", 0.8, [12, 26]), flame((758, 352), 70, "ffb347", 0.7, [10, 22]),
                     flame((867, 322), 70, "ffb347", 0.7, [10, 22]), flame((1175, 322), 70, "ffb347", 0.7, [10, 22]),
                     flame((1292, 352), 70, "ffb347", 0.7, [10, 22]), flame((1475, 467), 95, "ffb347", 0.8, [12, 26]),
                     flame((1717, 1085), 80, "ffb347", 0.8, [10, 24])],
         "souffles": [sway((810, 150, 890, 320), 2.0, 3), sway((1190, 130, 1270, 300), 2.0, 3)],
         "brumes": [mist("humidite", (300, 900, 1750, 1529), "7080a0", 0.08, (6, 0))],
         "lucioles": [motes("poussiere", (300, 300, 1750, 1300), 16, 6, "e8c98a")]},
        {"pas": "pas_marbre", "climat": {"region": "capitale", "moment": "nuit"}},
        {"peint": "nuit"}),
    "appartements_ngono": (
        {"flammes": [flame((197, 552), 90, "ffb347", 0.75, [10, 26]), flame((1012, 295), 80, "ffb347", 0.75, [10, 24]),
                     flame((937, 1085), 85, "ffb347", 0.8, [10, 26]), flame((1675, 445), 60, "ffb347", 0.6, [8, 18])],
         "souffles": [sway((250, 300, 350, 770), 2.0, 4), sway((1117, 117, 1267, 383), 2.0, 4),
                      sway((1492, 300, 1583, 567), 2.0, 4), sway((1800, 417, 1900, 767), 2.0, 4)],
         "lucioles": [motes("poussiere_lune", (667, 167, 867, 700), 14, 6, "cfe4ff")]},
        {"pas": "pas_bois", "climat": {"region": "capitale", "moment": "nuit"}},
        {"peint": "nuit"}),
    "couloir_sans_lune": (
        {"flammes": [flame((525, 135), 70, "ffb347", 0.7, [9, 20]), flame((400, 527), 80, "ffb347", 0.75, [10, 24]),
                     flame((833, 560), 80, "ffb347", 0.75, [10, 24]), flame((208, 1368), 85, "ffb347", 0.8, [10, 26])],
         "brumes": [mist("froid", (250, 700, 1143, 2048), "5a6a9a", 0.09, (5, 0))],
         "lucioles": [motes("lueur_porte", (560, 240, 760, 420), 10, 6, "6fe8d8"),
                      motes("poussiere", (250, 400, 900, 2000), 14, 6, "c9b88a")]},
        {"pas": "pas_marbre", "climat": {"region": "capitale", "moment": "nuit"}},
        {"peint": "nuit"}),
    "chambre_scellee": (
        {"flammes": [flame((628, 465), 55, "ffb347", 0.6, [7, 16]), flame((1447, 572), 55, "ffb347", 0.6, [7, 16]),
                     flame((603, 395), 70, "ffb347", 0.7, [8, 20]), flame((1845, 800), 70, "ffb347", 0.7, [8, 20]),
                     flame((205, 880), 60, "ffb347", 0.6, [7, 16]), flame((405, 1200), 85, "ffb347", 0.8, [10, 24]),
                     flame((985, 1355), 85, "ffb347", 0.8, [10, 24]), flame((1695, 1215), 85, "ffb347", 0.8, [10, 24])],
         "lucioles": [motes("eclats_turquoise", (700, 200, 1700, 1000), 22, 8, "6ff2e0")],
         "brumes": [mist("lueur_sol", (200, 900, 1850, 1500), "3fd8c8", 0.05, (4, 0))]},
        {"pas": "pas_marbre", "climat": {"region": "capitale", "moment": "nuit"}},
        {"peint": "nuit"}),
    "faubourg_teinturiers": (
        {"souffles": [sway((400, 310, 740, 480), 3.0, 7), sway((880, 520, 1560, 730), 3.0, 7),
                      sway((230, 760, 720, 960), 3.0, 7), sway((700, 780, 1040, 1420), 3.0, 7),
                      sway((1300, 1240, 2000, 1500), 3.0, 7), sway((1700, 700, 2040, 820), 2.5, 5)],
         "eaux": [water("cuve_bleue_g", [(440, 1060), (690, 1060), (690, 1160), (440, 1160)]),
                  water("cuve_ocre_g", [(450, 1230), (740, 1230), (740, 1330), (450, 1330)]),
                  water("cuve_bleue_d", [(1340, 830), (1500, 830), (1500, 890), (1340, 890)]),
                  water("cuve_ocre_d", [(1450, 940), (1650, 940), (1650, 1030), (1450, 1030)])],
         "brumes": [mist("poussiere", (0, 600, 2048, 1529), "ecd2a0", 0.06, (10, 0))],
         "lucioles": [motes("poussiere", (0, 200, 2048, 1400), 22, 7, "f3dcaa")]},
        {"pas": "pas_terre", "climat": {"region": "capitale", "moment": "jour"}},
        {"peint": "jour"}),
}


def ajoute_ligne(chemin, lieu, valeur, indent):
    """Ajoute (ou remplace) la ligne du lieu en fin de « lieux », sans reformater le fichier."""
    p = os.path.join(ROOT, chemin)
    lignes = open(p).read().split("\n")
    ligne = f'{indent}"{lieu}": ' + json.dumps(valeur, ensure_ascii=False)
    for i, l in enumerate(lignes):
        if l.startswith(f'{indent}"{lieu}": '):
            lignes[i] = ligne + ("," if l.rstrip().endswith(",") else "")
            open(p, "w").write("\n".join(lignes)); return
    fin = max(i for i, l in enumerate(lignes) if l.startswith(indent + '"') and not l.startswith(indent + " "))
    lignes[fin] = lignes[fin].rstrip() + ","
    lignes.insert(fin + 1, ligne)
    open(p, "w").write("\n".join(lignes))


def ecrire(lieu):
    amb, son, lum = LIEUX[lieu]
    d = json.load(open(os.path.join(ROOT, f"data/deux_d/lieux/{lieu}.json")))
    out = {"_doc": f"Vie du lieu {lieu} (chapitres 12 et 13) : positions en px de la peinture ({d['taille'][0]} × {d['taille'][1]}), valeurs [D] d'essai à juger à l'œil. Générée par tools/art/ambiances1213.py."}
    out.update(amb)
    json.dump(out, open(os.path.join(ROOT, f"data/deux_d/ambiances/{lieu}.json"), "w"), ensure_ascii=False, indent=1)
    ajoute_ligne("data/deux_d/sons.json", lieu, son, "  ")
    ajoute_ligne("data/deux_d/lumiere.json", lieu, lum, "    ")
    print("ambiance", lieu)


if __name__ == "__main__":
    for lieu in (sys.argv[1:] or LIEUX):
        ecrire(lieu)
