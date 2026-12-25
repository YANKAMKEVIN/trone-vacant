"""Décor des Monts Voilés : pièces posées et semées, lues par [monts.py]. Valeurs [D]."""
import math

from atelier import piece, toward

PLACE_ = (0, 16)               # la place de l'École
PONT_CRETES = (78, -48, 24.0, 44.0, 90)
PONT_CERCLE = (34, -80, 24.0, 47.4, 0)
STELES = [(-6.4, 128.6), (17.6, 133), (10, 122), (28, 116), (18.6, 104), (2, 101.6), (-7.4, 93.6), (-16.4, 83), (-10.4, 73), (1.6, 64), (-3.6, 53), (3.8, 50)]


def court():
    """L'École : la grande maison au nord, les maisons autour de la place, le parapet au bord du vide."""
    out = [piece("grande_maison", "grande_maison", 0, -5.5, 16.5, 0), piece("porte_sud", "porte_monts", 0, 42, 8.6), piece("refuge", "maison_monts", -18.5, 1.5, 6.8, toward(-18.5, 1.5, *PLACE_))]
    out += [piece("etage_0", "maison_etage", 19.5, 26.5, 7.8, toward(19.5, 26.5, *PLACE_)), piece("etage_1", "maison_etage", -19.5, 28, 7.8, toward(-19.5, 28, *PLACE_)), piece("maison_0", "maison_monts", 19.5, 2.5, 6.6, toward(19.5, 2.5, 2, 16)), piece("maison_1", "maison_monts", -10.5, 36, 6.2, 175)]
    out += [piece("maison_2", "maison_monts", 10.5, 36.4, 6.2, 185), piece("abri_place", "abri_monts", -24, 8.2, 5.2, 90)]
    for i, a in enumerate((52, 68, 122, 161, 199, 232, 292, 308)):  # parapet, ouvert aux quatre chemins
        t = math.radians(a)
        out.append(piece(f"parapet_{i}", "muret_monts", 0 + 26.4 * math.sin(t), 14 + 26.4 * math.cos(t), 8.0, a))
    out += [piece("mat_0", "mat_rubans", -7.6, 3.4, 1.0, 20), piece("mat_1", "mat_rubans", 7.6, 3.4, 1.0, -20), piece("jarres_0", "jarres_monts", 12.5, 27.5, 2.6, 30), piece("jarres_1", "jarres_monts", -13, 6.8, 2.6, 80), piece("anneau_falaise", "anneau_souffle", 36, -21.4, 7.2, toward(36, -21.4, 26, -14))]
    # La Cour d'armes.
    out += [piece("dallage", "dallage_monts", 0, 15, 26.0, 0), piece("arene", "arene_sable", 42, 12, 13.4, 0), piece("ratelier_0", "ratelier", 35.6, 3.6, 2.8, 40), piece("ratelier_1", "ratelier", 41, 22.4, 2.8, 180), piece("maison_armes", "maison_monts", 45, -1.6, 6.4, 0)]
    out += [piece(f"poteau_{i}", "poteau_exercice", x, z, 1.1, 50 * i) for i, (x, z) in enumerate([(37.4, 18.6), (47.4, 5.4), (50.6, 14.6), (42, 4.4)])]
    out += [piece("mat_armes", "mat_rubans", 33.6, 20.6, 1.0, 0), piece("parapet_armes", "muret_monts", 53.4, 12.5, 8.0, 90)]
    return out


def placed(peaks):
    out = court()
    out += [piece(f"stele_{i}", "stele_monts", x, z, 1.15, toward(x, z, 6, 110) if z > 60 else 0) for i, (x, z) in enumerate(STELES)]
    out += [piece("pont_cretes", "pont_cordes", PONT_CRETES[0], PONT_CRETES[1], PONT_CRETES[2], PONT_CRETES[4], PONT_CRETES[3] + .03, absolu=True), piece("pont_cercle", "pont_cordes", PONT_CERCLE[0], PONT_CERCLE[1], PONT_CERCLE[2], PONT_CERCLE[4], PONT_CERCLE[3] + .03, absolu=True)]
    # Le Cercle des Rois : huit pierres levées, la grande au nord.
    out += [piece("cercle", "cercle_rois", 0, -62, 16.6, 0, -.065), piece("stele_rois", "grande_stele", 0, -72.4, 4.4, 0)]
    for i, a in enumerate((35, 75, 112, 148, 212, 248, 285, 325)):
        t = math.radians(a)
        out.append(piece("inscription" if i == 3 else f"stele_cercle_{i}", "stele_monts", 10.4 * math.sin(t), -62 + 10.4 * math.cos(t), 1.5, a + 180))
    # La forge du sommet et ses ravines.
    out += [piece("forge", "forge_sommet", -80, -84, 6.8, 20), piece("maison_forge", "maison_monts", -84.5, -67.4, 6.4, toward(-84.5, -67.4, -78, -78)), piece("abri_forge", "abri_monts", -68.4, -78.6, 5.2, -70), piece("anneau_forge", "anneau_souffle", -93.5, -67, 7.0, 40), piece("mat_forge", "mat_rubans", -73.4, -67.6, 1.0, 0)]
    out += [piece(f"charbon_{i}", "tas_charbon", x, z, 2.0, 60 * i) for i, (x, z) in enumerate([(-107.4, -95.4), (-55, -105.6), (-50.4, -32.4), (-83.6, -89), (-85.4, -87.6)])]
    # Les Crêtes et leur sommet.
    out += [piece("stele_cretes", "grande_stele", 90, -115, 4.4, -20), piece("nid", "nid_aigle", 102.4, -104, 4.0, 0), piece("maison_cretes", "maison_monts", 66.6, -93.6, 6.0, 60), piece("anneau_cretes", "anneau_souffle", 77, -113.6, 7.0, 20), piece("mat_cretes_0", "mat_rubans", 82.4, -64, 1.0, 0), piece("mat_cretes_1", "mat_rubans", 73, -31, 1.0, 30), piece("mat_cretes_2", "mat_rubans", 95.6, -108, 1.0, -30)]
    # La Passe basse : le camp des chasseurs.
    out += [piece("tente_0", "tente", 116.6, 112, 4.6, -100), piece("tente_1", "tente", 115, 121.6, 4.6, -70), piece("mat_chasse_0", "mat_chasseurs", 102, 108, 1.6, 30), piece("mat_chasse_1", "mat_chasseurs", 103.4, 125, 1.6, -60), piece("pieux_0", "palissade_lance", 86, 83, 5.6, 60), piece("pieux_1", "palissade_lance", 98.6, 104, 5.6, -20)]
    out += [piece(f"stele_passe_{i}", "stele_monts", x, z, 1.2, 40 * i) for i, (x, z) in enumerate([(68.6, 31), (79.6, 57.6), (93.6, 73), (102, 91.6)])]
    # La Forêt des brumes.
    out += [piece("abri_foret", "abri_monts", -70, 22.6, 5.2, 10), piece("stele_foret_0", "stele_monts", -86, 44.6, 1.2, 160), piece("stele_foret_1", "stele_monts", -101, 24, 1.2, 60), piece("anneau_foret", "anneau_souffle", -60, 92.6, 7.0, 200)]
    out += [piece(f"cairn_{i}", "cairn", x, z, 1.4, 50 * i) for i, (x, z) in enumerate([(60.6, -9), (81.6, -33.4), (69, -80), (82, -94), (-24, -38.4), (-60, -52.6), (-121.6, -76), (-125.4, -44), (46, 102), (10, -34)])]
    out += [piece(f"pin_pic_{i}", "pin_tordu" if i % 2 else "pin_tordu_b", x, z, 4.4 * (.8 + .1 * (i % 4)), 67 * i, y - .15, absolu=True) for i, (x, z, y) in enumerate(peaks)]
    return out


def semis(forest, ledge):
    """Masques : forêt des brumes, corniches."""
    return [
        dict(piece="pin_droit", nombre=190, mini=2.0, portee=40, taille=(.75, 1.35), vue=28, loin=120, case=36, corps=(.45, 4.0), pente=.75, ecart=1.6, zone=forest),
        dict(piece="pin_tordu", nombre=70, mini=1.8, portee=18, taille=(.7, 1.2), vue=28, loin=120, case=36, corps=(.5, 2.6), pente=.8, ecart=3, zone=ledge),
        dict(piece="pin_tordu_b", nombre=60, mini=1.8, portee=18, taille=(.7, 1.25), vue=28, loin=120, case=36, corps=(.5, 2.6), pente=.8, ecart=3, zone=ledge),
        dict(piece="rocher_monts", nombre=120, mini=1.8, portee=22, taille=(.4, 1.3), vue=26, loin=90, case=40, corps=(1.3, 1.3), pente=1.0, ecart=1.6),
        dict(piece="fougere", nombre=700, mini=.9, portee=22, taille=(.6, 1.2), vue=9, loin=40, ombre=False, pente=.9, zone=forest),
        dict(piece="bruyere", nombre=520, mini=.9, portee=12, taille=(.5, 1.3), vue=9, loin=40, ombre=False, pente=.9, zone=ledge),
    ]


# Deux pins entraient dans la caméra de Kamé lors du premier combat du défilé. [D]
PASS_CAMERA_SHIFTS = {"pin_tordu": ((93.3, 64.1), (6.0, 0.0)),
                      "pin_tordu_b": ((90.5, 59.7), (0.0, -5.0))}


def clear_pass_camera(sows, blocs):
    """Même déplacement du modèle et du tronc solide ; seuls ces deux arbres changent."""
    for kind, (old, delta) in PASS_CAMERA_SHIFTS.items():
        for row in sows:
            if row["piece"] != kind:
                continue
            for point in row["points"]:
                if math.hypot(point[0] - old[0], point[1] - old[1]) < .2:
                    point[0] += delta[0]
                    point[1] += delta[1]
        for block in blocs:
            point = block["position"]
            if block["id"].startswith(kind + "_") and math.hypot(point[0] - old[0], point[2] - old[1]) < .2:
                point[0] += delta[0]
                point[2] += delta[1]


def story_fires():
    """La gueule réelle et la cheminée : froides jusqu’au feu de Ngando."""
    return [{'id': 'fourneau', 'si': 'forge.allumee|deblocage.feu', 'position': [-79.24, 1.0, -81.9], 'color': 'ff7a2e', 'energy': 3.2, 'range': 8.0, 'etincelles': True, 'fumee': True, 'fumee_decalage': [-0.76, 5.75, -2.1], 'batiment': 'forge', 'masquer_froid': {'flotte': True}, 'eclat': 0.45, 'grain_braise': True, 'hauteur_braise': [0.6, 2.0]}]
