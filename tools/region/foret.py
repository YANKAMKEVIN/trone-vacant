#!/usr/bin/env python3
"""Région de la Forêt des Racines (chapitre 8), modelée dans Blender : écrit le relief, le lieu et le parcours du bot.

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
import decor_foret as decor  # noqa: E402
import eau_foret  # noqa: E402

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../..")
HERBE, CHEMIN, ROCHE, CHAMP, LIT = range(5)
WALK = 5.0  # m/s : Sika court sans se lancer (réglage `sprint` réservé à Kamé)

# --- chemins : (x, z, hauteur), largeur ------------------------------------------------------
ROUTES = {
    "lisiere": (3.4, [(0, 142, 9), (6, 128, 8), (20, 114, 6.6), (18, 98, 5.4), (2, 86, 4.4), (-10, 72, 3.4), (-4, 58, 2.4), (0, 44, 2)]),
    "couvert": (2.8, [(36, 4, 2), (50, 0, 2.6), (64, 8, 3.2), (78, 2, 2.6), (90, -8, 1), (102, -18, -1), (114, -26, -2.5)]),
    "fromager": (2.4, [(64, 8, 3.2), (72, 24, 4), (84, 38, 5), (95, 52, 5.5), (102, 66, 5.5)]),
    "ravin": (3.0, [(-36, 4, 2), (-50, -2, 2.4), (-62, 2, .5), (-74, 6, -2.4), (-88, -2, -3.4), (-102, -16, -3), (-116, -28, -2.4), (-126, -34, -2.2)]),
    "gue": (2.0, [(-16, 34, 2), (-26, 40, .2), (-34, 45, -3), (-40, 48, -4.5), (-46, 51, -3.4), (-54, 56, -.6), (-66, 66, 2.4), (-76, 84, 4.6), (-80, 102, 5.4)]),
    "calao": (1.8, [(20, -25, 2), (30, -30, 2.8), (40, -38, 4)]),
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
    "barrage": (-124, -33, 8, -2.3), "pied_barrage": (-127, -23, 5, -2.5), "montee_bas": (-6, -56, 7, 6), "montee_haut": (6, -88, 7, 12.6), "sommet": (2, -102, 5, 14),
    "bois_sacre": (-56, -111, 12, 12), "reddition": (60, -113, 12, 12.4), "brulee": (-82, 104, 13, 5.4), "calao": (44, -40, 7, 4),
}
# La rivière : retenue derrière le barrage, puis son lit presque vide jusqu'au gué et au sud-ouest.
RIVIERE = [(-149, -12, 1.2), (-141, -16, .8), (-132, -19, -2.8), (-116, -14, -3.8), (-102, -1, -4.3), (-86, 13, -4.7), (-64, 28, -4.9),
           (-42, 46, -5.0), (-34, 66, -5.2), (-42, 88, -5.4), (-46, 112, -5.6), (-44, 149, -5.8)]
PONT = (-46.5, 115, 24.0, 6.6)  # le pont de racines du sud : x, z, longueur, hauteur du tablier


def water():
    """Lignes d'eau ([RegionWater] montre l'une ou l'autre) : la retenue et un filet, puis la rivière rendue."""
    bed = curve(RIVIERE)
    line = lambda up, start, gap: [[round(float(x), 1), round(float(z), 1), round(float(y + up), 2)] for x, z, y in bed[start::gap]]
    below = int(np.argmax(bed[:, 0] > -133))
    red = {"couleur": "b07a58", "fond": "5a2f20"}
    return {"nappes": [{"id": "retenue", "centre": [-144, -14.5], "taille": [17, 15], "y": 2.7, "yaw_deg": 12, **red}],
            "ruisseaux": [{"id": "filet", "points": line(.10, below, 6), "largeur": 1.1, "vitesse": .4, "ecume": .1, **red},
                          {"id": "riviere", "points": line(.95, 0, 6), "largeur": 9.5, "vitesse": 1.7, "ecume": .55, **red}]}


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


FINDS = [("souche", 30, 112, 40), ("lisiere_ouest", -20, 70, 45), ("gue", -35, 52, "baume"), ("couvert", 52, 12, 35), ("camp", 124, -20, "baume"),
         ("racines_nord", 108, -72, 60), ("clairiere", 70, -118, 50), ("bois", -64, -104, "tonique"), ("falaise", -112, -84, 70), ("barrage", -130, -28, 60),
         ("ravin", -70, 10, 45), ("fromager", 88, 64, "tonique"), ("pied", 72, 101, 50), ("brulis", -34, 121, 40), ("montee", -20, -66, 45), ("calao", 38, -46, "baume")]


LUEURS = {"moments": {"matin": .3, "jour": .12, "soir": .7, "nuit": 1.0}, "couleur": "ffad5c", "maisons": [f"case_{i}" for i in range(10)],
          "taches": [[0, 3, 7, "28c8b8"], [6, 5, 5, "ff9a40"], [-19, -28, 4, "28c8b8"], [101, 75, 5, "28c8b8"], [2, -107, 4, "28c8b8"], [-118, -39, 4, "28c8b8"], [114, -27, 5, "ff9a40"]]}

# Lumière [D] : le dossier veut des taches dorées sous la canopée, et des soirs d'ambre.
LUMIERE = {
    "matin": {"energie": 1.7, "elevation": 24, "azimut": 120, "soleil": "#FFE0A8", "ambiance": "#6E8A74", "brouillard": {"densite": .0105, "couleur": "#AEB98E"},
              "brume_altitude": 0, "brume_basse": .05, "contre_jour": {"couleur": "#9FC4D8", "energie": .25}, "meteo_masquee": ["vapeur"]},
    "jour": {"energie": 1.55, "elevation": 56, "azimut": 215, "soleil": "#FFE2AC", "ambiance": "#5B7560", "saturation": .94, "contraste": 1.1,
             "brouillard": {"densite": .0085, "couleur": "#8F9A62"}, "brume_altitude": -3.0, "brume_basse": .04, "contre_jour": {"couleur": "#9CC8C0", "energie": .3},
             "meteo_visuelle": ["poussiere_doree"], "meteo_masquee": ["pluie_canopee", "vapeur"]},
    "soir": {"energie": 1.7, "elevation": 14, "azimut": 215, "soleil": "#FFB766", "ambiance": "#5A6668", "brouillard": {"densite": .0095, "couleur": "#B08A52"},
             "brume_altitude": 0, "brume_basse": .08, "contre_jour": {"couleur": "#7FA0C8", "energie": .3}, "meteo_visuelle": ["lucioles"], "meteo_masquee": ["vapeur"]},
    "nuit": {"energie": 1.15, "elevation": 44, "azimut": 200, "soleil": "#86B4D8", "ambiance": "#5E93A0", "brouillard": {"densite": .011, "couleur": "#24454C"},
             "brume_altitude": -1, "brume_basse": .05, "contre_jour": {"couleur": "#5FA8B8", "energie": .3}, "meteo_visuelle": ["lucioles"], "meteo_masquee": ["vapeur"]},
}


OUVRAGES = [(-18.8, 13.6, 3), (20, 14, 3.4), (18.6, 18.8, 2.6), (-21.6, -6.2, 2.4), (8, 6, 3), (120, -22, 2.4), (115.4, -34.4, 2.4)]


def shafts(h, trees):
    """Rais du jour : une lame dorée tous les 45 m de chemin, là où aucune cime ne la couperait, dans l'axe du soleil de midi."""
    out, sun = [], (math.sin(math.radians(215)) * -.62, -1.0, math.cos(math.radians(215)) * .62)
    for name in ("lisiere", "couvert", "montee", "fromager", "bois", "clairiere"):
        for x, z, _ in curve(ROUTES[name][1])[20::44]:
            y = h[int(round(z + 150)), int(round(x + 150))]
            out.append({"id": f"rai_{len(out)}", "from": [round(float(x - sun[0] * 13), 1), round(float(y + 13), 1), round(float(z - sun[2] * 13), 1)],
                        "direction": [round(sun[0], 2), sun[1], round(sun[2], 2)], "size": [2.6 + len(out) % 3, 1.6], "length": 16, "color": "ffd98a", "intensity": .05, "dust": 0, "portee": 55, "moments": ["matin", "jour", "soir"]})
    return out


def blocked(steps, blocs, pieces):
    """Points du parcours trop près d'un volume solide ou d'une trouvaille : le robot s'y arrêterait dix minutes plus tard."""
    out, solid = [], [(q["id"], *q["position"][::2], q["taille"][0] / 2, q["taille"][1] / 2, math.radians(q["yaw_deg"])) for q in blocs]
    foot = {"case_racine": 1.05, "grenier_cabosse": .75, "gardien_sacre": 1.2, "souche_brulee": 1.0, "tour": 1, "perchoir_calao": .9, "abri_feuilles": 1.0, "lampe_calebasse": 1.0}
    solid += [(q["id"], *q["position"][::2], *[q["taille"][0] / 2 * foot[q["type"]]] * 2, 0) for q in pieces if q["type"] in foot]
    solid += [(f"trouvaille {k}", x, z, .4, .4, 0) for k, x, z, v in FINDS if not isinstance(v, int)]
    for (ax, az), (bx, bz) in zip(steps, steps[1:]):
        for t in np.linspace(0, 1, 9):
            x, z = ax + (bx - ax) * t, az + (bz - az) * t
            for name, cx, cz, w, d, a in solid:
                u, v = (x - cx) * math.cos(a) - (z - cz) * math.sin(a), (x - cx) * math.sin(a) + (z - cz) * math.cos(a)
                if abs(u) < w + .5 and abs(v) < d + .5:
                    out.append(f"{name} en ({x:.0f}, {z:.0f})")
    return sorted(set(out))


def main():
    h, kind, slope = relief()
    deci = np.clip(np.round(h * 100), -32768, 32767).astype("<i2")
    json.dump({"_doc": "Écrit par tools/region/foret.py. Une case par mètre, coin (-150, -150), x puis z : hauteurs en centimètres (int16) et matières "
                       "(uint8 : herbe, chemin, roche, champ, lit de rivière), en base64.", "id": "foret_region", "cote": N, "pas": 1.0,
               "hauteurs": base64.b64encode(deci.tobytes()).decode(), "matieres": base64.b64encode(kind.astype("u1").tobytes()).decode()},
              open(os.path.join(ROOT, "data/regions/foret_region.json"), "w"), ensure_ascii=False)
    homes = [(x, z, 3.4 * k) for x, z, k in decor.CASES]
    yards = [(x, z, r) for x, z, r, _ in PALIERS.values()] + [(0, 4, 34)]
    trees, blocs, away, wet = decor.forest(kind, slope, CHEMIN, LIT, yards)
    ways = np.concatenate([curve(pts)[:, :2] for _, pts in ROUTES.values()])
    pieces = [q for q in decor.placed(PONT) if q["type"] != "souche_brulee" or np.hypot(ways[:, 0] - q["position"][0], ways[:, 1] - q["position"][2]).min() > 3.2]
    solid = homes + [(x, z, r * .8) for x, z, r, _ in PALIERS.values()] + [(0, 6, 9), (-17.5, -23, 5), (-20, -13, 4)] + [(q["position"][0], q["position"][2], 2.4) for q in pieces if q["type"] not in ("passerelle", "barrage", "pont_racines")]
    pieces += decor.lamps(ROUTES, lambda x, z, r, on_path=False: not any(math.hypot(x - a, z - b) < q for a, b, q in homes))
    sows, more = decor.scatter(trees, away, wet, slope, solid)
    blocs += more
    s = Soil(SIZE)
    for width, pts in ROUTES.values():
        s.track([tuple(p[:2]) for p in curve(pts)[::4]], width * 1.15)
    for x, z, r, _ in PALIERS.values():
        s.yard(x, z, r * .72, .85)
    s.yard(0, 4, 15)
    for x, z, r in OUVRAGES + [(x, z, 4.6 * k) for x, z, k in decor.CASES]:  # là où l'on travaille, l'herbe est rase
        s.yard(x, z, r, .8)
    for p, x, z, _, k in trees:
        s.shade(x, z, 5.5 * k, 5.5 * k, 0, .45, 2.4)
    for x, z, r in homes:
        s.shade(x, z, r * 1.7, r * 1.7, 0, .5, 1.0)
    s.hollows(h, 1.0)
    s.save(os.path.join(ROOT, "assets/decor/foret/textures/foret_sol.png"))
    base = json.load(open(os.path.join(ROOT, "data/lieux/ekok.json")))
    place = {
        "_doc": "Région continue de la Forêt des Racines (tools/region/foret.py) : dix lieux du chapitre 8 en un seul morceau. Hors de l'histoire. Valeurs [D].",
        "id": "foret_region", "nom": "La Forêt des Racines", "contexte": "Le pays du couvert", "plein_air": True, "climat": {**base["climat"], "etalonnage": LUMIERE}, "light_shafts": shafts(h, trees),
        "lointain": {"origine": [0, 0], "altitude": 0, "cap_deg": 0, "reperes": False},
        "size": {"width": SIZE, "depth": SIZE, "height": 60.0}, "spawn": {"position": [0, 9, 141], "yaw": 0.0},
        "palette": base["palette"], "surfaces": base["surfaces"], "region": "foret_region", "sol": "res://assets/decor/foret/textures/foret_sol.png",
        "matieres": {"herbe": "res://assets/decor/foret/textures/litiere.jpg", "herbe_teinte": "c4c8b4", "terre_teinte": "9c8676", "roche_teinte": "a88878"},
        "herbes": {"pied": "2c3a18", "pointe": "8fa844", "verte": "5f7f2e"},
        "props": [{"id": "foyer", "model": "res://assets/decor/chapitre1/foyer_pierre.glb", "position": [6, 0, 5], "yaw_deg": 0, "height": .5, "collider": "box"}],
        "trouvailles": [{"id": k, "position": [x, z], **({"cauris": v} if isinstance(v, int) else {"objet": v, "modele": "res://assets/decor/prologue/jarre.glb", "hauteur": .6, "yaw_deg": 20})} for k, x, z, v in FINDS],
        "batisses": pieces, "semis_region": sows, "blocs": blocs, "hangings": [], **water(), "lueurs": LUEURS, "zones": [], "torches": [],
    }
    json.dump(eau_foret.update(place), open(os.path.join(ROOT, "data/lieux/foret_region.json"), "w"), ensure_ascii=False, indent=1)
    walk = lambda name, back=False: [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in curve(ROUTES[name][1])[::14]][::-1 if back else 1]
    ring = lambda *pts: [list(p) for p in pts]
    steps = (walk("lisiere") + ring((0, 34), (2, 16), (10, 3), (20, 3), (32, 3)) + walk("couvert") + walk("racines_nord") + walk("clairiere", True) + walk("bois")
             + walk("falaise_rouge", True) + walk("ravin", True) + ring((-34, 1), (-20, -1), (-9, 5), (-3, 15), (-13, 21), (-16, 32)) + walk("gue") + walk("brulis")
             + walk("lisiere")[1:4] + walk("pied_fromager", True) + walk("fromager", True) + walk("couvert", True)[-5:]
             + ring((32, 3), (20, 4), (9, 2), (7, -12), (2, -26)) + walk("montee"))
    json.dump({"_doc": "Écrit par tools/region/foret.py : le bot parcourt toute la Forêt des Racines en volumes gris, toutes les boucles, sans écran noir. Points en mètres (x, z).",
               "place": "foret_region", "waypoints": steps, "arrive_radius": 1.2, "run": True, "timeout_s": 900.0, "stuck_s": 5.0, "expect_flags": []},
              open(os.path.join(ROOT, "data/bot/foret_region.json"), "w"), ensure_ascii=False)
    for problem in blocked(steps, blocs, pieces):
        print("CHEMIN BARRÉ :", problem)
    for name, (_, pts) in ROUTES.items():
        c = curve(pts)
        run = np.hypot(*np.diff(c[:, :2], axis=0).T)
        y = h[np.round(c[:, 1] + 150).astype(int), np.round(c[:, 0] + 150).astype(int)]
        print(f"{name:14s} {run.sum():5.0f} m  {run.sum() / WALK:4.0f} s en courant  pente max {np.max(np.abs(y[6:] - y[:-6]) / 3.0):.2f}")
    print("hauteurs", h.min().round(1), h.max().round(1), "collisions", len(blocs), "arbres", len(trees), "pièces", len(pieces), "semis", {q["piece"]: len(q["points"]) for q in sows})
    if len(sys.argv) > 1:
        preview(sys.argv[1], h, kind, trees, pieces)


def preview(path, h, kind, trees, pieces):
    from PIL import Image, ImageDraw
    tones = np.array([[92, 122, 62], [196, 104, 66], [122, 66, 48], [196, 176, 70], [70, 140, 150]])
    gy, gx = np.gradient(h)
    im = Image.fromarray(np.clip(tones[kind] * np.clip(1 + .5 * gx - .5 * gy, .45, 1.5)[..., None], 0, 255).astype("u1")).resize((1204, 1204), Image.BILINEAR)
    d = ImageDraw.Draw(im)
    for p, x, z, _, k in trees:
        r = (19 if p == "vieux_fromager" else 8.5) * k * 2.2
        d.ellipse(((x + 150) * 4 - r, (z + 150) * 4 - r, (x + 150) * 4 + r, (z + 150) * 4 + r), fill="#3f5c28", outline="#2a3f1a")
    for q in pieces:
        x, z, r = (q["position"][0] + 150) * 4, (q["position"][2] + 150) * 4, max(q["taille"][0] * 2, 3)
        if q["type"] != "passerelle":
            d.ellipse((x - r, z - r, x + r, z + r), fill={"case_racine": "#c9743c", "arche_racine": "#3fc4b4", "lampe_calebasse": "#ffb050"}.get(q["type"], "#8a6a4a"))
    im.save(path)


if __name__ == "__main__":
    main()
