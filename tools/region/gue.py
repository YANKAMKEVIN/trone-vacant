#!/usr/bin/env python3
"""Région du Gué des Deux Rives et du camp de l'Aube (chapitres 11 et 12), modelée dans Blender : écrit le relief, le lieu et le parcours du bot.

    python3 tools/region/gue.py [apercu.png]

Le fleuve coule du nord au sud, profond ; un seul gué au milieu, entre les deux moitiés d'un anneau royal brisé. À l'est, la rive de Kamé et
ses marais ; à l'ouest, la descente de Sika depuis les Hautes Terres ; au nord-est, le camp sur sa butte ; un vieux bac au nord. Valeurs [D]."""
import json
import math
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import atelier  # noqa: E402
import decor_gue as decor  # noqa: E402
from forme import SIZE, X, Z, curve, near, noise, step  # noqa: E402
from monts import soften  # noqa: E402
from sol import Soil  # noqa: E402
from source import between_of  # noqa: E402

PLACE = "gue_region"
A, G = decor.HAUT, decor.GUE
ROUTES = {
    "est": (3.2, [(122, 138, 8), (114, 124, 7), (100, 112, 5.4), (88, 98, 3.6), (82, 82, 2.0), (70, 66, 1.1), (56, 52, 1.2), (48, 36, 1.8), (42, 20, 1.6), (36, 8, 1.2)]),
    "sel": (2.4, [(88, 98, 3.6), (100, 92, 4.4), (112, 87, 5)]),
    "gue": (4.0, [(36, 8, 1.2), (28, 5.6, .6), (18, 5, G), (0, 4.6, G), (-18, 5, G), (-28, 5.6, .6), (-36, 8, 1.2)]),
    "ouest": (3.2, [(-120, -138, 25), (-112, -122, 23.4), (-98, -108, 21), (-88, -90, 17.6), (-84, -74, 14.6), (-70, -56, 10.4), (-56, -40, 6.6), (-48, -22, 3.6), (-42, -6, 1.8), (-36, 8, 1.2)]),
    "abri": (2.4, [(-84, -74, 14.6), (-98, -72, 15.6), (-110, -70, 16.6)]),
    "camp": (3.2, [(36, 8, 1.2), (44, -8, 2.0), (56, -24, 4), (70, -38, 6.8), (84, -50, 9.6), (92, -62, 11.6), (92, -74, A)]),
    # Boucles.
    "crete_est": (2.2, [(106, -80, A), (122, -66, 11), (130, -44, 9), (126, -18, 7), (118, 6, 5.6), (112, 30, 4.6), (114, 56, 4.6), (113, 78, 5)]),
    "bac_est": (2.2, [(80, -94, A), (66, -102, 9.4), (52, -104, 5), (40, -101, 1.3)]), "bac_ouest": (2.2, [(-40, -101, 1.3), (-54, -98, 5), (-70, -94, 11), (-88, -90, 17.6)]),
    "ouest_sud": (2.4, [(-42, 18, 1.6), (-52, 34, 2.6), (-66, 52, 4.4), (-84, 70, 6.4), (-90, 90, 7.4), (-80, 104, 8), (-72, 112, 8.6)]),
    "haute_ouest": (2.0, [(-84, 70, 6.4), (-102, 54, 8.6), (-116, 30, 11), (-122, 2, 13.4), (-122, -28, 15), (-118, -52, 16.4), (-110, -70, 16.6)]),
}
QUAIS = {"bac": (2.2, [(40, -101, 1.3), (24, -99.6, 1.3), (8, -99, 1.3), (-8, -99, 1.3), (-24, -99.6, 1.3), (-40, -101, 1.3)])}
PALIERS = {
    "arrivee_est": (121, 137, 6, 8), "eclaireurs_est": (87, 95, 6.5, 3.4), "chacals": (69, 65, 6.5, 1.1), "sel": (113, 87, 7.5, 5), "bivouac": (42, 24, 8, 1.7), "berge_est": (35, 8, 6, 1.2), "duel": (0, 4.6, 8.5, G),
    "arrivee_ouest": (-119, -137, 6, 25), "eclaireurs_ouest": (-86, -82, 6.5, 16), "abri": (-111, -70, 7, 16.6), "berge_ouest": (-36, 8, 6, 1.2), "camp": (*decor.CAMP, 23, A), "tertre": (-72, 112, 9, 8.6), "belvedere": (-121, 0, 4, 13.4), "guet": (129, -42, 4, 9),
}
FLEUVE = [(16, -149), (6, -120), (0, -96), (-4, -66), (2, -34), (0, 0), (0, 10), (-3, 40), (3, 72), (-2, 104), (8, 149)]
ILES = [(24, 92, 9, .9), (-28, 60, 8, .8), (26, -66, 8, .9), (-26, -52, 8, .8)]


def path_mask():
    mask = np.zeros(X.shape, bool)
    for width, pts in ROUTES.values():
        for x, z, _ in curve(pts)[::2]:
            mask |= np.hypot(X - x, Z - z) < width * .5
    for x, z, r, _ in PALIERS.values():
        mask |= np.hypot(X - x, Z - z) < r * .8
    return mask


def relief():
    river = curve([(x, z, 0) for x, z in FLEUVE])
    d = np.min(np.stack([np.hypot(X - x, Z - z) for x, z, _ in river[::4]]), 0) + 4 * noise(22, 91) + 1.5 * noise(8, 92)
    land = between_of(ROUTES, X, Z) + 1.5 * noise(18, 93) + .7 * noise(7, 94)
    away = atelier.distance_transform_edt(~path_mask())
    land += step(8, 30, away) * step(46, 80, np.abs(X)) * (6 + 5 * noise(23, 95)) * (1 + .7 * (X < 0))
    bank = step(26, 42, d)
    h = (-.55 + .2 * noise(20, 96)) * (1 - bank) + land * bank
    for x, z, size, top in ILES:
        q = np.hypot(X - x, Z - z) + 3 * noise(10, int(abs(x * 3 + z)) + 90)
        h = np.maximum(h, -.5 + (top + .5) * (1 - step(size * .45, size, q)))
    h = np.minimum(h, -4.2 + 3.7 * step(13, 19, d) + 60 * step(19, 22, d))                              # le lit profond
    lip = np.minimum(150 - np.abs(X), 150 - np.abs(Z)) + 5 * noise(19, 66) + 2 * noise(8, 67)
    h += 9 * (1 - step(2, 14, lip)) * step(16, 30, d)
    h, kind = atelier.carve(h, ROUTES, PALIERS, (), 3.6)
    h = soften(h, kind)
    h, planks = atelier.carve(h, QUAIS, {}, (), 1.0)
    kind = np.where(planks == atelier.CHEMIN, atelier.CHEMIN, kind)
    kind = np.where((h < -.2) & (kind == atelier.HERBE), atelier.LIT, kind)
    kind, slope = atelier.slopes(h, kind, .9)
    return h, kind, slope, planks, d


FINDS = [("sel", 118, 79.4, "baume"), ("tertre_est", 131, -48, 120), ("berge", 63, 73, 40), ("marais", 76, 60, 45), ("bivouac", 47, 33, 35), ("pirogue", 37, 19, "tonique"), ("banc", 4, 12, "remede"), ("rocher", -30, 14, 110),
         ("cairn", -103, -113, 45), ("belvedere", -124.6, 2, 40), ("abri", -116, -66, "baume"), ("descente", -61, -50, 50), ("bac", -30, -96, 60), ("tertre", -66, 116, 90), ("sud", -93.4, 84, "remede"), ("camp", 112.6, -94.6, 40), ("crete", 121, 9, "tonique")]
LUEURS = {"moments": {"matin": .35, "jour": .1, "soir": .9, "nuit": 1.0}, "couleur": "ffb868", "maisons": ["relais", "conseil"] + [f"toile_{i}" for i in range(6)] + ["bivouac_0", "bivouac_1"],
          "taches": [[0, 4.6, 12, "ffd890"], [31, 0, 7, "30d0c4"], [-31, 0, 7, "30d0c4"], [40, 25, 7, "ffa04c"], [83, -88, 7, "ffa04c"], [92, -100, 5, "ffb868"], [74, -69, 6, "ffb868"], [-72, 112, 7, "30d0c4"]]}
# Lumière [D] : le soir de l'orage sec, ardoise et cuivre ; le matin du camp, crème et or.
LUMIERE = {
    "matin": {"ciel_energie": .8, "energie": 1.8, "elevation": 14, "azimut": 104, "soleil": "#FFD49C", "ambiance": "#8490A4", "brouillard": {"densite": .0052, "couleur": "#DCD0C0"}, "contraste": 1.08, "saturation": 1.08, "brume_altitude": 1.0, "brume_basse": .1,
              "contre_jour": {"couleur": "#8CB0E4", "energie": .32}, "meteo_visuelle": ["poussiere_doree"]},
    "jour": {"ciel_energie": .6, "energie": 1.6, "elevation": 50, "azimut": 208, "soleil": "#FFF1D4", "ambiance": "#8A94A0", "brouillard": {"densite": .0034, "couleur": "#C8D0D4"}, "contraste": 1.1, "saturation": 1.1, "brume_altitude": .4, "brume_basse": .05,
             "contre_jour": {"couleur": "#90B4DC", "energie": .28}},
    "soir": {"ciel_energie": .8, "energie": 1.35, "elevation": 11, "azimut": 244, "soleil": "#FFA468", "ambiance": "#7A88B0", "brouillard": {"densite": .0058, "couleur": "#6E7488"}, "contraste": 1.1, "brume_altitude": .4, "brume_basse": .07,
             "contre_jour": {"couleur": "#7EA4F0", "energie": .46}},
    "nuit": {"energie": 1.05, "elevation": 42, "azimut": 198, "soleil": "#A0BEF0", "ambiance": "#54709C", "brouillard": {"densite": .005, "couleur": "#20304A"}, "brume_altitude": .4, "brume_basse": .06, "exposition": 1.15,
             "contre_jour": {"couleur": "#FFB070", "energie": .26}, "meteo_visuelle": ["lucioles"]},
}
FEET = {"relais_aube": .86, "toile_aube": .9, "tente_conseil": .9, "charrette": .8, "arbre_fendu": .26, "borne_gue": .9, "grenier_sel": .95, "tas_sel": .9, "abri_monts": .9, "muret_monts": .5, "cairn": .9, "stele_monts": 1.0, "ratelier": .9, "jarres_monts": .9, "torchere": 1.0, "mat_rubans": 1.0}


def main():
    h, kind, slope, planks, deep = relief()
    atelier.write_map(PLACE, h, kind, "gue")
    pieces = decor.placed() + atelier.quays("passerelle_kossa", QUAIS)
    homes = [(q["position"][0], q["position"][2], q["taille"][0] * (.6 if q["type"] != "muret_monts" else .3)) for q in pieces if q["type"] in FEET]
    homes += [(31, 0, 3.4), (-31, 0, 3.4)]
    camp = decor.banners()
    solid = homes + [(x, z, r * .9) for x, z, r, _ in PALIERS.values()] + [(x, z, 1.5) for _, x, z, _ in FINDS]
    free = lambda x, z: not any(math.hypot(x - a, z - b) < r + .4 for a, b, r in homes)
    pieces += atelier.lamps("torchere", ROUTES, ("est", "ouest", "camp"), free, 34)
    for i, (x, z) in enumerate([(87, -70), (97, -70), (86, -98.4), (98, -98.4), (80, -76), (104, -92), (44.6, 30.6), (47, 18), (30.6, 11), (-30.6, 11), (108, 82), (-106, -66)]):
        pieces.append(atelier.piece(f"lampe_place_{i}", "torchere", x, z, .6, 70 * i))
    shallow = (h < .15) & (h > -.95) & (planks == 0) & (np.hypot(X, (Z - 5)) > 30)
    sows, blocs = atelier.scatter(decor.semis(shallow, (h >= .15) & (h < 4) & (planks == 0), h >= 4), kind, np.where(planks > 0, 9, slope), solid, 8, False)
    s = Soil(SIZE)
    for name, (width, pts) in [*ROUTES.items(), *QUAIS.items()]:
        s.track([tuple(p[:2]) for p in curve(pts)[::4]], width * 1.15)
    for name, (x, z, r, _) in PALIERS.items():
        s.yard(x, z, r * {"camp": .62, "duel": .5}.get(name, .74), .9)
    for q in pieces:
        if q["type"] in ("relais_aube", "tente_conseil", "toile_aube", "grenier_sel", "abri_monts"):
            x, _, z = q["position"]
            s.yard(x, z, q["taille"][0] * .7, .8)
            s.shade(x, z, q["taille"][0], q["taille"][0] * .8, 0, .45, 1.0)
    for row in sows:
        if row["piece"] in ("rocher_monts", "pin_tordu_b", "saule"):
            for x, z, _, k in row["points"]:
                s.shade(x, z, 2.2 * k, 2.2 * k, 0, .4, 1.2)
    s.hollows(np.maximum(h, -1), 1.0)
    s.save(os.path.join(atelier.ROOT, "assets/decor/gue/textures/gue_sol.png"))
    base = json.load(open(os.path.join(atelier.ROOT, "data/lieux/gue_deux_rives.json")))
    place = {
        "_doc": "Région continue du Gué des Deux Rives et du camp de l'Aube (tools/region/gue.py) : quatre lieux des chapitres 11 et 12 en un seul morceau. L'eau est à zéro. Valeurs [D].",
        "id": PLACE, "nom": "Le Gué des Deux Rives", "contexte": "Le camp de l'Aube", "plein_air": True, "climat": {**{k: v for k, v in base["climat"].items() if k != "etalonnage"}, "etalonnage": LUMIERE},
        "lointain": {"origine": [0, 0], "altitude": -4, "cap_deg": 0, "reperes": False},
        "size": {"width": SIZE, "depth": SIZE, "height": 60.0}, "spawn": {"position": [121, 8, 137], "yaw": 0.5},
        "palette": base["palette"], "surfaces": base["surfaces"], "region": PLACE, "sol": "res://assets/decor/gue/textures/gue_sol.png",
        "matieres": {**{k: f"res://assets/decor/{v}.jpg" for k, v in (("herbe", "hautes_terres/textures/herbe_altitude"), ("laterite", "hautes_terres/textures/terre_grise"), ("strates", "hautes_terres/textures/roche_ardoise"))}, "herbe_teinte": "d2cfa0", "terre_teinte": "d8c4a4", "roche_teinte": "c4ccd4"},
        "herbes": {"pied": "3c4424", "pointe": "c4b066", "verte": "7c8c46"},
        "nappes": [{"id": "fleuve", "centre": [0, 0], "taille": [190, 300], "y": 0, "yaw_deg": 0, "opacite": .84, "couleur": "6a8494", "fond": "22343f"}],
        "props": [{"id": "foyer", "model": "res://assets/decor/chapitre1/foyer_pierre.glb", "position": [83, 0, -88], "yaw_deg": 0, "height": .5, "collider": "box"},
                  {"id": "foyer_gue", "model": "res://assets/decor/chapitre1/foyer_pierre.glb", "position": [40, 0, 25], "yaw_deg": 30, "height": .5, "collider": "box"}],
        "trouvailles": atelier.finds(FINDS), "bannieres": camp, "batisses": pieces + [atelier.piece("table_carte", "table_aube", 92, -101.6, 2.6, 0)], "semis_region": sows, "blocs": blocs, "hangings": [], "lueurs": LUEURS, "zones": [], "torches": [],
    }
    atelier.write(f"data/lieux/{PLACE}.json", place, 1)
    walk = lambda name, back=False: [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in curve(({**ROUTES, **QUAIS})[name][1])[::14]][::-1 if back else 1]
    ring = lambda *pts: [list(p) for p in pts]
    steps = (walk("est")[:5] + walk("sel") + walk("sel", True) + walk("est")[5:] + walk("camp") + ring((92, -84), (100, -86)) + walk("crete_est") + ring((108, 88)) + walk("sel", True) + walk("est")[5:] + walk("gue") + ring((-42, 14)) + walk("ouest_sud") + walk("ouest_sud", True)[1:4]
             + walk("haute_ouest") + walk("abri", True) + ring((-86, -84)) + walk("bac_ouest", True) + walk("bac", True) + walk("bac_est", True) + ring((88, -86), (92, -78)) + walk("camp", True) + walk("gue") + walk("ouest", True))
    atelier.write(f"data/bot/{PLACE}.json", {"_doc": "Écrit par tools/region/gue.py : le bot parcourt les deux rives, le gué, le vieux bac et le camp, sans écran noir. Points en mètres (x, z).",
                                             "place": PLACE, "waypoints": steps, "arrive_radius": 1.2, "run": True, "timeout_s": 1800.0, "stuck_s": 5.0, "expect_flags": []})
    for problem in atelier.blocked(steps, blocs, pieces, FEET, FINDS):
        print("CHEMIN BARRÉ :", problem)
    atelier.report(h, {**ROUTES, **QUAIS})
    print("hauteurs", h.min().round(1), h.max().round(1), "collisions", len(blocs), "pièces", len(pieces), {q["piece"]: len(q["points"]) for q in sows})
    if len(sys.argv) > 1:
        atelier.preview(sys.argv[1], h, np.where(h < -1.2, 5, np.where(h < 0, 4, kind)), pieces, sows, [[170, 164, 110], [206, 186, 150], [130, 134, 140], [170, 140, 80], [124, 160, 170], [60, 90, 110]],
                        {"demi_anneau": "#30e0d0", "arc_aube": "#ffe090", "relais_aube": "#ffd080", "tente_conseil": "#fff0d0", "toile_aube": "#fff0d0", "pin_tordu_b": "#2f6a40", "saule": "#3f7a50", "arbre_fendu": "#201818", "torchere": "#ffd080", "roseliere": "#8a9a4a"})


if __name__ == "__main__":
    main()
