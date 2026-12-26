#!/usr/bin/env python3
"""Région des Hautes Savanes, en volumes gris : écrit le relief et le lieu.

    python3 tools/region/savanes.py [apercu.png]

Relief : `data/regions/savanes_region.json` (une hauteur et une matière par mètre, en base64), lu par
[RegionMap]. Lieu : `data/lieux/savanes_region.json`. Repère du jeu : x vers l'est, z vers le sud ; le col
est au sud (+z), le Grand Grenier au nord (-z), comme les portes actuelles de Kélenga. Valeurs [D]."""
import base64
import json
import math
import os
import sys

import numpy as np
from scipy.ndimage import map_coordinates

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from forme import N, SIZE, X, Z, curve, near, noise, step  # noqa: E402
from sol import Soil  # noqa: E402

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../..")
HERBE, CHEMIN, ROCHE, CHAMP, LIT = range(5)


# --- chemins : (x, z, hauteur), largeur ------------------------------------------------------
ROUTES = {
    "col": (3.4, [(0, 142, 24), (-4, 130, 21.8), (-22, 121, 18.8), (-31, 110, 16), (-18, 99, 13.8), (4, 98, 12.2),
                  (18, 91, 10.6), (27, 82, 9.8), (30, 70, 8.8), (19, 60, 5.6), (4, 55, 3.4), (0, 42, 2)]),
    "falaises": (2.8, [(-42, 0, 2), (-58, -3, 1), (-72, 6, 2.5), (-79, 22, 5.5), (-89, 28, 8.5), (-97, 14, 10), (-98, -6, 10.4),
                       (-104, -26, 13), (-116, -40, 16.5), (-129, -30, 20), (-131, -10, 22)]),
    "est": (3.2, [(42, 0, 2), (56, -2, .8), (66, 0, .5), (86, 1, .5), (100, 6, .6), (113, -4, .8), (118, -24, .4),
                  (112, -40, -1.8), (100, -52, -4)]),
    "grenier": (3.6, [(0, -42, 2), (-3, -54, 2), (0, -64, 4.4), (2, -74, 7.4), (0, -83, 9), (0, -92, 9)]),
    "crete": (1.6, [(-31, 110, 16), (-52, 104, 16.5), (-74, 90, 16), (-90, 70, 14.5), (-97, 46, 12), (-97, 14, 10)]),
    "herbes": (1.6, [(33, 78, 9.6), (52, 74, 5.4), (70, 72, 1.8), (90, 58, 1), (100, 34, .8), (100, 6, .6)]),
    "caves": (1.6, [(-42, -8, 2), (-52, -28, .8), (-56, -56, .6), (-50, -84, .6), (-38, -104, .6), (-31, -112, .6)]),
    "retour_camp": (1.8, [(100, -52, -4), (88, -68, -1.2), (66, -80, .8), (38, -72, 1), (14, -58, 1.6), (-3, -54, 2)]),
}
# Paliers plats : centre, rayon, hauteur. Tout combat et toute scène se tient sur un palier.
PALIERS = {
    "arrivee": (0, 141, 6, 24), "belvedere_col": (-31, 111, 6, 16), "hyenes": (27, 82, 8, 9.8), "pied_col": (4, 55, 4, 3.4),
    "champ_bataille": (-97, 4, 9, 10.2), "sommet_vent": (-131, -12, 8, 22), "saut_vent": (-122, -58, 4, 18.5),
    "tour_guet": (100, 6, 9, .6), "camp": (100, -52, 11, -4), "taniere": (75, 40, 7, -3.6),
    "abri": (-74, 90, 7, 16), "gue": (117, -25, 7, .3), "parvis": (0, -93, 9, 9), "caves": (-31, -112, 5, .6),
}
RAVIN = [(56, 78, 0), (70, 52, 0), (75, 30, 0), (75, 0, 0), (80, -24, 0), (98, -50, 0), (128, -62, 0), (149, -66, 0)]


def relief():
    wobble = 7 * noise(34, 3)
    h = 1.1 * noise(42, 1) + .45 * noise(14, 2) + .6
    h += 25 * step(66, 147, Z + wobble * .5) ** 1.15 * (1 - .25 * step(70, 150, X))            # le col
    west = step(-76, -88, X + wobble * .7) * 9.4 + step(-104, -116, X + wobble * .8) * 8.6   # deux terrasses
    h = np.maximum(h, west * (1 - step(-104, -128, Z)) + .4 * noise(14, 5))
    r = np.hypot(X, Z)
    h = np.where(r < 66, h * step(44, 66, r) + 2 * (1 - step(44, 66, r)), h)              # la butte de Kélenga
    d = np.maximum(np.abs(X) - 27, np.abs(Z + 116) - 27)                                   # la table du Grenier
    h = np.maximum(h, 9 * (1 - step(0, 5, d + .25 * wobble)))
    for x, z, s, y in ((58, -26, 5, 3.4), (90, 24, 6, 4.2), (112, 26, 5, 3.2), (128, 8, 7, 5), (62, -44, 5, 2.8), (122, -2, 4, 2.6)):
        h += y * np.exp(-((X - x) ** 2 + (Z - z) ** 2) / (s * s * .5))                     # les termitières
    dist, _ = near(curve(RAVIN))
    h -= 5.2 * (1 - step(4.5, 8.5, dist)) * (1 - step(60, 76, Z))
    edge = np.minimum(150 - np.abs(X), 150 - np.abs(Z))
    h += 13 * (1 - step(3, 13, edge)) * (1 - step(100, 125, Z))                             # le bord du monde
    bridge = (np.abs(X - 75) < 9.5) & (np.abs(Z) < 6)
    kind = np.full(X.shape, HERBE)
    for name, (width, pts) in ROUTES.items():
        dist, high = near(curve(pts))
        blend = 1 - step(width * .6, width * .6 + 5.0, dist)
        if name == "est":
            blend = np.where(bridge, 0, blend)
        h = h * (1 - blend) + high * blend
        kind = np.where((dist < width * .55) & ~bridge * (name == "est") | (dist < width * .55) & (name != "est"), CHEMIN, kind)
    for x, z, r, y in PALIERS.values():
        d = np.hypot(X - x, Z - z)
        blend = 1 - step(r, r + 4.5, d)
        h = h * (1 - blend) + y * blend
        kind = np.where(d < r * .92, CHEMIN, kind)
    # Les berges restent sous le tablier du pont : un rebord de 25 cm arrête le héros.
    h = np.where((np.abs(X - 75.5) < 13) & (np.abs(Z) < 5), np.minimum(h, .5), h)
    gy, gx = np.gradient(h)
    slope = np.hypot(gx, gy)
    kind = np.where((slope > .62) & (kind != CHEMIN), ROCHE, kind)
    for x0, x1, z0, z1 in FIELDS:
        inside = (X > x0) & (X < x1) & (Z > z0) & (Z < z1) & (kind == HERBE)
        kind = np.where(inside, CHAMP, kind)
    dist, _ = near(curve(RAVIN))
    kind = np.where((dist < 4.5) & (Z < 60) & (kind == HERBE), LIT, kind)
    return h, kind, slope


def bloc(name, x, z, size, color="9a948c", yaw=0, y=0.0, solid=True):
    return {"id": name, "position": [x, y, z], "yaw_deg": yaw, "taille": size, "couleur": color, "solide": solid}


def village():
    """Kélenga, 80 m sur 80 : une place, quatre quartiers, quatre portes."""
    out, blocs = [], []
    def hut(name, x, z, face, w=4.8, kind="case_fleur"):
        yaw = math.degrees(math.atan2(face[0] - x, face[1] - z))
        out.append({"id": name, "type": kind, "position": [x, 0, z], "yaw_deg": round(yaw), "taille": [{"case_jumelle": 6.6, "maison_terrasse": 5.0, "longue_maison": 7.6}.get(kind, w), w, 2.4]})
    def granary(name, x, z, w=2.8):
        out.append({"id": name, "type": "grenier_vent", "position": [x, 0, z], "yaw_deg": round(x * 7) % 90, "taille": [w, w, 5.0]})
    for i, (x, z) in enumerate([(-13, 12), (13, 12), (-16, -8), (15, -9)]):
        hut(f"place_{i}", x, z, (0, 0), 5.2, ("case_fleur", "maison_terrasse", "case_jumelle", "case_fleur")[i])
    # Potières (sud-ouest), éleveurs (nord-ouest), greniers (nord-est), marché (sud-est).
    for i, (x, z) in enumerate([(-24, 22), (-33, 14), (-15, 30)]):
        hut(f"potieres_{i}", x, z, (-24, 13), kind=("case_jumelle", "case_fleur", "maison_terrasse")[i])
    for i, (x, z) in enumerate([(-33, -14), (-26, -28)]):
        hut(f"eleveurs_{i}", x, z, (-22, -17), kind=("case_fleur", "case_jumelle")[i])
    for i, (x, z) in enumerate([(24, -24), (33, -15), (15, -32), (30, -31)]):
        granary(f"greniers_{i}", x, z)
    hut("greniers_garde", 20, -16, (24, -24), 4.4, "maison_terrasse")
    hut("tisserandes", 11.5, -24.5, (0, -20), 4.2, "longue_maison")
    for i, (x, z) in enumerate([(33, 14), (15, 32), (31, 27)]):
        hut(f"marche_{i}", x, z, (22, 21), kind=("maison_terrasse", "longue_maison", "case_jumelle")[i])
    # Mobilier : l'arbre à palabres et son banc, l'atelier, ce qui sèche, ce qu'on transporte, les jarres.
    for name, kind, x, z, yaw, w, d in (("arbre_palabre", "arbre_palabre", 0, -1, 0, 12.0, 12.0), ("banc_conseil", "banc_conseil", 0, -1, 0, 8.1, 8.1),
                                        ("atelier", "atelier_vent", -9, -27, 200, 4.6, 4.6), ("sechoir_0", "sechoir", -29.5, 21, 60, 4.2, 1.0),
                                        ("sechoir_1", "sechoir", 17.5, -28.5, 20, 4.2, 1.0), ("charrette_0", "charrette", 21.9, 30.5, 25, 1.7, 3.0),
                                        ("charrette_1", "charrette", 7.5, 35, 200, 1.7, 3.0), ("jarres_0", "jarres", -9.2, 14.2, 30, 2.4, 1.4),
                                        ("jarres_1", "jarres", 16.8, 8.2, 300, 2.4, 1.4), ("jarres_2", "jarres", 29.5, 11, 160, 2.4, 1.4),
                                        ("jarres_3", "jarres", -28.2, -9.8, 70, 2.4, 1.4), ("jarres_4", "jarres", -12.2, -5.0, 210, 2.4, 1.4)):
        out.append({"id": name, "type": kind, "position": [x, 0, z], "yaw_deg": yaw, "taille": [w, d, 2.0]})
    # Marché : les étals se font face autour d'une allée.
    for i, (x, z, yaw, what) in enumerate([(18.5, 17.5, 0, "grains"), (25.5, 17.5, 0, "tissus"), (18.5, 26.5, 180, "tissus"), (25.5, 26.5, 180, "grains")]):
        out.append({"id": f"etal_{i}", "type": f"etal_{what}", "position": [x, 0, z], "yaw_deg": yaw, "taille": [3.9, 3.0, 3.2]})
    out.append({"id": "four_potieres", "type": "four_vent", "position": [-25, 0, 15], "yaw_deg": 40, "taille": [2.8, 2.8, 2.4]})
    out.append({"id": "puits", "type": "puits_vent", "position": [-9, 0, 6], "yaw_deg": 20, "taille": [2.6, 2.6, 2.6]})
    out.append({"id": "mortier", "type": "mortier", "sans_pilon": True, "position": [-19, -.07, 20.4], "yaw_deg": 0, "taille": [.7, .7, .8]})
    out.append({"id": "enclos_zebus", "type": "enclos", "position": [-20, 0, -22], "yaw_deg": 30, "taille": [8.0, 8.0, 1.1]})
    out.append({"id": "tour_vent", "type": "tour_voiles", "position": [-34, 0, 32], "yaw_deg": 20, "taille": [3.2, 3.2, 14.0]})
    # Portes dans l'axe de l'enceinte ; un quart d'enceinte entre deux portes, ses collisions en boîtes cachées.
    for name, x, z, yaw in (("sud", 0, 41.5, 0), ("nord", 0, -41.5, 180), ("est", 41.5, 0, 90), ("ouest", -41.5, 0, 270)):
        out.append({"id": f"porte_{name}", "type": "porte_vent", "position": [x, 0, z], "yaw_deg": yaw, "taille": [10.0, 2.4, 8.0]})
    for i in range(4):
        out.append({"id": f"enceinte_{i}", "type": "enceinte_vent", "position": [0, 0, 0], "yaw_deg": 90 * i, "taille": [83.0, 83.0, 1.2]})
    for i in range(48):
        a = math.tau * i / 48
        if min(abs(math.remainder(a - k * math.pi / 2, math.tau)) for k in range(4)) < .16:
            continue
        x, z = 41.5 * math.cos(a), 41.5 * math.sin(a)
        blocs.append({**bloc(f"muret_{i}", round(x, 2), round(z, 2), [5.6, .8, 1.1], yaw=round(-math.degrees(a) - 90, 1)), "cache": True})
    for i, (x, z) in enumerate([(-3, 34), (3, 24), (-6, -14), (4, -26), (28, 0), (-28, -2), (-10, 22), (22, 8)]):
        out.append({"id": f"lampe_{i}", "type": "lampe_vent", "position": [x, 0, z], "yaw_deg": 0, "taille": [.3, .3, 1.8]})
    return out, blocs


def outside():
    """Hors du village : le Grand Grenier, la tour de guet, le camp, le pont, les repères."""
    b = []
    pieces = [{"id": "grand_grenier", "type": "grand_grenier", "position": [0, 0, -119], "yaw_deg": 0, "taille": [42.0, 38.0, 30.0]}]
    pieces.append({"id": "bouche_caves", "type": "bouche_caves", "position": [-28.2, 0, -112], "yaw_deg": 270, "taille": [5.0, 2.6, 4.0]})
    # Pont, tour de guet de Nafi, camp des déserteurs.
    pieces.append({"id": "pont", "type": "pont_vent", "position": [75.5, .47, 0], "yaw_deg": 0, "taille": [23.0, 3.6, .4], "absolu": True})
    pieces.append({"id": "tour_guet", "type": "tour_guet", "position": [108, 0, 13], "yaw_deg": -50, "taille": [3.8, 3.8, 13.0]})
    for i, (x, z, yaw) in enumerate([(92, -58, 20), (107, -59, -30), (109, -47, 80)]):
        pieces.append({"id": f"tente_{i}", "type": "tente", "position": [x, 0, z], "yaw_deg": yaw, "taille": [3.4, 4.0, 2.2]})
    # Repères : stèle du champ de bataille, pierre du sommet, bornes de lumière sur les routes.
    pieces.append({"id": "inscription", "type": "pierre_rois", "position": [-103, 0, 7], "yaw_deg": 70, "taille": [1.9, .9, 4.2]})
    pieces.append({"id": "pierre_vent", "type": "pierre_rois", "position": [-136, 0, -14], "yaw_deg": 80, "taille": [2.5, 1.2, 5.6]})
    for i, (x, z) in enumerate([(-6, 134), (-34, 105), (22, 91), (8, 60), (-60, 0), (-86, 24), (-99.5, -21), (-120, -38),
                                (58, 1), (92, 6), (118, -10), (108, -38), (-6, -57), (4, -82)]):
        pieces.append({"id": f"borne_{i}", "type": "lampe_vent", "position": [x, 0, z], "yaw_deg": 0, "taille": [.3, .3, 1.8]})
    for i, (x, z, w, h) in enumerate([(-58, 62, 5, 4), (46, 40, 4, 3), (-70, -70, 6, 5), (52, -64, 4, 4), (130, 40, 6, 6), (-40, 78, 5, 5)]):
        pieces.append({"id": f"rocher_{i}", "type": "chaos_roche", "position": [x, -.3, z], "yaw_deg": i * 37, "taille": [w * 1.3, w, h]})
    return pieces, b


def nature(kind, slope, pieces, h):
    """Arbres (pièces à collision) et semis : loin des chemins, des bâtiments et les uns des autres."""
    rng, trees = np.random.default_rng(12), []
    taken = [(p["position"][0], p["position"][2], max(p["taille"][:2]) / 2 + 3.5) for p in pieces if p["type"] != "enceinte_vent"]
    def free(x, z, r):
        return not any(math.hypot(x - a, z - b) < q + r for a, b, q in taken)
    def plain(x, z, wide, steep):
        j, i = round(z + 150), round(x + 150)
        return (kind[j - wide:j + wide + 1, i - wide:i + wide + 1] == HERBE).all() and slope[j, i] < steep
    for x, z, w in ((-48, 66, 4.8), (112, 66, 5.4), (-52, -88, 5.0)):
        trees.append(("baobab", x, z, w))
        taken.append((x, z, 6))
    for _ in range(9000):
        if len(trees) >= 45:
            break
        x, z = rng.uniform(-136, 136), rng.uniform(-136, 120)
        if math.hypot(x, z) < 48 or math.sin(x * .045 + 1) + math.cos(z * .05) < .1 or not plain(x, z, 3, .3) or not free(x, z, 0):
            continue
        taken.append((x, z, 6.0))
        trees.append((("acacia", "acacia_b", "acacia_c")[rng.integers(3)], x, z, rng.uniform(5.8, 8.6)))
    out = [{"id": f"arbre_{k}_{t}", "type": t, "position": [round(x, 1), -.1, round(z, 1)], "yaw_deg": int(rng.integers(360)),
            "taille": [round(w, 1), round(w, 1), 7.0]} for k, (t, x, z, w) in enumerate(trees)]
    sow = {}
    def put(piece, x, z, s):
        sow.setdefault(piece, []).append([round(float(x), 1), round(float(z), 1), int(rng.integers(360)), round(float(s), 2)])
    # Éboulis au pied des falaises : en bas d'une pente forte, sur du plat.
    gy, gx = np.gradient(h)
    for _ in range(30000):
        if len(sow.get("eboulis", [])) + len(sow.get("eboulis_b", [])) >= 110:
            break
        i, j = rng.integers(8, N - 8, 2)
        x, z = i - 150, j - 150
        up = max((h[j + dj, i + di] - h[j, i]) for di, dj in ((4, 0), (-4, 0), (0, 4), (0, -4)))
        if up > 2.0 and slope[j, i] < .55 and (kind[j - 2:j + 3, i - 2:i + 3] != CHEMIN).all() and free(x, z, -1.5):
            taken.append((x, z, 2.6))
            put("eboulis" if rng.random() < .5 else "eboulis_b", x, z, rng.uniform(.5, 1.25))
    for x, z in ((58, -26), (90, 24), (112, 26), (128, 8), (62, -44), (122, -2)):
        for k in range(4):
            a, r = rng.uniform(0, math.tau), 0 if k == 0 else rng.uniform(2, 5)
            put("termitiere", x + math.cos(a) * r, z + math.sin(a) * r, 1.35 if k == 0 else rng.uniform(.4, .85))
    for piece, count, far in (("buisson", 150, 2.0), ("bois_mort", 16, 3.0)):
        for _ in range(9000):
            if len(sow.get(piece, [])) >= count:
                break
            x, z = rng.uniform(-140, 140), rng.uniform(-138, 138)
            if math.hypot(x, z) > 46 and plain(x, z, 2, .45) and free(x, z, -1.0):
                taken.append((x, z, far))
                put(piece, x, z, rng.uniform(.7, 1.3))
    reach = {"termitiere": 170, "eboulis": 120, "eboulis_b": 120, "buisson": 70, "bois_mort": 70}
    return out, [{"piece": k, "portee": reach[k], "points": v} for k, v in sorted(sow.items())]


# Trois lumières (et la nuit) : soleil chaud, ombre froide, lointain pâle, brume dans le ravin [D].
MOMENTS = {
    "matin": {"energie": 1.7, "elevation": 17, "azimut": 120, "soleil": "#FFE2B8", "ambiance": "#8794BC", "saturation": .92, "contraste": 1.04,
              "brouillard": {"densite": .0024, "couleur": "#D8C3BE"}, "brume_altitude": 1.2, "brume_basse": .10, "contre_jour": {"couleur": "#9DB2E8", "energie": .28}},
    "jour": {"energie": 1.35, "exposition": .82, "ciel_energie": .85, "elevation": 52, "azimut": 215, "soleil": "#FFF1DC", "ambiance": "#76849F", "saturation": 1.0, "contraste": 1.1,
             "brouillard": {"densite": .0009, "couleur": "#B9BCBE"}, "brume_altitude": -2.5, "brume_basse": .05, "contre_jour": {"couleur": "#A9BCE6", "energie": .2}},
    "soir": {"energie": 2.0, "elevation": 11, "azimut": 205, "soleil": "#FFD09A", "ambiance": "#6F78A8", "saturation": .84, "contraste": 1.06, "ciel_energie": .92,
             "brouillard": {"densite": .0019, "couleur": "#C99C92"}, "brume_altitude": -1.0, "brume_basse": .12, "contre_jour": {"couleur": "#8C9BE0", "energie": .38},
             "meteo_visuelle": ["poussiere_doree"]},
    "nuit": {"energie": .62, "ambiance": "#34458A", "soleil": "#7C98FF", "saturation": .85, "brouillard": {"densite": .0022, "couleur": "#31406B"},
             "brume_altitude": .5, "brume_basse": .10, "contre_jour": {"couleur": "#5E74C8", "energie": .15}},
}
PROPS = [{"id": "foyer", "model": "res://assets/decor/chapitre1/foyer_pierre.glb", "position": [6.2, 0, 3.4], "yaw_deg": 0, "height": .5, "collider": "box"},
         {"id": "banc_foyer", "model": "res://assets/decor/marais/banc_bois.glb", "position": [7.6, 0, 1.4], "yaw_deg": 40, "height": .75, "collider": "box"},
         {"id": "lance_brisee", "model": "res://assets/decor/savanes/lance_brisee.tscn", "position": [-93.0, 0, -4.8], "yaw_deg": 25, "height": 1.25, "collider": "none"},
         {"id": "cristal_puits", "model": "res://assets/decor/savanes/cristal_falaises.tscn", "position": [-118.85, 0, -39.15], "yaw_deg": 25, "height": 0.4, "collider": "none"}]
FINDS = [{"id": k, "position": [x, z], **({"cauris": v} if isinstance(v, int) else {"objet": v, "modele": "res://assets/decor/prologue/jarre.glb", "hauteur": .6, "yaw_deg": 20})}
         for k, x, z, v in (("belvedere_col", -36, 113, 40), ("crete", -91, 66, 60), ("abri_berger", -78, 93, "baume"), ("herbes", 72, 73.5, 45), ("ravin", 77.5, 22, 50),
                            ("termitiere", 122, 1, 40), ("tour_guet", 111, 9, "baume"), ("bataille", -103.5, 2, 55), ("sommet", -135, -9, "tonique"), ("saut", -124, -60, 70),
                            ("baobab_ouest", -52, 71, 35), ("baobab_nord", -48, -92, 50), ("caves", -35, -107, "baume"), ("retour", 60, -77, 45), ("tour_voiles", -36.5, 29.5, 30))]
HOUSES = ("case_fleur", "case_jumelle", "maison_terrasse", "longue_maison")
FIELDS = ((-34, -8, 47, 62), (12, 34, 44, 58), (34, 54, 14, 36), (-56, -44, 14, 40))
WIDE = ("col", "est", "grenier", "falaises")


def paint_soil(h, kind, pieces, semis):
    """Carte du sol : usure des chemins et des seuils, champs, sable du ravin, ombres de contact."""
    s = Soil(SIZE)
    for name, (width, pts) in ROUTES.items():
        s.track([tuple(p[:2]) for p in curve(pts)[::4]], width * 1.15, ruts=name in WIDE)
    for x, z, r, _ in PALIERS.values():
        s.yard(x, z, r * .72, .9)
    # Village : des portes à la place, au marché, au puits, aux seuils.
    s.yard(0, -1, 9.5)
    s.yard(22, 22, 6.5, .95)
    for a, b, w in (((0, 42), (0, 8), 3.4), ((0, -42), (0, -9), 3.0), ((42, 0), (9, 0), 3.0), ((-42, 0), (-9, 0), 3.0), ((4, 9), (18, 20), 2.2),
                    ((40, 2), (28, 20), 1.8), ((-8, 4), (-20, 12), 1.8), ((-20, 12), (-26, 20), 1.6), ((-20, 12), (-33, 30), 1.4),
                    ((-10, -4), (-21, -16), 1.8), ((8, -8), (22, -20), 1.8), ((22, -20), (27, -30), 1.5), ((2, 34), (13, 30), 1.4), ((-2, 34), (-13, 29), 1.4)):
        mid = ((a[0] + b[0]) / 2 + (b[1] - a[1]) * .06, (a[1] + b[1]) / 2 - (b[0] - a[0]) * .06)
        s.track([tuple(p[:2]) for p in curve([(*a, 0), (*mid, 0), (*b, 0)])[::2]], w, .95)
    # Entre les maisons, l'herbe est foulée par plaques : on vit partout, pas seulement sur les chemins.
    r = np.hypot(s.X, s.Z)
    s.worn = np.maximum(s.worn, np.clip(.52 + .30 * s.rough, 0, .85) * np.clip((40 - r) / 6, 0, 1))
    for p in pieces:
        x, _, z = p["position"]
        w, d = p["taille"][:2]
        yaw = math.radians(p["yaw_deg"])
        t = p["type"]
        if t in HOUSES + ("four_vent", "puits_vent", "tente", "tour_guet", "tour_voiles", "grenier_vent"):
            reach = min(w, d) / 2 + .9
            s.yard(x + math.sin(yaw) * reach, z + math.cos(yaw) * reach, 1.7, .95)
            s.yard(x, z, w / 2 + .8, .7)
        if t == "puits_vent":
            s.yard(x, z, 3.4)
        if t in ("arbre_palabre", "banc_conseil", "lampe_vent", "enceinte_vent", "pont_vent", "porte_vent"):
            continue
        if t == "grand_grenier":
            s.shade(x, z, 43, 39, 0, .5, 1.6, False)
        elif t.startswith("acacia") or t == "baobab":
            s.shade(x, z, w * .75, w * .75, 0, .20, 1.6)
            s.shade(x, z, 1.0 if t != "baobab" else w * .9, 1.0 if t != "baobab" else w * .9, 0, .5, .7)
        else:
            s.shade(x, z, w, d, p["yaw_deg"], .6, .8, t not in ("etal_grains", "etal_tissus", "tente"))
    s.shade(0, -1, 5, 5, 0, .6, 2.2)
    for i in range(160):
        a = math.tau * i / 160
        s.shade(41.5 * math.cos(a), 41.5 * math.sin(a), 1.8, 1.8, 0, .4, .5)
    for q in semis:
        size = {"eboulis": 2.6, "eboulis_b": 2.6, "termitiere": 2.0, "buisson": 1.2, "bois_mort": 2.0}[q["piece"]]
        for x, z, _, k in q["points"]:
            s.shade(x, z, size * k, size * k, 0, .5, .45)
    for q in FIELDS:
        s.crop(*q)
    bed, _ = near(curve(RAVIN))
    g = np.stack([s.Z + SIZE / 2, s.X + SIZE / 2])
    s.sand = np.clip(1.5 - map_coordinates(bed, g, order=1, mode="nearest") / (3.6 + .8 * s.rough), 0, 1) * (s.Z < 60)
    s.hollows(h, 1.0)
    s.save(os.path.join(ROOT, "assets/decor/savanes/textures/savanes_sol.png"))


def main():
    h, kind, slope = relief()
    deci = np.clip(np.round(h * 100), -32768, 32767).astype("<i2")
    json.dump({"_doc": "Écrit par tools/region/savanes.py. Une case par mètre, coin (-150, -150), x puis z : hauteurs en "
                       "centimètres (int16) et matières (uint8 : herbe, chemin, roche, champ, lit sec), en base64.",
               "id": "savanes_region", "cote": N, "pas": 1.0, "hauteurs": base64.b64encode(deci.tobytes()).decode(),
               "matieres": base64.b64encode(kind.astype("u1").tobytes()).decode()},
              open(os.path.join(ROOT, "data/regions/savanes_region.json"), "w"), ensure_ascii=False)
    base = json.load(open(os.path.join(ROOT, "data/lieux/kelenga.json")))
    huts, blocs = village()
    pieces, volumes = outside()
    huts += pieces
    trees, semis = nature(kind, slope, huts, h)
    huts += trees
    paint_soil(h, kind, huts, semis)
    # L'air est plus clair que dans un petit lieu : du col, on doit lire le Grand Grenier à 260 m.
    climat = json.loads(json.dumps({**base["climat"], "moment": "soir"}))
    climat["etalonnage"] = MOMENTS
    trees = []
    glow = []
    for p in huts:
        x, z, t = p["position"][0], p["position"][2], p["type"]
        spec = {"porte_vent": (6.5, "ff9a40"), "puits_vent": (4.6, "28c8b8"), "four_vent": (4.4, "ff7a28"), "lampe_vent": (3.6, "28c8b8"),
                "tour_voiles": (6, "ffb050"), "etal_grains": (3.4, "28c8b8"), "etal_tissus": (3.4, "28c8b8")}.get(t)
        if spec:
            glow.append([x, z, *spec])
    place = {
        "_doc": "Région continue des Hautes Savanes, en volumes gris (tools/region/savanes.py) : essai des distances, des chemins et des combats avant le décor. Hors de l'histoire. Valeurs [D].",
        "id": "savanes_region", "nom": "Les Hautes Savanes", "contexte": "Le pays du vent", "plein_air": True,
        "climat": climat, "lointain": {"origine": [0, 0], "altitude": 0, "cap_deg": 0, "reperes": False},
        "size": {"width": SIZE, "depth": SIZE, "height": 60.0}, "spawn": {"position": [0, 24, 141], "yaw": 0.0},
        "palette": base["palette"], "surfaces": base["surfaces"], "region": "savanes_region", "sol": "res://assets/decor/savanes/textures/savanes_sol.png", "semis_region": semis, "lueurs": {"moments": {"matin": .2, "soir": .5, "nuit": 1.0}, "couleur": "ffad5c", "maisons": [p["id"] for p in huts if p["type"] in HOUSES], "taches": glow},
        "props": [{"id": f"arbre_{i}", "model": "res://assets/decor/prologue/fromager.glb", "position": [x, -.2, z], "yaw_deg": i * 47,
                   "height": t, "collider": "cylinder", "collider_scale": .2, "tint": "c8b070"} for i, (x, z, t) in enumerate(trees)] + PROPS,
        "trouvailles": FINDS, "feux_recit": [{"id": "foyer", "si": "!ch5.etape | ch5.pas>=3", "position": [6.2, .35, 3.4], "color": "e8a04a", "energy": 2.2, "range": 8.0},
                                                 {"id": "grenier_brule", "si": "ch5.etape=grenier & !ch5.choix=justice", "position": [-33, 3.4, 14], "color": "ff7a2a", "energy": 5.0, "range": 16.0, "etincelles": True, "fumee": True}]
                                                + [{"id": f"conseil_{k}", "si": "ch5.etape=serment | ch5.etape=nuit", "position": [x, 1.25, z], "color": "ffb066", "energy": 3.2, "range": 10.0, "support": {"model": "res://assets/decor/prologue/brasero_pied.glb", "height": 1.2}} for k, (x, z) in enumerate(((-5.2, 6.6), (8.0, 8.6)))],
        "batisses": huts, "blocs": blocs + volumes, "hangings": [], "zones": [], "torches": [],
        "passages": [
            {"id": "ravin_sud", "geste": "descendre", "a": [66.5, 24], "b": [71, 25]},
            {"id": "ravin_est", "geste": "descendre", "a": [84, 18], "b": [79, 19]},
            {"id": "corde_grenier", "geste": "accrocher", "a": [-120, -60], "b": [-16, -108]},
        ],
    }
    json.dump(place, open(os.path.join(ROOT, "data/lieux/savanes_region.json"), "w"), ensure_ascii=False, indent=1)
    # Parcours du bot : le col, le village, l'ouest jusqu'au sommet, retour, l'est, le camp, le Grenier.
    walk = lambda name, back=False: [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in curve(ROUTES[name][1])[::14]][::-1 if back else 1]
    steps = (walk("col") + [[0, 34], [-1, 20], [-8, -2], [-24, -4], [-38, 0]] + walk("falaises") + walk("falaises", True)
             + [[-38, 0], [-24, -4], [-8, -3], [0, 8], [8, 3], [24, -4], [38, 0]] + walk("est") + walk("retour_camp") + walk("grenier") + [{"position": [0, -90], "attendre": 8}])
    json.dump({"_doc": "Écrit par tools/region/savanes.py : le bot parcourt toute la région des Savanes en volumes gris, combats compris, sans écran noir. Points en mètres (x, z).",
               "place": "savanes_region", "waypoints": steps, "arrive_radius": 1.2, "run": True, "timeout_s": 900.0, "stuck_s": 5.0,
               "expect_flags": ["combat.reg_hyenes", "combat.reg_lanciers", "combat.reg_camp", "combat.reg_abords"]},
              open(os.path.join(ROOT, "data/bot/savanes_region.json"), "w"), ensure_ascii=False)
    for name, (_, pts) in ROUTES.items():
        c = curve(pts)
        run = np.hypot(*np.diff(c[:, :2], axis=0).T)
        j, i = np.round(c[:, 1] + 150).astype(int), np.round(c[:, 0] + 150).astype(int)
        y = h[j, i]
        worst = np.max(np.abs(y[6:] - y[:-6]) / 3.0) if name != "est" else 0
        print(f"{name:12s} {run.sum():5.0f} m  {run.sum() / 3.73:4.0f} s en courant  pente max {worst:.2f}")
    print("hauteurs", h.min().round(1), h.max().round(1))
    if len(sys.argv) > 1:
        from PIL import Image, ImageDraw
        tones = np.array([[150, 140, 80], [214, 176, 120], [110, 96, 88], [196, 176, 70], [170, 130, 96]])
        gy, gx = np.gradient(h)
        light = np.clip(1 + .5 * gx - .5 * gy, .45, 1.5)[..., None]
        im = Image.fromarray(np.clip(tones[kind] * light, 0, 255).astype("u1")).resize((1204, 1204), Image.BILINEAR)
        d = ImageDraw.Draw(im)
        for q in place["blocs"] + huts:
            x, z = (q["position"][0] + 150) * 4, (q["position"][2] + 150) * 4
            w, l = q["taille"][0] * 2, q["taille"][1] * 2
            a = -math.radians(q["yaw_deg"])
            pts = [(x + u * math.cos(a) - v * math.sin(a), z + u * math.sin(a) + v * math.cos(a)) for u, v in ((-w, -l), (w, -l), (w, l), (-w, l))]
            d.polygon(pts, fill="#" + q.get("couleur", "e08040"))
        im.save(sys.argv[1])


if __name__ == "__main__":
    main()
