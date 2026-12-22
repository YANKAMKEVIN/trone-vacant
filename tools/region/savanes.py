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

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../..")
SIZE, N = 300, 301
X, Z = np.meshgrid(np.arange(N) - SIZE / 2, np.arange(N) - SIZE / 2)
HERBE, CHEMIN, ROCHE, CHAMP, LIT = range(5)


def step(a, b, v):
    t = np.clip((v - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def noise(scale, seed):
    rng = np.random.default_rng(seed)
    g = rng.uniform(-1, 1, (int(SIZE / scale) + 4,) * 2)
    u, v = (X + SIZE / 2) / scale, (Z + SIZE / 2) / scale
    i, j = u.astype(int), v.astype(int)
    fu, fv = u - i, v - j
    fu, fv = fu * fu * (3 - 2 * fu), fv * fv * (3 - 2 * fv)
    return (g[j, i] * (1 - fu) + g[j, i + 1] * fu) * (1 - fv) + (g[j + 1, i] * (1 - fu) + g[j + 1, i + 1] * fu) * fv


def curve(points, pace=0.5):
    """Courbe douce par les points (x, z, y), tous les demi-mètres."""
    p = np.array([list(q) for q in points], float)
    p = np.vstack([2 * p[0] - p[1], p, 2 * p[-1] - p[-2]])
    out = []
    for a, b, c, d in zip(p, p[1:], p[2:], p[3:]):
        n = max(2, int(np.hypot(*(c - b)[:2]) / pace))
        for t in np.arange(n) / n:
            out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    out.append(p[-2])
    return np.array(out)


def near(path):
    """Distance de chaque case au chemin, et hauteur du chemin au point le plus proche."""
    dist, high = np.full(X.shape, 1e9), np.zeros(X.shape)
    for x, z, y in path[::2]:
        i0, i1 = int(max(0, x + 150 - 16)), int(min(N, x + 150 + 17))
        j0, j1 = int(max(0, z + 150 - 16)), int(min(N, z + 150 + 17))
        s = np.s_[j0:j1, i0:i1]
        d = np.hypot(X[s] - x, Z[s] - z)
        m = d < dist[s]
        dist[s] = np.where(m, d, dist[s])
        high[s] = np.where(m, y, high[s])
    return dist, high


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
    "parvis": (0, -93, 9, 9), "caves": (-31, -112, 5, .6),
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
    for x0, x1, z0, z1 in ((-34, -8, 47, 62), (12, 34, 44, 58), (34, 54, 14, 36), (-56, -44, 14, 40)):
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
    def hut(name, x, z, face, w=4.8):
        yaw = math.degrees(math.atan2(face[0] - x, face[1] - z))
        out.append({"id": name, "type": "case_fleur", "position": [x, 0, z], "yaw_deg": round(yaw), "taille": [w, w, 2.4]})
    def granary(name, x, z, w=2.8):
        out.append({"id": name, "type": "grenier_vent", "position": [x, 0, z], "yaw_deg": round(x * 7) % 90, "taille": [w, w, 5.0]})
    for i, (x, z) in enumerate([(-13, 12), (13, 12), (-16, -8), (15, -9)]):
        hut(f"place_{i}", x, z, (0, 0), 5.2)
    # Potières (sud-ouest), éleveurs (nord-ouest), greniers (nord-est), marché (sud-est).
    for i, (x, z) in enumerate([(-24, 22), (-33, 14), (-15, 30)]):
        hut(f"potieres_{i}", x, z, (-24, 13))
    for i, (x, z) in enumerate([(-33, -14), (-26, -28)]):
        hut(f"eleveurs_{i}", x, z, (-22, -17))
    for i, (x, z) in enumerate([(24, -24), (33, -15), (15, -32), (30, -31)]):
        granary(f"greniers_{i}", x, z)
    hut("greniers_garde", 20, -16, (24, -24), 4.4)
    for i, (x, z) in enumerate([(33, 14), (15, 32), (31, 27)]):
        hut(f"marche_{i}", x, z, (22, 21))
    # Marché : les étals se font face autour d'une allée.
    for i, (x, z, yaw, what) in enumerate([(18.5, 17.5, 0, "grains"), (25.5, 17.5, 0, "tissus"), (18.5, 26.5, 180, "tissus"), (25.5, 26.5, 180, "grains")]):
        out.append({"id": f"etal_{i}", "type": f"etal_{what}", "position": [x, 0, z], "yaw_deg": yaw, "taille": [3.9, 3.0, 3.2]})
    out.append({"id": "four_potieres", "type": "four_vent", "position": [-25, 0, 15], "yaw_deg": 40, "taille": [2.8, 2.8, 2.4]})
    out.append({"id": "puits", "type": "puits_vent", "position": [-9, 0, 6], "yaw_deg": 20, "taille": [2.6, 2.6, 2.6]})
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
    b.append(bloc("bouche_caves", -26.6, -112, [2.4, 4, 3.4], "201814", solid=False))
    # Pont, tour de guet de Nafi, camp des déserteurs.
    pieces.append({"id": "pont", "type": "pont_vent", "position": [75.5, .47, 0], "yaw_deg": 0, "taille": [23.0, 3.6, .4], "absolu": True})
    pieces.append({"id": "tour_guet", "type": "tour_guet", "position": [108, 0, 13], "yaw_deg": -50, "taille": [3.8, 3.8, 13.0]})
    for i, (x, z, yaw) in enumerate([(92, -58, 20), (107, -59, -30), (109, -47, 80)]):
        pieces.append({"id": f"tente_{i}", "type": "tente", "position": [x, 0, z], "yaw_deg": yaw, "taille": [3.4, 4.0, 2.2]})
    # Repères : stèle du champ de bataille, pierre du sommet, bornes de lumière sur les routes.
    pieces.append({"id": "stele_roi", "type": "pierre_rois", "position": [-103, 0, 7], "yaw_deg": 70, "taille": [1.9, .9, 4.2]})
    pieces.append({"id": "pierre_vent", "type": "pierre_rois", "position": [-136, 0, -14], "yaw_deg": 80, "taille": [2.5, 1.2, 5.6]})
    for i, (x, z) in enumerate([(-6, 134), (-34, 105), (22, 91), (8, 60), (-60, 0), (-86, 24), (-99.5, -21), (-120, -38),
                                (58, 1), (92, 6), (118, -10), (108, -38), (-6, -57), (4, -82)]):
        pieces.append({"id": f"borne_{i}", "type": "lampe_vent", "position": [x, 0, z], "yaw_deg": 0, "taille": [.3, .3, 1.8]})
    for i, (x, z, w, h) in enumerate([(-58, 62, 5, 4), (46, 40, 4, 3), (-70, -70, 6, 5), (52, -64, 4, 4), (130, 40, 6, 6), (-40, 78, 5, 5)]):
        pieces.append({"id": f"rocher_{i}", "type": "chaos_roche", "position": [x, -.3, z], "yaw_deg": i * 37, "taille": [w * 1.3, w, h]})
    return pieces, b


def acacias(kind, slope, pieces, count=34):
    """Acacias semés dans l'herbe plate, en bosquets lâches, loin des chemins, des pièces et entre eux."""
    rng, out = np.random.default_rng(12), []
    taken = [(p["position"][0], p["position"][2], max(p["taille"][:2]) / 2 + 3.5) for p in pieces if p["type"] != "enceinte_vent"]
    for _ in range(6000):
        x, z = rng.uniform(-136, 136), rng.uniform(-136, 120)
        if len(out) == count:
            break
        if math.hypot(x, z) < 47 or math.sin(x * .045 + 1) + math.cos(z * .05) < .1:
            continue
        j, i = round(z + 150), round(x + 150)
        around = kind[j - 3:j + 4, i - 3:i + 4]
        if (around != HERBE).any() or slope[j, i] > .3 or any(math.hypot(x - a, z - b) < r for a, b, r in taken):
            continue
        w = rng.uniform(5.5, 8.5)
        taken.append((x, z, 6.5))
        out.append({"id": f"acacia_{len(out)}", "type": "acacia", "position": [round(x, 1), -.1, round(z, 1)], "yaw_deg": int(rng.integers(360)), "taille": [round(w, 1), round(w, 1), 7.0]})
    return out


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
    huts += pieces + acacias(kind, slope, huts + pieces)
    # L'air est plus clair que dans un petit lieu : du col, on doit lire le Grand Grenier à 260 m.
    climat = json.loads(json.dumps({**base["climat"], "moment": "soir"}))
    climat["etalonnage"]["soir"]["brouillard"]["densite"] = 0.0016
    trees = [(0, -1, 11), (-46, 48, 7), (50, 48, 6)]
    place = {
        "_doc": "Région continue des Hautes Savanes, en volumes gris (tools/region/savanes.py) : essai des distances, des chemins et des combats avant le décor. Hors de l'histoire. Valeurs [D].",
        "id": "savanes_region", "nom": "Les Hautes Savanes", "contexte": "Essai de région", "plein_air": True,
        "climat": climat, "lointain": {"origine": [0, 0], "altitude": 0, "cap_deg": 0, "reperes": False},
        "size": {"width": SIZE, "depth": SIZE, "height": 60.0}, "spawn": {"position": [0, 24, 141], "yaw": 0.0},
        "palette": base["palette"], "surfaces": base["surfaces"], "region": "savanes_region", "faune": False,
        "props": [{"id": f"arbre_{i}", "model": "res://assets/decor/prologue/fromager.glb", "position": [x, -.2, z], "yaw_deg": i * 47,
                   "height": t, "collider": "cylinder", "collider_scale": .2, "tint": "c8b070"} for i, (x, z, t) in enumerate(trees)],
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


main()
