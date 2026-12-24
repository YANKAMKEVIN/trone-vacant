"""Décor de la Source : pièces posées et semées, lues par [source.py]. Valeurs [D]."""
import math

from atelier import piece, toward

COUR, HAUT = (-45, -30), 26.0          # le sanctuaire
BASSIN, SACRE = (-45, -92), 30.0
KOSSA, BAS = (98, 66), 1.3
CASES = [(-106, "case_source_haute"), (-127, "case_source"), (-148, "case_source"), (22, "case_source"), (43, "case_source_haute"), (100, "case_source"), (152, "case_source"), (-62, "case_source")]
HAUTES = [(-78, -66, 27.6), (-12, -66, 27.4), (-88, -58, 26.6), (-2, -56, 26.2), (-66, -72, 28.4), (-22, -74, 28.4)]   # le second rang, plus haut dans la pente
PILOTIS = [(68, 58), (70, 74), (76, 90), (121, 84), (127, 71), (126, 54), (114, 38), (80, 40)]
RUCHES = [(-101, -28.6), (-104.6, -27), (-108, -13), (-117, -8.6), (-115.4, -3), (-106, 1.6), (-93, -37)]


def around(centre, deg, r):
    return centre[0] + r * math.cos(math.radians(deg)), centre[1] + r * math.sin(math.radians(deg))


def placed(paddies):
    on = lambda name, kind, x, z, size, yaw, y: piece(name, kind, x, z, size, yaw, y, absolu=True)
    out = []
    # Le sanctuaire : la cour ronde, ses frangipaniers, son canal, les cases ivoire sur deux rangs.
    for i, (deg, kind) in enumerate(CASES):
        x, z = around(COUR, deg, 28)
        out.append(piece(f"case_{i}", kind, x, z, 7.5 if "haute" in kind else 6.5, toward(x, z, *COUR)))
    out += [on(f"case_haute_{i}", "case_source", x, z, 6.0, toward(x, z, *COUR), y) for i, (x, z, y) in enumerate(HAUTES)]
    out += [piece("soins", "maison_soins", -12.6, -32, 13.0, -90), piece("jarres_0", "jarres_source", -20, -23.4, 2.6, -70), piece("jarres_1", "jarres_source", -60, -14.6, 2.6, 40), piece("jarre_cachette", "jarres_source", -36.4, -22.4, 2.0, 80)]
    for i, deg in enumerate((-60, -20, 8, 120, 200, 235)):
        x, z = around(COUR, deg, 13.4)
        out.append(piece(f"frangipanier_{i}", "frangipanier", x, z, 3.6 + .4 * (i % 3), 70 * i))
    for i, deg in enumerate((-66, -44, -22, 22, 44, 100, 158, 206, 228, 250)):
        x, z = around(COUR, deg, 19.6)
        out.append(piece(f"canal_{i}", "canal", x, z, 7.6, -deg + 90))
    for i, deg in enumerate((-75, -104, 72, 142, 172)):
        x, z = around(COUR, deg, 17)
        out.append(piece(f"glyphe_{i}", "pierre_glyphes", x, z, 1.5, toward(x, z, *COUR)))
    # Le Bassin : l'anneau de piliers dans son cirque moussu.
    out.append(piece("bassin", "bassin_sacre", *BASSIN, 9.2))
    for i, deg in enumerate((-150, -122, -94, -58, -28, 156, 180)):
        x, z = around(BASSIN, deg, 10.6)
        out.append(piece(f"pilier_{i}", "pilier_glyphes", x, z, 1.6 + .12 * (i % 3), toward(x, z, *BASSIN)))
    for i, deg in enumerate((52, 128)):
        x, z = around(BASSIN, deg, 11)
        out.append(piece(f"garde_bassin_{i}", "pierre_glyphes", x, z, 1.8, toward(x, z, -45, -70)))
    # Les terrasses aux simples : murets, jardins, ruches, un canal.
    for i, (x, z, yaw) in enumerate([(-84, -41, 6), (-92, -40, 6), (-101, -36.4, -30), (-108, -31.4, -40), (-113.4, -24, -62), (-88, -25.4, -10), (-94, -19.4, -46), (-100.4, -14, -64), (-103.4, -5.4, -76), (-120, -14, -70), (-121.6, -5, -86)]):
        out.append(piece(f"muret_{i}", "muret_moussu", x, z, 8.0, yaw))
    for i, (x, z, yaw) in enumerate([(-84, -38.4, 6), (-91.4, -37.4, 6), (-105.4, -30.4, -40), (-110.4, -23.4, -62), (-90, -22.4, -20), (-97.4, -16, -60), (-117, -12, -70), (-106.4, -2, -80), (-28, -48, 40), (-66, -48, -40)]):
        out.append(piece(f"jardin_{i}", "jardin", x, z, 6.0, yaw))
    out += [piece(f"ruche_{i}", "ruche", x, z, 1.25, 50 * i) for i, (x, z) in enumerate(RUCHES)]
    # Le Chemin des pèlerins : trois autels, le guet, le pont emporté.
    out += [piece("autel_haut", "autel_pelerins", -19.4, 13.6, 2.2, 130), piece("autel_milieu", "autel_pelerins", 19.4, 8.6, 2.2, 40), piece("autel_bas", "autel_pelerins", 27, 45, 2.2, 100), piece("autel", "autel_pelerins", -40, -50.6, 2.2, 10), piece("autel_source", "autel_pelerins", -24.6, 34, 2.0, 150)]
    out += [piece(f"borne_{i}", "pierre_glyphes", x, z, 1.4, yaw) for i, (x, z, yaw) in enumerate([(-31.4, 1.4, 60), (-5, 21.4, 20), (12, 14.4, 200), (36.6, 22, -90), (28.4, 34, 80), (42.6, 49.4, -60), (-101.6, 100, 40), (-70, 77, 90)])]
    out += [on("pont_sud", "pont_emporte", 45.6, 57.4, 4.2, -40, 8.6), on("pont_nord", "pont_emporte", 67.4, 68.4, 4.2, 150, 2.0)]
    # La gorge et le sentier d'en bas.
    out += [piece("grotte", "grotte", -109, 98, 8.4, 100), on("eboulis", "eboulis", -61, 110, 12.0, 82, 4.0)]
    # Kossa : l'arbre du conseil, les cases sur pilotis et leurs passerelles.
    out += [piece("arbre_kossa", "arbre_kossa", 98, 68.4, 9.4, 20), piece("dallage_cour", "dallage_monts", *COUR, 24.0), piece("case_cheffe", "case_kossa", 82, 52.4, 8.4, toward(83, 53, 98, 68)), piece("grenier_0", "grenier_riz", 110.6, 47.6, 3.2, 200), piece("grenier_1", "grenier_riz", 115, 51, 3.2, 230)]
    for i, (x, z) in enumerate(PILOTIS):
        a = toward(x, z, *KOSSA)
        out.append(on(f"pilotis_{i}", "case_kossa", x, z, 6.0 + .3 * (i % 3), a, .3))
    out += [piece(f"filet_{i}", "sechoir_filets", x, z, 4.4, yaw) for i, (x, z, yaw) in enumerate([(88, 82, 40), (109, 88, -30), (84, 66, 90)])]
    out += [piece("jarres_k0", "jarres_source", 108.6, 58, 2.6, 30), piece("jarres_k1", "jarres_source", 115.6, 74.6, 2.6, 120), piece("jarres_k2", "jarres_source", 88, 74, 2.4, 200)]
    out += [piece(f"riziere_{i}", "riziere", x, z, 8.2, yaw, y + .06, absolu=True) for i, (x, z, y, yaw) in enumerate(paddies)]
    out += [on(f"pirogue_{i}", "pirogue_roseaux", x, z, 5.0, yaw, .02) for i, (x, z, yaw) in enumerate([(74, 82, 70), (120, 63, 10), (106, 97, 100), (84, 100, 60), (60, 90, 30), (112, 26, 80), (134, 44, 20)])]
    out.append(on("pirogue_echouee", "pirogue_roseaux", 118.4, 12.6, 5.0, 40, .5))
    # La digue et son marais.
    for i in range(12):
        x = 60 + 8 * i
        if abs(x - 100) > 5 and x != 116:
            out.append(piece(f"claie_{i}", "claie_digue", x + (3.4 if x == 108 else 0), -63, 6.4, 4 * math.sin(i * 1.7)))
    out += [on("claies_breche", "claie_digue", 103.4, -63.4, 8.6, 0, 1.9)]
    out += [piece(f"claie_m{i}", "claie_digue", x, z, 5.4, yaw) for i, (x, z, yaw) in enumerate([(102, 28, 70), (87.6, 14, 60), (107, 4, 40), (111.4, -16.4, 48), (79.6, -32, 80), (92.4, -34, 60)])]
    return out


def semis(shallow, shore, hill, gorge):
    """Masques : eau peu profonde, rives, pentes du sanctuaire, gorge."""
    return [
        dict(piece="jeune_arbre", nombre=150, mini=3.0, portee=40, taille=(.8, 1.6), vue=26, loin=120, case=40, corps=(.4, 3.4), pente=.9, ecart=3.4, zone=hill | gorge),
        dict(piece="frangipanier", nombre=46, mini=1.6, portee=18, taille=(.8, 1.3), vue=24, loin=70, case=60, corps=(.3, 2.4), pente=.6, ecart=4, zone=hill & ~gorge),
        dict(piece="arbre_marais", nombre=52, mini=1.6, portee=30, taille=(.8, 1.4), vue=26, loin=100, case=60, corps=(.45, 3.0), pente=.9, ecart=5, zone=shallow | shore),
        dict(piece="rocher_monts", nombre=130, mini=1.8, portee=34, taille=(.5, 1.5), vue=24, loin=70, case=50, corps=(1.3, 1.4), pente=2.0, ecart=2, zone=hill | gorge),
        dict(piece="roseliere", nombre=620, mini=1.0, portee=26, taille=(.7, 1.4), vue=10, loin=50, ombre=False, pente=2.0, zone=shallow),
        dict(piece="papyrus", nombre=200, mini=1.0, portee=20, taille=(.7, 1.3), vue=10, loin=36, ombre=False, pente=2.0, zone=shallow),
        dict(piece="nenuphars", nombre=300, mini=1.8, portee=30, taille=(.7, 1.5), vue=16, loin=60, ombre=False, pente=2.0, zone=shallow, niveau=.03),
        dict(piece="buisson_fleuri", nombre=220, mini=1.0, portee=14, taille=(.6, 1.2), vue=11, loin=44, ombre=False, pente=.8, zone=hill & ~gorge),
        dict(piece="fougere", nombre=760, mini=.9, portee=18, taille=(.7, 1.5), vue=9, loin=40, ombre=False, pente=1.0, zone=hill | gorge | shore),
    ]
