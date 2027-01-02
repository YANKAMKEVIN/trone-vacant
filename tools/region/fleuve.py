#!/usr/bin/env python3
"""Région du Grand Fleuve (chapitre 9), modelée dans Blender : écrit le relief, le lieu et le parcours du bot.

    python3 tools/region/fleuve.py [apercu.png]

L'eau est à zéro. Presque partout on a pied : on patauge jusqu'aux genoux et l'on remonte où l'on veut ; seul le chenal est profond, bordé de
collisions cachées. Itôndo tient sur des terrasses de rondins au centre ; la piste au sud, la mangrove à l'ouest, les îles et le gué au nord, les
salines à l'est, le péage et sa chaîne au nord-est, les Vannes au sud-est, l'île aux Palétuviers au sud-ouest. Valeurs [D]."""
import json
import math
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import atelier  # noqa: E402
import decor_fleuve as decor  # noqa: E402
import fleuve_stage_clearance  # noqa: E402
from forme import SIZE, X, Z, curve, near, noise, step  # noqa: E402
from sol import Soil  # noqa: E402

PLACE = "fleuve_region"
Q = decor.PONT
ROUTES = {
    "piste": (3.2, [(0, 142, 10), (14, 128, 9), (22, 112, 7.4), (8, 98, 6), (-6, 86, 4.6), (-2, 72, 3.2), (0, 58, 2), (0, 47, Q)]),
    "mangrove": (2.6, [(-46, 2, 1.2), (-60, 12, .5), (-76, 8, .4), (-92, -4, .4), (-96, -20, .7), (-90, -36, .6)]),
    "racines": (1.8, [(-92, -4, .4), (-103, -8, .4), (-114, -10, .5)]),
    "royale": (1.6, [(-60, 12, .5), (-65, 22, .3), (-68, 34, .4)]),
    "iles": (2.6, [(-90, -36, .6), (-80, -54, 1.6), (-64, -70, 1.6), (-50, -84, 1.4), (-40, -92, 1.2)]),
    "gue": (3.4, [(-40, -92, 1.2), (-28, -98, .2), (-14, -98, -.22), (0, -90, -.25), (8, -78, -.2), (6, -64, .6), (0, -48, 1.3), (0, -40, Q)]),
    "salines": (3.0, [(48, 22, Q), (62, 28, 1.8), (78, 34, 2), (92, 38, 2.2), (104, 45, 2.8)]),
    "pointe": (2.8, [(78, 34, 2), (84, 24, 1.8), (86, 12, Q)]),
    "digue": (2.8, [(104, 45, 2.8), (116, 60, 4), (122, 80, 5.4), (116, 100, 5.6), (100, 113, 5.6)]),
    # Boucles.
    "retour_digue": (1.8, [(100, 113, 5.6), (80, 122, 6.6), (52, 120, 7.4), (22, 112, 7.4)]),
    "paletuviers": (1.8, [(-6, 86, 4.6), (-30, 88, 3), (-56, 84, 1.4), (-84, 78, .7), (-102, 72, 1.4)]),
    "chenal_ouest": (1.8, [(-102, 72, 1.4), (-112, 50, .4), (-104, 26, .3), (-92, -4, .4)]),
}
# Quais de rondins : le relief porte, les planches couvrent. Bords à pic.
QUAIS = {
    "sud": (2.4, [(0, 47, Q), (0, 32, Q), (0, 16, Q)]), "passeur": (2.4, [(9.5, 9, Q), (17, 11.5, Q)]), "marche": (2.4, [(-9.5, 11, Q), (-15, 14, Q)]), "nord": (2.4, [(0, -4, Q), (0, -13, Q)]),
    "est": (2.4, [(9, -.5, Q), (15, -5, Q)]), "ouest": (2.4, [(-9.5, 1, Q), (-15, -2.6, Q)]), "sortie_est": (2.4, [(30.5, 16, Q), (48, 22, Q)]), "sortie_ouest": (2.4, [(-27.5, -4, Q), (-46, 2, Q)]), "sortie_nord": (2.4, [(0, -25, Q), (0, -41, Q)]),
    "ponton": (2.4, [(86, 12, Q), (87, 2, Q), (90, -8, Q), (90.4, -18.6, Q)]),
}
PALIERS = {
    "arrivee": (0, 141, 6, 10), "crocos": (18, 113, 6, 7.4), "moustiques": (-5, 85, 6, 4.6), "mangrove_1": (-73, 9, 5.5, .5), "mangrove_2": (-95, -18, 5.5, .7), "akwa": (-114, -10, 6, .5), "royale": (-67, 35, 4, .4),
    "iles_berge": (-82, -51, 6, 1.6), "fromager": (-84, -64, 5, 1.8), "grand_crocodile": (-54, -81, 6.5, 1.4), "hippos": (-24, -98, 6, .1), "epreuve": (-3, -92, 6.5, -.22),
    "salines": (80, 34, 7, 2), "ponton_1": (87, 3, 5.5, Q), "cour": (91, -33, 11, 2.2), "bastion": (111, -37, 8.5, 3.4), "sel": (100, 42, 5, 2.6),
    "vannes_1": (117, 62, 5.5, 4.2), "vannes_2": (121, 86, 5.5, 5.5), "glyphes": (100, 112, 7, 5.6), "embuscade": (-102, 70, 8, 1.4),
}
ILES = [(-76, -60, 19, 1.7), (-54, -80, 16, 1.6), (-40, -93, 11, 1.2), (30, -38, 9, 1.0), (-46, 40, 10, 1.5), (58, -22, 9, 1.1), (-102, 72, 17, 1.6), (44, 40, 8, .9), (-28, -62, 9, 1.1), (30, 62, 10, 2.0), (-30, 60, 9, 1.4), (62, -48, 10, 1.6), (-120, -50, 16, 1.3), (-66, 60, 9, 1.0)]
CHENAL = [(-60, -149), (-44, -126), (-20, -113), (6, -104), (26, -88), (50, -74), (76, -70), (100, -71), (126, -64), (149, -52)]
VANNES = [(124.5, 70, 96, 4.6), (125.5, 88, 86, 5.2), (113, 109, 40, 5.4)]


def relief():
    wobble = 15 * noise(34, 43) + 5 * noise(13, 48)
    deep = near([(x, z, 0) for x, z, _ in curve([(x, z, 0) for x, z in CHENAL])])[0]
    h = -.5 + .22 * noise(24, 41) + .12 * noise(8, 42)
    h += 10.5 * step(50, 138, Z + wobble) + .9 * step(44, 56, Z + wobble)                                       # la rive sud
    west = step(-50, -66, X + wobble) * step(-52, -36, Z) * step(66, 50, Z)
    h += west * (.32 + .55 * noise(11, 44) + .25 * noise(5, 45))                                                # vasières de la mangrove
    h += 2.6 * step(56, 68, X + wobble) * step(6, 18, Z + .6 * wobble)                                          # la rive des salines
    h += 2.2 * step(76, 84, X + .5 * wobble) * step(-20, -27, Z) * step(-58, -51, Z)                            # la Pointe
    h += 3.4 * step(100, 128, X + wobble) * step(-54, -40, Z)
    h += 5.0 * step(-104, -128, Z + .7 * wobble) * step(9, 16, deep)                                            # la rive nord, hors d'atteinte
    for x, z, r, top in ILES:
        d = np.hypot(X - x, Z - z) + 3.5 * noise(10, int(abs(x * 3 + z)) + 60)
        h = np.maximum(h, -.5 + (top + .5) * (1 - step(r * .45, r, d)))
    edge = np.minimum(150 - np.abs(X), 150 - np.abs(Z)) + 5 * noise(19, 46) + 2 * noise(8, 47)
    h += 9 * (1 - step(2, 12, edge)) * (1 - step(120, 138, Z) * (np.abs(X) < 16)) * step(6, 12, deep)
    h, kind = atelier.carve(h, ROUTES, PALIERS, (), 3.4)
    h, planks = atelier.carve(h, QUAIS, {k: (x, z, r - 1.5, Q) for k, (x, z, r) in decor.TERRASSES.items()}, (), 1.1)
    h = np.where(deep < 8.5, np.minimum(h, -3.4 + 3.1 * step(4.5, 8.5, deep)), h)
    kind = np.where(planks == atelier.CHEMIN, atelier.CHEMIN, kind)
    kind = np.where((h < -.12) & (kind == atelier.HERBE), atelier.LIT, kind)
    kind, slope = atelier.slopes(h, kind, 1.0)
    return h, kind, slope, planks, deep


def banks():
    """Collisions cachées des deux rives du chenal : le courant est trop fort pour y nager."""
    c, out = curve([(x, z, 0) for x, z in CHENAL]), []
    for side in (-1, 1):
        for i in range(8, len(c) - 8, 16):
            t = c[i + 8][:2] - c[i - 8][:2]
            t = t / np.hypot(*t)
            x, z = c[i][0] - t[1] * 8.2 * side, c[i][1] + t[0] * 8.2 * side
            out.append(atelier.hidden(f"courant_{side}_{i}", x, z, 9.4, .5, 5.0, math.degrees(math.atan2(-t[1], t[0])), -2.0, absolu=True))
    return out


FINDS = [("piste", 27, 116, 40), ("berge", -13, 80, "baume"), ("quai", -23, 20, 30), ("est", 24, -4.6, 35), ("mangrove", -84, 1, "baume"), ("racines", -118, -6, 60), ("iles", -70, -52, 50), ("nord", -59, -88, "tonique"),
         ("gue", 11, -72, 45), ("salines", 88, 45, 50), ("ponton", 84, -30, "baume"), ("pointe", 97, -30, 40), ("digue", 118, 95, 60), ("ile", -109, 77, "tonique"), ("chenal", -110, 44, 50), ("retour", 64, 125, 55)]
LUEURS = {"moments": {"matin": .3, "jour": .1, "soir": .75, "nuit": 1.0}, "couleur": "ffb05c", "maisons": [],
          "taches": [[0, 6, 8, "30c8d0"], [24, 14, 5, "ffb05c"], [-21, 17, 5, "ffb05c"], [21, -9, 5, "ffb05c"], [-21, -6, 5, "ffb05c"], [0, -19, 5, "ffb05c"], [91, -41, 6, "ff7a30"], [111, -42, 6, "30c8d0"], [100, 113, 6, "30c8d0"], [-68, 38, 6, "30c8d0"], [97, 35, 4, "ffb05c"]]}
# Lumière [D] : moiteur dorée, eau de nacre ; la nuit, les perles d'eau et les lampes se doublent dans le fleuve.
LUMIERE = {
    "matin": {"ciel_energie": .8, "energie": 1.6, "elevation": 16, "azimut": 112, "soleil": "#FFD9A0", "ambiance": "#7C93A0", "brouillard": {"densite": .0075, "couleur": "#D8CDB4"}, "brume_altitude": 1.0, "brume_basse": .05,
              "contre_jour": {"couleur": "#8AB4DC", "energie": .3}, "meteo_masquee": ["vapeur"]},
    "jour": {"ciel_energie": .62, "energie": 1.35, "elevation": 54, "azimut": 210, "soleil": "#FFEFC8", "ambiance": "#7E97A4", "brouillard": {"densite": .0045, "couleur": "#C4D2CC"}, "contraste": 1.08, "saturation": 1.05, "brume_altitude": -4, "brume_basse": .03,
             "contre_jour": {"couleur": "#90B8DC", "energie": .28}, "meteo_masquee": ["brume_chaleur"], "meteo_visuelle": ["poussiere_doree"]},
    "soir": {"energie": 1.7, "elevation": 9, "azimut": 236, "soleil": "#FF9F58", "ambiance": "#6E7090", "brouillard": {"densite": .0068, "couleur": "#D8976A"}, "contraste": 1.05, "brume_altitude": 0, "brume_basse": .05,
             "contre_jour": {"couleur": "#6E9AE0", "energie": .38}, "meteo_masquee": ["moustiques"], "meteo_visuelle": ["lucioles"]},
    "nuit": {"energie": 1.05, "elevation": 40, "azimut": 196, "soleil": "#8CB6EC", "ambiance": "#52749A", "brouillard": {"densite": .006, "couleur": "#1C3444"}, "brume_altitude": 0, "brume_basse": .05,
             "contre_jour": {"couleur": "#4FB8C8", "energie": .28}, "meteo_visuelle": ["lucioles"]},
}
FEET = {"coeur_eau": 1.0, "case_fleuve": .95, "case_fleuve_bleue": .95, "case_fleuve_haute": .95, "etal_poisson": .95, "sechoir_filets": .7, "jarres_fleuve": .9, "tas_sel": .95, "grenier_sel": .95, "tour_chaine": 1.0, "maison_peage": 1.0, "lampe_perle": 1.0, "galets_fleuve": .9}


def main():
    h, kind, slope, planks, deep = relief()
    atelier.write_map(PLACE, h, kind, "fleuve")
    pieces = decor.placed(None, VANNES) + atelier.quays("quai_rondins", QUAIS)
    homes = [(q["position"][0], q["position"][2], q["taille"][0] * .6) for q in pieces if q["type"] in FEET or q["type"] == "bassin_sel"]
    solid = homes + [(x, z, r * .85) for x, z, r, _ in PALIERS.values()] + [(x, z, r + 1) for x, z, r in decor.TERRASSES.values()] + [(-70, 40, 7)] + [(x, z, 1.5) for _, x, z, _ in FINDS]
    free = lambda x, z: not any(math.hypot(x - a, z - b) < r + .4 for a, b, r in homes)
    pieces += atelier.lamps("lampe_perle", ROUTES, ("piste", "mangrove", "iles", "salines", "pointe", "digue", "gue"), free, 34)
    for i, (x, z) in enumerate([(1.8, 40), (-1.8, 28), (8.6, 14.4), (-8.6, 13.8), (-10, 3.8), (8.2, -2.4), (30, 11), (18.6, 18.6), (-27, 21.4), (-15, 21), (-26.4, -2), (-16.6, -11), (26.6, -5), (17.4, -15), (4.4, -15), (-4.6, -23), (39, 21.2), (-37, 2.6), (1.8, -34), (88.6, 6), (88.5, -12), (83, -28), (99, -36), (104, -40), (107, -43), (-97, 66)]):
        pieces.append(atelier.piece(f"lampe_place_{i}", "lampe_perle", x, z, .3, 70 * i))
    shallow = (h < .15) & (h > -.9) & (deep > 10) & (planks == 0)
    sows, blocs = atelier.scatter(decor.semis(shallow, (h < .75) & (h > -.8) & (X < -50) & (Z > -52) & (deep > 11), (h > .5) & (planks == 0)), kind, slope, solid, 8, False)
    blocs += banks()
    s = Soil(SIZE)
    for width, pts in [*ROUTES.values(), *QUAIS.values()]:
        s.track([tuple(p[:2]) for p in curve(pts)[::4]], width * 1.15)
    for x, z, r, _ in PALIERS.values():
        s.yard(x, z, r * .72, .85)
    for x, z, r in decor.TERRASSES.values():
        s.yard(x, z, r * 1.1, 1.0)
    for q in pieces:
        if q["type"] in FEET and q["type"] not in ("lampe_perle", "galets_fleuve"):
            s.yard(q["position"][0], q["position"][2], q["taille"][0] * .7, .8)
    for q in pieces:
        if q["type"] == "bassin_sel":
            s.yard(q["position"][0], q["position"][2], 5.0, 1.0)
    s.hollows(h, 1.0)
    s.save(os.path.join(atelier.ROOT, "assets/decor/fleuve/textures/fleuve_sol.png"))
    base = json.load(open(os.path.join(atelier.ROOT, "data/lieux/itondo.json")))
    water = {"couleur": "4a8486", "fond": "1c3e46"}
    river = [[round(float(x), 1), round(float(z), 1), .05] for x, z, _ in curve([(x, z, 0) for x, z in CHENAL])[::8]]
    place = {
        "_doc": "Région continue du Grand Fleuve (tools/region/fleuve.py) : dix lieux du chapitre 9 en un seul morceau. L'eau est à zéro. Valeurs [D].",
        "id": PLACE, "nom": "Le Grand Fleuve", "contexte": "Le pays de l'eau", "plein_air": True, "climat": {**base["climat"], "etalonnage": LUMIERE},
        "lointain": {"origine": [0, 0], "altitude": -4, "cap_deg": 0, "reperes": False},
        "size": {"width": SIZE, "depth": SIZE, "height": 60.0}, "spawn": {"position": [0, 10, 141], "yaw": 0.0},
        "palette": base["palette"], "surfaces": base["surfaces"], "region": PLACE, "sol": "res://assets/decor/fleuve/textures/fleuve_sol.png",
        "matieres": {"herbe_teinte": "a4b48c", "terre_teinte": "a89c88", "roche_teinte": "a89c8c"},
        "herbes": {"pied": "31421f", "pointe": "a8ac56", "verte": "6b8a3a"},
        "nappes": [{"id": "lac", "centre": [0, 0], "taille": [300, 300], "y": 0, "yaw_deg": 0, "opacite": .84, **water}],
        "ruisseaux": [{"id": "chenal", "points": river, "largeur": 17, "vitesse": 1.9, "ecume": .5, "couleur": "6aa6a0", "fond": "1f4448"}],
        "props": [{"id": "foyer", "model": "res://assets/decor/chapitre1/foyer_pierre.glb", "position": [4.8, 0, 11.4], "yaw_deg": 0, "height": .5, "collider": "box"}],
        "trouvailles": atelier.finds(FINDS), "batisses": pieces, "semis_region": sows, "blocs": blocs, "hangings": [], "lueurs": LUEURS, "zones": [], "torches": [],
    }
    fleuve_stage_clearance.apply(place)
    atelier.write(f"data/lieux/{PLACE}.json", place, 1)
    walk = lambda name, back=False, of=ROUTES: [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in curve(of[name][1])[::14]][::-1 if back else 1]
    ring = lambda *pts: [list(p) for p in pts]
    round_heart = ring((0, 14), (-5, 10), (-6, 3), (-13, -1.5), (-21, -5))
    steps = (walk("piste") + ring((0, 40), (0, 24)) + round_heart + ring((-28, -4), (-46, 2)) + walk("mangrove")[:-6] + walk("racines") + walk("racines", True) + walk("mangrove")[-7:] + walk("iles") + walk("gue") + ring((0, -30), (0, -13), (0, -3), (5, 1), (7, 7), (17, 11.5), (24, 13), (31, 16), (48, 22))
             + walk("salines") + walk("digue") + walk("retour_digue") + walk("piste")[4:8] + walk("paletuviers") + walk("chenal_ouest") + walk("mangrove", True)[-8:] + ring((-46, 2), (-28, -4), (-14, -2), (-10, .7), (-6, -1.2), (0, -2.4), (6, -1.4), (7.8, 4), (9.4, 9), (17, 11.5), (24, 13), (31, 16), (48, 22))
             + walk("salines")[:6] + walk("pointe") + ring((87, 2), (90, -8), (90.4, -18), (91, -33.4), (102, -35), (109, -37)))
    atelier.write(f"data/bot/{PLACE}.json", {"_doc": "Écrit par tools/region/fleuve.py : le bot parcourt tout le Grand Fleuve, quais, îles, gué et digue, sans écran noir. Points en mètres (x, z).",
                                             "place": PLACE, "waypoints": steps, "arrive_radius": 1.2, "run": True, "timeout_s": 1200.0, "stuck_s": 5.0, "expect_flags": []})
    for problem in atelier.blocked(steps, blocs, pieces, FEET, FINDS):
        print("CHEMIN BARRÉ :", problem)
    atelier.report(h, {**ROUTES, **QUAIS})
    print("hauteurs", h.min().round(1), h.max().round(1), "collisions", len(blocs), "pièces", len(pieces), {q["piece"]: len(q["points"]) for q in sows})
    if len(sys.argv) > 1:
        view = np.where(h < 0, 4, kind)
        atelier.preview(sys.argv[1], h, np.where(deep < 8, 2, view), pieces, sows, [[150, 160, 90], [196, 150, 104], [40, 80, 96], [170, 140, 80], [96, 160, 160]],
                        {"case_fleuve": "#7a4a2a", "case_fleuve_bleue": "#3a6a9a", "case_fleuve_haute": "#7a4a2a", "terrasse_eau": "#c8a878", "quai_rondins": "#c8a878", "bassin_sel": "#f0c8c0", "tas_sel": "#ffffff", "paletuvier": "#2f5a30",
                         "paletuvier_b": "#2f5a30", "papyrus": "#7a9a3a", "roseliere": "#8a9a4a", "nenuphars": "#3a8a50", "tour_chaine": "#d08040", "fromager_b": "#3f5c28", "lampe_perle": "#ffd080"})


if __name__ == "__main__":
    main()
