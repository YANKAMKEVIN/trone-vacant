#!/usr/bin/env python3
"""Région de la Source (chapitres 3 et 4), modelée dans Blender : écrit le relief, le lieu et le parcours du bot.

    python3 tools/region/source.py [apercu.png]

À l'ouest, le massif du sanctuaire : la Cour des novices, le Bassin au nord, les Terrasses, la Gorge aux échos au sud-ouest, le Chemin des
pèlerins jusqu'au pont emporté. À l'est, la vallée inondée : Kossa sur ses pilotis, le marais, la digue et son lac. Le sentier d'en bas les
relie, barré par un éboulement tout le chapitre 3. La Maison des soins et la chambre d'Aya restent des intérieurs. Valeurs [D]."""
import json
import math
import os
import sys

import numpy as np
from scipy.ndimage import distance_transform_edt

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import atelier  # noqa: E402
import decor_source as decor  # noqa: E402
from forme import SIZE, X, Z, curve, near, noise, step  # noqa: E402
from monts import soften  # noqa: E402
from sol import Soil  # noqa: E402

PLACE = "source_region"
C, S, K = decor.HAUT, decor.SACRE, decor.BAS
LAC = 1.5                      # niveau du lac derrière la digue ; la vallée est à zéro
ROUTES = {
    "bassin": (3.2, [(-45, -48, C), (-44, -60, 27.4), (-46, -72, 29.4), (-45, -82, S)]),
    "soins": (3.0, [(-32, -30, C), (-26, -31, C), (-20.6, -32, C)]),
    "terrasses": (3.0, [(-62, -32, C), (-76, -34.4, 25.4), (-90, -32.6, 24), (-101, -23, 22.4), (-108, -10, 21), (-112, 2, 20)]),
    "gorge": (3.2, [(-57, -14, C), (-67, 2, 24.6), (-82, 15, 21.6), (-78, 32, 18), (-83, 48, 15), (-97, 62, 12.4), (-92, 78, 9.6), (-98, 94, 7)]),
    "singes": (2.4, [(-83, 48, 15), (-100, 49, 15.2), (-117, 47, 15.4)]),
    "belvedere": (2.2, [(-92, 78, 9.6), (-80, 84, 11.4), (-68, 80, 13.4)]),
    "fougeres": (2.0, [(-78, 32, 18), (-66, 38, 18.4), (-58, 45, 18.8)]),
    "chemin": (3.2, [(-35, -12, C), (-28, 0, 25.4), (-13, 9, 23), (5, 21, 20), (24, 14, 17), (36, 27, 14.2), (32, 42, 10.8), (45, 57, 8.6)]),
    "source_cachee": (2.2, [(-13, 9, 23), (-16, 24, 22), (-20, 38, 21)]),
    "guet": (2.2, [(24, 14, 17), (34, 2, 18.4), (46, -8, 19.6)]),
    "bas": (3.0, [(-98, 94, 7), (-83, 106, 5.4), (-62, 110, 4), (-38, 113, 2.8), (-10, 118, 1.8), (20, 112, 1.3), (48, 106, 1.1), (76, 101, 1.1), (92, 96, 1.2), (97, 88, K)]),
    "marais": (3.0, [(98, 46, K), (98, 34, 1.2), (91, 20, 1.0), (100, 6, 1.1), (110, -8, 1.1), (99, -20, 1.0), (85, -27, 1.0), (88, -41, 1.1), (97, -49, 1.2), (98, -55, 1.7), (97, -60.6, 2.7), (96.8, -65.6, 3.1)]),
    "nim": (2.0, [(100, 6, 1.1), (110, 14, .9), (118, 18, .9)]),
    # Boucles.
    "crete": (2.0, [(-112, 2, 20), (-125, 18, 18.6), (-126, 35, 16.8), (-117, 47, 15.4)]),
    "haut": (2.0, [(-34, -90, S), (-16, -90, 29), (4, -78, 27), (20, -58, 25), (34, -34, 22), (46, -8, 19.6)]),
    "rizieres": (2.0, [(114, 66, K), (128, 62, 1), (136, 48, .9), (134, 28, .9), (131, 6, .9), (134, -16, 1), (130, -38, 1.4), (122, -54, 2.6), (118, -64, 3.4)]),
    "digue": (3.0, [(58, -67, 3.6), (78, -67, 3.4), (96, -67, 3.1), (110, -67, 3.4), (142, -67, 3.6)]),
    "pont": (2.0, [(66, 67.6, 2), (72, 66, 1.4), (80, 66, K)]),
}
QUAIS = {f"case_{i}": (2.2, [(*[a + (b - a) * t for a, b in zip((x, z), decor.KOSSA)], K) for t in (.115, .25, .4)]) for i, (x, z) in enumerate(decor.PILOTIS)}
# Paliers plats : centre, rayon, hauteur. Tout combat et toute scène se tient sur un palier.
PALIERS = {
    "cour": (*decor.COUR, 24, C), "bassin": (-45, -89, 11.5, S), "soins": (-14, -32, 8.5, C), "terrasse_haute": (-92, -31, 6, 23.8), "terrasse_basse": (-111, -4, 7, 20.6),
    "chiens": (-83, 47, 7, 15), "singes": (-117, 47, 6.5, 15.4), "fond": (-98, 95, 8.5, 7), "belvedere": (-67, 80, 4, 13.4), "fougeres": (-57, 45, 4, 18.8),
    "autel_haut": (-13, 9, 7, 23), "autel_milieu": (24, 14, 7, 17), "autel_bas": (32, 42, 7, 10.8), "pont": (43.6, 55.4, 4.4, 8.6), "source_cachee": (-20, 38, 6.5, 21), "guet": (46, -8, 6.5, 19.6),
    "kossa": (*decor.KOSSA, 21, K), "varans_1": (99, 4, 7, 1.1), "varans_2": (86, -29, 6.5, 1.0), "grand_varan": (95, -47, 8, 1.2), "nim": (117, 17, 4, .9),
}
ILES = [(20, 126, 9, 1.4), (60, 118, 10, 1.6), (40, 88, 11, 1.8), (132, 92, 12, 1.4), (118, 122, 14, 1.8), (64, 24, 10, 1.6), (70, -10, 11, 1.8), (124, -4, 8, 1.2), (66, -46, 9, 1.6), (108, 44, 9, 1.0), (84, 124, 10, 1.4), (0, 100, 12, 3), (138, 116, 12, 2), (100, -110, 13, 3.4), (76, -128, 11, 3.2), (130, -96, 10, 2.8)]


def path_mask():
    mask = np.zeros(X.shape, bool)
    for width, pts in ROUTES.values():
        for x, z, _ in curve(pts)[::2]:
            mask |= np.hypot(X - x, Z - z) < width * .5
    for x, z, r, _ in PALIERS.values():
        mask |= np.hypot(X - x, Z - z) < r * .8
    return mask


def between_of(routes, x_, z_):
    """Hauteur portée par les chemins : la moyenne de leurs points, pesée par la distance."""
    top, low = np.zeros(x_.shape), np.zeros(x_.shape)
    for _, pts in routes.values():
        for x, z, y in curve(pts)[::10]:
            w = 1 / ((x_ - x) ** 2 + (z_ - z) ** 2 + 24) ** 1.9
            top, low = top + w * y, low + w
    return top / low


GORGE = step(-52, -62, X) * step(2, 16, Z) * step(-140, -130, X)


def edge_of_hills():
    """Le bord est du massif : la ligne x où la vallée commence, selon z."""
    line = np.interp(Z[:, 0], [-150, -90, -60, -30, 0, 30, 50, 66, 80, 95, 150], [44, 46, 44, 54, 56, 48, 50, 48, 10, -44, -60])
    return line[:, None] + 3.5 * noise(18, 82) + 1.5 * noise(7, 83)


def relief():
    away = distance_transform_edt(~path_mask())
    hills = step(9, -9, X - edge_of_hills())
    h = between_of(ROUTES, X, Z) + 1.3 * noise(17, 73) + .6 * noise(7, 74)
    h += 13 * hills * step(7, 26, away) * (.8 + .5 * noise(21, 75)) * (1 - GORGE)                      # le massif monte derrière les chemins
    h += GORGE * 17 * step(4.5, 10.5, away + 2 * noise(9, 76))                                          # la gorge : un couloir de falaises
    h += 9 * step(14, 24, np.hypot(X + 45, Z + 92)) * step(-88, -100, Z) * hills                        # le cirque du Bassin
    ridge = (1 - step(5, 13, np.abs(X + 61))) * step(3.4, 7, np.abs(Z - 110)) * step(90, 98, Z) * step(134, 122, Z)
    h += 13 * ridge                                                                                      # le verrou de l'éboulement
    water = -.6 + .22 * noise(24, 61) + .14 * noise(8, 62)
    h = h * hills + water * (1 - hills)
    for x, z, size, top in ILES:
        q = np.hypot(X - x, Z - z) + 3.5 * noise(10, int(abs(x * 3 + z)) + 90)
        h = np.maximum(h, -.5 + (top + .5) * (1 - step(size * .45, size, q)))
    dyke = np.maximum(1 - step(3.2, 8, np.abs(Z + 67)), 0) * step(50, 56, X)
    h = h * (1 - dyke) + np.maximum(h, 3.2) * dyke
    lip = np.minimum(150 - np.abs(X), 150 - np.abs(Z)) + 5 * noise(19, 66) + 2 * noise(8, 67)
    h += 10 * (1 - step(2, 14, lip))
    h, kind = atelier.carve(h, ROUTES, PALIERS, (), 3.6)
    h = soften(h, kind)
    h, planks = atelier.carve(h, QUAIS, {}, (), 1.0)
    kind = np.where(planks == atelier.CHEMIN, atelier.CHEMIN, kind)
    level = np.where((Z < -67) & (X > 50), LAC, 0)
    kind = np.where((h < level - .12) & (kind == atelier.HERBE), atelier.LIT, kind)
    h, spots = paddies(h, kind)
    kind, slope = atelier.slopes(h, kind, .9)
    return h, kind, slope, planks, spots, level


def paddies(h, kind):
    """Casiers de rizière autour de Kossa : posés à plat, au ras de l'eau."""
    road = near(np.vstack([curve(p) for _, p in [*ROUTES.values(), *QUAIS.values()]]))[0]
    rng, spots = np.random.default_rng(12), []
    busy = [(x, z, r + 4.6) for x, z, r, _ in PALIERS.values()] + [(x, z, 8) for x, z in decor.PILOTIS]
    for _ in range(9000):
        x, z = rng.uniform(16, 142), rng.uniform(22, 140)
        j, i = int(round(z + 150)), int(round(x + 150))
        if len(spots) >= 28 or not 6.2 < road[j, i] < 15.9 or h[j, i] > 1.4 or any(math.hypot(x - a, z - b) < c for a, b, c in busy):
            continue
        spots.append((round(x, 1), round(z, 1), .3, round(float(rng.integers(0, 4) * 90 + rng.uniform(-8, 8)), 1)))
        busy.append((x, z, 8.7))
    for x, z, y, _ in spots:
        q = np.hypot(X - x, Z - z)
        flat = (1 - step(4.4, 6.4, q)) * step(1.6, 3.4, road)
        h = h * (1 - flat) + y * flat
    return h, spots


FINDS = [("cour", -61, -41, 25), ("bassin", -54.6, -85, "baume"), ("ruchers", -107, 6, "baume"), ("terrasse", -96.6, -34.6, 30), ("crete", -128.4, 27, 40), ("gorge", -89.6, 47.4, 25), ("grotte", -104.6, 92, "tonique"), ("belvedere", -64.6, 82, 30), ("singes", -121.6, 50, 45),
         ("autel", -9, 13.4, "baume"), ("source_cachee", -24, 41, "remede"), ("guet", 49.6, -10.4, "sel_de_reveil"), ("sentier_haut", 5.6, -80.6, 50), ("bas", -11, 121, 40), ("kossa", 112.6, 57, 30), ("rizieres", 137.6, 30, "remede"), ("pirogue", 120.4, 15, "remede"), ("digue", 139, -68, 60), ("lac", 60, -68.6, "tonique")]
LUEURS = {"moments": {"matin": .35, "jour": .1, "soir": .8, "nuit": 1.0}, "couleur": "ffb868", "maisons": ["soins", "case_cheffe"] + [f"case_{i}" for i in range(len(decor.CASES))] + [f"case_haute_{i}" for i in range(len(decor.HAUTES))] + [f"pilotis_{i}" for i in range(len(decor.PILOTIS))],
          "taches": [[-45, -92, 11, "5fe6e0"], [-45, -28, 7, "ffb868"], [-19, 12, 4, "ffb868"], [20, 10, 4, "ffb868"], [28, 44, 4, "ffb868"], [-20, 36, 4, "5fe6e0"], [103, 77, 6, "ffb868"], [-108, 97, 6, "5fe6e0"]]}
# Lumière [D] : la fin des pluies, un soleil lavé sur l'ivoire ; la nuit, l'eau de la Source éclaire les piliers.
LUMIERE = {
    "matin": {"ciel_energie": .7, "energie": 1.7, "elevation": 17, "azimut": 104, "soleil": "#FFDEB0", "ambiance": "#8494A0", "brouillard": {"densite": .0062, "couleur": "#D6DCD0"}, "contraste": 1.08, "saturation": 1.12, "brume_altitude": 1.6, "brume_basse": .1,
              "contre_jour": {"couleur": "#96C4E0", "energie": .3}, "meteo_masquee": ["brume_sol"], "meteo_visuelle": ["poussiere_doree"]},
    "jour": {"ciel_energie": .55, "energie": 1.75, "elevation": 50, "azimut": 206, "soleil": "#FFF2D6", "ambiance": "#8E9A92", "brouillard": {"densite": .0036, "couleur": "#C2D4CE"}, "contraste": 1.1, "saturation": 1.18, "brume_altitude": .8, "brume_basse": .05,
             "contre_jour": {"couleur": "#94BCDC", "energie": .28}},
    "soir": {"energie": 1.55, "elevation": 10, "azimut": 240, "soleil": "#FFA874", "ambiance": "#747A9A", "brouillard": {"densite": .0062, "couleur": "#D0A89C"}, "contraste": 1.07, "brume_altitude": .8, "brume_basse": .08,
             "contre_jour": {"couleur": "#88A4E4", "energie": .38}, "meteo_visuelle": ["lucioles"]},
    "nuit": {"energie": 1.05, "elevation": 44, "azimut": 198, "soleil": "#A4C4F0", "ambiance": "#54749C", "brouillard": {"densite": .0055, "couleur": "#243850"}, "brume_altitude": 1.2, "brume_basse": .06, "exposition": 1.15,
             "contre_jour": {"couleur": "#5CD0CC", "energie": .32}, "meteo_visuelle": ["lucioles"]},
}
FEET = {"case_source": .9, "case_source_haute": .9, "maison_soins": .62, "bassin_sacre": .86, "pilier_glyphes": 1.0, "pierre_glyphes": .9, "autel_pelerins": .9, "ruche": 1.0, "frangipanier": .2, "muret_moussu": .5, "grotte": .8, "case_kossa": .95, "arbre_kossa": .36,
        "grenier_riz": 1.0, "sechoir_filets": .7, "jarres_source": .9, "lampe_source": 1.0}


def main():
    h, kind, slope, planks, spots, level = relief()
    atelier.write_map(PLACE, h, kind, "source")
    pieces = decor.placed(spots) + atelier.quays("passerelle_kossa", QUAIS)
    homes = [(q["position"][0], q["position"][2], q["taille"][0] * (.6 if q["type"] not in ("muret_moussu", "claie_digue") else .3)) for q in pieces if q["type"] in (*FEET, "claie_digue", "jardin")]
    solid = homes + [(x, z, r * .85) for x, z, r, _ in PALIERS.values()] + [(x, z, 1.5) for _, x, z, _ in FINDS] + [(-61, 110, 9), (55, 62, 9), (-28, -4, 4)]
    free = lambda x, z: not any(math.hypot(x - a, z - b) < r + .4 for a, b, r in homes)
    pieces += atelier.lamps("lampe_source", ROUTES, ("bassin", "terrasses", "gorge", "chemin", "bas", "marais"), free, 32)
    for i, (x, z) in enumerate([(-39, -24), (-51, -24), (-36.6, -46.6), (-51, -46.6), (-28, -36.4), (-63, -36), (-38.6, -81), (-51.4, -81), (-17.6, 4), (28, 19.6), (26, 38.4), (-94, 102), (89, 78.4), (110.6, 83), (90, 48.6), (104.6, 47.6), (87, 62), (112.4, 60.4), (89, -51), (101, -52)]):
        pieces.append(atelier.piece(f"lampe_place_{i}", "lampe_source", x, z, .6, 70 * i))
    hills = X < edge_of_hills()
    shallow = (h < level + .1) & (h > level - .95) & (planks == 0) & ~hills
    sows, blocs = atelier.scatter(decor.semis(shallow, (h > level + .25) & ~hills & (planks == 0), hills, GORGE > .5), kind, np.where(planks > 0, 9, slope), solid, 8, False)
    # Un rocher du semis tombait sur le talus de la Gorge : posé au centre, il flottait côté pente,
    # dans le champ des scènes du chapitre 3. Retiré après le tirage, pour ne déplacer aucun autre semis.
    for row in sows:
        if row["piece"] == "rocher_monts":
            row["points"] = [q for q in row["points"] if math.hypot(q[0] + 88.3, q[1] - 86.6) > .5]
    blocs = [b for b in blocs if not (b["id"].startswith("rocher_monts_") and math.hypot(b["position"][0] + 88.28, b["position"][2] - 86.58) < .5)]
    s = Soil(SIZE)
    for width, pts in [*ROUTES.values(), *QUAIS.values()]:
        s.track([tuple(p[:2]) for p in curve(pts)[::4]], width * 1.15)
    for name, (x, z, r, _) in PALIERS.items():
        s.yard(x, z, r * {"cour": .52, "kossa": .6}.get(name, .72), .9)
    for q in pieces:
        if q["type"] in ("case_source", "case_source_haute", "maison_soins", "grenier_riz", "arbre_kossa"):
            x, _, z = q["position"]
            s.yard(x, z, q["taille"][0] * .7, .8)
            s.shade(x, z, q["taille"][0], q["taille"][0] * .9, 0, .45, 1.0)
        elif q["type"] in ("riziere", "jardin"):
            s.yard(q["position"][0], q["position"][2], 4.4, .8)
    for row in sows:
        if row["piece"] in ("rocher_monts", "jeune_arbre"):
            for x, z, _, k in row["points"]:
                s.shade(x, z, 2.2 * k, 2.2 * k, 0, .4, 1.2)
    s.hollows(h, 1.0)
    s.save(os.path.join(atelier.ROOT, "assets/decor/source/textures/source_sol.png"))
    base = json.load(open(os.path.join(atelier.ROOT, "data/lieux/cour_novices.json")))
    fall = lambda name, x, y, z, wide, tall, yaw=0: {"id": name, "haut": [x, y, z], "largeur": wide, "hauteur": tall, "yaw_deg": yaw, "couleur": "b8dade", "bruine": 18}
    place = {
        "_doc": "Région continue de la Source (tools/region/source.py) : huit lieux des chapitres 3 et 4 en un seul morceau. La vallée est à zéro, le lac de la digue à 1,5 m. Valeurs [D].",
        "id": PLACE, "nom": "La Source", "contexte": "Le sanctuaire et la vallée de Kossa", "plein_air": True, "climat": {**{k: v for k, v in base["climat"].items() if k != "etalonnage"}, "etalonnage": LUMIERE},
        "lointain": {"origine": [0, 0], "altitude": -4, "cap_deg": 0, "reperes": False},
        "size": {"width": SIZE, "depth": SIZE, "height": 70.0}, "spawn": {"position": [-58, 26, -30], "yaw": -1.57},
        "palette": base["palette"], "surfaces": base["surfaces"], "region": PLACE, "sol": "res://assets/decor/source/textures/source_sol.png",
        "dialogue_lumiere": {"energie": {"rapproche": .85, "gros_plan": 1.15}, "couleur": "fff0df"},
        "matieres": {**{k: f"res://assets/decor/{v}.jpg" for k, v in (("herbe", "hautes_terres/textures/herbe_altitude"), ("laterite", "hautes_terres/textures/terre_grise"), ("strates", "hautes_terres/textures/roche_ardoise"))}, "herbe_teinte": "c8dca4", "terre_teinte": "d2cdb4", "roche_teinte": "d8dcc4"},
        "herbes": {"pied": "2f4a22", "pointe": "a8c068", "verte": "6a9440",
                   "vides": [{"centre": [83.5, 70.1], "taille": [2.8, 3.5]}]},
        "nappes": [{"id": "vallee", "centre": [60, 40], "taille": [180, 222], "y": 0, "yaw_deg": 0, "opacite": .8, "couleur": "86a894", "fond": "34584c"},
                   {"id": "lac", "centre": [97, -109], "taille": [106, 84], "y": LAC, "yaw_deg": 0, "opacite": .85, "couleur": "6fa6b4", "fond": "24505e"}],
        "ruisseaux": [{"id": "breche", "points": [[103.4, -71, 1.6], [103.4, -67, 3.35], [104, -62.6, 2.4], [105, -58, 1.0], [108, -54, .2], [114, -50, .06]], "largeur": 4.4, "vitesse": 2.8, "ecume": 1.0, "couleur": "a08a68", "fond": "5a4630"}],
        "cascades": [fall("cascade_bassin", -45, 40, -105.2, 2.4, 10.4), fall("cascade_gorge", -106, 22, 103.6, 2.6, 15.6, 130)],
        "props": [{"id": "foyer", "model": "res://assets/decor/chapitre1/foyer_pierre.glb", "position": [-45, 0, -28], "yaw_deg": 0, "height": .5, "collider": "box"},
                  {"id": "foyer_kossa", "model": "res://assets/decor/chapitre1/foyer_pierre.glb", "position": [103.6, 0, 76], "yaw_deg": 40, "height": .5, "collider": "box"}],
        "trouvailles": atelier.finds(FINDS), "batisses": pieces, "semis_region": sows, "blocs": blocs, "hangings": [], "lueurs": LUEURS, "zones": [], "torches": [],
    }
    atelier.write(f"data/lieux/{PLACE}.json", place, 1)
    walk = lambda name, back=False: [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in curve(ROUTES[name][1])[::14]][::-1 if back else 1]
    ring = lambda *pts: [list(p) for p in pts]
    steps = (ring((-50, -38), (-45, -44)) + walk("bassin") + walk("haut") + walk("guet", True) + [p for p in walk("chemin", True) if -12 < p[0] < 24 and p[1] < 22] + walk("source_cachee") + walk("source_cachee", True) + walk("chemin") + walk("chemin", True) + ring((-40, -22), (-32, -30)) + walk("soins") + walk("soins", True) + ring((-45, -34), (-58, -32)) + walk("terrasses")
             + walk("crete") + walk("singes", True) + walk("gorge")[8:] + walk("belvedere") + walk("belvedere", True) + ring((-97, 88)) + walk("bas") + ring((90, 76), (90, 62), (97, 50)) + walk("marais") + ring((97, -58), (96.8, -66.4), (102, -67)) + [p for p in walk("digue") if 104 < p[0] < 119] + walk("rizieres", True) + ring((114, 67), (106, 80)))
    atelier.write(f"data/bot/{PLACE}.json", {"_doc": "Écrit par tools/region/source.py : le bot parcourt toute la Source, sanctuaire, gorge, vallée, marais et digue, sans écran noir. Points en mètres (x, z).",
                                             "place": PLACE, "waypoints": steps, "arrive_radius": 1.2, "run": True, "timeout_s": 1800.0, "stuck_s": 5.0, "expect_flags": []})
    for problem in atelier.blocked(steps + walk("fougeres") + walk("nim"), blocs, pieces, FEET, FINDS):
        print("CHEMIN BARRÉ :", problem)
    atelier.report(h, {**ROUTES, **QUAIS})
    print("hauteurs", h.min().round(1), h.max().round(1), "collisions", len(blocs), "pièces", len(pieces), "rizières", len(spots), {q["piece"]: len(q["points"]) for q in sows})
    if len(sys.argv) > 1:
        atelier.preview(sys.argv[1], h, np.where(h < level, 4, kind), pieces, sows, [[130, 156, 90], [206, 186, 150], [120, 124, 112], [170, 140, 80], [104, 156, 160]],
                        {"case_source": "#ffe8b0", "case_source_haute": "#ffe8b0", "maison_soins": "#ffd080", "case_kossa": "#d09050", "bassin_sacre": "#20e0e0", "pilier_glyphes": "#ffffff", "riziere": "#5fae5a", "jeune_arbre": "#2f6a40", "arbre_marais": "#3f6c58", "muret_moussu": "#e0dcc8", "eboulis": "#ff3010", "autel_pelerins": "#3050c0", "lampe_source": "#ffd080", "roseliere": "#8a9a4a", "nenuphars": "#3a8a60"})


if __name__ == "__main__":
    main()
