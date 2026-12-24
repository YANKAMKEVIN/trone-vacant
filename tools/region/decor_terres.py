"""Décor des Hautes Terres : pièces posées et semées, lues par [terres.py]. Valeurs [D]."""
import math

from atelier import piece, toward

CENTRE = (0, 4)
RAYON = 30.0  # la Grande Enceinte
CASES = [(11, 23), (-11, 23.5), (-17.5, 18.5), (21.5, 13.5), (21, -7), (11.5, -16), (-9, -19.5), (-23.5, -9.5), (25.5, -1.5), (3.5, -21.5), (-24.5, 11.5)]
MAISONS = [("maison_mvondo", -16.5, -5.5), ("maison_ayissi", 20, 24.5)]
FEUX = [("feu_col", -70, -105.5, 1.35), ("feu_pierre", -15.5, -88, 1.0), ("feu_cretes", -106, 21, 1.0), ("feu_fort", -97.5, -80, .9)]
PONT = (-52, 4, 24.0, 27.4)


def ring():
    """La Grande Enceinte : quatre arcs de pierre entre quatre portes."""
    out = []
    for side in range(4):
        for i in range(4):
            a = math.radians(90 * side + 45 + (i - 1.5) * 18.2)
            out.append(piece(f"enceinte_{side}_{i}", "grande_enceinte", CENTRE[0] + RAYON * math.sin(a), CENTRE[1] + RAYON * math.cos(a), 10, math.degrees(a)))
        a = math.radians(90 * side)
        out.append(piece(f"porte_{side}", "porte_enceinte", CENTRE[0] + RAYON * math.sin(a), CENTRE[1] + RAYON * math.cos(a), 9, 90 * side))
    return out


def fold(name, x, z, w, d, yaw, open_=0):
    """Enclos rectangulaire ; un côté reste ouvert."""
    c, s = math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
    out = []
    for i, (dx, dz, turn) in enumerate([(0, d / 2, 0), (w / 2, 0, 90), (0, -d / 2, 180), (-w / 2, 0, 270)]):
        if i != open_:
            out.append(piece(f"{name}_{i}", "muret_enclos", x + dx * c + dz * s, z - dx * s + dz * c, w if turn % 180 == 0 else d, yaw + turn))
    return out


def placed():
    out = ring()
    out += [piece(f"case_{i}", "case_pierre", x, z, 5.2, toward(x, z, *CENTRE)) for i, (x, z) in enumerate(CASES)]
    out += [piece(n, "maison_clan", x, z, 7.6, toward(x, z, *CENTRE)) for n, x, z in MAISONS]
    out += [piece("tour_clan", "tour_conique", 9.5, -8.5, 5.6)]
    out += [piece("metier_0", "metier_laine", -12.5, 12.5, 4.4, 120), piece("metier_1", "metier_laine", 18.5, 9.8, 4.4, -60), piece("jarres_0", "jarres_terres", -7.5, 26.5, 2.6, 30), piece("jarres_1", "jarres_terres", 17.5, -13, 2.6, -40),
            piece("jarres_2", "jarres_terres", -19.5, 7.5, 2.6, 100)]
    out += [piece("pont", "pont_cordes", PONT[0], PONT[1], PONT[2], 0, PONT[3] + .03, absolu=True)]
    out += [piece(n, "feu_signal", x, z, 5.0 * k, 0) for n, x, z, k in FEUX]
    out += [piece("pierre", "pierre_serment", 0, -87, 10.4, 0)]
    # La vallée des bergers.
    out += [piece("case_v0", "case_pierre", 118, 64, 5.0, toward(118, 64, 108, 54)), piece("case_v1", "case_pierre", 95, 43.5, 4.8, toward(95, 43.5, 108, 54)), piece("bergerie_v", "bergerie", 124, 52, 8.0, -80), piece("metier_v", "metier_laine", 112, 66.5, 4.2, 190), piece("jarres_v", "jarres_terres", 114.5, 40, 2.6, 20)]
    out += fold("enclos_v", 98, 72, 8, 8, 20, 3) + [piece("cairn_colline", "cairn", 76.5, 59.5, 1.6)]
    # Les bergeries de pierre : deux longues maisons basses et leurs enclos.
    out += [piece("bergerie_0", "bergerie", 110.5, -44, 8.4, -35), piece("bergerie_1", "bergerie", 87.5, -21.5, 8.4, 40), piece("bergerie_2", "bergerie", 81, -36, 8.0, 95)]
    out += fold("enclos_e", 113, -30, 8, 8, 10, 3) + fold("enclos_o", 97, -17, 8, 8, -10, 0) + [piece("jarres_b", "jarres_terres", 101, -46.5, 2.6, 10), piece("metier_b", "metier_laine", 86.5, -29.5, 4.2, 90)]
    # Le fort du col.
    out += [piece("porte_fort", "porte_fort", -93, -59.5, 9.4, 143), piece("case_fort_0", "case_pierre", -76, -65.5, 5.0, toward(-76, -65.5, -84, -74)), piece("case_fort_1", "case_pierre", -92.5, -70.5, 4.6, toward(-92.5, -70.5, -84, -74)), piece("jarres_f", "jarres_terres", -74, -72.5, 2.6, -90)]
    for i, (x, z, yaw) in enumerate([(-101, -66, -73), (-84.5, -54.6, 2), (-75, -57.5, 36), (-69, -65, 69), (-102, -75.5, -105)]):
        out.append(piece(f"rempart_{i}", "grande_enceinte", x, z, 10, yaw))
    out += [piece(f"mat_{i}", "mat_laine", x, z, 1.0, yaw) for i, (x, z, yaw) in enumerate([(-6.5, 19, 20), (6.5, 19, -10), (-12.5, 8.6, 60), (12.5, -2, 30), (-5.5, -11, 0), (4.6, 40, 15), (-4.6, 40, 40), (-37, 8, 0), (-67, 7.4, 20), (102, 44, 50), (104, -41, 10), (-9, -73, 0), (10, -72, 40), (-100.5, -47.5, 30),
                                                                                                (-78, -70, 0), (-62.5, -96, 20), (-74, -91.5, 50), (93, -58, 0)])]
    # Pierres levées et cairns : on suit les cairns quand la neige cache le chemin.
    out += [piece(f"cairn_{i}", "cairn", x, z, 1.4, 50 * i) for i, (x, z) in enumerate([(22, 125), (24, 100), (-19, 87), (4, 53), (-70, 14), (-101, 8), (-121, -18), (-116, -39), (4, -57), (-11, -45), (93, -64), (70, -96), (12.4, -74.6), (12, 134), (-88, 58), (-27, -92), (63, 8.8), (94, 14), (131, 20)])]
    out += [piece(f"levee_{i}", "pierre_levee", x, z, 1.0, 40 * i) for i, (x, z) in enumerate([(-3.6, 48), (3.8, 49), (-3.2, -34), (3.6, -33), (-9.5, -66.5), (9.5, -67), (-14, -74), (14.5, -76), (-4, 134), (5, 136)])]
    return out


def semis(high, dry):
    """Masques : au-dessus de la neige, prairie."""
    return [
        dict(piece="chaos_ardoise", nombre=120, mini=2.0, portee=34, taille=(.6, 1.9), vue=30, loin=110, case=40, corps=(1.4, 1.3), pente=1.2, ecart=2),
        dict(piece="senecon", nombre=120, mini=2.2, portee=30, taille=(.7, 1.3), vue=24, loin=110, case=36, corps=(.45, 2.8), pente=.8, ecart=3),
        dict(piece="lobelie", nombre=190, mini=1.4, portee=20, taille=(.55, 1.25), vue=16, loin=70, case=30, pente=.8),
        dict(piece="bruyere", nombre=950, mini=1.0, portee=18, taille=(.6, 1.7), vue=10, loin=44, ombre=False, pente=.9, zone=dry),
        dict(piece="plaque_neige", nombre=170, mini=.6, portee=22, taille=(.5, 1.6), vue=22, loin=80, ombre=False, pente=.35, zone=high),
        dict(piece="pierre_levee", nombre=26, mini=3.0, portee=40, taille=(.6, 1.3), vue=26, loin=90, case=40, corps=(.45, 2.2), pente=.6, ecart=8),
    ]
