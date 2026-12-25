#!/usr/bin/env python3
"""Région des Monts Voilés (chapitres 1 et 2), modelée dans Blender : écrit le relief, le lieu et le parcours du bot.

    python3 tools/region/monts.py [apercu.png]

Un archipel de crêtes au-dessus d'une mer de nuages. L'École au milieu, le Sentier au sud, la Cour d'armes à l'est, la Forêt des brumes à
l'ouest, le Cercle des Rois au nord, les Crêtes au nord-est, la Forge au nord-ouest, la Passe basse au sud-est. Qui tombe dans les nuages se
retrouve sur le dernier chemin ([RegionRescue]). Le Refuge reste un intérieur. Valeurs [D]."""
import json
import math
import os
import sys

import numpy as np
from scipy.ndimage import distance_transform_edt, gaussian_filter

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import atelier  # noqa: E402
import decor_monts as decor  # noqa: E402
from forme import SIZE, X, Z, curve, near, noise, step  # noqa: E402
from sol import Soil  # noqa: E402

PLACE = "monts_region"
E = 32.0      # hauteur de l'École
VOID = -3.0   # fond de la mer de nuages
ROUTES = {
    "sentier": (3.4, [(0, 142, 14), (14, 128, 16.4), (24, 112, 20), (6, 98, 23.6), (-12, 86, 26.6), (-5, 70, 29.4), (0, 55, 31.4), (0, 42, E), (0, 34, E)]),
    "cour": (3.2, [(20, 15, E), (32, 12.4, 32.4), (38, 12, 32.6)]),
    "cercle": (3.0, [(11, 6, E), (15.4, -8, 32.6), (14, -20, 35.2), (4, -32, 38.4), (0, -44, 42), (0, -54, 44)]),
    "cretes": (2.8, [(50, 8, 32.6), (62, -5, 35.8), (73, -12, 38), (78, -25, 42), (78, -36, 44), (78, -48, 44), (78, -60, 44), (78.4, -64.4, 44.8), (83.6, -72, 47), (75, -84, 50), (79, -97, 53.4), (87, -108, 55.6)]),
    "forge": (2.8, [(4, -32, 38.4), (-10, -37, 40), (-26, -42, 42), (-44, -46, 44), (-58, -56, 46.6), (-70, -70, 49), (-78, -77, 49)]),
    "ravine_o": (2.2, [(-84, -78, 49), (-97, -87, 47.2), (-105, -93, 44.6)]),
    "ravine_e": (2.2, [(-74, -86, 49), (-63, -97, 47.2), (-57, -103.6, 44.8)]),
    "ravine_s": (2.0, [(-44, -46, 44), (-50, -38, 42.4), (-51.4, -34.6, 41.8)]),
    "foret": (2.8, [(-24, 17, E), (-38, 20, 30), (-50, 28, 27), (-64, 30, 24.4), (-79, 40, 22), (-94, 38, 20), (-106, 24, 18.4), (-112, 8, 17.4), (-112, -8, 17)]),
    "falaise": (2.4, [(15.4, -9, 32.8), (23, -13.4, 33), (30, -17, 33)]),
    "passe": (3.2, [(46, 20, 32.4), (56, 25, 30.6), (66, 33, 27), (75, 45, 22.6), (84, 58, 19), (87, 72, 16.4), (95, 87, 14.6), (104, 98, 13.6), (109, 112, 13), (108, 126, 12.6), (108, 138, 12)]),
    # Boucles.
    "retour_passe": (2.0, [(95, 87, 14.6), (72, 98, 16), (48, 107, 18), (24, 112, 20)]),
    "lisiere": (2.0, [(-94, 38, 20), (-86, 62, 18.6), (-62, 85, 18.4), (-36, 104, 18.2), (-12, 126, 16), (0, 138, 14.4)]),
    "descente_forge": (2.0, [(-105, -93, 44.6), (-118, -74, 38), (-122, -48, 29.4), (-117, -25, 21), (-112, -8, 17)]),
    "corde": (2.2, [(75, -84, 50), (58, -84, 48.6), (46.6, -80, 47.4), (34, -80, 47.4), (21.4, -80, 47.4), (12, -72, 45.4), (5, -66, 44)]),
}
# Paliers plats : centre, rayon, hauteur. Tout combat et toute scène se tient sur un palier.
PALIERS = {
    "arrivee": (0, 141, 6, 14), "loups_sentier": (14, 104, 6, 22), "sanglier": (-10, 81, 6, 27.4), "ecole": (0, 14, 27, E), "falaise": (31, -17.6, 5.6, 33), "cour": (43, 11, 12.5, 32.6), "cercle": (0, -62, 13, 44),
    "aigles_1": (71, -11.4, 4.6, 37.5), "aigles_2": (75, -84, 4.6, 50.5), "sommet": (88, -109, 8, 55.6), "forge": (-79, -78, 14, 49), "sangliers_1": (-97, -87, 4.8, 47), "sangliers_2": (-63, -97, 4.8, 47),
    "eclaireurs_1": (-64, 30, 6, 24.4), "eclaireurs_2": (-93, 38, 6.5, 20), "leopard": (-108, 18, 7, 18), "ravine": (-112, -6, 7, 17), "chasseurs_1": (86, 66, 5.4, 17.9), "chasseurs_2": (98, 91, 6, 14.3), "arene": (109, 116, 9.5, 12.9),
}


def path_mask():
    mask = np.zeros(X.shape, bool)
    for name, (width, pts) in ROUTES.items():
        for x, z, _ in curve(pts)[::2]:
            if name == "cretes" and -58 < z < -38 or name == "corde" and 24 < x < 44:
                continue
            mask |= np.hypot(X - x, Z - z) < width * .5
    for x, z, r, _ in PALIERS.values():
        mask |= np.hypot(X - x, Z - z) < r * .8
    return mask


def between():
    top, low = np.zeros(X.shape), np.zeros(X.shape)
    for _, pts in ROUTES.values():
        for x, z, y in curve(pts)[::10]:
            w = 1 / ((X - x) ** 2 + (Z - z) ** 2 + 24) ** 1.9
            top, low = top + w * y, low + w
    return top / low


FOREST = step(-34, -46, X) * step(-30, -14, Z)


def soften(h, kind):
    """Adoucit les cassures des chemins, là où un palier plat coupe une pente ; les bords de la falaise ne comptent pas."""
    path = (kind == atelier.CHEMIN).astype(float)
    mean = gaussian_filter(h * path, 1.8) / np.maximum(gaussian_filter(path, 1.8), 1e-6)
    return np.where(path > 0, mean, h)


def relief():
    away = distance_transform_edt(~path_mask())
    rough = 3.2 * noise(13, 71) + 1.6 * noise(6, 72)
    h = between() + 1.0 * noise(17, 73) + .5 * noise(7, 74) + 1.6 * step(3, 9, away) * noise(9, 75)
    gorge = step(66, 78, X + .5 * Z - 12) * step(30, 44, Z) * step(150, 128, Z)                          # la Passe basse : un défilé
    h += gorge * 19 * step(5.5, 12, away + .5 * rough)
    reach = 5.5 + 19 * FOREST + 13 * gorge
    drop = step(reach, reach + 8, away + rough)
    h = h * (1 - drop) + VOID * drop
    peaks = []
    rng = np.random.default_rng(21)
    for _ in range(4000):                                                                                # pics de roche dressés dans les nuages
        if len(peaks) >= 26:
            break
        x, z, r = rng.uniform(-144, 144), rng.uniform(-144, 144), rng.uniform(5, 10.5)
        j, i = int(round(z + 150)), int(round(x + 150))
        if away[j, i] < reach[j, i] + r + 9 or any(math.hypot(x - a, z - b) < r + c + 7 for a, b, _, c in peaks):
            continue
        peaks.append((x, z, 18 + 34 * rng.random() + .08 * abs(z - 140), r))
    for x, z, y, r in peaks:
        q = np.hypot((X - x) * (1 + .25 * noise(11, 76)), Z - z) + 1.4 * noise(5, 77)
        h = np.maximum(h, VOID + (y - VOID) * (1 - step(r * .42, r, q)))
    spans = [("cretes", (np.abs(Z + 48) < 11.2) & (np.abs(X - 78) < 9)), ("corde", (np.abs(X - 34) < 11.2) & (np.abs(Z + 80) < 9))]
    h, kind = atelier.carve(h, ROUTES, PALIERS, spans, 2.6)
    h = soften(h, kind)
    for bx, bz, wide, deep in ((78, -48, 5, 9.6), (34, -80, 9.6, 5)):                                    # sous les ponts, le vide
        under = (np.abs(X - bx) < wide) & (np.abs(Z - bz) < deep)
        off = np.abs(Z - bz) if deep > wide else np.abs(X - bx)
        deck = 44.0 if deep > wide else 47.4                                                              # aucun rebord au bout des planches
        along, side = (np.abs(Z - bz), np.abs(X - bx)) if deep > wide else (np.abs(X - bx), np.abs(Z - bz))
        level = (1 - step(14, 19, along)) * (1 - step(2.4, 5, side))
        h = h * (1 - level) + deck * level
        h = np.where(under, np.minimum(h, 43.4 + (3.4 if deep < wide else 0) - 46 * step(9.6, 5.5, off)), h)
    kind, slope = atelier.slopes(h, kind, .85)
    return h, kind, slope, [(round(x, 1), round(z, 1), float(h[int(round(z + 150)), int(round(x + 150))])) for x, z, _, _ in peaks]


FINDS = [("sentier", 31, 109, 25), ("detour", -19, 88, "baume"), ("place", -25.6, 20, 20), ("cour", 52, 5.4, 25), ("foret", -70, 19, "baume"), ("lisiere", -66, 91, 40), ("ravine", -118, -9, 35), ("cercle", 11.4, -70, 30), ("ravine_o", -110, -90, "tonique"),
         ("ravine_e", -52, -101, 40), ("descente", -127, -58, "remede"), ("cretes", 70, -89, 45), ("sommet", 95, -113, 60), ("passe", 81, 64, "baume"), ("camp", 118, 117, 50), ("retour", 60, 105, 35), ("pont", 10, -78, 40)]
LUEURS = {"moments": {"matin": .4, "jour": .1, "soir": .85, "nuit": 1.0}, "couleur": "ffa04c", "maisons": ["refuge", "etage_0", "etage_1", "maison_0", "maison_1", "maison_2", "maison_forge", "maison_cretes", "maison_armes"],
          "taches": [[0, -.5, 7, "ffa04c"], [0, 42, 6, "ffa04c"], [0, -62, 9, "30d0c4", .015], [-80, -80, 9, "ff6a24"], [87, -112, 6, "30d0c4"], [34, -20, 6, "30d0c4"], [109, 117, 6, "ff8a40"], [-60, 91, 5, "30d0c4"]]}
# Lumière [D] : l'or rasant sur la mer de nuages ; la nuit, une lune froide et les fenêtres de l'École.
LUMIERE = {
    "matin": {"ciel_energie": .85, "energie": 1.75, "elevation": 12, "azimut": 108, "soleil": "#FFD2A0", "ambiance": "#7E8CAC", "brouillard": {"densite": .0042, "couleur": "#D4CCD0"}, "contraste": 1.08, "brume_altitude": 7, "brume_basse": .2,
              "contre_jour": {"couleur": "#8CB0E8", "energie": .32}, "meteo_masquee": ["brume_froide"], "meteo_visuelle": ["poussiere_doree"]},
    "jour": {"ciel_energie": .7, "energie": 1.5, "elevation": 48, "azimut": 210, "soleil": "#FFF0D4", "ambiance": "#8492A6", "brouillard": {"densite": .003, "couleur": "#C6D0DA"}, "contraste": 1.1, "saturation": 1.08, "brume_altitude": 7, "brume_basse": .2,
             "contre_jour": {"couleur": "#90B4E0", "energie": .28}},
    "soir": {"energie": 1.7, "elevation": 9, "azimut": 238, "soleil": "#FF9C60", "ambiance": "#6C74A0", "brouillard": {"densite": .0044, "couleur": "#C89A96"}, "contraste": 1.08, "brume_altitude": 7, "brume_basse": .2,
             "contre_jour": {"couleur": "#7898E8", "energie": .42}, "meteo_masquee": ["brume_froide"]},
    "nuit": {"ciel_energie": 2.2, "energie": 1.15, "elevation": 40, "azimut": 196, "soleil": "#A0C0F8", "ambiance": "#5878A8", "brouillard": {"densite": .0036, "couleur": "#121C34"}, "brume_altitude": 7, "brume_basse": .2, "exposition": 1.25,
             "contre_jour": {"couleur": "#FFA868", "energie": .22}, "meteo_masquee": ["brume_froide"]},
}
FEET = {"maison_monts": .8, "maison_etage": .85, "grande_maison": .62, "stele_monts": 1.0, "grande_stele": .8, "poteau_exercice": 1.0, "forge_sommet": .85, "tas_charbon": .8, "mat_rubans": 1.0, "torchere": 1.0, "jarres_monts": .9, "ratelier": .9, "nid_aigle": 1.0, "mat_chasseurs": .8, "tente": .95, "cairn": .9, "palissade_lance": .7}


def main():
    h, kind, slope, peaks = relief()
    atelier.write_map(PLACE, h, kind, "monts")
    pieces = decor.placed(peaks)
    homes = [(q["position"][0], q["position"][2], q["taille"][0] * .6) for q in pieces if q["type"] in (*FEET, "abri_monts", "anneau_souffle", "muret_monts", "porte_monts")]
    solid = homes + [(x, z, r * .85) for x, z, r, _ in PALIERS.values()] + [(78, -48, 13), (34, -80, 13)] + [(x, z, 1.5) for _, x, z, _ in FINDS]
    free = lambda x, z: not any(math.hypot(x - a, z - b) < r + .3 for a, b, r in homes) and not (abs(x - 78) < 5 and abs(z + 48) < 13) and not (abs(z + 80) < 5 and abs(x - 34) < 13)
    pieces += atelier.lamps("torchere", ROUTES, ("sentier", "cercle", "cretes", "forge", "foret", "passe"), free, 32)
    for i, (x, z) in enumerate([(-6.5, 11), (6, 6.6), (-8, 25), (8, 25), (3.6, 38), (-3.6, 38), (36.6, 21.6), (49.4, 20), (-7, -55), (7, -55), (-73, -81), (-88, -84), (81.4, -103), (25, -18.4), (103, 117)]):
        pieces.append(atelier.piece(f"lampe_place_{i}", "torchere", x, z, .6, 70 * i))
    ground_ = h > 6
    sows, blocs = atelier.scatter(decor.semis(ground_ & (FOREST > .5), ground_ & (FOREST < .3)), kind, np.where(ground_, slope, 9), solid, 8, False)
    decor.clear_pass_camera(sows, blocs)
    s = Soil(SIZE)
    for width, pts in ROUTES.values():
        s.track([tuple(p[:2]) for p in curve(pts)[::4]], width * 1.15)
    for name, (x, z, r, _) in PALIERS.items():
        s.yard(x, z, r * (.72 if name != "ecole" else .78), .9)
    for q in pieces:
        if q["type"] in ("maison_monts", "maison_etage", "grande_maison", "forge_sommet", "abri_monts"):
            x, _, z = q["position"]
            s.yard(x, z, q["taille"][0] * .7, .8)
            s.shade(x, z, q["taille"][0], q["taille"][0] * .9, 0, .5, 1.0)
    for row in sows:
        if row["piece"] in ("rocher_monts", "pin_droit"):
            for x, z, _, k in row["points"]:
                s.shade(x, z, 2.4 * k, 2.4 * k, 0, .4, 1.2)
    s.hollows(np.maximum(h, 4), 1.0)
    s.save(os.path.join(atelier.ROOT, "assets/decor/monts/textures/monts_sol.png"))
    base = json.load(open(os.path.join(atelier.ROOT, "data/lieux/ecole_monts.json")))
    place = {
        "_doc": "Région continue des Monts Voilés (tools/region/monts.py) : huit lieux des chapitres 1 et 2 en un seul archipel. Valeurs [D].",
        "id": PLACE, "nom": "Les Monts Voilés", "contexte": "L'École au-dessus des nuages", "plein_air": True, "climat": {**base["climat"], "etalonnage": LUMIERE},
        "lointain": {"origine": [0, 0], "altitude": -14, "cap_deg": 0, "reperes": False},
        "size": {"width": SIZE, "depth": SIZE, "height": 90.0}, "spawn": {"position": [0, 14, 141], "yaw": 0.0},
        "palette": base["palette"], "surfaces": base["surfaces"], "region": PLACE, "sol": "res://assets/decor/monts/textures/monts_sol.png",
        "matieres": {**{k: f"res://assets/decor/hautes_terres/textures/{v}.jpg" for k, v in (("herbe", "herbe_altitude"), ("laterite", "terre_grise"), ("strates", "roche_ardoise"))}, "herbe_teinte": "c4c8a0", "terre_teinte": "dcccb4", "roche_teinte": "d4ccc0"},
        "herbes": {"pied": "35401f", "pointe": "a8985a", "verte": "6a7a3a"},
        "props": [{"id": "foyer", "model": "res://assets/decor/chapitre1/foyer_pierre.glb", "position": [4.6, 0, 20.4], "yaw_deg": 0, "height": .5, "collider": "box"}],
        "trouvailles": atelier.finds(FINDS), "batisses": pieces, "semis_region": sows, "blocs": blocs, "hangings": [], "lueurs": LUEURS, "zones": [], "torches": [],
        "feux_recit": decor.story_fires(),
    }
    atelier.write(f"data/lieux/{PLACE}.json", place, 1)
    walk = lambda name, back=False: [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in curve(ROUTES[name][1])[::14]][::-1 if back else 1]
    ring = lambda *pts: [list(p) for p in pts]
    steps = (walk("sentier") + ring((0, 24), (8, 17)) + walk("cour") + ring((44, 9)) + walk("cretes") + walk("cretes", True)[:4] + walk("corde") + ring((0, -62)) + walk("cercle", True)[:4] + walk("forge") + walk("ravine_e") + walk("ravine_e", True) + ring((-79, -77)) + walk("ravine_o") + walk("descente_forge")
             + walk("foret", True) + ring((-14, 16), (-4, 14), (9, 9)) + walk("cercle")[:2] + walk("falaise") + walk("falaise", True) + ring((11, 6), (12, 14)) + walk("cour") + ring((44, 14)) + walk("passe") + walk("passe", True)[2:8] + walk("retour_passe") + walk("sentier", True)[-6:] + walk("lisiere", True))
    atelier.write(f"data/bot/{PLACE}.json", {"_doc": "Écrit par tools/region/monts.py : le bot parcourt tous les Monts Voilés, crêtes, ponts, forge, forêt et passe, sans écran noir. Points en mètres (x, z).",
                                             "place": PLACE, "waypoints": steps, "arrive_radius": 1.2, "run": True, "timeout_s": 1800.0, "stuck_s": 5.0, "expect_flags": []})
    for problem in atelier.blocked(steps, blocs, pieces, FEET, FINDS):
        print("CHEMIN BARRÉ :", problem)
    atelier.report(h, {k: v for k, v in ROUTES.items() if k not in ("cretes", "corde")})
    print("hauteurs", h.min().round(1), h.max().round(1), "collisions", len(blocs), "pièces", len(pieces), {q["piece"]: len(q["points"]) for q in sows})
    if len(sys.argv) > 1:
        atelier.preview(sys.argv[1], h, np.where(h < 5, 4, kind), pieces, sows, [[140, 146, 90], [190, 170, 140], [104, 104, 108], [170, 140, 80], [225, 230, 240]],
                        {"maison_monts": "#d08030", "maison_etage": "#d08030", "grande_maison": "#d08030", "pont_cordes": "#c8a878", "anneau_souffle": "#20e0d0", "cercle_rois": "#20a0a0", "forge_sommet": "#ff4010", "pin_droit": "#204a30", "pin_tordu": "#3f6c38", "pin_tordu_b": "#3f6c38", "torchere": "#ffd080", "tente": "#802020"})


if __name__ == "__main__":
    main()
