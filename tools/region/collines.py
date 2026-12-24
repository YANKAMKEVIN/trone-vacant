#!/usr/bin/env python3
"""Région des Collines de fer (chapitre 7), modelée dans Blender : écrit le relief, le lieu et le parcours du bot.

    python3 tools/region/collines.py [apercu.png]

Repère commun : x vers l'est, z vers le sud. Les cinq lieux de plein air gardent leurs directions autour de Sombe : la piste au sud, les
mines à l'est (une fosse en spirale), la crête à l'ouest, le Grand Fourneau au nord. Mine profonde, cœur et chambre restent des intérieurs. Valeurs [D]."""
import json
import math
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import atelier  # noqa: E402
import decor_collines as decor  # noqa: E402
from forme import SIZE, X, Z, curve, near, noise, step  # noqa: E402
from sol import Soil  # noqa: E402

PLACE = "collines_region"
CX, CZ, RIM, DEEP, HIGH, LOW = decor.FOSSE


TURNS = 1.0


def spiral(turns=TURNS, first=195.0, n=22):
    """La route de la fosse : du bord ouest au fond, en tournant dans le sens des aiguilles."""
    out = []
    for i in range(n + 1):
        t = i / n
        a = math.radians(first + 360 * turns * t)
        r = RIM - 4 + (DEEP + 3.5 - RIM + 4) * t
        out.append((round(CX + r * math.cos(a), 1), round(CZ + r * math.sin(a), 1), round(HIGH + (LOW - HIGH) * min(1, t * 1.04), 2)))
    return out + [(CX - 10, CZ - 2.5, LOW)]


SPIRALE = spiral()
ROUTES = {
    "piste": (3.4, [(0, 142, 24), (14, 130, 22), (30, 118, 19.5), (20, 104, 16.5), (-4, 96, 14), (-22, 84, 11.5), (-12, 70, 9.2), (4, 58, 7.2), (0, 44, 6)]),
    "mines": (3.0, [(34, 2, 6), (48, 5, 6.2), (62, 2, 5.6)] + SPIRALE),
    "crete": (2.6, [(-34, 2, 6), (-48, 6, 9), (-62, 2, 13), (-72, -8, 17.4), (-69, -20, 19), (-69, -31, 22.4), (-80, -38, 26), (-94, -34, 29.5), (-106, -24, 32), (-117, -14, 34)]),
    "fourneau": (3.6, [(0, -26, 6), (6, -38, 7.5), (-4, -50, 10), (0, -62, 11.8), (0, -72, 13)]),
    # Boucles : chaque bout du monde a une autre sortie.
    "cables": (1.8, [(-117, -14, 34), (-115, -34, 33), (-111, -56, 31), (-98, -76, 27), (-78, -86, 22.5), (-58, -84, 18.5), (-40, -76, 15.5), (-22, -68, 13), (-2, -62, 11.8)]),
    "aiguiseurs": (1.8, [(-117, -14, 34), (-117, 10, 33), (-112, 32, 29.5), (-98, 50, 26), (-82, 64, 22), (-62, 76, 17.5), (-40, 82, 13.5), (-22, 84, 11.5)]),
    "haldes": (1.8, [(30, 118, 19.5), (48, 112, 19), (62, 100, 16.5), (68, 84, 13.5), (62, 68, 10.5), (56, 50, 8), (56, 30, 6.4), (52, 14, 6)]),
    "voie": (2.0, [(62, 2, 5.6), (62, -20, 6), (66, -42, 7.5), (64, -60, 9.5), (52, -70, 10.8), (40, -64, 11.4), (31, -62, 11.6), (15, -62, 11.6), (2, -62, 11.8)]),
}
PIT = curve(SPIRALE)


def at_pit(t):
    p = PIT[int(t * (len(PIT) - 1))]
    return float(p[0]), float(p[1]), float(p[2])


def bench(t, size):
    x, z, y = at_pit(t)
    return (round(x, 1), round(z, 1), size, round(y, 2))


# Paliers plats : centre, rayon, hauteur. Tout combat et toute scène se tient sur un palier.
PALIERS = {
    "arrivee": (0, 141, 6, 24), "hyenes_1": (28, 116, 6.5, 19.2), "hyenes_2": (-20, 84, 6.5, 11.6), "sombe": (0, 4, 33, 6), "bord": (64, 2, 6, 5.6),
    "gardes_mines": bench(.2, 5.5), "lezards_1": bench(.52, 5.0), "lezards_2": bench(.8, 4.4), "fond": (CX, CZ, DEEP - 2.5, LOW),
    "crete_1": (-70, -13, 5.2, 18.2), "crete_2": (-94, -35, 6.5, 29.6), "sommet": (-117, -13, 7.5, 34), "cour": (0, -88, 18, 13), "belvedere": (-112, 34, 6, 29.5), "haldes": (66, 86, 6, 13.8),
}
PONT = (23, -62, 16.0, 11.62)
COULEE = [(22, -84, 11.4), (23, -70, 9.6), (23, -54, 7.6), (22, -40, 6.3), (17, -27, 5.8)]


def channel():
    """Marches de fonte qui se chevauchent, huit mètres tous les cinq : (x, z, hauteur, lacet)."""
    c, out = curve(COULEE), []
    far = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(c[:, :2], axis=0).T))])
    for s in np.arange(3, far[-1], 5.2):
        k = int(np.searchsorted(far, s))
        a, b = c[max(k - 8, 0)], c[min(k + 8, len(c) - 1)]
        out.append((float(c[k][0]), float(c[k][1]), float(c[k][2]), math.degrees(math.atan2(-(b[1] - a[1]), b[0] - a[0]))))
    return out


# Reliefs entre les chemins : x, z, rayon, hauteur.
BUTTES = [(-42, -112, 22, 11), (-66, 36, 17, 9), (-34, -46, 13, 8), (44, -36, 15, 9), (92, -62, 24, 14), (104, -112, 26, 12), (112, 78, 24, 13), (92, 124, 22, 8), (30, 84, 14, 8), (-62, 112, 24, 10),
          (-118, 108, 24, 12), (36, 56, 11, 6), (-30, 54, 12, 6), (52, -112, 18, 9), (-92, 6, 9, 6), (6, 84, 8, 5)]


def relief():
    wobble = 7 * noise(28, 23)
    h = 6.5 + 2.2 * noise(44, 21) + 1.0 * noise(16, 22) + .35 * noise(7, 24)
    h += 17 * step(56, 138, Z + wobble) * (1 - .35 * step(60, 130, np.abs(X)))                 # la rampe des scories, au sud
    h += 7.5 * step(-34, -84, Z + wobble)                                                       # le plateau du Fourneau, au nord
    ridge = -117 + 6 * np.sin(Z / 24)
    crest = np.exp(-((X - ridge) / 26) ** 2) * step(92, 40, Z) * step(-108, -66, Z)
    h = h * (1 - .4 * crest) + 27 * crest + 5 * np.exp(-((X - ridge) / 9) ** 2) * step(70, 40, Z) * step(-84, -56, Z)   # la crête, à l'ouest
    r = np.hypot(X, Z - 4)
    h = np.where(r < 62, h * step(36, 62, r) + 6 * (1 - step(36, 62, r)), h)                   # la cuvette de Sombe
    for x, z, r, top in BUTTES:                                                                  # chicots et tables de roche noire
        d = np.hypot((X - x) * (1 + .3 * noise(23, 31)), (Z - z)) + 3 * noise(11, int(x) % 97 + 100)
        h = np.maximum(h, h + top * (1 - step(r * .55, r, d)))
    # La fosse : des gradins, plus bas à chaque tour de la route.
    q = np.hypot(X - CX, Z - CZ)
    turn = (np.degrees(np.arctan2(Z - CZ, X - CX)) - 195) % 360 / 360
    t = np.clip((RIM - 4 - q) / (RIM - DEEP), 0, 1)
    level = np.floor(t * TURNS - turn + 1.0) + turn - 1.0 + .0
    floor_ = HIGH + (LOW - HIGH) * np.clip(level / TURNS + .1, 0, 1)
    h = np.where(q < RIM + 8, h * step(RIM - 2, RIM + 8, q) + HIGH * (1 - step(RIM - 2, RIM + 8, q)), h)
    h = np.where(q < RIM, np.minimum(h, floor_), h)
    # Tranchée de la coulée.
    d, y = near(curve(COULEE))
    bank = 1 - step(1.8, 6.5, d)
    h = h * (1 - bank) + (y - .45) * bank
    edge = np.minimum(150 - np.abs(X), 150 - np.abs(Z)) + 5 * noise(19, 26) + 2 * noise(8, 27)
    h += 13 * (1 - step(3, 13, edge)) * (1 - step(120, 138, Z) * (np.abs(X) < 16))               # le bord du monde : des murs de roche
    span = (np.abs(X - PONT[0]) < PONT[2] / 2 - 1.5) & (np.abs(Z - PONT[1]) < 9)
    h, kind = atelier.carve(h, ROUTES, PALIERS, [("voie", span)], 3.6)
    kind = np.where((d < 1.6) & (kind == 0), atelier.LIT, kind)
    # La coulée repasse sous le pont, et ses bords restent plus bas que le tablier.
    under = (np.abs(X - PONT[0]) < 5) & (np.abs(Z - PONT[1]) < 7)
    h = np.where(under, np.minimum(h, y - .45 + 1.2 * np.maximum(0, np.abs(X - PONT[0]) - 2)), h)
    h = np.where((np.abs(X - PONT[0]) < PONT[2] / 2 + 1) & (np.abs(Z - PONT[1]) < 4), np.minimum(h, PONT[3]), h)
    kind, slope = atelier.slopes(h, kind, .7)
    return h, kind, slope


FINDS = [("lacet", 42, 121, 40), ("scories", -14, 101, "baume"), ("haldes", 72, 90, 60), ("mines", 50, 11, 35), ("fond", 111, 14, "tonique"), ("gradin", *[round(v, 1) for v in at_pit(.66)[:2]], 45),
         ("crete", -60, -32, 50), ("belvedere", -115, 38, 70), ("cables", -104, -72, "baume"), ("cables_2", -48, -84, 45), ("aiguiseurs", -72, 73, "tonique"), ("voie", 70, -50, 50), ("sombe", -28, 21, 30), ("cour", 14, -98, 60)]

LUEURS = {"moments": {"matin": .35, "jour": .15, "soir": .8, "nuit": 1.0}, "couleur": "ff8a3c", "maisons": [f"case_{i}" for i in range(10)],
          "taches": [[14, 13, 4, "ff8a3c"], [-15, 3, 4, "ff8a3c"], [0, -13, 4.5, "ff8a3c"], [14, -11, 3.6, "ff8a3c"], [0, -99, 9, "ff6a20"], [18, -28, 5, "ff8a20"], [-117, -14, 6, "28c8b8"],
                     [23, -62, 5, "ff8a20"], [CX, CZ - 9, 5, "28c8b8"], [*map(round, at_pit(0)[:2]), 4, "ff8a3c"], *[[x, z, 3.5, "28c8b8"] for x, z, _ in decor.PYLONES]]}

# Lumière [D] : ciel d'orage et terre de braise. La nuit, la fonte et la foudre éclairent seules, mais on lit tout le relief.
LUMIERE = {
    "matin": {"energie": 1.75, "elevation": 17, "azimut": 118, "soleil": "#FFCB94", "ambiance": "#6C6A80", "brouillard": {"densite": .0058, "couleur": "#B08E80"}, "saturation": 1.02, "contraste": 1.08,
              "brume_altitude": -22, "brume_basse": .03, "contre_jour": {"couleur": "#7E92C8", "energie": .3}, "meteo_masquee": ["fumee"], "meteo_visuelle": ["poussiere_doree"]},
    "jour": {"energie": 1.6, "elevation": 50, "azimut": 215, "soleil": "#FFE2B8", "ambiance": "#6E6C7C", "brouillard": {"densite": .0042, "couleur": "#A99A94"}, "contraste": 1.1,
             "brume_altitude": -22, "brume_basse": .03, "contre_jour": {"couleur": "#8A9CC8", "energie": .28}, "meteo_masquee": ["fumee"], "meteo_visuelle": ["poussiere_doree"]},
    "soir": {"energie": 1.5, "elevation": 11, "azimut": 232, "soleil": "#FF9A5C", "ambiance": "#5C6488", "brouillard": {"densite": .0062, "couleur": "#6E5A68"}, "contraste": 1.08,
             "brume_altitude": -21, "brume_basse": .03, "contre_jour": {"couleur": "#6E8AE0", "energie": .4}},
    "nuit": {"energie": .95, "elevation": 42, "azimut": 200, "soleil": "#8EA2E8", "ambiance": "#5A6494", "brouillard": {"densite": .0058, "couleur": "#2A2C46"},
             "brume_altitude": -21, "brume_basse": .03, "contre_jour": {"couleur": "#FF8A4A", "energie": .3}, "meteo_visuelle": ["lucioles"]},
}
FEET = {"case_fer": 1.05, "case_fer_haute": 1.05, "bas_fourneau": 1.1, "paratonnerre": 1.0, "chevalement": 1.0, "roche_aimantee": 1.0, "forge_fer": .95, "tas_scories": .95, "lampe_braise": 1.0, "wagonnet": .8, "ratelier": .9, "lingots": .9, "jarres_fer": .9, "charrette_fer": .9}
MINE = (CX, CZ - DEEP + 1.2)


def main():
    h, kind, slope = relief()
    atelier.write_map(PLACE, h, kind, "collines")
    high = lambda x, z: atelier.ground(h, x, z)
    pieces = decor.placed(high, channel(), PONT, MINE) + decor.rails(curve(ROUTES["voie"][1])[:, :2], 9) + decor.rails(curve(SPIRALE)[:, :2], 0)
    homes = [(q["position"][0], q["position"][2], q["taille"][0] * .62) for q in pieces if q["type"] in FEET and q["type"] != "lampe_braise"]
    solid = homes + [(x, z, r * .85) for x, z, r, _ in PALIERS.values()] + [(*p[:2], 3) for p in curve(COULEE)[::6]] + [(0, -104, 16)] + [(x, z, 1.5) for _, x, z, _ in FINDS]
    pieces += atelier.lamps("lampe_braise", ROUTES, ("piste", "mines", "crete", "fourneau", "voie"), lambda x, z: not any(math.hypot(x - a, z - b) < r + .5 for a, b, r in homes) and abs(x - 23) > 9)
    for i, (x, z) in enumerate([(-7, 12), (8, 11), (-8, -6), (8, -7), (4.6, 45), (-4.6, 45), (38, 5.5), (-39, 6), (-5, -31), (5, -31), (CX - 6, CZ + 7), (CX + 6, CZ - 8), (-9, -80), (9, -80), (-6, -98), (6, -98), (-112, -9), (-108, -4)]):
        pieces.append(atelier.piece(f"lampe_place_{i}", "lampe_braise", x, z, .3, 70 * i))
    sows, blocs = atelier.scatter(decor.SEMIS, kind, slope, solid)
    # Au bord de la fosse, on ne tombe pas d'un gradin à l'autre : la pente arrête, et la coulée brûle (bords pleins des rigoles).
    s = Soil(SIZE)
    for width, pts in ROUTES.values():
        s.track([tuple(p[:2]) for p in curve(pts)[::4]], width * 1.15)
    for name, (x, z, r, _) in PALIERS.items():
        s.yard(x, z, r * (.72 if name != "sombe" else .5), .85)
    for q in pieces:
        if q["type"] in ("case_fer", "case_fer_haute", "forge_fer", "bas_fourneau"):
            x, _, z = q["position"]
            s.yard(x, z, q["taille"][0] * .85, .8)
            s.shade(x, z, q["taille"][0] * .8, q["taille"][0] * .8, 0, .5, 1.0)
    for row in sows:
        if row["piece"] in ("rocher_fer", "tas_scories"):
            for x, z, _, k in row["points"]:
                s.shade(x, z, 2.4 * k, 2.4 * k, 0, .45, 1.2)
    s.hollows(h, 1.0)
    s.save(os.path.join(atelier.ROOT, "assets/decor/collines/textures/collines_sol.png"))
    base = json.load(open(os.path.join(atelier.ROOT, "data/lieux/sombe.json")))
    place = {
        "_doc": "Région continue des Collines de fer (tools/region/collines.py) : cinq lieux du chapitre 7 en un seul morceau. Valeurs [D].",
        "id": PLACE, "nom": "Les Collines de fer", "contexte": "Le pays de la foudre", "plein_air": True, "climat": {**base["climat"], "etalonnage": LUMIERE},
        "lointain": {"origine": [0, 0], "altitude": -20, "cap_deg": 0, "reperes": False},
        "size": {"width": SIZE, "depth": SIZE, "height": 70.0}, "spawn": {"position": [0, 24, 141], "yaw": 0.0},
        "palette": base["palette"], "surfaces": base["surfaces"], "region": PLACE, "sol": "res://assets/decor/collines/textures/collines_sol.png",
        "matieres": {"herbe_teinte": "b0a298", "terre_teinte": "a8958e", "roche_teinte": "7c7074"},
        "herbes": {"pied": "35281e", "pointe": "a4794a", "verte": "6e6638"},
        "props": [{"id": "foyer", "model": "res://assets/decor/chapitre1/foyer_pierre.glb", "position": [9.5, 0, 9], "yaw_deg": 0, "height": .5, "collider": "box"}],
        "trouvailles": atelier.finds(FINDS), "batisses": pieces, "semis_region": sows, "blocs": blocs, "hangings": [], "lueurs": LUEURS, "zones": [], "torches": [],
    }
    atelier.write(f"data/lieux/{PLACE}.json", place, 1)
    walk = lambda name, back=False: [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in curve(ROUTES[name][1])[::14]][::-1 if back else 1]
    ring = lambda *pts: [list(p) for p in pts]
    steps = (walk("piste") + ring((0, 36), (0, 22), (7, 8), (22, 3), (32, 2)) + walk("mines") + walk("mines", True)[:-3] + walk("voie") + walk("fourneau")[-3:] + ring((0, -80), (0, -72)) + walk("cables", True)
             + walk("aiguiseurs") + walk("piste", True)[4:-4] + walk("haldes") + ring((49, 5), (40, 3), (24, 2), (8, -6), (-10, 0), (-32, 2)) + walk("crete"))
    atelier.write(f"data/bot/{PLACE}.json", {"_doc": "Écrit par tools/region/collines.py : le bot parcourt toutes les Collines de fer, fosse et boucles, sans écran noir. Points en mètres (x, z).",
                                             "place": PLACE, "waypoints": steps, "arrive_radius": 1.2, "run": True, "timeout_s": 1200.0, "stuck_s": 5.0, "expect_flags": []})
    for problem in atelier.blocked(steps, blocs, pieces, FEET, FINDS):
        print("CHEMIN BARRÉ :", problem)
    atelier.report(h, ROUTES)
    print("hauteurs", h.min().round(1), h.max().round(1), "collisions", len(blocs), "pièces", len(pieces), {q["piece"]: len(q["points"]) for q in sows})
    if len(sys.argv) > 1:
        atelier.preview(sys.argv[1], h, kind, pieces, sows, [[150, 116, 84], [186, 120, 84], [84, 70, 70], [170, 140, 80], [240, 130, 40]],
                        {"case_fer": "#d8875a", "case_fer_haute": "#d8875a", "forge_fer": "#ffb050", "bas_fourneau": "#c04a2a", "grand_fourneau": "#ff7020", "paratonnerre": "#30d0c0", "lampe_braise": "#ffd080", "rigole_fonte": "#ff9020",
                         "euphorbe": "#4a7a3a", "aloes": "#6a8a5a", "rocher_fer": "#3a3030", "tas_scories": "#201c20", "arbre_foudroye": "#50443c", "muraille_fer": "#403438"})


if __name__ == "__main__":
    main()
