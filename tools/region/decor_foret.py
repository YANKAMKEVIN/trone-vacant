"""Décor de la Forêt des Racines : pièces modelées posées (`batisses`), semées (`semis_region`) et collisions cachées (`blocs`). Lu par [foret.py]."""
import math
import os
import sys

import numpy as np
from scipy.ndimage import distance_transform_edt

sys.path.append(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../blender"))
import contreforts  # noqa: E402
from forme import curve  # noqa: E402

CASES = [(-14, 13, 1.0), (-25, 6, 1.1), (-13, -17, .95), (14, 14, 1.0), (25, 9, 1.15), (-7, 27, .9), (12, 28, 1.0), (24, -12, 1.05), (13, -21, .9), (-27, -10, 1.0)]
CABOSSES = [(-20, 20), (20, 21), (19, -3), (-31, -4), (10, -29), (31, -3), (-3, 21)]
# Arbres nommés : pièce, x, z, taille.
NOMMES = {"conseil": ("arbre_conseil", 0, -4, 1.0), "vieux_fromager": ("vieux_fromager", 113, 81, 1.0), "arche_ekok": ("fromager_b", -26, -24, 1.0),
          "ekok_ouest": ("fromager", -36, 17, .95), "ekok_est": ("fromager_b", 34, -21, 1.05), "camp": ("fromager_c", 127, -39, 1.15),
          "bois_0": ("fromager_c", -56, -129, 1.2), "bois_1": ("fromager", -73, -117, 1.2), "bois_2": ("fromager_b", -67, -97, 1.2),
          "bois_3": ("fromager", -40, -125, 1.1), "lisiere_0": ("fromager_c", 33, 125, 1.2), "sommet": ("fromager_c", 13, -115, 1.1)}


# Sous-bois semé en petites cases : la version légère prend le relais à quelques pas, jusqu'à cette distance (m).
SOUS_BOIS = {"fougere": 40, "taro": 42, "jeune_arbre": 70, "racine_terre": 55, "champignons": 34}


def piece(name, kind, x, z, k_or_size, yaw=0.0, y=0.0, **more):
    return {"id": name, "type": kind, "position": [round(x, 2), round(y, 2), round(z, 2)], "yaw_deg": round(yaw, 1), "taille": [round(k_or_size, 2)] * 2 + [1], **more}


def toward(x, z, tx, tz):
    """Lacet qui tourne la face (+z) vers (tx, tz)."""
    return math.degrees(math.atan2(tx - x, tz - z))


def placed(pont):
    out = [piece(f"case_{i}", "case_racine", x, z, 5.5 * k, toward(x, z, 0, 2)) for i, (x, z, k) in enumerate(CASES)]
    out += [piece(f"cabosse_{i}", "grenier_cabosse", x, z, 3.0, 50 * i) for i, (x, z) in enumerate(CABOSSES)]
    for a, b in (("conseil", "arche_ekok"), ("conseil", "ekok_est"), ("arche_ekok", "ekok_ouest")):
        (ka, ax, az, _), (_, bx, bz, _) = NOMMES[a], NOMMES[b]
        far, ux, uz = math.hypot(bx - ax, bz - az), bx - ax, bz - az
        ux, uz, near = ux / far, uz / far, 4.2 if ka == "arbre_conseil" else 1.0
        span = far - near - 1.0
        out.append(piece(f"passerelle_{a}_{b}", "passerelle", ax + ux * (near + span / 2), az + uz * (near + span / 2), span,
                         math.degrees(math.atan2(-uz, ux)), 8.15, absolu=True))
    out += [piece(f"abri_{i}", "abri_feuilles", x, z, 3.6, yaw) for i, (x, z, yaw) in enumerate([(107, -37, 30), (125, -23, -60), (112, -17, 150), (104.5, -28, 90)])]
    out += [piece(f"arche_{n}", "arche_racine", x, z, 5.0, yaw) for n, x, z, yaw in
            (("ekok", -20, -30, 32), ("fromager", 101, 77, 170), ("sommet", 2, -109, 0), ("ravin", -118, -41, 0))]
    out.append(piece("barrage", "barrage", -135.5, -18.5, 16, 102, -3.2, absolu=True))
    out.append(piece("pont_racines", "pont_racines", pont[0], pont[1], pont[2], 0, pont[3] + .03, absolu=True))
    out.append(piece("tour_calao", "perchoir_calao", 47.5, -45.5, 2.4))
    for i in range(6):
        a = math.tau * i / 6 + .4
        out.append(piece(f"gardien_{i}", "gardien_sacre", -56 + 9.3 * math.cos(a), -111 + 9.3 * math.sin(a), .9, toward(math.cos(a), math.sin(a), 0, 0)))
    out.append(piece("autel", "gardien_sacre", 91.2, 79, 1.1, toward(91.2, 79, 96, 70)))
    rng = np.random.default_rng(4)
    for i in range(14):
        a, r = math.tau * i / 14 + rng.uniform(-.12, .12), rng.uniform(10, 15.5)
        out.append(piece(f"souche_{i}", "souche_brulee", -82 + r * math.cos(a), 104 + r * math.sin(a), rng.uniform(1.5, 2.8), rng.uniform(0, 360)))
    return out


def lamps(routes, free):
    """Une calebasse tous les 15 m, tantôt à gauche tantôt à droite, la crosse penchée sur le chemin."""
    out = []
    for name in ("lisiere", "couvert", "montee", "ravin", "fromager", "bois", "clairiere"):
        width, pts = routes[name]
        c = curve(pts)[:, :2]
        for n, i in enumerate(range(16, len(c) - 8, 32 if name == "ravin" else 30)):
            t = c[min(i + 2, len(c) - 1)] - c[i - 2]
            t = t / np.hypot(*t) * (1 if n % 2 else -1)
            x, z = c[i][0] - t[1] * (width * .5 + 1.1), c[i][1] + t[0] * (width * .5 + 1.1)
            if free(x, z, .3, on_path=True):
                # La crosse de la pièce part vers +x.
                out.append(piece(f"lampe_{name}_{n}", "lampe_calebasse", x, z, .3, math.degrees(math.atan2(-(c[i][1] - z), c[i][0] - x))))
    for i, (x, z) in enumerate([(-8, 9), (9, 9), (-10, -9), (11, -10), (4, 40), (-31, 3), (34, 0), (-5, -31), (108, -20), (121, -37), (108, 62), (99, 62)]):
        out.append(piece(f"lampe_place_{i}", "lampe_calebasse", x, z, .3, 70 * i))
    return out


def hidden(name, x, z, w, d, h, yaw, y=-.3):
    return {"id": name, "position": [round(x, 2), y, round(z, 2)], "yaw_deg": round(yaw, 1), "taille": [round(w, 2), round(d, 2), h], "solide": True, "cache": True}


def forest(kind, slope, chemin, lit, keep_out, count=190):
    """Les arbres : (pièce, x, z, lacet, taille), et leurs collisions. Un contrefort ne coupe jamais un chemin."""
    away = distance_transform_edt(kind != chemin)
    wet = distance_transform_edt(kind != lit)
    rng, trees, blocs = np.random.default_rng(8), [], []
    cell = lambda x, z: (int(round(z + 150)), int(round(x + 150)))

    def boxes(piece_, x, z, turn, k):
        return [(x + bx, z + bz, w, d, yaw) for bx, bz, w, d, yaw in contreforts.boites(piece_, k, turn)]

    def fits(bs):
        for bx, bz, w, _, yaw in bs:
            for t in (-.5, 0, .5):
                q = math.radians(yaw)
                j, i = cell(bx + t * w * math.cos(q), bz - t * w * math.sin(q))
                if not (3 <= j < 298 and 3 <= i < 298) or away[j, i] < 1.5 or wet[j, i] < 1.5:
                    return False
        return True

    for name, (piece_, x, z, k) in NOMMES.items():
        turn = max((rng.uniform(0, math.tau) for _ in range(40)), key=lambda q: fits(boxes(piece_, x, z, q, k))) if name != "conseil" else 0.0
        trees.append((piece_, x, z, turn, k))
    for _ in range(60000):
        if len(trees) >= count:
            break
        x, z = rng.uniform(-144, 144, 2)
        j, i = cell(x, z)
        piece_, k, turn = ("fromager", "fromager_b", "fromager_c")[rng.integers(3)], rng.uniform(.75, 1.3), rng.uniform(0, math.tau)
        if slope[j, i] > .8 or any(math.hypot(x - a, z - b) < r + 3 for a, b, r in keep_out) or any(math.hypot(x - q[1], z - q[2]) < 9.5 * (k + q[4]) / 2 + (8 if q[0] == "vieux_fromager" else 0) for q in trees):
            continue
        if fits(boxes(piece_, x, z, turn, k)):
            trees.append((piece_, x, z, turn, k))
    for n, (piece_, x, z, turn, k) in enumerate(trees):
        for b, (bx, bz, w, d, yaw) in enumerate(boxes(piece_, x, z, turn, k)):
            blocs.append(hidden(f"arbre_{n}_{b}", bx, bz, w, d, 9 if b == 0 else round(1.5 + k, 1), yaw))
    return trees, blocs, away, wet


# Scènes jouées sur un chemin : aucune grande feuille entre l'objectif et les acteurs (x, z, rayon).
SCENES = [(0, 38, 4.5)]


def scatter(trees, away, wet, slope, solid):
    """Semis : la futaie, et un sous-bois serré le long des chemins, clair au cœur de la forêt."""
    rng = np.random.default_rng(21)
    sows, blocs = [], []
    for piece_ in sorted({t[0] for t in trees}):
        far = 230 if piece_ in ("vieux_fromager", "arbre_conseil") else 155
        sows.append({"piece": piece_, "portee": 60 if far > 200 else 26, "loin": far, "case": 30 if far < 200 else 60,
                     "points": [[round(x, 1), round(z, 1), round(math.degrees(turn) % 360), round(k, 2)] for p, x, z, turn, k in trees if p == piece_]})
    trunks = np.array([(x, z, 2.2 * k * (2.6 if p == "vieux_fromager" else 1)) for p, x, z, _, k in trees])
    # pièce, nombre, distance au chemin (mini, portée), tailles, portée de vue, ombre, rayon de collision
    for piece_, count, near, reach, lo, hi, view, shade, body in (
            ("fougere", 4300, 1.4, 15, .6, 1.35, 6, False, 0), ("taro", 1500, 1.7, 13, .7, 1.4, 10, False, 0), ("jeune_arbre", 420, 3.5, 40, .7, 1.35, 14, True, 0),
            ("champignons", 260, 1.2, 9, .8, 1.5, 8, False, 0), ("rocher_mousse", 80, 2.4, 22, .5, 1.5, 75, True, 1.0),
            ("racine_terre", 80, 2.8, 12, .7, 1.2, 14, True, 0), ("tronc_couche", 26, 4.2, 14, .8, 1.15, 75, True, 3.0)):
        points = []
        for _ in range(count * 40):
            if len(points) >= count:
                break
            x, z = rng.uniform(-146, 146, 2)
            j, i = int(round(z + 150)), int(round(x + 150))
            d = away[j, i]
            if d < near or rng.random() > math.exp(-(d - near) / reach) or wet[j, i] < 1 or slope[j, i] > (.9 if piece_ == "fougere" else .5):
                continue
            k = rng.uniform(lo, hi)
            if (np.hypot(trunks[:, 0] - x, trunks[:, 1] - z) < trunks[:, 2] * .55 + body).any() or any(math.hypot(x - a, z - b) < r + body for a, b, r in solid):
                continue
            yaw = rng.uniform(0, 360)
            points.append([round(x, 1), round(z, 1), round(yaw), round(k, 2)])
            if piece_ == "rocher_mousse":
                blocs.append(hidden(f"rocher_{len(points)}", x, z, 1.8 * k, 1.6 * k, round(1.1 * k + .3, 2), yaw))
            elif piece_ == "tronc_couche":
                blocs.append(hidden(f"couche_{len(points)}", x, z, 5.8 * k, 1.0 * k, round(.95 * k + .3, 2), yaw))
        if piece_ in ("taro", "jeune_arbre"):  # retiré après le tirage : le reste du semis ne bouge pas
            points = [q for q in points if not any(math.hypot(q[0] - a, q[1] - b) < r for a, b, r in SCENES)]
        sows.append({"piece": piece_, "portee": view, "points": points, **({} if shade else {"ombre": False}), **({"loin": SOUS_BOIS[piece_], "case": 24} if piece_ in SOUS_BOIS else {})})
    return sows, blocs
