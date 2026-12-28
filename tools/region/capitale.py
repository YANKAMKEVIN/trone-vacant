#!/usr/bin/env python3
"""Région d'Ekondo, la capitale (chapitres 12 à 14), modelée dans Blender : écrit le relief, le lieu et le parcours du bot.

    python3 tools/region/capitale.py [apercu.png]

Au sud, la plaine du siège ; le rempart de latérite, sa grande porte et sa brèche ; la ville basse et le marché ; les roues, le grand escalier, la
cour et le palais sous l'anneau des rois ; les toits à l'ouest, les jardins au nord-est, la porte du fleuve à l'est, le faubourg des teinturiers
hors les murs. Le prologue et les intérieurs du palais gardent leurs lieux. Valeurs [D]."""
import json
import math
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import atelier  # noqa: E402
import decor_capitale as decor  # noqa: E402
from forme import SIZE, X, Z, curve, noise, step  # noqa: E402
from monts import soften  # noqa: E402
from sol import Soil  # noqa: E402
from source import between_of  # noqa: E402

PLACE = "capitale_region"
V, C = decor.VILLE, decor.COUR[2]
T, J, P = decor.TOITS, decor.JARDINS, decor.TOUR
ROUTES = {
    "plaine": (4.0, [(0, 142, 3), (0, 124, 2.4), (0, 100, 2.2), (0, 78, 2.2), (0, 62, 2.8), (0, 52, V)]),
    "avenue": (5.0, [(0, 52, V), (0, 40, V), (0, 24, V), (0, 7, V), (0, -10, V), (0, -20, 4.4), (0, -26, 5.0), (0, -50, 14.6), (0, -56, C), (0, -64, C)]),
    "breche": (3.2, [(-20, 82, 2.2), (-34, 68, 2.4), (-42, 56, 3.0), (-42, 46, 3.8), (-40, 34, V), (-30, 22, V), (-16, 13, V), (-8, 9, V)]),
    "rue_ouest": (3.4, [(-8, 4, V), (-20, 3.4, V), (-34, 3, V), (-50, -2, 4.4), (-68, -4, 4.2), (-84, -4, V), (-96, -4, 3.8)]),
    "toits": (3.0, [(-50, -2, 4.4), (-62, -14, 6), (-70, -28, 8.4), (-68, -42, 11), (-58, -48, 12), (-54, -52, T[2])]),
    "rue_est": (3.4, [(8, 4, V), (22, 3, V), (38, 1, 4.6), (54, -5, 5.8), (70, -12, 7), (82, -17, P[2])]),
    "rue_nord": (2.8, [(-34, 3, V), (-44, 14, V), (-58, 22, V), (-72, 18, V), (-68, -4, 4.2)]), "rue_sud": (2.8, [(38, 1, 4.6), (46, 14, 4.2), (40, 28, V), (24, 32, V), (10, 26, V), (0, 24, V)]),
    "jardins": (3.0, [(10, -76, C), (22, -80, 14.4), (34, -86, 12), (44, -90, 9.4), (52, -93, 7.4), (56, -98, J[2])]),
    "quai": (2.8, [(56, -108, J[2]), (56, -117, 6.4), (61, -125, 4.4), (74, -122.6, 2.0), (90, -108, 1.6), (99, -88, 1.8), (101, -66, 2.6), (98, -46, 4.8), (94, -34, 7), (92, -26, P[2])]),
    "ouest_haut": (2.6, [(-54, -70, T[2]), (-54, -76.4, 12), (-46, -78.6, 12.6), (-32, -76, 14.2), (-14, -76, C)]),
    "faubourg": (3.0, [(0, 100, 2.2), (-24, 96, 2.0), (-50, 92, 1.8), (-76, 86, 2.0), (-94, 82, 2.4), (-108, 80, 2.4)]), "poterne": (2.6, [(-108, 72, 2.4), (-112, 52, 2.6), (-110, 28, 3.2), (-106, 8, 3.6), (-96, -4, 3.8)]),
}
PALIERS = {
    "arrivee": (0, 140, 6, 3), "plaine": (0, 100, 17, 2.2), "modou": (0, 74, 8, 2.2), "porte": (0, 50, 6, V), "breche": (-41, 38, 9, V), "marche": (0, 7, 17, V), "cour": (*decor.COUR[:2], 19, C), "palais": (0, -94, 10, C), "toits": (T[0], T[1], 14, T[2]),
    "jardins": (J[0], J[1], 14, J[2]), "tour": (P[0], P[1], 12.4, P[2]), "faubourg": (-108, 80, 17, 2.4),
}
FLEUVE = [(30, -149), (52, -142), (84, -137), (108, -122), (121, -96), (124, -60), (121, -20), (124, 20), (130, 60), (128, 100), (134, 149)]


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
    d = np.min(np.stack([np.hypot(X - x, Z - z) for x, z, _ in river[::4]]), 0) + 2.4 * noise(20, 91) + 1.2 * noise(8, 92)
    land = between_of(ROUTES, X, Z)
    away = atelier.distance_transform_edt(~path_mask())
    town = step(-96, -90, X) * step(90, 84, X) * step(48, 44, Z)
    land += (1 - town) * (1.2 * noise(18, 93) + .5 * noise(7, 94)) + town * .25 * noise(9, 95)
    crag = step(-88, -104, Z) * step(14, 40, away) * step(48, 30, np.abs(X + 10))                       # l'éperon derrière le palais
    west = step(-108, -132, X) * step(40, 10, Z)
    land += 16 * crag * (.8 + .5 * noise(15, 96)) + 13 * west * (.8 + .5 * noise(17, 97))
    for (ax, az), (bx, bz) in decor.MURS:                                                                # la semelle du rempart, à plat
        q = np.hypot(np.maximum(np.maximum(min(ax, bx) - X, X - max(ax, bx)), 0), np.maximum(np.maximum(min(az, bz) - Z, Z - max(az, bz)), 0))
        flat = 1 - step(3, 8, q)
        land = land * (1 - flat) + (V - .3) * flat
    bank = step(12, 18, d)
    h = -4.0 * (1 - bank) + land * bank
    lip = np.minimum(150 - np.abs(X), 150 - np.abs(Z)) + 5 * noise(19, 66) + 2 * noise(8, 67)
    h += 9 * (1 - step(2, 14, lip)) * step(14, 26, d)
    h, kind = atelier.carve(h, ROUTES, PALIERS, (), 3.0)
    h = soften(h, kind)
    kind = np.where((h < -.2) & (kind == atelier.HERBE), atelier.LIT, kind)
    kind, slope = atelier.slopes(h, kind, .9)
    return h, kind, slope, d, town > .5


FINDS = [("plaine", 27, 118, 45), ("tranchee", -31, 82, "baume"), ("faubourg", -121, 77.6, 50), ("poterne", -117, 40, "remede"), ("marche", 11, 26, 40), ("ruelle", -76, 13, "tonique"), ("sud", 51, 20, 55), ("toits", -44.4, -71.6, 60), ("escalier", 8.6, -57, "baume"),
         ("cour", -16.6, -84, 70), ("jardin", 65, -112, "remede"), ("quai", 84, -118, 60), ("port", 104, -76, 45), ("tour", 84, -11.6, "sel_de_reveil"), ("ouest", -62, 27, 35)]
LUEURS = {"moments": {"matin": .4, "jour": .12, "soir": .9, "nuit": 1.0}, "couleur": "ffb058", "maisons": [f"maison_{i}" for i in range(46)] + [f"faubourg_{i}" for i in range(5)] + ["toit_maison", "palais"],
          "taches": [[0, -76, 13, "ffb058"], [0, -92, 8, "ffd890"], [0, 7, 12, "ffb058"], [0, 48, 6, "ffb058"], [-17, -25, 6, "30d0c4"], [17, -25, 6, "30d0c4"], [56, -104, 9, "30d0c4"], [92, -20, 8, "ff9a4c"], [-108, 80, 9, "ffb058"], [-54, -62, 7, "ffb058"], [7, 124, 7, "ffa04c"]]}
# Lumière [D] : la capitale vit au couchant, pourpre et or, comme sur l'image cible ; la nuit, lanternes et veines.
LUMIERE = {
    "matin": {"ciel_energie": .8, "energie": 1.8, "elevation": 15, "azimut": 100, "soleil": "#FFCF9C", "ambiance": "#8E8CA8", "brouillard": {"densite": .0034, "couleur": "#E0C8BC"}, "contraste": 1.08, "saturation": 1.1, "brume_altitude": 1.0, "brume_basse": .08,
              "contre_jour": {"couleur": "#9CAEE8", "energie": .32}, "meteo_visuelle": ["poussiere_doree"]},
    "jour": {"ciel_energie": .6, "energie": 1.65, "elevation": 50, "azimut": 206, "soleil": "#FFF0D2", "ambiance": "#94929C", "brouillard": {"densite": .0032, "couleur": "#D0CCCC"}, "contraste": 1.1, "saturation": 1.14, "brume_altitude": .4, "brume_basse": .04,
             "contre_jour": {"couleur": "#94B0DC", "energie": .28}, "meteo_visuelle": ["poussiere_doree"]},
    "soir": {"ciel_energie": .9, "energie": 1.7, "elevation": 11, "azimut": 236, "soleil": "#FF9A58", "ambiance": "#80709C", "brouillard": {"densite": .0046, "couleur": "#B07C94"}, "contraste": 1.08, "saturation": 1.0, "brume_altitude": .4, "brume_basse": .06,
             "contre_jour": {"couleur": "#8C90F0", "energie": .44}},
    "nuit": {"energie": 1.05, "elevation": 42, "azimut": 196, "soleil": "#98B4F0", "ambiance": "#54689C", "brouillard": {"densite": .0044, "couleur": "#1E2848"}, "brume_altitude": .4, "brume_basse": .05, "exposition": 1.18,
             "contre_jour": {"couleur": "#FFB468", "energie": .3}},
}
FEET = {"tour_rempart": .9, "maison_ekondo": .9, "maison_ekondo_claire": .9, "maison_ekondo_haute": .86, "maison_arcades": .82, "monolithe": .9, "etal_ekondo": .7, "vasque_feu": .8, "grand_tambour": .9, "banniere_palais": .7, "cuves_teinture": .9, "toile_aube": .9, "tente_conseil": .9,
        "charrette": .8, "palissade_lance": .7, "jarres_monts": .9, "jarres_fleuve": .9, "sechoir_filets": .7, "tour_chaine": .9, "lanterne_ekondo": .9, "jardin_suspendu": .6, "frangipanier": .2, "rocher_monts": .8}


COURONNEMENT_SOIR = {'soleil': '#FFD2AD', 'energie': 1.4, 'ambiance': '#9696AE', 'exposition': 1.0, 'contraste': 1.04, 'contre_jour': {'couleur': '#A7B7D6', 'energie': 0.35}}
COURONNEMENT_CLE = {'plans': ['rapproche', 'gros_plan', 'insert'], 'couleur': 'e4e9f2', 'energie': {'rapproche': 1.35, 'gros_plan': 1.6, 'insert': 1.0}}

SIEGE_SOIR = {'soleil': '#FFE0C0', 'energie': 1.25, 'ambiance': '#9A9AA8', 'saturation': 0.95, 'contraste': 1.02, 'exposition': 1.0, 'contre_jour': {'couleur': '#A7B7D6', 'energie': 0.32}}

def main():
    h, kind, slope, deep, town = relief()
    atelier.write_map(PLACE, h, kind, "capitale")
    pieces = decor.placed()
    road = atelier.distance_transform_edt(kind != atelier.CHEMIN)
    foot = lambda q: (q["position"][0], q["position"][2], q["taille"][0] * (.6 if q["type"] in FEET else .3))
    pieces += decor.houses(h, slope, road, [foot(q) for q in pieces if not q["type"].startswith(("dallage", "anneau", "volee", "rempart"))] + [(x, z, r * .9) for x, z, r, _ in PALIERS.values()] + [(x, z, 1.5) for _, x, z, _ in FINDS])
    homes = [foot(q) for q in pieces if q["type"] in (*FEET, "grande_roue", "arche_rois", "parapet_ekondo", "porte_ekondo")] + [(x, -103, 9) for x in (-18, -8, 8, 18)]
    walls = [(ax + (bx - ax) * t, az + (bz - az) * t, 3.0) for (ax, az), (bx, bz) in decor.MURS for t in np.linspace(0, 1, 24)]
    stair = [(x, z, 3.4) for x in (-7, 7) for z in (-30, -36, -42, -48)]
    solid = homes + walls + stair + [(x, z, r * .92) for x, z, r, _ in PALIERS.values()] + [(x, z, 1.5) for _, x, z, _ in FINDS]
    free = lambda x, z: not any(math.hypot(x - a, z - b) < r + .3 for a, b, r in homes + walls + stair)
    pieces += atelier.lamps("lanterne_ekondo", ROUTES, ("avenue", "rue_ouest", "rue_est", "rue_nord", "rue_sud", "toits", "jardins", "quai", "poterne"), free, 30, .6)
    for i, (x, z) in enumerate([(-11, 17), (11, 17), (-12, -7), (12, -7), (-6, -62), (6, -62), (-16.4, -66), (16.4, -66), (47, -96), (65, -96), (84, -28), (84, -10), (-100, 88), (-98, 76), (-112, 70), (-64, -52), (-44, -52)]):
        pieces.append(atelier.piece(f"lampe_place_{i}", "lanterne_ekondo", x, z, .6, 70 * i))
    dry = h > .2
    sows, blocs = atelier.scatter(decor.semis(dry & (Z > 52), town & dry, (h < .1) & (h > -.95), dry & ~town & (Z < 52)), kind, slope, solid, 8, False)
    s = Soil(SIZE)
    for width, pts in ROUTES.values():
        s.track([tuple(p[:2]) for p in curve(pts)[::4]], width * 1.2)
    for name, (x, z, r, _) in PALIERS.items():
        s.yard(x, z, r * .86, .95)
    for q in pieces:
        if q["type"].startswith("maison") or q["type"] in ("tour_rempart", "monolithe"):
            x, _, z = q["position"]
            s.yard(x, z, q["taille"][0] * .8, .8)
            s.shade(x, z, q["taille"][0], q["taille"][0], 0, .45, 1.0)
        elif q["type"] == "rempart":
            s.shade(q["position"][0], q["position"][2], *((q["taille"][0], 5) if q["yaw_deg"] % 180 == 0 else (5, q["taille"][0])), 0, .5, 1.6)
    s.hollows(np.maximum(h, -1), 1.0)
    s.save(os.path.join(atelier.ROOT, "assets/decor/capitale/textures/capitale_sol.png"))
    base = json.load(open(os.path.join(atelier.ROOT, "data/lieux/plaine_siege.json")))
    fall = lambda name, x, y, z, wide, tall: {"id": name, "haut": [x, y, z], "largeur": wide, "hauteur": tall, "yaw_deg": 0, "couleur": "b8dade", "bruine": 14}
    place = {
        "_doc": "Région continue d'Ekondo, la capitale (tools/region/capitale.py) : sept lieux des chapitres 12 à 14 en un seul morceau. Le fleuve est à zéro. Valeurs [D].",
        "id": PLACE, "nom": "Ekondo", "contexte": "La capitale", "plein_air": True, "climat": {**{k: v for k, v in base["climat"].items() if k != "etalonnage"}, "etalonnage": LUMIERE},
        "lointain": {"origine": [0, 0], "altitude": -4, "cap_deg": 0, "reperes": False},
        "size": {"width": SIZE, "depth": SIZE, "height": 90.0}, "spawn": {"position": [0, 3, 138], "yaw": 0.0},
        "palette": base["palette"], "surfaces": base["surfaces"], "region": PLACE, "sol": "res://assets/decor/capitale/textures/capitale_sol.png",
        "matieres": {**{k: f"res://assets/decor/{v}.jpg" for k, v in (("herbe", "hautes_terres/textures/herbe_altitude"), ("laterite", "hautes_terres/textures/terre_grise"), ("strates", "lacs/textures/berge_argile"))}, "herbe_teinte": "ccd098", "terre_teinte": "e2b894", "roche_teinte": "d89c80"},
        "herbes": {"pied": "3a4a20", "pointe": "c8b464", "verte": "7a9840"},
        "nappes": [{"id": "fleuve", "centre": [84, 0], "taille": [130, 300], "y": 0, "yaw_deg": 0, "opacite": .84, "couleur": "7a94a4", "fond": "243a4a"}],
        "ruisseaux": [{"id": "canal", "points": [[-40, -25, 4.3], [-26, -25, 4.3], [-10, -25, 4.25], [-3, -22.4, 3.9], [3, -22.4, 3.9], [10, -25, 4.25], [26, -25, 4.2], [40, -25, 4.0]], "largeur": 3.2, "vitesse": 1.4, "ecume": .4, "couleur": "6fc0c4", "fond": "1c4c5c"}],
        "cascades": [fall("chute_o", -17, 13.4, -30.4, 2.6, 9.4), fall("chute_e", 17, 13.4, -30.4, 2.6, 9.4)],
        "props": [{"id": "foyer", "model": "res://assets/decor/chapitre1/foyer_pierre.glb", "position": [7, 0, 124], "yaw_deg": 0, "height": .5, "collider": "box"}],
        "trouvailles": atelier.finds(FINDS), "batisses": pieces, "semis_region": sows, "blocs": blocs, "hangings": [], "lueurs": LUEURS, "zones": [], "torches": [],
    }
    # La fête finale garde le soir du récit, avec des peaux moins orangées ; les autres moments restent identiques.
    place["eclairages"] = {"couronnement": {"climat": {**place["climat"], "etalonnage": {**LUMIERE, "soir": {**LUMIERE["soir"], **COURONNEMENT_SOIR}}}, "dialogue_lumiere": COURONNEMENT_CLE}}
    place["climat"]["etalonnages_conditionnels"] = [{"si": "ch14.etape", "etalonnage": {"soir": SIEGE_SOIR}}]
    atelier.write(f"data/lieux/{PLACE}.json", place, 1)
    walk = lambda name, back=False: [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in curve(ROUTES[name][1])[::14]][::-1 if back else 1]
    ring = lambda *pts: [list(p) for p in pts]
    steps = (walk("plaine")[:1] + ring((3, 130), (4, 116), (0, 104)) + walk("faubourg") + walk("poterne") + walk("rue_ouest", True)[:4] + walk("rue_nord", True)[1:] + walk("rue_ouest", True)[-3:] + ring((-6, 5)) + walk("avenue")[5:] + walk("jardins") + walk("quai") + walk("rue_est", True) + ring((38, 1)) + walk("rue_sud") + ring((0, 8), (-8, 4)) + walk("rue_ouest")[:5]
             + walk("toits") + ring((-54, -66)) + walk("ouest_haut") + ring((-4, -72)) + walk("avenue", True)[1:-6] + ring((-8, 9)) + walk("breche", True) + ring((-8, 84)) + walk("plaine")[-5:] + walk("avenue")[:3])
    atelier.write(f"data/bot/{PLACE}.json", {"_doc": "Écrit par tools/region/capitale.py : le bot parcourt Ekondo, plaine, faubourg, ville, palais, jardins, port, toits et brèche, sans écran noir. Points en mètres (x, z).",
                                             "place": PLACE, "waypoints": steps, "arrive_radius": 1.2, "run": True, "timeout_s": 1800.0, "stuck_s": 5.0, "expect_flags": []})
    for problem in atelier.blocked(steps, blocs, pieces, FEET, FINDS):
        print("CHEMIN BARRÉ :", problem)
    atelier.report(h, ROUTES)
    print("hauteurs", h.min().round(1), h.max().round(1), "collisions", len(blocs), "pièces", len(pieces), "maisons", sum(q["id"].startswith("maison_") for q in pieces), {q["piece"]: len(q["points"]) for q in sows})
    if len(sys.argv) > 1:
        atelier.preview(sys.argv[1], h, np.where(h < 0, 4, kind), pieces, sows, [[150, 160, 96], [226, 176, 140], [176, 120, 96], [170, 140, 80], [104, 146, 170]],
                        {"rempart": "#a03818", "tour_rempart": "#702008", "porte_ekondo": "#702008", "palais_ekondo": "#ffd080", "anneau_ekondo": "#00000000", "grande_roue": "#ffd020", "monolithe": "#30e0d0", "arche_rois": "#30e0d0", "palmier_royal": "#2f6a40", "jeune_arbre": "#3f7a50", "lanterne_ekondo": "#ffd080",
                         **{k: "#e8a040" for k in ("maison_ekondo", "maison_ekondo_claire", "maison_ekondo_haute", "maison_arcades")}, "etal_ekondo": "#8030a0", "dallage_monts": "#00000000", "volee_royale": "#fff0d0"})


if __name__ == "__main__":
    main()
