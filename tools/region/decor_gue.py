"""Décor du Gué des Deux Rives et du camp de l'Aube : pièces posées et semées, lues par [gue.py]. Valeurs [D]."""
import json
import math
import os

from atelier import ROOT, piece, toward

CAMP, HAUT = (92, -90), 12.0        # le camp de l'Aube, sur sa butte
GUE = -.12                          # hauteur des dalles du gué
TENTES = [(77.4, -80), (75, -91.6), (78, -102.4), (106, -75.4), (109, -89), (107.4, -99.6)]


def placed():
    on = lambda name, kind, x, z, size, yaw, y: piece(name, kind, x, z, size, yaw, y, absolu=True)
    # L'anneau royal brisé : une moitié sur chaque rive, l'arc d'aube qui les rejoint quand la clé est entière.
    out = [on("demi_est", "demi_anneau", 23, 0, 18, 0, 1.0), on("demi_ouest", "demi_anneau", -23, 0, 18, 180, 1.0), on("arc_aube", "arc_aube", 0, 0, 46.0, 0, 14.4)]
    out += [on(f"dalles_{i}", "dalles_gue", x, z, 8.0, 0, GUE + .06) for i, (x, z) in enumerate([(-20, 5.4), (-12, 5), (-4, 4.6), (4, 4.6), (12, 5), (20, 5.4)])]
    out += [on(f"borne_{i}", "borne_gue", x, z, .75, 0, GUE - .2) for i, (x, z) in enumerate([(-22, 8.6), (-14, 1.8), (-7, 8.4), (0, .6), (7, 8.4), (14, 1.8), (22, 8.6)])]
    # Le bivouac du gué, rive est au sud : la nuit des retrouvailles.
    out += [piece("bivouac_0", "toile_aube", 37.4, 33.4, 4.4, 170), piece("bivouac_1", "toile_aube", 50, 23, 4.4, -150), piece("bivouac_jarres", "jarres_monts", 33.4, 29, 2.4, 40)]
    # La rive est : le grenier à sel, des pirogues tirées au sec.
    out += [piece("sel_0", "grenier_sel", 120, 84, 5.6, -100), piece("sel_1", "tas_sel", 113.6, 80.4, 2.6, 20), piece("sel_2", "tas_sel", 121, 91, 2.6, 80), piece("charrette_sel", "charrette", 112, 93, 3.6, 200)]
    out += [on(f"pirogue_{i}", "pirogue_roseaux", x, z, 5.0, yaw, y) for i, (x, z, yaw, y) in enumerate([(33, 22, 70, .5), (30.4, 27, 60, .4), (-30, -24, 100, .4), (18, 70, 90, .02), (-14, -60, 80, .02), (38, -32, 40, .02)])]
    # La rive ouest : l'abri du berger, les cairns des Hautes Terres.
    out += [piece("abri_berger", "abri_monts", -117, -72, 5.2, 60), piece("enclos_0", "muret_monts", -108.6, -80, 7.0, 20), piece("enclos_1", "muret_monts", -120, -61.6, 7.0, -10)]
    out += [piece(f"cairn_{i}", "cairn", x, z, 1.8, 40 * i) for i, (x, z) in enumerate([(-122, -128), (-105, -118.6), (-94.6, -99), (-78.4, -58), (-52.6, -28), (-66, 47), (-91, 78)])]
    # Le tertre du sud-ouest, les bêtes sculptées des anciens passeurs.
    out += [piece(f"stele_{i}", "stele_monts", -72 + 7 * math.cos(a), 112 + 7 * math.sin(a), 1.3, math.degrees(-a) - 90) for i, a in enumerate((.4, 1.4, 2.4, 3.6, 5.4))]
    # Le vieux bac : un ponton de planches entre deux îlots.
    out += [piece("bac_arbre", "arbre_fendu", -36, -108.6, 4.6, 20)]
    # Le camp de l'Aube.
    out += [piece("relais", "relais_aube", 92, -110, 13.0, 0), piece("conseil", "tente_conseil", 74.4, -68, 9.2, 130), piece("charrette_0", "charrette", 103.4, -106, 3.6, 30)]
    out += [piece(f"toile_{i}", "toile_aube", x, z, 4.6, toward(x, z, *CAMP)) for i, (x, z) in enumerate(TENTES)]
    out += [piece("ratelier", "ratelier", 82.4, -104, 2.6, 30), piece("ratelier_1", "ratelier", 106.4, -83, 2.6, -110), piece("jarres_0", "jarres_monts", 84.4, -101, 2.4, 100), piece("jarres_1", "jarres_monts", 101.6, -73.6, 2.4, -40)]
    out += [piece(f"muret_{i}", "muret_monts", x, z, 7.6, yaw) for i, (x, z, yaw) in enumerate([(79, -114, 14), (106, -113, -16), (117.6, -98, -76), (66, -84, 82), (118, -80, 80)])]
    out += [piece(f"rubans_{i}", "mat_rubans", x, z, 1.0, 60 * i) for i, (x, z) in enumerate([(84.6, -74), (99.4, -74), (83.6, -96.4), (100.4, -96.4)])]
    out += [piece("charrette_1", "charrette", 98.4, -78, 3.4, 110), piece("jarres_2", "jarres_monts", 86.6, -82.4, 2.4, 10)]
    out += [piece(f"foudroye_{i}", "arbre_fendu", x, z, 4.4 + .3 * (i % 3), 90 * i) for i, (x, z) in enumerate([(34, -14), (-36, 16), (62, 52), (-60, -30), (84, 70), (120, 10), (-96, 20), (-20, 96)])]
    return out


def banners():
    """Les bannières du camp d'origine, sur l'allée du nouveau : même ordre, mêmes conditions."""
    rows = json.load(open(os.path.join(ROOT, "data/lieux/camp_aube.json"), encoding="utf-8"))["bannieres"]
    return [{**b, "position": [round(CAMP[0] + b["position"][0] * 1.35, 1), round(CAMP[1] + 1.5 + b["position"][1] * 1.3, 1)]} for b in rows]


def semis(shallow, shore, hill):
    return [
        dict(piece="saule", nombre=60, mini=2.4, portee=40, taille=(.8, 1.4), vue=26, loin=110, case=50, corps=(.6, 3.4), pente=.8, ecart=5, zone=shore),
        dict(piece="pin_tordu_b", nombre=90, mini=2.6, portee=44, taille=(.8, 1.5), vue=26, loin=110, case=50, corps=(.45, 3.0), pente=.9, ecart=4, zone=hill),
        dict(piece="rocher_monts", nombre=130, mini=1.8, portee=40, taille=(.5, 1.6), vue=24, loin=70, case=50, corps=(1.3, 1.4), pente=2.0, ecart=2, zone=hill | shore),
        dict(piece="roseliere", nombre=640, mini=1.0, portee=24, taille=(.8, 1.6), vue=10, loin=48, ombre=False, pente=2.0, zone=shallow),
        dict(piece="papyrus", nombre=260, mini=1.0, portee=20, taille=(.7, 1.3), vue=10, loin=40, ombre=False, pente=2.0, zone=shallow),
        dict(piece="nenuphars", nombre=140, mini=2.4, portee=30, taille=(.7, 1.4), vue=16, loin=50, ombre=False, pente=2.0, zone=shallow, niveau=.03),
        dict(piece="bruyere", nombre=420, mini=.9, portee=20, taille=(.7, 1.4), vue=9, loin=40, ombre=False, pente=1.0, zone=hill),
        dict(piece="fougere", nombre=360, mini=.9, portee=16, taille=(.6, 1.2), vue=8, loin=36, ombre=False, pente=1.0, zone=shore),
    ]
