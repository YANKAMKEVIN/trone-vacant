"""Décor d'Ekondo, la capitale : pièces posées et semées, lues par [capitale.py]. Valeurs [D]."""
import math

import numpy as np

from atelier import piece, toward

VILLE, COUR, PALAIS = 4.0, (0, -76, 15.0), (0, -103)
TOITS, JARDINS, TOUR = (-54, -62, 12.0), (56, -104, 7.0), (92, -20, 8.0)
BRECHE = (-42, 46)                       # trou du mur sud
# Lignes du rempart (de, à), droites, un morceau tous les seize mètres.
MURS = [((-94, 46), (-50, 46)), ((-34, 46), (-8.6, 46)), ((8.6, 46), (88, 46)), ((-94, 46), (-94, 6)), ((-94, -14), (-94, -98)), ((88, 46), (88, -8))]
TOURS = [(-94, 46), (-52, 46), (-32, 46), (28, 46), (58, 46), (88, 46), (-94, 8), (-94, -16), (-94, -56), (-94, -98), (88, 14)]
MARCHE = [(-14.6, 19.4, 50), (-15, 6, 90), (-13, -2, 120), (13, 14, -60), (15, 6, -90), (13, -2, -120), (-9, 21, 20), (9, 21, -20)]


def ramparts():
    out = []
    for w, ((ax, az), (bx, bz)) in enumerate(MURS):
        long = math.hypot(bx - ax, bz - az)
        n = max(1, round(long / 15.6))
        for i in range(n):
            t = (i + .5) / n
            yaw = 0 if az == bz else 90
            out.append(piece(f"rempart_{w}_{i}", "rempart", ax + (bx - ax) * t, az + (bz - az) * t, long / n + .4, yaw + (180 if az == bz else 0), VILLE, absolu=True))
    return out + [piece(f"tour_{i}", "tour_rempart", x, z, 6.0, 0, VILLE, absolu=True) for i, (x, z) in enumerate(TOURS)]


def houses(h, slope, road, solid):
    """Les maisons de la ville basse : tirées au sort le long des rues, la porte vers la rue la plus proche."""
    rng, spots, out = np.random.default_rng(31), [], []
    path = np.argwhere(road < 1)
    for _ in range(12000):
        if len(spots) >= 46:
            break
        x, z = rng.uniform(-88, 82), rng.uniform(-62, 40)
        j, i = int(round(z + 150)), int(round(x + 150))
        if not 5.6 < road[j, i] < 24 or slope[j, i] > .3 or abs(x) < 27 and z < -12 or x > 76:
            continue
        if any((x - a) ** 2 + (z - b) ** 2 < (r + 4.4) ** 2 for a, b, r in solid) or any((x - a) ** 2 + (z - b) ** 2 < 10.4 ** 2 for a, b in spots):
            continue
        spots.append((x, z))
        near = path[np.argmin((path[:, 1] - 150 - x) ** 2 + (path[:, 0] - 150 - z) ** 2)]
        kind, size = (("maison_ekondo", 6.8), ("maison_ekondo_haute", 7.6), ("maison_ekondo_claire", 6.2), ("maison_arcades", 9.2))[len(spots) % 4]
        out.append(piece(f"maison_{len(spots) - 1}", kind, x, z, size, toward(x, z, near[1] - 150, near[0] - 150)))
    return out


def placed():
    on = lambda name, kind, x, z, size, yaw, y: piece(name, kind, x, z, size, yaw, y, absolu=True)
    out = ramparts() + [on("porte_sud", "porte_ekondo", 0, 46, 17.0, 0, VILLE)]
    # Le palais, l'anneau des rois, le grand escalier et ses roues.
    out += [on("palais", "palais_ekondo", *PALAIS, 46.8, 0, COUR[2]), on("anneau", "anneau_ekondo", 0, -96, 63.4, 0, 50.0)]
    out += [on(f"volee_{i}", "volee_royale", 0, -29 - 6 * i, 12.0, 0, 5.0 + 2.4 * i) for i in range(4)]
    out += [on("roue_o", "grande_roue", -17, -25, 9.4, 0, 3.2), on("roue_e", "grande_roue", 17, -25, 9.4, 0, 3.2)]
    out += [piece(f"suspendu_{i}", "jardin_suspendu", x, z, 6.3, yaw) for i, (x, z, yaw) in enumerate([(-13, -36, 0), (13, -36, 0), (-13, -46, 0), (13, -46, 0), (-22, -52, 0), (22, -52, 0), (-20, -36, 0), (20, -36, 0), (-9, -22.6, 0), (9, -22.6, 0)])]
    # La grande cour : tambours, vasques, bannières.
    out += [piece(f"vasque_{i}", "vasque_feu", x, z, 2.3, 0) for i, (x, z) in enumerate([(-11, -66), (11, -66), (-8, -92), (8, -92)])]
    out += [piece(f"tambour_{i}", "grand_tambour", x, z, 2.4, yaw) for i, (x, z, yaw) in enumerate([(-16.4, -70.4, 80), (-16.6, -81.4, 110), (16.4, -70.4, -80), (16.6, -81, -110)])]
    out += [piece(f"banniere_{i}", "banniere_palais", x, z, 1.4, yaw) for i, (x, z, yaw) in enumerate([(-14, -86, 40), (14, -86, -40), (-7.4, -57, 0), (7.4, -57, 0), (-6, 39, 0), (6, 39, 0), (-6, 31, 0), (6, 31, 0)])]
    out.append(piece("dallage_cour", "dallage_monts", COUR[0], COUR[1], 30.0, 0))
    # Le marché royal, au pied des roues.
    out += [piece(f"etal_{i}", "etal_ekondo", x, z, 4.4, yaw) for i, (x, z, yaw) in enumerate(MARCHE)] + [piece("dallage_marche", "dallage_monts", 0, 7, 22.0, 0)]
    # Les pierres des rois, veines endormies.
    out += [piece(f"monolithe_{i}", "monolithe", x, z, 4.2 + .5 * (i % 3), yaw) for i, (x, z, yaw) in enumerate([(-34, -30, 20), (36, -34, -20), (-74, -30, 60), (72, -52, -60), (-28, -110, 40), (30, -112, -40), (-120, 112, 60), (60, 88, -20)])]
    out += [piece(f"arche_{i}", "arche_rois", x, z, 9.0, yaw) for i, (x, z, yaw) in enumerate([(-28, 3.4, 90), (30, 3, 90), (30.6, -84.4, 100), (-34, -76, 80)])]
    # Les toits d'Ekondo : une terrasse de parapets, ses jarres de pluie.
    x, z, _ = TOITS
    out += [piece(f"toit_{i}", "parapet_ekondo", x + a, z + b, 8.0, yaw) for i, (a, b, yaw) in enumerate([(-8, 12.4, 0), (8, 12.4, 0), (-8, -12.4, 0), (8, -12.4, 0), (-12.4, -8, 90), (-12.4, 0, 90), (-12.4, 8, 90), (12.4, -8, 90), (12.4, 0, 90), (12.4, 8, 90)])]
    out += [piece("jarre_o", "jarres_monts", x - 9.4, z + .2, 2.2, 90), piece("jarre_e", "jarres_monts", x + 9.4, z - 6.8, 2.2, -90), piece("toit_maison", "maison_arcades", x, z - 24.4, 9.2, 0)]
    # Les jardins du fleuve : leur porte, le bassin, les manguiers.
    x, z, _ = JARDINS
    out += [piece("porte_fleuve", "arche_rois", x, z - 13.4, 9.0, 0)] + [piece(f"clos_{i}", "parapet_ekondo", x + a, z + b, 8.0, yaw) for i, (a, b, yaw) in enumerate([(-8.6, -13.2, 0), (8.6, -13.2, 0), (-12.6, -8, 90), (-12.6, 0, 90), (12.6, -8, 90), (12.6, 0, 90), (12.6, 8, 90)])]
    out += [piece(f"manguier_{i}", "frangipanier", x + a, z + b, 4.4, 60 * i) for i, (a, b) in enumerate([(-7.4, -7.6), (7.2, 5.4), (-8, 5), (8, -8)])] + [piece("jardin_o", "jardin_suspendu", x - 9.6, z - 1.4, 6.3, 90), piece("jardin_e", "jardin_suspendu", x + 9.8, z - 1, 6.3, 90)]
    # La porte du fleuve : la tour de la chaîne, au-dessus du port.
    x, z, _ = TOUR
    out += [piece("chaine", "tour_chaine", x + 13, z - 6, 9.0, -90)] + [piece(f"quai_{i}", "parapet_ekondo", x + a, z + b, 8.0, yaw) for i, (a, b, yaw) in enumerate([(-9.4, -11.4, 0), (11.4, 4, 90), (-8, 11.4, 0), (4, 11.4, 0)])]
    out += [piece("port_jarres_0", "jarres_fleuve", x - 9, z + 8.6, 2.6, 30), piece("port_jarres_1", "jarres_fleuve", x + 8.6, z + 8.8, 2.6, 200), piece("port_filets", "sechoir_filets", x - 9.6, z - 6.4, 4.4, 70), piece("port_charrette", "charrette", x + 3, z + 9, 3.4, 160)]
    out += [on(f"pirogue_{i}", "pirogue_roseaux", a, b, 5.0, yaw, .02) for i, (a, b, yaw) in enumerate([(104, -98, 60), (110, -82, 80), (108.6, -64, 100), (84, -126, 20), (70, -130, 10), (113, -40, 90)])]
    # Le faubourg des teinturiers, hors les murs.
    out += [piece(f"cuves_{i}", "cuves_teinture", x, z, 5.6, 40 * i) for i, (x, z) in enumerate([(-118, 74), (-108, 92), (-99, 71.6)])] + [piece(f"etendoir_{i}", "etendoir", x, z, 9.6, yaw) for i, (x, z, yaw) in enumerate([(-122, 84, 80), (-101, 63.6, 10), (-114, 97.6, -20), (-92, 95, 40)])]
    out += [piece(f"faubourg_{i}", kind, x, z, size, toward(x, z, -108, 80)) for i, (kind, size, x, z) in enumerate([("maison_ekondo_claire", 6.2, -126, 68), ("maison_ekondo", 6.8, -128, 94), ("maison_ekondo_claire", 6.2, -104, 104), ("maison_ekondo", 6.8, -84, 72), ("maison_ekondo_claire", 6.2, -121, 57)])]
    # La plaine du siège : les tentes de l'Aube, un chariot renversé, des palissades.
    out += [piece("tente_o", "toile_aube", -14, 122, 4.6, 10), piece("tente_e", "toile_aube", 15, 121, 4.6, -10), piece("tente_conseil", "tente_conseil", 24, 108, 9.2, -70), piece("chariot", "charrette", -13, 92, 3.6, 40), piece("chariot_1", "charrette", 17, 84, 3.6, 200)]
    out += [piece(f"palissade_{i}", "palissade_lance", x, z, 6.0, yaw) for i, (x, z, yaw) in enumerate([(-22, 70, 10), (-14, 66, -6), (15, 67, 8), (24, 72, -12), (-34, 76, 20), (38, 78, -10)])]
    out += [piece(f"eboulis_{i}", "rocher_monts", BRECHE[0] + a, BRECHE[1] + b, s, 70 * i) for i, (a, b, s) in enumerate([(-6.6, 1, 3.6), (6.8, -1, 3.8), (-5.6, -4, 2.6), (6, 5, 2.4)])]
    return out


def semis(plain, town, water, hill):
    return [
        dict(piece="palmier_royal", nombre=70, mini=2.0, portee=26, taille=(.75, 1.25), vue=26, loin=90, case=60, corps=(.35, 6.0), pente=.6, ecart=4, zone=town | hill),
        dict(piece="jeune_arbre", nombre=110, mini=2.6, portee=40, taille=(.9, 1.7), vue=24, loin=90, case=60, corps=(.4, 3.4), pente=.9, ecart=4, zone=plain | hill),
        dict(piece="buisson_fleuri", nombre=190, mini=1.0, portee=16, taille=(.6, 1.3), vue=10, loin=36, ombre=False, pente=.8, zone=town | hill),
        dict(piece="rocher_monts", nombre=90, mini=2.0, portee=40, taille=(.5, 1.5), vue=22, loin=60, case=60, corps=(1.3, 1.4), pente=2.0, ecart=2, zone=plain | hill),
        dict(piece="fougere", nombre=320, mini=.9, portee=18, taille=(.6, 1.2), vue=8, loin=34, ombre=False, pente=1.0, zone=town | plain),
        dict(piece="roseliere", nombre=360, mini=1.0, portee=24, taille=(.8, 1.5), vue=10, loin=44, ombre=False, pente=2.0, zone=water),
        dict(piece="nenuphars", nombre=90, mini=2.0, portee=30, taille=(.7, 1.4), vue=14, loin=44, ombre=False, pente=2.0, zone=water, niveau=.03),
    ]
