"""Décor du Grand Fleuve : pièces posées et semées, lues par [fleuve.py]. Valeurs [D]."""
import math

from atelier import piece, toward

# Terrasses d'Itôndo : x, z, rayon. Toutes à la même hauteur, au-dessus de l'eau.
PONT = 1.5
TERRASSES = {"coeur": (0, 6, 11), "passeur": (24, 14, 7.6), "marche": (-21, 17, 7.2), "nord": (0, -19, 7), "est": (21, -9, 7.6), "ouest": (-21, -6, 7.2)}
CASES = [("case_fleuve", -7.6, 25.5), ("case_fleuve_bleue", 8.4, 25.0), ("case_fleuve", -31.5, 21.5), ("case_fleuve_haute", -31.8, -8.5), ("case_fleuve_bleue", -20, -17), ("case_fleuve", -8.8, -27.5), ("case_fleuve_haute", 10.4, -26),
         ("case_fleuve_bleue", 31.5, -13.5), ("case_fleuve", 20.5, -20), ("case_fleuve", 23, 25.4), ("case_fleuve_bleue", -20.5, 28), ("case_fleuve", 34, 6.5)]
TOUR = (113, -49)
PILIER = (112, -92)


def placed(high, vannes):
    out = [piece(f"terrasse_{n}", "terrasse_eau", x, z, r * 2, 17 * i, PONT + .03, absolu=True) for i, (n, (x, z, r)) in enumerate(TERRASSES.items())]
    # Les cases tiennent sur leurs propres pieux, face à la terrasse la plus proche.
    for i, (kind, x, z) in enumerate(CASES):
        near = min(TERRASSES.values(), key=lambda t: math.hypot(t[0] - x, t[1] - z))
        out.append(piece(f"case_{i}", kind, x, z, 6.4, toward(x, z, near[0], near[1]), PONT - .75, absolu=True))
    out.append(piece("coeur_eau", "coeur_eau", 0, 6, 5.0, 0, PONT, absolu=True))
    on = lambda name, kind, x, z, size, yaw, y=PONT: piece(name, kind, x, z, size, yaw, y, absolu=True)
    out += [on("etal_0", "etal_poisson", -25, 13.6, 3.4, 40), on("etal_1", "etal_poisson", -19.4, 12.4, 3.4, -10), on("sechoir_0", "sechoir_filets", -16.8, 21.6, 4.4, 60), on("sechoir_1", "sechoir_filets", 26.4, -14, 4.4, -25),
            on("jarres_0", "jarres_fleuve", -26, -9.6, 2.6, 70), on("jarres_1", "jarres_fleuve", 28.6, 17.6, 2.6, -120), on("jarres_2", "jarres_fleuve", 4.4, -22.4, 2.6, 160)]
    out += [on("porte_sud", "porte_fleuve", 0, 46, 7.6, 0, 1.4), on("porte_est", "porte_fleuve", 49, 22, 7.6, 70, 1.3), on("porte_ouest", "porte_fleuve", -47, 2.2, 7.6, 90, 1.1)]
    for i, (x, z, yaw) in enumerate([(5.4, 36, 80), (31.5, 21.8, 40), (17, 20.8, -30), (-13, -1.4, 20), (12, -15.6, 100), (-31, 11, 75), (29, -2.6, 160), (4.6, -31, 95), (-36, 7.6, 20), (44, 14, 60), (96, -8, 85), (82.6, -12, 100), (-58, -60, 30), (-94, 43.6, 90), (-24, -104, 60)]):
        out.append(piece(f"pirogue_{i}", "pirogue", x, z, 6.2, yaw, .06, absolu=True))
    # Mangrove, îles, île aux Palétuviers.
    out += [on("royale", "pirogue_royale", -70, 40, 13.0, 24, .55)]
    # Les salines : des bassins en damier, du sel en cônes.
    for i, (x, z) in enumerate([(70, 40), (78, 44.5), (70, 48.5), (78, 53), (70, 57), (86.5, 50), (86.5, 58.5), (95, 56), (78, 22.8), (70, 19), (95, 47.4)]):
        out.append(piece(f"bassin_{i}", "bassin_sel", x, z, 7.0, 4))
    out += [piece(f"sel_{i}", "tas_sel", x, z, 3.0 * k, 50 * i) for i, (x, z, k) in enumerate([(83, 38.2, 1.1), (88, 41.5, .9), (74, 29.5, .8), (108, 38, 1.2), (63, 44, .9), (92, 28, 1.0)])]
    out += [piece("grenier_0", "grenier_sel", 96, 32, 3.4, 200), piece("grenier_1", "grenier_sel", 101, 34.5, 3.4, 240), piece("grenier_2", "grenier_sel", 62, 36.5, 3.4, 100), piece("sechoir_sel", "sechoir_filets", 72, 25.5, 4.4, 10),
            piece("jarres_sel", "jarres_fleuve", 79, 39.5, 2.6, 160)]
    # Le péage de la Pointe et sa chaîne.
    out += [piece("maison_peage", "maison_peage", 91, -46.5, 8.6, 0), piece("tour_chaine", "tour_chaine", *TOUR, 8.6, -20), piece("pilier_chaine", "pilier_chaine", *PILIER, 4.0, 0, .3, absolu=True),
            piece("chaine", "chaine_fleuve", (TOUR[0] + PILIER[0]) / 2 - .2, (TOUR[1] + PILIER[1]) / 2 - 1.4, 37.5, 90, 6.0, absolu=True),
            piece("etal_peage", "etal_poisson", 82.5, -36, 3.4, 90), piece("jarres_peage", "jarres_fleuve", 99.5, -42, 2.6, -60), piece("porte_peage", "porte_fleuve", 90.4, -21.5, 7.6, 0)]
    out += [piece(f"vanne_{i}", "vanne_fleuve", x, z, 8.0, yaw, y, absolu=True) for i, (x, z, yaw, y) in enumerate(vannes)]
    out += [piece(f"galets_{i}", "galets_fleuve", x, z, 3.0 * k, 70 * i) for i, (x, z, k) in enumerate([(-27, -103, 1.2), (-19, -93.5, .9), (-8, -102, 1.3), (-1, -96, 1.0), (6.4, -90, 1.0), (-13, -91, .8), (11.5, -81, 1.2), (-32, -101, 1.0)])]
    return out


def semis(shallow, mangrove, dry):
    """Masques : eau peu profonde, mangrove, terre ferme."""
    return [
        dict(piece="paletuvier", nombre=86, mini=1.6, portee=60, taille=(.75, 1.25), vue=24, loin=120, case=30, corps=(1.2, 2.6), pente=2.0, ecart=1.6, zone=mangrove),
        dict(piece="paletuvier_b", nombre=60, mini=2.0, portee=60, taille=(.8, 1.25), vue=24, loin=120, case=30, corps=(1.4, 2.8), pente=2.0, ecart=2, zone=mangrove),
        dict(piece="papyrus", nombre=620, mini=.9, portee=20, taille=(.7, 1.3), vue=10, loin=48, ombre=False, pente=2.0, zone=shallow),
        dict(piece="roseliere", nombre=620, mini=.9, portee=26, taille=(.7, 1.3), vue=10, loin=48, ombre=False, pente=2.0, zone=shallow),
        dict(piece="nenuphars", nombre=300, mini=2.2, portee=24, taille=(.7, 1.4), vue=16, loin=60, ombre=False, pente=2.0, zone=shallow, niveau=.03),
        dict(piece="fromager_b", nombre=46, mini=4, portee=50, taille=(.45, .8), vue=26, loin=140, case=40, corps=(1.8, 6), pente=.8, ecart=9, zone=dry),
        dict(piece="jeune_arbre", nombre=110, mini=2.2, portee=30, taille=(.8, 1.4), vue=14, loin=70, pente=.8, zone=dry),
        dict(piece="fougere", nombre=700, mini=1.0, portee=16, taille=(.6, 1.2), vue=8, loin=40, ombre=False, pente=.9, zone=dry),
        dict(piece="taro", nombre=300, mini=1.2, portee=12, taille=(.6, 1.2), vue=10, loin=40, ombre=False, pente=.8, zone=dry),
        dict(piece="galets_fleuve", nombre=60, mini=2.4, portee=40, taille=(.5, 1.3), vue=22, loin=70, corps=(1.1, .7), pente=1.2, ecart=3, case=40),
    ]
