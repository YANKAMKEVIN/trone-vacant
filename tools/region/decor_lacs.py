"""Décor des Lacs de brume : pièces posées et semées, lues par [lacs.py]. Valeurs [D]."""
import math

from atelier import piece, toward

SOL = 1.6                      # hauteur de Mbanda, au-dessus de l'eau
CENTRE = (0, 10)
COLONNE = (-98, -94, 13.0)     # le Grand Puits : centre, hauteur du sommet
CASES = [(-13, 30), (13, 31), (-24, 21), (25, 15), (-26, 4), (23, -4), (-7.5, -20.5), (14, -16), (4, 34), (-5.5, 34.5)]
GRENIERS = [(20.5, -13), (25.5, -10.5), (22.5, -17.5), (17, -21)]
MORTS = [(4, -108), (-8, -108), (13, -103), (-20, -98), (-2, -88), (22, -91), (-31, -95)]


def placed(paddies):
    on = lambda name, kind, x, z, size, yaw=0.0, y=SOL: piece(name, kind, x, z, size, yaw, y, absolu=True)
    out = [piece(f"case_{i}", "case_obus", x, z, 5.4 if i % 3 else 6.0, toward(x, z, *CENTRE)) for i, (x, z) in enumerate(CASES)]
    out += [piece("case_nanga", "case_conseil", -17, -4.5, 9.6, toward(-17, -4.5, 2, 12)), piece("puits_place", "puits_brume", 0, 9, 5.6)]
    out += [piece(f"grenier_{i}", "grenier_riz", x, z, 3.2, toward(x, z, 12, -6)) for i, (x, z) in enumerate(GRENIERS)]
    out += [piece("abri", "abri_nattes", 13.5, 5.5, 7.2, -70), piece("filet_0", "filet_brume", -20.5, 28.5, 5.2, 40), piece("filet_1", "filet_brume", 21, 25, 5.2, -40), piece("filet_2", "filet_brume", -26, 13, 5.2, 80), piece("filet_3", "filet_brume", 8.6, -25, 5.2, -20)]
    out += [piece("jarres_0", "jarres_lacs", -9, 19, 2.6, 30), piece("jarres_1", "jarres_lacs", 17.5, 20.5, 2.6, -70), piece("jarres_2", "jarres_lacs", -4.4, -16, 2.6, 100), piece("sechoir", "sechoir_filets", 9.5, 26, 4.4, 30)]
    out += [piece("porte_sud", "porte_lacs", 0, 42.5, 7.6), piece("porte_est", "porte_lacs", 34, 8.6, 7.6, 90), piece("porte_nord", "porte_lacs", 0, -27, 7.6), piece("porte_ouest", "porte_lacs", -34, 8, 7.6, 90)]
    # Le ponton du conseil : une salle à ciel ouvert sur l'eau.
    out += [on("lampe_conseil_0", "lampe_lacs", -34, -21.6, .6, 0, 1.35), on("lampe_conseil_1", "lampe_lacs", -30, -26, .6, 0, 1.35), on("filet_conseil", "filet_brume", -38, -26, 5.2, 50, .2)]
    for i, (x, z, yaw) in enumerate([(-9, 48, 70), (32, 34, 20), (37, 25, 60), (-28, -30, 100), (12, -33, 30), (-40, 14, 90), (60, -109, 10), (46, -98, 40), (87, -108, 80), (-30, -110, 120), (-58, 8, 60), (-62, 40, 20), (44, 70, 130), (16, 104, 100), (-20, 96, 50), (-8, 111.6, 90)]):  # la dernière : celle de l'arrivée, le nez sur la rive du chenal
        out.append(on(f"pirogue_{i}", "pirogue_roseaux", x, z, 5.0, yaw, .02))
    # Le chenal, les îles basses.
    out += [piece("case_chenal", "case_obus", 27, 104, 5.0, -120), piece("filet_chenal", "filet_brume", 9, 114, 5.2, 60), piece("case_ouest", "case_obus", -86, 38, 5.2, 90), piece("filet_ouest", "filet_brume", -92, 45, 5.2, 20), piece("case_sud", "case_obus", 62, 58, 5.2, -90), piece("puits_ouest", "puits_eteint", -55, 73, 5.4, 40)]
    # Les rizières en terrasses.
    out += [piece(f"riziere_{i}", "riziere", x, z, 8.2, yaw, y + .06, absolu=True) for i, (x, z, y, yaw) in enumerate(paddies)]
    out += [piece("cabane_semences", "case_obus", 125, 13.4, 5.0, -100), piece("grenier_t0", "grenier_riz", 103, -52, 3.2, 20), piece("filet_t0", "filet_brume", 118, -34, 5.2, -60)]
    # L'îlot des Pêcheurs.
    out += [piece("case_i0", "case_obus", 83, -109, 5.2, 10), piece("case_i1", "case_obus", 71, -86, 5.2, 170), piece("case_i2", "case_obus", 91, -86.5, 4.8, 200), piece("sechoir_i0", "sechoir_filets", 74, -107, 4.4, 20), piece("filet_i0", "filet_brume", 64, -92, 5.2, 60), piece("jarres_i", "jarres_lacs", 80, -88, 2.6, 10)]
    # Le champ des puits éteints.
    out += [piece(f"mort_{i}", "puits_eteint", x, z, 5.4, 50 * i) for i, (x, z) in enumerate(MORTS)]
    # Le camp de la Lance et la colonne.
    out += [piece(f"palissade_{i}", "palissade_lance", x, z, 6.0, yaw) for i, (x, z, yaw) in enumerate([(-86.5, -33, 20), (-92, -31.6, 10), (-72, -44, 60), (-69.4, -49.4, 70), (-104.6, -53, -80), (-68, -34.6, 40), (-80.4, -57.4, 165)])]
    out += [piece("tente_0", "tente", -78, -48.6, 4.6, 40), piece("tente_1", "tente", -73.6, -56, 4.6, 10), piece("tente_2", "tente", -66.6, -40.6, 4.6, 80), piece("cage", "cage_otages", -87.6, -55.8, 5.4, -20)]
    out += [piece(f"torche_{i}", "torche_lance", x, z, 1.0, 60 * i) for i, (x, z) in enumerate([(-68.6, -26), (-76, -26.6), (-82.4, -36.6), (-75.4, -41.6), (-90, -44), (-83.4, -49.6), (-101.4, -62), (-93, -62.4), (-120, -76), (-71.4, -103)])]
    out += [piece("grand_puits", "grand_puits", COLONNE[0], COLONNE[1], 15.0, 0)]
    return out


def semis(shallow, shore, hill):
    """Masques : eau peu profonde, rives basses, collines."""
    return [
        dict(piece="saule", nombre=74, mini=2.2, portee=40, taille=(.75, 1.35), vue=26, loin=120, case=36, corps=(.6, 3.4), pente=.8, ecart=5, zone=shore | hill),
        dict(piece="roseliere", nombre=780, mini=1.0, portee=24, taille=(.7, 1.4), vue=10, loin=50, ombre=False, pente=2.0, zone=shallow),
        dict(piece="papyrus", nombre=420, mini=1.0, portee=20, taille=(.6, 1.2), vue=10, loin=48, ombre=False, pente=2.0, zone=shallow),
        dict(piece="nenuphars", nombre=420, mini=1.8, portee=30, taille=(.7, 1.5), vue=16, loin=60, ombre=False, pente=2.0, zone=shallow, niveau=.03),
        dict(piece="galet_lacs", nombre=80, mini=2.2, portee=44, taille=(.5, 1.4), vue=24, loin=80, case=40, corps=(1.35, 1.0), pente=1.4, ecart=3),
        dict(piece="riz", nombre=520, mini=.9, portee=12, taille=(.7, 1.3), vue=9, loin=36, ombre=False, pente=.8, zone=hill),
        dict(piece="fougere", nombre=420, mini=1.0, portee=16, taille=(.6, 1.1), vue=8, loin=36, ombre=False, pente=.9, zone=shore | hill),
    ]
