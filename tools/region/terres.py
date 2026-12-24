#!/usr/bin/env python3
"""Région des Hautes Terres (chapitre 10), modelée dans Blender : écrit le relief, le lieu et le parcours du bot.

    python3 tools/region/terres.py [apercu.png]

Neuf lieux de plein air en un seul massif : le sentier monte du sud, Mbéhla tient le milieu dans sa Grande Enceinte ; la vallée et les
bergeries à l'est, les falaises des Aigles au nord-est, la Pierre du serment au nord, la gorge et son pont de cordes à l'ouest, les crêtes, le
fort du col et la tour du Feu-signal au nord-ouest. La tour de Mvondo reste un intérieur. Valeurs [D]."""
import json
import math
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import atelier  # noqa: E402
import decor_terres as decor  # noqa: E402
from forme import SIZE, X, Z, curve, near, noise, step  # noqa: E402
from sol import Soil  # noqa: E402

PLACE = "terres_region"
ROUTES = {
    "sentier": (3.2, [(0, 142, 6), (16, 128, 8), (30, 112, 12), (14, 97, 16.6), (-6, 92, 20), (-15, 78, 22.6), (-4, 62, 24.6), (0, 46, 26), (0, 36, 26)]),
    "vallee": (3.0, [(30, 4, 26), (42, 5, 25.8), (54, 8, 24), (70, 0, 20), (86, 10, 15), (98, 24, 11), (106, 42, 7.4), (108, 52, 7)]),
    "bergeries": (3.0, [(108, 52, 7), (120, 44, 7.4), (128, 28, 10), (126, 8, 15), (118, -8, 20.4), (110, -20, 25), (98, -33, 27)]),
    "falaises": (2.8, [(98, -33, 27), (88, -48, 28.4), (84, -60, 30.4), (92, -74, 34), (78, -88, 38), (62, -94, 41.6), (56, -96, 42)]),
    "aigles": (2.6, [(56, -96, 42), (40, -92, 42.4), (24, -84, 41), (12, -80, 40)]),
    "serment": (3.0, [(0, -26, 26), (0, -33, 27), (-6, -43, 31), (8, -54, 35.5), (0, -66, 39.6)]),
    "cretes": (2.8, [(-30, 4, 26), (-39, 4, 27.4), (-52, 4, 27.4), (-65, 4, 27.4), (-74, 9, 31.8), (-84, 3, 34.6), (-98, 12, 39), (-112, 0, 43.4), (-118, -24, 47), (-108, -44, 49.4), (-95, -57, 50), (-86, -70, 50)]),
    "falaise_fort": (2.4, [(-118, -24, 47), (-125, -44, 50), (-124, -66, 52), (-113, -86, 54), (-96, -95, 55), (-80, -98, 56), (-72, -97, 56)]),
    "tour": (2.8, [(-86, -70, 50), (-73, -80, 51.8), (-65, -89, 55), (-70, -97, 56)]),
    # Boucles.
    "retour_col": (2.0, [(-65, -89, 55), (-52, -92, 52), (-38, -88, 47.4), (-24, -80, 42.4), (-12, -78, 40)]),
    "sentier_ouest": (2.0, [(-15, 78, 22.6), (-40, 88, 23), (-66, 80, 26), (-86, 58, 31), (-98, 34, 35.6), (-98, 12, 39.4)]),
    "fond_vallee": (2.0, [(108, 58, 7), (100, 82, 8), (84, 98, 9), (62, 106, 10.4), (44, 112, 11.6), (30, 112, 12)]),
    "colline": (1.8, [(106, 56, 7), (95, 56, 7), (88, 57, 9.4), (81, 58, 11.4)]),
    "promontoire": (1.8, [(58, -97, 42), (64, -108, 43.4)]),
}
# Paliers plats : centre, rayon, hauteur. Tout combat et toute scène se tient sur un palier.
PALIERS = {
    "arrivee": (0, 141, 6, 6), "corniche_1": (27, 113, 5.2, 11.9), "corniche_2": (-11, 86, 5.6, 21.2), "mbehla": (0, 4, 33, 26), "vallee": (108, 54, 14, 7), "colline": (79, 58, 3.4, 11.6),
    "bergeries": (98, -33, 12.5, 27), "falaises_1": (84, -60, 6, 30.4), "promontoire": (64, -109, 4, 43.4), "grotte": (56, -96, 8, 42), "pierre": (0, -80, 16, 40),
    "cretes_1": (-83, 4, 4.4, 34.3), "cretes_2": (-116, -14, 6.5, 45.8), "belvedere": (-105, 16, 5, 40), "cour": (-85, -71, 12.5, 50), "falaise_1": (-125, -46, 5.5, 50), "falaise_2": (-117, -80, 5.5, 53.4), "tour": (-70, -98, 9.5, 56),
}
GORGE = [(-46, -58, 26), (-50, -40, 15), (-53, -18, 10), (-52, 4, 9), (-54, 26, 9.4), (-52, 44, 13), (-46, 58, 21)]
RU = [(146, 24, 9), (138, 40, 7), (133, 56, 6), (126, 74, 5.6), (120, 92, 5), (122, 112, 4), (128, 148, 2)]
BUTTES = [(48, 40, 24, 13), (56, -47, 21, 16), (30, -56, 15, 11), (-32, -52, 13, 9), (-74, -32, 22, 15), (-30, 56, 15, 8), (60, 74, 20, 9), (-60, 112, 26, 10), (-112, 88, 30, 18), (30, 78, 13, 9), (-118, 46, 20, 14), (24, -119, 25, 14), (-30, -118, 24, 16),
          (108, -106, 28, 14), (134, -52, 20, 16), (-78, 36, 12, 7), (60, 134, 24, 10), (-32, 126, 20, 8), (64, 26, 10, 6), (66, -20, 12, 9), (-132, -100, 18, 12)]


def between():
    """Le massif suit ses chemins : moyenne de leurs hauteurs, pesée par la distance."""
    top, low = np.zeros(X.shape), np.zeros(X.shape)
    for _, pts in ROUTES.values():
        for x, z, y in curve(pts)[::10]:
            w = 1 / ((X - x) ** 2 + (Z - z) ** 2 + 30) ** 1.7
            top, low = top + w * y, low + w
    return top / low


def relief():
    h = between() + 1.6 * noise(26, 51) + .8 * noise(11, 52) + .3 * noise(5, 53)
    for x, z, r, high in BUTTES:                                                       # tables et dents d'ardoise
        d = np.hypot((X - x) * (1 + .3 * noise(23, 54)), Z - z) + 3.5 * noise(10, int(abs(x * 3 + z)) + 200)
        h = h + high * (1 - step(r * .45, r, d))
    # Terrasses de culture sous Mbéhla et au-dessus de la vallée : la montagne taillée à la main.
    zone = np.maximum(step(66, 52, np.hypot(X, Z - 10)), step(60, 44, np.hypot(X - 88, Z - 34)))
    rise = 1.5
    steps_ = np.floor(h / rise) * rise + rise * step(.7, 1.0, (h / rise) % 1)
    h = h * (1 - zone) + steps_ * zone
    d, y = near(curve(GORGE))
    ends = step(-56, -40, Z) * step(56, 42, Z)
    wall = 1 - step(3.0, 9.5, d + 1.2 * noise(9, 55))
    h = np.where(ends > 0, h * (1 - wall * ends) + (y - .7) * wall * ends, h)
    ru, level = near(curve(RU))
    bank = 1 - step(2.2, 7, ru)
    h = h * (1 - bank) + (level - .8) * bank
    edge = np.minimum(150 - np.abs(X), 150 - np.abs(Z)) + 5 * noise(19, 56) + 2 * noise(8, 57)
    h += 17 * (1 - step(3, 14, edge)) * (1 - step(120, 138, Z) * (np.abs(X) < 16)) * step(5, 10, ru)
    span = np.abs(X - decor.PONT[0]) < 11.2
    h, kind = atelier.carve(h, ROUTES, PALIERS, [("cretes", span & (np.abs(Z - 4) < 9))], 3.4)
    under = (np.abs(X + 52) < 9.6) & (np.abs(Z - 4) < 6)
    h = np.where(under, np.minimum(h, 27.0 - 14 * step(9.6, 6, np.abs(X + 52))), h)
    kind = np.where(((d < 2.0) & (ends > .5) | (ru < 2.0)) & (kind == atelier.HERBE), atelier.LIT, kind)
    kind, slope = atelier.slopes(h, kind, .8)
    return h, kind, slope


FINDS = [("corniche", 35, 109, 60), ("abri", -13, 101, "baume"), ("porte", 7, 55, 40), ("village", -25, 1, 40), ("pont", -67, -1, 60), ("cretes", -90, -3, "remede"), ("belvedere", -100, 19, 80), ("falaise", -128, -70, 90), ("cour", -78, -79, "tonique"),
         ("col", -46, -95, 70), ("pierre", 11, -89, 60), ("aigles", 34, -96, "baume"), ("promontoire", 66, -111, 80), ("bergeries", 104, -21.5, 50), ("vallee", 120, 58, "tonique"), ("fond", 74, 107, 60), ("ouest", -76, 73, 70)]
LUEURS = {"moments": {"matin": .3, "jour": .1, "soir": .8, "nuit": 1.0}, "couleur": "ffa850", "maisons": [f"case_{i}" for i in range(len(decor.CASES))],
          "taches": [[5.5, 3, 7, "ff9a40"], [9.5, -8.5, 5, "30c8c0"], [-13, -2, 5, "ffa850"], [17, 21, 5, "ffa850"], [0, -82, 8, "30c8c0"], [-91, -60, 6, "ff8a30"], [108, 57, 5, "ffa850"], [98, -37, 5, "ffa850"], *[[x, z, 7, "30d0c4"] for _, x, z, _ in decor.FEUX]]}
# Lumière [D] : air sec et froid, ombres bleues, soleil d'or rasant ; la nuit, les feux des rois.
LUMIERE = {
    "matin": {"ciel_energie": .85, "energie": 1.7, "elevation": 14, "azimut": 115, "soleil": "#FFD8A4", "ambiance": "#7C8AA4", "brouillard": {"densite": .0048, "couleur": "#B8C2D2"}, "contraste": 1.08, "brume_altitude": 7, "brume_basse": .035,
              "contre_jour": {"couleur": "#88AEE8", "energie": .32}, "meteo_masquee": ["givre"], "meteo_visuelle": ["poussiere_doree"]},
    "jour": {"ciel_energie": .7, "energie": 1.45, "elevation": 46, "azimut": 205, "soleil": "#FFF0D2", "ambiance": "#8792A2", "brouillard": {"densite": .0032, "couleur": "#A8BACE"}, "contraste": 1.1, "saturation": 1.06, "brume_altitude": 4, "brume_basse": .03,
             "contre_jour": {"couleur": "#8AB0E0", "energie": .28}, "meteo_masquee": ["givre"]},
    "soir": {"energie": 1.7, "elevation": 9, "azimut": 238, "soleil": "#FF9E5E", "ambiance": "#5E6E9C", "brouillard": {"densite": .005, "couleur": "#C08E86"}, "contraste": 1.08, "brume_altitude": 5, "brume_basse": .035,
             "contre_jour": {"couleur": "#6C94E4", "energie": .42}},
    "nuit": {"energie": 1.05, "elevation": 42, "azimut": 200, "soleil": "#9CC0F4", "ambiance": "#54729E", "brouillard": {"densite": .0046, "couleur": "#1E3048"}, "brume_altitude": 5, "brume_basse": .035,
             "contre_jour": {"couleur": "#48C0C0", "energie": .3}},
}
FEET = {"case_pierre": 1.05, "maison_clan": 1.02, "tour_conique": 1.0, "metier_laine": .9, "jarres_terres": .9, "feu_signal": 1.0, "bergerie": .85, "cairn": .9, "pierre_levee": .95, "lampe_pierre": 1.0, "mat_laine": 1.0}


def main():
    h, kind, slope = relief()
    atelier.write_map(PLACE, h, kind, "terres")
    pieces = decor.placed()
    homes = [(q["position"][0], q["position"][2], q["taille"][0] * .6) for q in pieces if q["type"] in (*FEET, "muret_enclos", "grande_enceinte", "porte_fort")]
    solid = homes + [(x, z, r * .85) for x, z, r, _ in PALIERS.values()] + [(0, -87, 9), (-52, 4, 13)] + [(x, z, 1.5) for _, x, z, _ in FINDS]
    free = lambda x, z: not any(math.hypot(x - a, z - b) < r + .4 for a, b, r in homes) and not (abs(x + 52) < 14 and abs(z - 4) < 6)
    pieces += atelier.lamps("lampe_pierre", ROUTES, ("sentier", "vallee", "bergeries", "falaises", "serment", "cretes", "tour"), free, 34)
    for i, (x, z) in enumerate([(-6, 14), (6.5, 14), (-9, 2), (12, 1.5), (4, -14.5), (-4, -14), (3.4, 38), (-3.4, 38), (34, 7.4), (-34, 7.4), (3.2, -30), (100, 46), (113, 45), (103, -40), (89, -31), (-8, -70), (8, -70), (-11.6, -79), (10, -83), (-78, -84), (-62, -100), (-77, -103), (52, -90), (-80, -77)]):
        pieces.append(atelier.piece(f"lampe_place_{i}", "lampe_pierre", x, z, .6, 70 * i))
    cap = h + 2.2 * noise(17, 58)
    sows, blocs = atelier.scatter(decor.semis(cap > 36, cap < 42), kind, slope, solid)
    s = Soil(SIZE)
    for width, pts in ROUTES.values():
        s.track([tuple(p[:2]) for p in curve(pts)[::4]], width * 1.15)
    for name, (x, z, r, _) in PALIERS.items():
        s.yard(x, z, r * (.72 if name not in ("mbehla", "vallee", "bergeries", "pierre") else .42), .85)
    for q in pieces:
        if q["type"] in ("case_pierre", "maison_clan", "bergerie", "tour_conique", "feu_signal"):
            x, _, z = q["position"]
            s.yard(x, z, q["taille"][0] * .75, .7)
            s.shade(x, z, q["taille"][0] * 1.0, q["taille"][0] * 1.0, 0, .5, 1.0)
    for row in sows:
        if row["piece"] == "chaos_ardoise":
            for x, z, _, k in row["points"]:
                s.shade(x, z, 2.6 * k, 2.6 * k, 0, .45, 1.2)
    # Neige : au-dessus de quarante mètres, dans les creux d'abord ; les chemins restent foulés.
    from scipy.ndimage import zoom
    snow = np.clip((cap - 40) / 7, 0, 1)
    s.sand = np.clip(zoom(snow, 1200 / snow.shape[0], order=1)[:1200, :1200] + .16 * s.rough * (zoom(snow, 1200 / snow.shape[0], order=1)[:1200, :1200] > .05), 0, 1)
    s.hollows(h, 1.0)
    s.save(os.path.join(atelier.ROOT, "assets/decor/hautes_terres/textures/terres_sol.png"))
    base = json.load(open(os.path.join(atelier.ROOT, "data/lieux/mbehla.json")))
    brook = lambda pts, drop: [[round(float(x), 1), round(float(z), 1), round(float(y) - drop, 2)] for x, z, y in curve(pts)[::8]]
    place = {
        "_doc": "Région continue des Hautes Terres (tools/region/terres.py) : neuf lieux du chapitre 10 en un seul morceau. Valeurs [D].",
        "id": PLACE, "nom": "Les Hautes Terres", "contexte": "Le pays de la pierre qui chante", "plein_air": True, "climat": {**base["climat"], "etalonnage": LUMIERE},
        "lointain": {"origine": [0, 0], "altitude": -10, "cap_deg": 0, "reperes": False},
        "size": {"width": SIZE, "depth": SIZE, "height": 90.0}, "spawn": {"position": [0, 6, 141], "yaw": 0.0},
        "palette": base["palette"], "surfaces": base["surfaces"], "region": PLACE, "sol": "res://assets/decor/hautes_terres/textures/terres_sol.png",
        "matieres": {**{k: f"res://assets/decor/hautes_terres/textures/{v}.jpg" for k, v in (("sable", "neige"), ("herbe", "herbe_altitude"), ("laterite", "terre_grise"), ("strates", "roche_ardoise"))}, "herbe_teinte": "d8dcc0", "terre_teinte": "d4ccc0", "roche_teinte": "c4c8d0"},
        "herbes": {"pied": "3a4326", "pointe": "b8a860", "verte": "72803c"},
        "ruisseaux": [{"id": "gorge", "points": brook(GORGE[1:-1], .2), "largeur": 5, "vitesse": 2.6, "ecume": .8, "couleur": "7ab0b8", "fond": "24485a"},
                      {"id": "vallee", "points": brook(RU, .3), "largeur": 4.6, "vitesse": 1.6, "ecume": .5, "couleur": "7ab0b8", "fond": "2c5260"}],
        "props": [{"id": "foyer", "model": "res://assets/decor/chapitre1/foyer_pierre.glb", "position": [5.5, 0, 3], "yaw_deg": 0, "height": .5, "collider": "box"}, {"id": "foyer_bergeries", "model": "res://assets/decor/chapitre1/foyer_pierre.glb", "position": [98.5, 0, -38], "yaw_deg": 0, "height": .5, "collider": "box"}],
        "trouvailles": atelier.finds(FINDS), "batisses": pieces, "semis_region": sows, "blocs": blocs, "hangings": [], "lueurs": LUEURS, "zones": [], "torches": [],
    }
    atelier.write(f"data/lieux/{PLACE}.json", place, 1)
    walk = lambda name, back=False: [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in curve(ROUTES[name][1])[::14]][::-1 if back else 1]
    ring = lambda *pts: [list(p) for p in pts]
    SPLIT = min(range(len(walk("cretes"))), key=lambda i: math.dist(walk("cretes")[i], (-118, -24)))
    steps = (walk("sentier") + ring((0, 22), (1, 10), (10, 3.6), (22, 4)) + walk("vallee") + walk("colline") + walk("colline", True) + walk("bergeries") + walk("falaises") + walk("aigles") + ring((2, -78)) + walk("serment", True) + ring((0, -16), (0, -2), (-8, 4.6), (-22, 4))
             + walk("cretes") + walk("tour") + walk("falaise_fort", True) + walk("cretes")[SPLIT:] + walk("tour") + walk("retour_col") + ring((-2, -72)) + walk("serment", True) + ring((0, -16), (0, -2), (-8, 4.6), (-22, 4)) + walk("cretes")[:15] + walk("sentier_ouest", True) + walk("sentier", True)[7:-3] + walk("fond_vallee", True))
    atelier.write(f"data/bot/{PLACE}.json", {"_doc": "Écrit par tools/region/terres.py : le bot parcourt toutes les Hautes Terres, vallée, falaises, gorge, crêtes et fort, sans écran noir. Points en mètres (x, z).",
                                             "place": PLACE, "waypoints": steps, "arrive_radius": 1.2, "run": True, "timeout_s": 1200.0, "stuck_s": 5.0, "expect_flags": []})
    for problem in atelier.blocked(steps + walk("falaise_fort"), blocs, pieces, FEET, FINDS):
        print("CHEMIN BARRÉ :", problem)
    atelier.report(h, {**ROUTES, "cretes": (2.8, ROUTES["cretes"][1][3:]), "vers_pont": (2.8, ROUTES["cretes"][1][:2])})
    print("hauteurs", h.min().round(1), h.max().round(1), "collisions", len(blocs), "pièces", len(pieces), {q["piece"]: len(q["points"]) for q in sows})
    if len(sys.argv) > 1:
        atelier.preview(sys.argv[1], h, np.where((cap > 43) & (kind == 0), 5, kind), pieces, sows, [[130, 140, 90], [176, 164, 140], [84, 92, 106], [170, 140, 80], [70, 150, 170], [236, 240, 246]],
                        {"case_pierre": "#c03030", "maison_clan": "#c03030", "grande_enceinte": "#30343c", "porte_enceinte": "#d08040", "feu_signal": "#20e0d0", "tour_conique": "#20e0d0", "senecon": "#3f6c28", "bruyere": "#7a5a7a", "pont_cordes": "#c8a878", "lampe_pierre": "#ffd080", "muret_enclos": "#444"})


if __name__ == "__main__":
    main()
