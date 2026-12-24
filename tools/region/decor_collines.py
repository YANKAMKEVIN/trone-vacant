"""Décor des Collines de fer : pièces posées, lues par [collines.py]. Valeurs [D]."""
import math

import numpy as np

from atelier import hidden, piece, toward

CENTRE = (0, 4)
CASES = [("case_fer", -14, 21, 5.4), ("case_fer_haute", -25, 12, 6.0), ("case_fer", -27, -4, 5.2), ("case_fer", 13, 27, 5.2), ("case_fer_haute", 27, 17, 6.2),
         ("case_fer", 29, -8, 5.4), ("case_fer", -12, -24, 5.0), ("case_fer", -9, 32, 4.8), ("case_fer", 25, 30, 4.6), ("case_fer_haute", -23, -17, 6.4)]
FORGES = [("forge_abena", 14, 15.5, 200), ("forge_ouest", -18, 8, 100), ("forge_nord", 14, -13, -30), ("forge_commune", 0, -15.5, 0), ("forge_sud", -21, 28, 150)]
FOURNEAUX = [(-34, 18), (35, 6), (-33, -10), (33, 27), (10, -24), (-4, 40)]
PYLONES = [(-121, -58, 31), (-123, -36, 33), (-124, -12, 34), (-125, 12, 33), (-121, 36, 29.5), (-108, 58, 25.5)]
COUR = (0, -88, 17, 13)  # le Grand Fourneau : centre de la cour, rayon, hauteur
FOSSE = (104, 10, 38, 13, 5, -16)  # la mine : centre, rayon du bord, rayon du fond, hauteurs


def court():
    """Murailles de la cour, ouvertes au sud ; le Fourneau ferme le nord."""
    x0, z0, r, y = COUR
    out = [piece("grand_fourneau", "grand_fourneau", x0, z0 - 15.5, 24, 0)]
    for i, (dx, dz, yaw) in enumerate([(-11.5, 16.6, 0), (11.5, 16.6, 0), (-18, 11, 90), (18, 11, 90), (-18.6, -1, 90), (18.6, -1, 90), (-16.5, -12, 70), (16.5, -12, -70)]):
        out.append(piece(f"muraille_{i}", "muraille_fer", x0 + dx, z0 + dz, 12, yaw))
    out.append(piece("porte_cour", "porte_fer", x0, z0 + 16.6, 7.6, 0))
    out += [piece("ratelier_0", "ratelier", x0 - 12.5, z0 + 9, 2.8, 60), piece("ratelier_1", "ratelier", x0 + 13, z0 + 5, 2.8, -80), piece("lingots_cour", "lingots", x0 + 12, z0 - 4, 3.4, -100),
            piece("wagon_cour_0", "wagonnet", x0 + 7.5, z0 + 10, 2.6, 20), piece("wagon_cour_1", "wagonnet", x0 + 10.5, z0 + 11.5, 2.6, -35), piece("lingots_registre", "lingots", x0 - 13, z0 - 3, 3.4, 90),
            piece("four_cour", "bas_fourneau", x0 - 13.5, z0 - 9.5, 3.6, 50), piece("charrette_cour", "charrette_fer", x0 - 8.5, z0 + 11.5, 3.0, 110)]
    return out


def placed(high, channel, bridge, mine):
    """high(x, z) : hauteur du sol. channel : coulée de fonte ; bridge : pont de tôle ; mine : place de la bouche de la mine."""
    out = [piece(f"case_{i}", kind, x, z, size, toward(x, z, *CENTRE)) for i, (kind, x, z, size) in enumerate(CASES)]
    out += [piece(name, "forge_fer", x, z, 5.2, yaw) for name, x, z, yaw in FORGES]
    out += [piece(f"four_{i}", "bas_fourneau", x, z, 3.6, toward(x, z, *CENTRE)) for i, (x, z) in enumerate(FOURNEAUX)]
    out.append(piece("gibet", "gibet", 0, 3.4, 4.2))
    out += [piece("porte_sud", "porte_fer", 0, 43.5, 7.6), piece("porte_nord", "porte_fer", 0, -29.5, 7.6), piece("porte_est", "porte_fer", 36.5, 1.6, 7.6, 90), piece("porte_ouest", "porte_fer", -37.5, 2.6, 7.6, 90)]
    out += [piece("jarres_0", "jarres_fer", -9.5, 14.5, 2.6, 30), piece("jarres_1", "jarres_fer", 21, 6.5, 2.6, -70), piece("charrette_0", "charrette_fer", 8.5, 21, 3.0, 40), piece("charrette_1", "charrette_fer", -14, -11.5, 3.0, 200),
            piece("lingots_0", "lingots", 19.5, -13.5, 3.4, 70), piece("lingots_1", "lingots", -22.5, 4.5, 3.4, 90), piece("ratelier_quota", "ratelier", -9.6, -8.6, 2.8, 35), piece("scories_0", "tas_scories", -30, 24, 3.4, 10), piece("scories_1", "tas_scories", 21, -22, 3.6, 80)]
    # La crête : six paratonnerres, et la foudre qui passe de l'un à l'autre.
    out += [piece(f"paratonnerre_{i}", "paratonnerre", x, z, 3.8, 40 * i) for i, (x, z, _) in enumerate(PYLONES)]
    for i, (a, b) in enumerate(zip(PYLONES, PYLONES[1:])):
        far = math.hypot(b[0] - a[0], b[1] - a[1])
        ya, yb = high(a[0], a[1]), high(b[0], b[1])
        out.append(piece(f"cable_{i}", "cable_foudre", (a[0] + b[0]) / 2, (a[1] + b[1]) / 2, far, math.degrees(math.atan2(-(b[1] - a[1]), b[0] - a[0])), (ya + yb) / 2 + 13.2, absolu=True))
    out += [piece(f"aimant_{i}", "roche_aimantee", x, z, size, 60 * i) for i, (x, z, size) in enumerate([(-108, -8, 4.4), (-112, 22, 3.6), (-100, -46, 3.8), (-88, -24, 3.0), (-96, 62, 3.4), (-56, 12, 3.0), (-128, 48, 5.0), (52, -86, 3.6)])]
    # La coulée : des marches de fonte, du Fourneau aux forges.
    for i, (x, z, y, yaw) in enumerate(channel):
        out.append(piece(f"rigole_{i}", "rigole_fonte", x, z, 8.3, yaw, y, absolu=True))
    out.append(piece("pont_tole", "pont_tole", bridge[0], bridge[1], bridge[2], 0, bridge[3] + .03, absolu=True))
    # La mine : chevalement au bord, bouche au fond, voie de cuivre.
    cx, cz, r, deep, _, _ = FOSSE
    out += [piece("bouche_mine", "bouche_mine", mine[0], mine[1], 5.0, 0), piece("chevalement", "chevalement", cx - r - 5.5, cz + 9.5, 4.0, 20), piece("chevalement_nord", "chevalement", cx - 8, cz - r - 4.5, 4.0, 80),
            piece("wagon_fond", "wagonnet", cx + 5, cz + 6, 2.6, 60), piece("wagon_bord", "wagonnet", cx - r - 5, cz - 3.5, 2.6, 88), piece("lingots_mine", "lingots", cx - r - 9.5, cz - 14, 3.4, 40),
            piece("case_mine_0", "case_fer", 58, 15, 4.8, toward(58, 15, 60, 2)), piece("case_mine_1", "case_fer", 55, -12, 4.6, toward(55, -12, 60, 2)), piece("four_mine", "bas_fourneau", 66, 18, 3.6, 200)]
    return out + court()


def rails(route, count, start=0):
    """Voie de cuivre le long d'un chemin : un tronçon de douze mètres, tourné dans l'axe."""
    out = []
    for i in range(start, count):
        k = 12 + i * 24
        if k + 12 >= len(route):
            break
        a, b = route[k - 11], route[k + 11]
        out.append(piece(f"voie_{i}", "rails_fer", route[k][0] + .1, route[k][1], 11.2, math.degrees(math.atan2(-(b[1] - a[1]), b[0] - a[0]))))
    return out


SEMIS = [
    dict(piece="rocher_fer", nombre=70, mini=2.2, portee=30, taille=(.6, 1.6), vue=30, loin=95, case=40, corps=(1.5, 1.7), pente=1.0, ecart=2),
    dict(piece="arbre_foudroye", nombre=46, mini=2.0, portee=26, taille=(.75, 1.25), vue=30, loin=85, case=40, corps=(.4, 3.0), ecart=5),
    dict(piece="tas_scories", nombre=54, mini=1.6, portee=9, taille=(.6, 1.5), vue=26, loin=75, case=40, corps=(1.3, 1.0), ecart=2),
    dict(piece="euphorbe", nombre=120, mini=1.8, portee=26, taille=(.7, 1.25), vue=20, loin=80, case=30),
    dict(piece="aloes", nombre=900, mini=1.0, portee=16, taille=(.6, 1.5), vue=10, loin=40, ombre=False, pente=.8),
]
