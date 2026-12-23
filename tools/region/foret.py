#!/usr/bin/env python3
"""Région de la Forêt des Racines (chapitre 8), en volumes gris : écrit le relief, le lieu et le parcours du bot.

    python3 tools/region/foret.py [apercu.png]

Mêmes fichiers et même repère que [savanes.py] : x vers l'est, z vers le sud. Les dix petits lieux gardent leurs
directions : la lisière au sud, le couvert et le camp à l'est, le Ravin rouge à l'ouest, la montée au nord. L'eau
va de la source barrée (ouest) au gué d'Ekok, à sec tant que le barrage tient. Valeurs [D]."""
import base64
import json
import math
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from forme import N, SIZE, X, Z, curve, near, noise, step  # noqa: E402
from sol import Soil  # noqa: E402

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../..")
HERBE, CHEMIN, ROCHE, CHAMP, LIT = range(5)
WALK = 5.0  # m/s : Sika court sans se lancer (réglage `sprint` réservé à Kamé)

# --- chemins : (x, z, hauteur), largeur ------------------------------------------------------
ROUTES = {
    "lisiere": (3.4, [(0, 142, 9), (6, 128, 8), (20, 114, 6.6), (18, 98, 5.4), (2, 86, 4.4), (-10, 72, 3.4), (-4, 58, 2.4), (0, 44, 2)]),
    "couvert": (2.8, [(36, 4, 2), (50, 0, 2.6), (64, 8, 3.2), (78, 2, 2.6), (90, -8, 1), (102, -18, -1), (114, -26, -2.5)]),
    "fromager": (2.4, [(64, 8, 3.2), (72, 24, 4), (84, 38, 5), (95, 52, 5.5), (102, 66, 5.5)]),
    "ravin": (3.0, [(-36, 4, 2), (-50, -2, 2.4), (-62, 2, .5), (-74, 6, -2.4), (-88, -2, -3.4), (-102, -16, -3), (-116, -28, -2.4), (-126, -34, -2.2)]),
    "gue": (2.0, [(-16, 34, 2), (-28, 42, .2), (-40, 48, -2.6), (-52, 54, -1), (-66, 66, 2.4), (-76, 84, 4.6), (-80, 102, 5.4)]),
    "montee": (3.2, [(0, -30, 2), (4, -44, 3.4), (-6, -56, 6), (-14, -68, 8.6), (-4, -80, 11), (8, -90, 13), (2, -102, 14)]),
    "bois": (2.4, [(2, -102, 14), (-16, -108, 13.6), (-34, -106, 12.6), (-52, -110, 12)]),
    "clairiere": (2.4, [(2, -102, 14), (20, -110, 13.6), (38, -108, 13), (56, -112, 12.4)]),
    # Boucles : chaque bout du monde a une autre sortie, souvent plus belle ou mieux gardée.
    "racines_nord": (1.8, [(114, -26, -2.5), (119, -42, -1.8), (120, -56, 1.6), (111, -70, 5), (94, -83, 8), (76, -98, 11), (56, -112, 12.4)]),
    "falaise_rouge": (1.8, [(-126, -34, -2.2), (-134, -54, 2), (-124, -74, 6), (-104, -90, 9), (-78, -102, 11), (-52, -110, 12)]),
    "pied_fromager": (1.8, [(102, 66, 5.5), (92, 84, 6), (70, 98, 6.4), (44, 104, 6.6), (18, 98, 5.4)]),
    "brulis": (1.8, [(-80, 102, 5.4), (-64, 114, 6.6), (-58, 115, 6.6), (-35, 115, 6.6), (-26, 117, 7), (-10, 124, 8), (6, 128, 8)]),
}
# Paliers plats : centre, rayon, hauteur. Tout combat et toute scène se tient sur un palier.
PALIERS = {
    "arrivee": (0, 141, 6, 9), "singes": (19, 106, 7, 6), "fourmis": (-8, 72, 7, 3.4), "yande": (62, 7, 7, 3.2), "traqueurs": (90, -8, 7, 1),
    "camp": (116, -28, 11, -2.5), "serpents": (86, 40, 7, 5), "fromager": (102, 68, 11, 5.5), "ravin_poste": (-86, -1, 7, -3.4),
    "barrage": (-124, -33, 8, -2.3), "montee_bas": (-6, -56, 7, 6), "montee_haut": (6, -88, 7, 12.6), "sommet": (2, -102, 5, 14),
    "bois_sacre": (-56, -111, 12, 12), "reddition": (60, -113, 12, 12.4), "brulee": (-82, 104, 13, 5.4), "calao": (44, -40, 7, 4),
}
# La rivière : retenue derrière le barrage, puis son lit presque vide jusqu'au gué et au sud-ouest.
RIVIERE = [(-149, -12, 3.0), (-141, -16, 2.6), (-132, -19, -2.8), (-116, -14, -3.8), (-102, -1, -4.3), (-86, 13, -4.7), (-64, 28, -4.9),
           (-42, 46, -5.0), (-34, 66, -5.2), (-42, 88, -5.4), (-46, 112, -5.6), (-44, 149, -5.8)]
# Géants : (x, z, rayon du pied, hauteur). Les premiers sont nommés par l'histoire.
GEANTS = [("conseil", 0, -4, 3.4, 30), ("vieux_fromager", 112, 80, 7.5, 58), ("arche_ekok", -26, -24, 3, 28), ("camp", 126, -38, 4, 34),
          ("bois_0", -56, -128, 4.5, 40), ("bois_1", -72, -116, 4, 38), ("bois_2", -66, -98, 4, 36), ("bois_3", -40, -124, 4, 38),
          ("lisiere", 32, 124, 4.5, 40), ("sommet", 12, -114, 4, 36)]


PONT = (-46.5, 115, 24.0, 6.6)  # le pont de racines du sud : x, z, longueur, hauteur du tablier


def relief():
    wobble = 6 * noise(30, 13)
    h = 2.4 + 1.6 * noise(46, 11) + .7 * noise(17, 12) + .25 * noise(7, 14)
    h += 12.5 * step(-34, -104, Z + wobble) * (1 - .15 * step(90, 150, np.abs(X)))           # la montée, au nord
    h += 5.5 * step(60, 140, Z + wobble)                                                      # la lisière, au sud
    h += 9.5 * step(-54, -78, X + wobble) * step(74, 34, Z) * step(-96, -52, Z)               # les murs du Ravin rouge
    h += 3.0 * step(44, 70, X + wobble) * step(-30, 10, Z)                                    # la butte du vieux fromager
    r = np.hypot(X, Z - 4)
    h = np.where(r < 60, h * step(38, 60, r) + 2 * (1 - step(38, 60, r)), h)                  # la clairière d'Ekok
    dist, high = near(curve(RIVIERE))
    bank = 1 - step(2.6, 8.5 + 1.5 * noise(9, 15), dist)
    h = h * (1 - bank) + np.minimum(high, h) * bank
    edge = np.minimum(150 - np.abs(X), 150 - np.abs(Z)) + 5 * noise(19, 16) + 2 * noise(8, 17)
    bed = 1 - step(6, 14, dist)
    h += 11 * (1 - step(3, 14, edge)) * (1 - step(120, 138, Z) * (np.abs(X) < 16)) * (1 - bed)  # le bord du monde : un talus boisé
    kind = np.full(X.shape, HERBE)
    span = (np.abs(X - PONT[0]) < PONT[2] / 2 - 1.5) & (np.abs(Z - PONT[1]) < 9)
    for name, (width, pts) in ROUTES.items():
        d, y = near(curve(pts))
        if name == "brulis":
            d = np.where(span, 99, d)
        blend = 1 - step(width * .6, width * .6 + 4.5, d)
        h = h * (1 - blend) + y * blend
        kind = np.where(d < width * .55, CHEMIN, kind)
    for x, z, size, y in PALIERS.values():
        d = np.hypot(X - x, Z - z)
        blend = 1 - step(size, size + 4.5, d)
        h = h * (1 - blend) + y * blend
        kind = np.where(d < size * .92, CHEMIN, kind)
    # Les berges restent sous le tablier : un rebord de 10 cm arrête le héros.
    h = np.where((np.abs(X - PONT[0]) < PONT[2] / 2 + 1) & (np.abs(Z - PONT[1]) < 4), np.minimum(h, PONT[3]), h)
    gy, gx = np.gradient(h)
    slope = np.hypot(gx, gy)
    kind = np.where((slope > .75) & (kind != CHEMIN), ROCHE, kind)
    kind = np.where((dist < 3.2) & (kind == HERBE), LIT, kind)
    return h, kind, slope


def bloc(name, x, z, size, color="9a948c", yaw=0, y=0.0, **more):
    return {"id": name, "position": [round(x, 2), y, round(z, 2)], "yaw_deg": yaw, "taille": size, "couleur": color, "solide": True, **more}


def village():
    """Ekok : la clairière, l'arbre du conseil au milieu, trois quartiers entre les racines, un étage de passerelles."""
    out = []
    homes = [(-14, 13), (-25, 6), (-13, -17), (14, 14), (25, 9), (-7, 27), (12, 28), (24, -12), (13, -21), (-27, -10)]
    for i, (x, z) in enumerate(homes):
        yaw = round(math.degrees(math.atan2(-x, 2 - z)))
        out.append(bloc(f"case_{i}", x, z, [5.6, 5.6, 2.7], "a5502f", yaw))
        out.append(bloc(f"toit_{i}", x, z, [7.4, 7.4, 1.6], "8a8a3c", yaw + 45, 2.7, solide=False))
    for i, (x, z) in enumerate([(-20, 20), (20, 21), (19, -3), (-18, -4), (4, -24), (30, -2)]):
        out.append(bloc(f"cabosse_{i}", x, z, [2.2, 2.2, 3.0], "6b5236", 0, 4.4, solide=False))
    for i, (ax, az, bx, bz) in enumerate([(0, -4, -26, -24), (-26, -24, -31, 10), (0, -4, 30, -18)]):
        long = math.hypot(bx - ax, bz - az)
        out.append(bloc(f"passerelle_{i}", (ax + bx) / 2, (az + bz) / 2, [1.4, long, .3], "7a5a3c", round(math.degrees(math.atan2(bx - ax, bz - az)), 1), 6.2, solide=False))
    return out


def outside():
    out = []
    for i, (x, z, yaw) in enumerate([(108, -36, 30), (124, -24, -60), (112, -18, 150), (104, -28, 90)]):
        out.append(bloc(f"abri_{i}", x, z, [3.6, 3.0, 2.2], "5f6a34", yaw))
    out.append(bloc("barrage", -135.5, -18.5, [2.4, 16, 6.4], "7d6a58", 12, -3.2, absolu=True))
    for i, (x, z, yaw) in enumerate([(-28, -18, 30), (104, 77.5, -20), (2, -108, 0), (-118, -40, 60)]):  # Racines-chemins
        out.append(bloc(f"arche_{i}", x, z, [3.6, .8, 4.0], "3fc4b4", yaw))
    out.append(bloc("pont_racines", PONT[0], PONT[1], [PONT[2], 3.0, .4], "7a5a3c", 0, PONT[3] - .37, absolu=True))
    out.append(bloc("tour_calao", 48, -46, [2.4, 2.4, 9.0], "6b5236"))
    for i in range(12):
        a = math.tau * i / 12
        out.append(bloc(f"cendre_{i}", -82 + 11.5 * math.cos(a), 104 + 11.5 * math.sin(a), [.7, .7, 1.4 + (i * 7 % 5) * .6], "2c2522"))
    return out


def giants(kind, slope):
    """La futaie : fromagers géants loin des chemins ; collision au tronc, contreforts hauts comme des cases."""
    rng, out = np.random.default_rng(8), []
    taken = [(x, z, r + 5) for _, x, z, r, _ in GEANTS] + [(x, z, r + 2) for x, z, r, _ in PALIERS.values()] + [(0, 4, 40)]
    spots = list(GEANTS)
    for _ in range(20000):
        if len(spots) >= 128:
            break
        x, z = rng.uniform(-143, 143, 2)
        j, i = round(z + 150), round(x + 150)
        r = rng.uniform(1.6, 3.4)
        w = int(math.ceil(r)) + 1
        near_ = kind[max(j - w, 0):j + w + 1, max(i - w, 0):i + w + 1]
        if (near_ == CHEMIN).any() or (near_ == LIT).any() or slope[j, i] > .8 or any(math.hypot(x - a, z - b) < q + r for a, b, q in taken):
            continue
        taken.append((x, z, r + 6.5))
        spots.append((f"g{len(spots)}", x, z, r, rng.uniform(22, 36)))
    for name, x, z, r, tall in spots:
        yaw = int(rng.integers(90))
        out.append(bloc(f"tronc_{name}", x, z, [round(r * 1.1, 1), round(r * 1.1, 1), round(tall, 1)], "6a5846", yaw, -.5))
        for k in range(2):
            out.append(bloc(f"racine_{name}_{k}", x, z, [round(r * 2.4, 1), round(r * .28, 1), round(r * 1.1, 1)], "6a5846", yaw + 25 + 90 * k, -.5))
        out.append(bloc(f"cime_{name}", x, z, [round(r * 4.2, 1), round(r * 4.2, 1), 3.0], "4d6a2c", yaw, round(tall - 2, 1), solide=False))
    return out, spots


FINDS = [("souche", 30, 112, 40), ("lisiere_ouest", -20, 70, 45), ("gue", -35, 52, "baume"), ("couvert", 52, 12, 35), ("camp", 124, -20, "baume"),
         ("racines_nord", 108, -72, 60), ("clairiere", 70, -118, 50), ("bois", -64, -104, "tonique"), ("falaise", -112, -84, 70), ("barrage", -130, -28, 60),
         ("ravin", -70, 10, 45), ("fromager", 94, 74, "tonique"), ("pied", 72, 101, 50), ("brulis", -34, 121, 40), ("montee", -20, -66, 45), ("calao", 38, -46, "baume")]


def blocked(steps, blocs):
    """Points du parcours trop près d'un volume solide ou d'une trouvaille : le robot s'y arrêterait dix minutes plus tard."""
    out, solid = [], [(q["id"], *q["position"][::2], q["taille"][0] / 2, q["taille"][1] / 2, math.radians(q["yaw_deg"])) for q in blocs
                      if q["solide"] and not q["id"].startswith("pont")]
    solid += [(f"trouvaille {k}", x, z, .4, .4, 0) for k, x, z, v in FINDS if not isinstance(v, int)]
    for (ax, az), (bx, bz) in zip(steps, steps[1:]):
        for t in np.linspace(0, 1, 9):
            x, z = ax + (bx - ax) * t, az + (bz - az) * t
            for name, cx, cz, w, d, a in solid:
                u, v = (x - cx) * math.cos(a) - (z - cz) * math.sin(a), (x - cx) * math.sin(a) + (z - cz) * math.cos(a)
                if abs(u) < w + .55 and abs(v) < d + .55:
                    out.append(f"{name} en ({x:.0f}, {z:.0f})")
    return sorted(set(out))


def main():
    h, kind, slope = relief()
    deci = np.clip(np.round(h * 100), -32768, 32767).astype("<i2")
    json.dump({"_doc": "Écrit par tools/region/foret.py. Une case par mètre, coin (-150, -150), x puis z : hauteurs en centimètres (int16) et matières "
                       "(uint8 : herbe, chemin, roche, champ, lit de rivière), en base64.", "id": "foret_region", "cote": N, "pas": 1.0,
               "hauteurs": base64.b64encode(deci.tobytes()).decode(), "matieres": base64.b64encode(kind.astype("u1").tobytes()).decode()},
              open(os.path.join(ROOT, "data/regions/foret_region.json"), "w"), ensure_ascii=False)
    trees, spots = giants(kind, slope)
    blocs = village() + outside() + trees
    s = Soil(SIZE)
    for width, pts in ROUTES.values():
        s.track([tuple(p[:2]) for p in curve(pts)[::4]], width * 1.15)
    for x, z, r, _ in PALIERS.values():
        s.yard(x, z, r * .72, .85)
    s.yard(0, 4, 15)
    for _, x, z, r, _ in spots:
        s.shade(x, z, r * 2.2, r * 2.2, 0, .5, 1.6)
    s.hollows(h, 1.0)
    s.save(os.path.join(ROOT, "assets/decor/foret/textures/foret_sol.png"))
    base = json.load(open(os.path.join(ROOT, "data/lieux/ekok.json")))
    place = {
        "_doc": "Région continue de la Forêt des Racines, en volumes gris (tools/region/foret.py) : essai des distances, des chemins et des combats avant le décor. Hors de l'histoire. Valeurs [D].",
        "id": "foret_region", "nom": "La Forêt des Racines", "contexte": "Le pays du couvert", "plein_air": True, "climat": base["climat"],
        "lointain": {"origine": [0, 0], "altitude": 0, "cap_deg": 0, "reperes": False},
        "size": {"width": SIZE, "depth": SIZE, "height": 60.0}, "spawn": {"position": [0, 9, 141], "yaw": 0.0},
        "palette": base["palette"], "surfaces": base["surfaces"], "region": "foret_region", "sol": "res://assets/decor/foret/textures/foret_sol.png",
        "props": [{"id": "foyer", "model": "res://assets/decor/chapitre1/foyer_pierre.glb", "position": [6, 0, 5], "yaw_deg": 0, "height": .5, "collider": "box"}],
        "trouvailles": [{"id": k, "position": [x, z], **({"cauris": v} if isinstance(v, int) else {"objet": v, "modele": "res://assets/decor/prologue/jarre.glb", "hauteur": .6, "yaw_deg": 20})} for k, x, z, v in FINDS],
        "batisses": [], "blocs": blocs, "hangings": [], "zones": [], "torches": [],
    }
    json.dump(place, open(os.path.join(ROOT, "data/lieux/foret_region.json"), "w"), ensure_ascii=False, indent=1)
    walk = lambda name, back=False: [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in curve(ROUTES[name][1])[::14]][::-1 if back else 1]
    ring = lambda *pts: [list(p) for p in pts]
    steps = (walk("lisiere") + ring((0, 34), (6, 16), (20, 4), (32, 3)) + walk("couvert") + walk("racines_nord") + walk("clairiere", True) + walk("bois")
             + walk("falaise_rouge", True) + walk("ravin", True) + ring((-34, 1), (-20, -1), (-9, 5), (-3, 15), (-13, 21), (-16, 32)) + walk("gue") + walk("brulis")
             + walk("lisiere")[1:4] + walk("pied_fromager", True) + walk("fromager", True) + walk("couvert", True)[-5:]
             + ring((32, 3), (20, 4), (9, 2), (7, -12), (2, -26)) + walk("montee"))
    json.dump({"_doc": "Écrit par tools/region/foret.py : le bot parcourt toute la Forêt des Racines en volumes gris, toutes les boucles, sans écran noir. Points en mètres (x, z).",
               "place": "foret_region", "waypoints": steps, "arrive_radius": 1.2, "run": True, "timeout_s": 900.0, "stuck_s": 5.0, "expect_flags": []},
              open(os.path.join(ROOT, "data/bot/foret_region.json"), "w"), ensure_ascii=False)
    for problem in blocked(steps, blocs):
        print("CHEMIN BARRÉ :", problem)
    for name, (_, pts) in ROUTES.items():
        c = curve(pts)
        run = np.hypot(*np.diff(c[:, :2], axis=0).T)
        y = h[np.round(c[:, 1] + 150).astype(int), np.round(c[:, 0] + 150).astype(int)]
        print(f"{name:14s} {run.sum():5.0f} m  {run.sum() / WALK:4.0f} s en courant  pente max {np.max(np.abs(y[6:] - y[:-6]) / 3.0):.2f}")
    print("hauteurs", h.min().round(1), h.max().round(1), "blocs", len(blocs), "géants", len(spots))
    if len(sys.argv) > 1:
        preview(sys.argv[1], h, kind, blocs)


def preview(path, h, kind, blocs):
    from PIL import Image, ImageDraw
    tones = np.array([[92, 122, 62], [196, 104, 66], [122, 66, 48], [196, 176, 70], [70, 140, 150]])
    gy, gx = np.gradient(h)
    im = Image.fromarray(np.clip(tones[kind] * np.clip(1 + .5 * gx - .5 * gy, .45, 1.5)[..., None], 0, 255).astype("u1")).resize((1204, 1204), Image.BILINEAR)
    d = ImageDraw.Draw(im)
    for q in blocs:
        if q["id"].startswith(("tronc", "racine")):
            continue
        x, z = (q["position"][0] + 150) * 4, (q["position"][2] + 150) * 4
        w, l, a = q["taille"][0] * 2, q["taille"][1] * 2, -math.radians(q["yaw_deg"])
        if q["id"].startswith("cime"):
            d.ellipse((x - w, z - w, x + w, z + w), fill="#3f5c28", outline="#2a3f1a")
            continue
        d.polygon([(x + u * math.cos(a) - v * math.sin(a), z + u * math.sin(a) + v * math.cos(a)) for u, v in ((-w, -l), (w, -l), (w, l), (-w, l))], fill="#" + q["couleur"])
    im.save(path)


if __name__ == "__main__":
    main()
