#!/usr/bin/env python3
"""Région des Lacs de brume (chapitre 6), modelée dans Blender : écrit le relief, le lieu et le parcours du bot.

    python3 tools/region/lacs.py [apercu.png]

L'eau est à zéro et l'on a pied partout. Mbanda au centre sur son île ; le chenal au sud, les rizières en terrasses à l'est, l'îlot des Pêcheurs
au nord-est, les puits éteints au nord, le camp de la Lance à l'ouest et, derrière lui, la butte du Grand Puits, visible de partout. Valeurs [D]."""
import json
import math
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import atelier  # noqa: E402
import decor_lacs as decor  # noqa: E402
from forme import SIZE, X, Z, curve, near, noise, step  # noqa: E402
from sol import Soil  # noqa: E402

PLACE = "lacs_region"
CX, CZ, TOP = decor.COLONNE
S = decor.SOL
ROUTES = {
    "chenal": (3.0, [(0, 142, 4), (12, 128, 2.6), (22, 114, 1.6), (8, 100, 1.2), (-10, 90, 1.1), (-14, 76, 1.0), (-4, 62, 1.1), (0, 50, 1.4), (0, 38, S)]),
    "terrasses": (3.0, [(30, 8, S), (44, 9, 1.4), (56, 6, 2.4), (68, 14, 4.4), (82, 9, 6.6), (98, 16, 9), (112, 6, 11.4), (106, -10, 13), (93, -14, 14), (82, -26, 15.6), (93, -38, 17.4), (109, -43, 18)]),
    "descente": (2.8, [(109, -43, 18), (119, -56, 15), (122, -70, 10), (113, -83, 5), (100, -93, 1.8)]),
    "ilot": (3.0, [(100, -93, 1.8), (88, -98, 1.6), (74, -97, 1.6), (62, -101, 1.4), (55, -103, 1.2)]),
    "puits": (3.0, [(35, -102, 1.25), (22, -98, 1.25), (11, -95, 1.2), (4, -98, 1.3), (-8, -99, 1.3), (-15, -89, 1.2), (-12, -76, 1.0), (-3, -61, 1.0), (0, -44, 1.3), (0, -24, S)]),
    "silure": (2.4, [(-8, -99, 1.3), (-20, -106, .9), (-34, -104, .7)]),
    "camp": (3.0, [(-30, 8, S), (-44, 6, 1.4), (-56, -3, 1.4), (-65, -16, 1.7), (-71, -28, 2.0), (-78, -39, 2.2), (-88, -47, 2.4), (-97, -58, 3)]),
    "roseaux": (2.2, [(-65, -16, 1.7), (-80, -20, .9), (-96, -26, .8), (-105, -37, 1.0), (-101, -46, 2.0), (-97, -58, 3)]),
    "colonne": (3.0, [(-97, -58, 3), (-112, -65, 4), (-124, -79, 6), (-127, -97, 7.6), (-119, -113, 9), (-103, -121, 10.2), (-86, -118, 11.4), (-75, -107, 12.4), (-80, -97, 13), (-85, -94, TOP)]),
    "cabane": (2.0, [(112, 6, 11.4), (120, 10.6, 11.8)]), "herbes": (2.0, [(93, -38, 17.4), (84, -43, 17.4)]),
    # Boucles.
    "iles_ouest": (2.0, [(-56, -3, 1.4), (-70, 14, .8), (-80, 34, 1.3), (-66, 54, .9), (-44, 68, 1.0), (-14, 76, 1.0)]),
    "iles_est": (2.0, [(44, 9, 1.4), (56, 30, .8), (56, 54, 1.4), (46, 78, .8), (26, 92, .9), (8, 100, 1.2)]),
    "digue_nord": (2.0, [(-97, -58, 3), (-74, -64, 1.4), (-52, -76, .8), (-32, -84, .9), (-15, -89, 1.2)]),
}
# Pontons de roseaux : le relief porte, les bottes couvrent.
QUAIS = {"conseil": (2.4, [(-19, -13, 1.35), (-26, -18, 1.35), (-32, -23, 1.35)]), "embarcadere": (2.4, [(20, 22, 1.35), (27, 27, 1.35), (33, 31, 1.2)]), "barque": (2.4, [(55, -103, 1.2), (45, -104, 1.15), (35, -102.4, 1.2)]), "silure": (2.0, [(-34, -104, .7), (-40, -101, .6)])}
PALIERS = {
    "arrivee": (0, 141, 6, 4), "anguilles": (17, 111, 6, 1.5), "sanglier": (-13, 82, 6, 1.05), "mbanda": (0, 9, 31, S), "conseil": (-33, -24, 5, 1.35),
    "cabane": (120, 11, 3.4, 11.8), "herbes": (84, -43, 3, 17.4), "terrasse_1": (84, 9.4, 6, 6.8), "terrasse_2": (94, -14, 6, 14), "coumba": (108, -44, 8.5, 18), "ilot": (78, -97, 15, 1.6), "barque": (58, -101.6, 4.5, 1.35), "archers": (31, -101, 6, 1.3), "gue": (10, -95.4, 6, 1.2), "heron": (-5, -98.6, 7, 1.3), "trou": (-28.6, -106, 6.4, .7),
    "torches": (-71.6, -29, 6, 2.0), "palissade": (-80, -41, 6, 2.2), "enclos": (-94.6, -50.4, 7, 2.5), "palier_1": (-122, -77, 5.5, 5.8), "palier_2": (-113, -117.5, 5.5, 9.6), "palier_3": (-77, -109, 5.5, 12.2), "sommet": (CX, CZ, 20, TOP),
}
ILES = [(27, 106, 11, 1.8), (9, 117, 9, 1.5), (-86, 38, 13, 1.8), (-52, 66, 10, 1.4), (61, 57, 12, 1.8), (-60, -70, 9, 1.2), (-26, 50, 10, 1.6), (30, 50, 9, 1.5), (-110, 8, 16, 2.4), (-118, 74, 20, 3.0), (44, -56, 12, 1.8), (28, -72, 9, 1.4), (-42, -48, 11, 1.7), (-66, 98, 16, 2.4), (74, 104, 18, 2.8), (-34, 112, 11, 1.7), (38, -124, 12, 1.8), (-52, -118, 12, 1.8)]


def relief():
    wobble = 14 * noise(34, 63) + 5 * noise(13, 64)
    h = -.55 + .2 * noise(24, 61) + .12 * noise(8, 62)
    h += 4.6 * step(112, 140, Z + .6 * wobble)                                                          # la berge sud
    d = np.hypot((X - 118) / 1.15, (Z + 14) / 1.0) + .5 * wobble                                        # la montagne des rizières
    h += 22 * (1 - step(6, 70, d))
    r = np.hypot(X - CX, Z - CZ) + 1.6 * noise(14, 65)                                                  # la butte du Grand Puits
    h = np.maximum(h, -.5 + (TOP + .5) * (1 - step(19, 46, r)))
    for x, z, size, top in ILES:
        q = np.hypot(X - x, Z - z) + 3.5 * noise(10, int(abs(x * 3 + z)) + 90)
        h = np.maximum(h, -.5 + (top + .5) * (1 - step(size * .45, size, q)))
    # Terrasses : la pente devient un escalier.
    zone, rise = 1 - step(56, 70, d), 1.5
    stairs = np.floor(h / rise) * rise + rise * step(.4, 1.0, (h / rise) % 1)
    h = np.where(h > 1.2, h * (1 - zone) + stairs * zone, h)
    edge = np.minimum(150 - np.abs(X), 150 - np.abs(Z)) + 5 * noise(19, 66) + 2 * noise(8, 67)
    h += 9 * (1 - step(2, 13, edge)) * (1 - step(120, 138, Z) * (np.abs(X) < 16))
    h, kind = atelier.carve(h, ROUTES, PALIERS, (), 3.4)
    h, planks = atelier.carve(h, QUAIS, {}, (), 1.0)
    kind = np.where(planks == atelier.CHEMIN, atelier.CHEMIN, kind)
    kind = np.where((h < -.12) & (kind == atelier.HERBE), atelier.LIT, kind)
    h, spots = paddies(h, kind)
    kind, slope = atelier.slopes(h, kind, .95)
    return h, kind, slope, planks, spots


def paddies(h, kind):
    """Casiers de rizière posés à plat à côté des chemins des terrasses : (relief, [(x, z, hauteur, lacet)])."""
    road, spots, rng = near(np.vstack([curve(ROUTES[n][1]) for n in ("terrasses", "descente")]))[0], [], np.random.default_rng(12)
    gy, gx = np.gradient(h)
    busy = [(x, z, r + 5) for x, z, r, _ in PALIERS.values()] + [(122, 12, 8), (103, -52, 6), (118, -34, 7)]
    for _ in range(9000):
        x, z = rng.uniform(52, 138), rng.uniform(-84, 46)
        j, i = int(round(z + 150)), int(round(x + 150))
        if not 6.4 < road[j, i] < 15 or not 1.8 < h[j, i] < 21 or math.hypot(gx[j, i], gy[j, i]) > .9 or any(math.hypot(x - a, z - b) < c for a, b, c in busy):
            continue
        y, turn = float(h[j, i]), math.degrees(math.atan2(gx[j, i], gy[j, i]))
        spots.append((round(x, 1), round(z, 1), y, round(turn, 1)))
        busy.append((x, z, 9.4))
    for x, z, y, _ in spots:
        q = np.hypot(X - x, Z - z)
        flat = (1 - step(4.6, 8.6, q)) * step(1.6, 3.4, road)
        h = h * (1 - flat) + y * flat
    return h, spots


FINDS = [("chenal", 31, 109, 40), ("tertre", 9, 122, "baume"), ("quai", 34.6, 32, 35), ("mbanda", -28.5, 17, 30), ("terrasse", 81.4, -45, "baume"), ("semences", 121.4, 7.6, 40), ("crete", 116, -47, "tonique"), ("ilot", 84, -103, 45), ("archers", 54, -97.6, "remede"),
         ("puits", 19, -106, 45), ("silure", -39, -107, 60), ("camp", -72, -51, 50), ("roseaux", -108, -30, "baume"), ("colonne", -130, -88, 60), ("sommet", -99, -110, 80), ("ouest", -90, 34, 50), ("est", 65, 53, "tonique"), ("digue", -60, -74, 45)]
LUEURS = {"moments": {"matin": .4, "jour": .12, "soir": .8, "nuit": 1.0}, "couleur": "ffb868", "maisons": [f"case_{i}" for i in range(len(decor.CASES))],
          "taches": [[0, 9, 7, "7fe0e0"], [12, 5, 5, "ffb868"], [-14, -1, 6, "ffb868"], [-33, -24, 5, "ffb868"], [CX, CZ, 13, "7fe0e0"], [-79, -40, 6, "ff7a30"], [-70, -28, 5, "ff7a30"], [-90, -47, 5, "ff7a30"], [78, -97, 6, "ffb868"]]}
# Lumière [D] : perle et nacre, la brume rase l'eau sans jamais cacher le chemin ; la nuit, l'eau et les puits éclairent.
LUMIERE = {
    "matin": {"ciel_energie": .7, "energie": 1.6, "elevation": 15, "azimut": 110, "soleil": "#FFE0BC", "ambiance": "#8C9AA6", "brouillard": {"densite": .0105, "couleur": "#D8DAD6"}, "contraste": 1.06, "brume_altitude": .9, "brume_basse": .11,
              "contre_jour": {"couleur": "#9CC4E0", "energie": .3}, "meteo_masquee": ["brume"]},
    "jour": {"ciel_energie": .5, "energie": 1.75, "elevation": 52, "azimut": 206, "soleil": "#FFF2D8", "ambiance": "#9A9890", "brouillard": {"densite": .0048, "couleur": "#C4D6D2"}, "contraste": 1.1, "saturation": 1.22, "brume_altitude": .8, "brume_basse": .05,
             "contre_jour": {"couleur": "#94BCDC", "energie": .28}, "meteo_masquee": ["averse"]},
    "soir": {"energie": 1.5, "elevation": 10, "azimut": 238, "soleil": "#FFAE84", "ambiance": "#7A7C9A", "brouillard": {"densite": .009, "couleur": "#D4AEA6"}, "contraste": 1.06, "brume_altitude": .3, "brume_basse": .08,
             "contre_jour": {"couleur": "#88A4E4", "energie": .38}, "meteo_masquee": ["brume"], "meteo_visuelle": ["lucioles"]},
    "nuit": {"energie": 1.0, "elevation": 44, "azimut": 198, "soleil": "#A4C4F0", "ambiance": "#587498", "brouillard": {"densite": .0065, "couleur": "#26384C"}, "brume_altitude": 1.2, "brume_basse": .06,
             "contre_jour": {"couleur": "#5CC8CC", "energie": .3}, "meteo_visuelle": ["lucioles"]},
}
FEET = {"case_obus": 1.0, "case_conseil": .95, "grenier_riz": 1.0, "puits_brume": .8, "puits_eteint": .8, "grand_puits": .9, "filet_brume": .9, "abri_nattes": .85, "jarres_lacs": .9, "sechoir_filets": .7, "lampe_lacs": 1.0, "tente": .95, "torche_lance": .8, "palissade_lance": .8, "riziere": .7}


def main():
    h, kind, slope, planks, spots = relief()
    atelier.write_map(PLACE, h, kind, "lacs")
    pieces = decor.placed(spots) + atelier.quays("ponton_roseaux", QUAIS)
    homes = [(q["position"][0], q["position"][2], q["taille"][0] * .6) for q in pieces if q["type"] in FEET]
    solid = homes + [(x, z, r * .85) for x, z, r, _ in PALIERS.values()] + [(x, z, 1.5) for _, x, z, _ in FINDS]
    free = lambda x, z: not any(math.hypot(x - a, z - b) < r + .4 for a, b, r in homes)
    pieces += atelier.lamps("lampe_lacs", ROUTES, ("chenal", "terrasses", "descente", "ilot", "puits", "camp", "colonne"), free, 34)
    for i, (x, z) in enumerate([(-6, 16), (6.4, 16.4), (-11, 5), (3.4, -2), (3, 37), (-3, 37), (30, 12), (-30, 12), (3, -22), (-21, -16.6), (22.6, 21), (30, 32), (47, -101), (33, -104.6), (84, -92), (72, -101), (-88, -86), (-88, -102), (-108, -86), (-108, -102)]):
        pieces.append(atelier.piece(f"lampe_place_{i}", "lampe_lacs", x, z, .6, 70 * i))
    shallow = (h < .1) & (h > -.95) & (planks == 0)
    sows, blocs = atelier.scatter(decor.semis(shallow, (h > .25) & (h < 3.2) & (planks == 0), h >= 3.2), kind, slope, solid, 8, False)
    s = Soil(SIZE)
    for width, pts in [*ROUTES.values(), *QUAIS.values()]:
        s.track([tuple(p[:2]) for p in curve(pts)[::4]], width * 1.15)
    for name, (x, z, r, _) in PALIERS.items():
        s.yard(x, z, r * (.72 if name not in ("mbanda", "ilot") else .5), .85)
    for q in pieces:
        if q["type"] in ("case_obus", "case_conseil", "grenier_riz", "abri_nattes", "puits_brume", "tente"):
            x, _, z = q["position"]
            s.yard(x, z, q["taille"][0] * .75, .8)
            s.shade(x, z, q["taille"][0], q["taille"][0], 0, .45, 1.0)
        elif q["type"] == "riziere":
            s.yard(q["position"][0], q["position"][2], 4.6, .8)
    s.hollows(h, 1.0)
    s.save(os.path.join(atelier.ROOT, "assets/decor/lacs/textures/lacs_sol.png"))
    base = json.load(open(os.path.join(atelier.ROOT, "data/lieux/mbanda.json")))
    place = {
        "_doc": "Région continue des Lacs de brume (tools/region/lacs.py) : sept lieux du chapitre 6 en un seul morceau. L'eau est à zéro. Valeurs [D].",
        "id": PLACE, "nom": "Les Lacs de brume", "contexte": "Le pays des puits", "plein_air": True, "climat": {**base["climat"], "etalonnage": LUMIERE},
        "lointain": {"origine": [0, 0], "altitude": -4, "cap_deg": 0, "reperes": False},
        "size": {"width": SIZE, "depth": SIZE, "height": 60.0}, "spawn": {"position": [0, 4, 141], "yaw": 0.0},
        "palette": base["palette"], "surfaces": base["surfaces"], "region": PLACE, "sol": "res://assets/decor/lacs/textures/lacs_sol.png",
        "matieres": {**{k: f"res://assets/decor/{v}.jpg" for k, v in (("herbe", "hautes_terres/textures/herbe_altitude"), ("laterite", "hautes_terres/textures/terre_grise"), ("strates", "lacs/textures/berge_argile"))}, "herbe_teinte": "e4ecc8", "terre_teinte": "e8d4bc", "roche_teinte": "dcd8cc"},
        "herbes": {"pied": "3a4c26", "pointe": "bcc070", "verte": "7c9a44"},
        "nappes": [{"id": "lac", "centre": [0, 0], "taille": [300, 300], "y": 0, "yaw_deg": 0, "opacite": .8, "couleur": "7aa09c", "fond": "2e5458"}],
        "props": [{"id": "foyer", "model": "res://assets/decor/chapitre1/foyer_pierre.glb", "position": [-6.6, 0, 11.4], "yaw_deg": 0, "height": .5, "collider": "box"}],
        "trouvailles": atelier.finds(FINDS), "batisses": pieces, "semis_region": sows, "blocs": blocs, "hangings": [], "lueurs": LUEURS, "zones": [], "torches": [],
    }
    atelier.write(f"data/lieux/{PLACE}.json", place, 1)
    walk = lambda name, back=False, of=ROUTES: [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in curve(of[name][1])[::14]][::-1 if back else 1]
    ring = lambda *pts: [list(p) for p in pts]
    steps = (walk("chenal") + ring((0, 24), (5, 15), (8, 9), (16, 9.6), (26, 8)) + walk("terrasses")[:14] + walk("cabane") + walk("cabane", True) + walk("terrasses")[14:] + walk("descente") + walk("ilot") + walk("barque", of=QUAIS) + walk("puits")[:7] + walk("silure") + walk("silure", True) + walk("puits")[4:] + ring((0, -14), (-5, 0), (-10, 7.6), (-22, 8))
             + walk("camp") + walk("colonne") + walk("colonne", True) + walk("roseaux", True) + walk("camp", True)[-6:-3] + walk("iles_ouest") + walk("chenal")[6:] + ring((0, 24), (5, 15), (8, 9), (16, 9.6), (26, 8)) + walk("terrasses")[:3] + walk("iles_est"))
    atelier.write(f"data/bot/{PLACE}.json", {"_doc": "Écrit par tools/region/lacs.py : le bot parcourt tous les Lacs de brume, rizières, îlot, puits, camp et butte, sans écran noir. Points en mètres (x, z).",
                                             "place": PLACE, "waypoints": steps, "arrive_radius": 1.2, "run": True, "timeout_s": 1800.0, "stuck_s": 5.0, "expect_flags": []})
    for problem in atelier.blocked(steps + walk("digue_nord"), blocs, pieces, FEET, FINDS):
        print("CHEMIN BARRÉ :", problem)
    atelier.report(h, {**ROUTES, **QUAIS})
    print("hauteurs", h.min().round(1), h.max().round(1), "collisions", len(blocs), "pièces", len(pieces), "rizières", len(spots), {q["piece"]: len(q["points"]) for q in sows})
    if len(sys.argv) > 1:
        atelier.preview(sys.argv[1], h, np.where(h < 0, 4, kind), pieces, sows, [[150, 160, 100], [206, 186, 150], [110, 110, 104], [170, 140, 80], [104, 156, 160]],
                        {"case_obus": "#e8c8a0", "case_conseil": "#e8c8a0", "ponton_roseaux": "#d0b060", "riziere": "#5fae5a", "grand_puits": "#ffffff", "puits_eteint": "#405040", "puits_brume": "#60e0e0", "saule": "#2f6a40", "palissade_lance": "#802020", "tente": "#802020", "roseliere": "#8a9a4a", "nenuphars": "#3a8a60", "lampe_lacs": "#ffd080"})


if __name__ == "__main__":
    main()
