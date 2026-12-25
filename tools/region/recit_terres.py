#!/usr/bin/env python3
"""Pose le chapitre 10 dans la région des Hautes Terres ([recit_commun.py]) : python3 tools/region/recit_terres.py"""
import terres
from atelier import write
from recit_commun import AUTO, pose

HEART = {**AUTO, "rayon": 6.0}
TRIGGERS = {
    "sentier": ("sentier_falaises", "arrivee", [0, 141], {}), "vers_mbehla": ("sentier_falaises", "vers_mbehla", [0, 41], {"rayon": 3.0}),
    "festin": ("mbehla", "festin", [0, 20], HEART), "tempete": ("mbehla", "tempete", [0, 20], HEART), "aube": ("mbehla", "aube", [0, 20], HEART),
    "foyer": ("mbehla", "foyer", [5.5, 3], {"rayon": 1.3}), "porte": ("mbehla", "porte", [23.6, 4.4], {"rayon": 2.0}),
    "mvondo": ("mbehla", "mvondo", [-5, 2], {}), "vision": ("mbehla", "vision", [-5, 2], {}), "ayissi_soupcon": ("mbehla", "ayissi_soupcon", [-7.4, 11], {}), "ayissi": ("mbehla", "ayissi", [-7.4, 11], {}),
    "tour": ("mbehla", "tour", [-11.6, -2.7], {}), "frere": ("mbehla", "frere", [6.4, -14.4], {}), "depart": ("mbehla", "depart", [-.4, -20], {"rayon": 2.0}),
    "serment_mvondo": ("mbehla", "serment_mvondo", [-5, 2], {}), "serment_ayissi": ("mbehla", "serment_ayissi", [-5, 2], {}),
    "tribut": ("vallee", "tribut", [102, 33], {**AUTO, "rayon": 5.0}), "soigner": ("vallee", "soigner", [112.4, 50.4], {}), "bilong": ("vallee", "bilong", [102.4, 61], {}), "colline": ("vallee", "colline", [79.6, 58], {"rayon": 1.8}),
    "veuve": ("vallee", "veuve", [112, 63.4], {}), "depart_vallee": ("vallee", "depart", [119.4, 44.6], {"rayon": 2.4}),
    "bergeries": ("bergeries", "arrivee", [113.4, -16], {**AUTO, "rayon": 5.0}), "foyer_bergeries": ("bergeries", "foyer", [98.5, -38], {"rayon": 1.3}), "berger": ("bergeries", "berger", [90, -27.4], {"pnj": False}),
    "vers_falaises": ("bergeries", "vers_falaises", [88, -48.6], {"rayon": 2.8}),
    "falaises": ("falaises_aigles", "arrivee", [87, -52], {**AUTO, "rayon": 5.0}), "grotte": ("falaises_aigles", "grotte", [51, -97], {"rayon": 3.0}), "cavalier": ("falaises_aigles", "cavalier", [64, -109], {"rayon": 2.0}),
    "vers_pierre": ("falaises_aigles", "vers_pierre", [37, -90.6], {"rayon": 3.0}),
    "arrivee_pierre": ("pierre_serment", "arrivee", [13, -79.8], {**AUTO, "rayon": 5.0}), "pierre": ("pierre_serment", "pierre", [0, -80.6], {}), "secret": ("pierre_serment", "secret", [4, -81.2], {"rayon": 1.5}),
    "feu_1": ("pierre_serment", "feu_1", [-12.2, -85.6], {"rayon": 1.8}), "cairn": ("pierre_serment", "cairn", [10.6, -74.2], {"rayon": 1.8}), "retour_mbehla": ("pierre_serment", "vers_mbehla", [0, -65], {"rayon": 2.8}),
    "parole": ("pierre_serment", "parole", [0, -75], {**AUTO, "rayon": 4.0}),
    "cretes": ("cretes_feux", "arrivee", [-36, 4], {**AUTO, "rayon": 4.0}), "feu_2": ("cretes_feux", "feu_2", [-104.4, 17.2], {"rayon": 1.8}), "vers_fort": ("cretes_feux", "vers_fort", [-118, -23.4], {"rayon": 3.0}),
    "porte_fort": ("fort_col", "porte", [-117, -26], {**AUTO, "rayon": 6.0}), "falaise": ("fort_col", "falaise", [-117, -26], {**AUTO, "rayon": 6.0}), "feu_3": ("fort_col", "feu_3", [-94.4, -77.6], {"rayon": 1.8}),
    "tour_porte": ("fort_col", "tour_porte", [-66, -87.6], {"rayon": 3.0}), "tour_falaise": ("fort_col", "tour_falaise", [-80, -98], {"rayon": 3.0}),
    "ngambi": ("tour_feu_signal", "ngambi", [-70, -95.6], {**AUTO, "rayon": 5.0}),
}
NIGHT, STORM, DAWN = "ch10.etape=nuit", "ch10.etape=tempete", "ch10.etape=aube"
KNOWN = "hautes_terres.lettres & !seconde_trahison_dejouee"
# Ces gens n'avaient pas de corps dans les petits lieux : on parlait à une place vide. Leurs tenues suivent les figures peintes de la version 2D.
CROWD = {
    "mvondo_jour": ("mvondo", "mvondo", [-6.2, 1.4], 70, "ch10.etape=mbehla"), "ayissi_jour": ("ayissi", "ayissi", [-4.2, 14.6], 30, "ch10.etape=mbehla"),
    "mvondo_nuit": ("mvondo", "mvondo", [-6.2, 1.4], 70, NIGHT + " & !seconde_trahison_dejouee"), "ayissi_nuit": ("ayissi", "ayissi", [-8.6, 11.6], 110, NIGHT),
    "frere_nuit": ("frere_tamo", "frere_tamo", [7.2, -15.6], -30, NIGHT + " & !recit.ch10_q_frere"),
    "eyenga": ("eyenga", "eyenga", [1.6, 24.6], 200, STORM), "lance_a": ("eyenga", "garde_terres", [-.6, 26], 180, STORM), "lance_b": ("eyenga", "garde_terres", [3.4, 26.2], 200, STORM),
    "mvondo_tempete": ("mvondo", "mvondo", [-3.4, 16.6], 40, STORM), "ayissi_tempete": ("ayissi", "ayissi", [3.6, 16.8], -20, STORM),
    "mvondo_aube": ("mvondo", "mvondo", [-6.2, 1.4], 70, DAWN + " & !seconde_trahison_dejouee"), "ayissi_aube": ("ayissi", "ayissi", [-6.2, 1.4], 70, DAWN + " & seconde_trahison_dejouee"), "bilong_aube": ("bilong", "bilong", [-7, 4.8], 90, DAWN + " & acte.hautes_terres.chant_pierre"),
    "collecteur_a": ("collecteur", "collecteur_clan", [109.6, 46.6], 60, "ch10.etape=vallee & !recit.ch10_03_tribut"), "collecteur_b": ("frere_tamo", "frere_tamo", [112, 47.4], 40, "ch10.etape=vallee & !recit.ch10_03_tribut"),
    "tamo": ("tamo", "tamo", [113.4, 51.2], -130, "ch10.etape=vallee"), "bilong": ("bilong", "bilong", [101.2, 61.8], 120, "ch10.etape=vallee_soir"), "berger_1": ("berger", "berger", [78, 58.6], 110, "ch10.chant=1"),
    "veuve": ("veuve", "veuve", [112.2, 64.8], 180, "ch10.etape=vallee_soir"), "berger_2": ("berger", "berger", [88.8, -26.8], 120, "ch10.etape=bergeries"), "berger_3": ("berger", "berger", [11.4, -73], -120, "ch10.chant=3"),
    "mvondo_pierre": ("mvondo", "mvondo", [3.4, -78.6], -40, KNOWN), "ayissi_pierre": ("ayissi", "ayissi", [-3.6, -78.4], 40, KNOWN),
    "eyenga_fort": ("eyenga", "eyenga", [-98, -57.6], 100, "ch10.etape=fort & hautes_terres.choix=hospitalite"), "ngambi": ("ngambi", "ngambi", [-70.4, -101], 0, "ch10.etape=tour & !combat.ngambi"),
}
NORTH, SOUTH, EAST, WEST = (0, 180), (180, 0), (90, 90), (-90, -90)
CLIFF = {"si": "ch10.etape=cretes & hautes_terres.choix=renvoi | ch10.etape=fort & hautes_terres.choix=renvoi"}
FIGHTS = {
    "corniche_1": ("sentier_falaises", [27, 113], *NORTH), "corniche_2": ("sentier_falaises", [-11, 86], *NORTH), "frere": ("mbehla", [0, 7], *NORTH),
    "veuves_1": ("vallee", [108, 54], *SOUTH), "veuves_2": ("vallee", [107, 53], *EAST), "enclos_est": ("bergeries", [104, -28], *WEST), "enclos_ouest": ("bergeries", [93, -38.5], *NORTH),
    "corniche": ("falaises_aigles", [84, -61], *NORTH), "grotte": ("falaises_aigles", [57, -96], *WEST),
    "aigle_epreuve": ("pierre_serment", [0, -76], *NORTH), "chant_pierre": ("pierre_serment", [2, -76], *NORTH),
    "tour_1": ("cretes_feux", [-83, 4], *WEST), "tour_2": ("cretes_feux", [-116, -13], *NORTH), "feux_eteints": ("cretes_feux", [-103, 14.4], *WEST),
    "cour": ("fort_col", [-85, -71], *NORTH), "falaise_1": ("fort_col", [-125, -46], *NORTH, CLIFF), "falaise_2": ("fort_col", [-117, -80], *NORTH, CLIFF), "ngambi": ("tour_feu_signal", [-70, -98], *NORTH),
}
SLIDES = {"corniche_2": (-2.2, 2.4), "enclos_est": (.9, -.9), "enclos_ouest": (-1.3, .9), "corniche": (-1.6, -.5), "grotte": (.8, -2.5), "tour_1": (1.8, -2.7), "tour_2": (-3.2, 1.0), "cour": (-1.0, -1.4), "falaise_1": (-3.4, .3), "falaise_2": (-2.4, -1.6)}
LINES = [
    ("ter_vue", [22, 122], 6, "coumba", "Pas un arbre droit. Même les plantes se bouchent les oreilles, ici.", ""),
    ("ter_pierre", [6, 54], 6, "ndeye", "Elles sonnent quand le vent passe. Écoute : pas une ne chante la même note.", ""),
    ("ter_porte", [0, 32], 4, "yande", "Le linteau ne touche rien. Personne d'autre que moi ne trouve ça inquiétant ?", ""),
    ("ter_tour", [6, -4], 5, "sika", "Une tour sans porte. On ne monte pas une chose pareille pour rien.", "!ch10.etape=nuit"),
    ("ter_vallee", [70, 1], 6, "coumba", "Des murets jusqu'en bas. Chaque champ a été porté pierre par pierre.", ""),
    ("ter_enclos", [96, 60], 5, "ndeye", "Des enclos pour cent bêtes. J'en compte douze.", "ch10.etape=vallee_soir"),
    ("ter_bergerie", [104, -24], 4, "tamo", "Mon grand-père a posé ce mur. Il disait que la pierre garde la chaleur des bêtes.", "tamo.compagnon & combat.enclos_est"),
    ("ter_aigles", [80, -86], 6, "yande", "Ne regarde pas en bas. … J'ai regardé en bas.", ""),
    ("ter_pont", [-44, 4], 4, "tamo", "Un à la fois si le vent tourne. Et tenez la laine, pas la corde.", "tamo.compagnon"),
    ("ter_gorge", [-60, 4], 4, "yande", "Qui tresse un pont en laine de mouton ? Des gens très sûrs de leurs moutons.", ""),
    ("ter_neige", [-112, -2], 6, "coumba", "La forêt me manque. Là-bas au moins, le froid a des feuilles.", ""),
    ("ter_fort", [-108, -44], 5, "ndeye", "Des boucliers rouges sur une vieille maison de lumière. Ils n'ont rien compris à cet endroit.", "!feu_signal.rallume"),
    ("ter_libre", [0, 26], 8, "sika", "D'une crête à l'autre, tout le nord se répond.", "feu_signal.rallume"),
]
PEOPLE = [
    ("fileuse_a", "fileuse", [-10.6, 14.2], 210, "tisser", "mjs"), ("fileuse_b", "vendeuse", [16.6, 12.0], 60, "tisser", "mj"), ("fileuse_c", "fileuse", [20.2, 7.6], -60, "tisser", "js"), ("pileuse", "pileuse", [-18.8, 5.4], 90, "piler", "mjs"),
    ("ancien_a", "ancien_ekok", [8.2, 5.2], 230, "parler", "mjsn"), ("ancien_b", "guerisseuse", [8.6, 1.6], 290, "parler", "sn"), ("macon", "berger_terres", [22.6, -13.4], 130, "reparer", "mj"),
    ("porteuse", "porteuse", [[0, 40, 4], [0, 28, 0], [-3, 12, 3], [-9, -1.6, 5], [-3, 12, 0], [0, 28, 0]], 1.0, "", "mjs"), ("passant", "berger_terres", [[24, 4, 5], [12, 4.6, 0], [0, -6, 3], [0, -22, 5], [0, -6, 0], [12, 4.6, 0]], 1.1, "", "mjs"),
    ("enfant_a", "enfant_place", [[3, 13, 1.5], [-5, 11, 0], [-8, 3, 2], [-3, -7, 0], [4, -5, 1], [9, 8, 0]], 2.1, "", "mjs"), ("enfant_b", "enfant_bleu", [[4, 12, 1], [-4, 12, 0], [-7, 4, 2.4], [-2, -6, 0], [4, -4, 1], [8, 9, 0]], 2.1, "", "mj"),
    ("veilleur", "berger_terres", [[1, 24, 8], [-1, 37, 8]], .9, "veiller", "sn"),
    ("bergere_v", "fileuse", [110.6, 65.4], 200, "tisser", "mjs"), ("berger_v", "berger_terres", [[98, 50, 6], [108, 47, 4], [116, 55, 6], [108, 60, 0]], .9, "", "mjs"), ("berger_b", "berger_terres", [103.4, -43.4], 200, "reparer", "mj"), ("bergere_b", "fileuse", [86, -31.4], 80, "tisser", "js"),
    ("garde_a", "garde_terres", [[-90, -64, 8], [-80, -72, 8]], .9, "veiller", "mjsn"), ("garde_b", "garde_terres", [-92.4, -54.8], -40, "veiller", "mjsn"),
]
HERDS = [{"id": "moutons_vallee", "piece": "mouton", "nombre": 7, "centre": [88, 68], "rayon": 6, "moments": {"soir": [98, 72, 2.6], "nuit": [98, 72, 2.6]}}, {"id": "moutons_bergerie", "piece": "mouton", "nombre": 5, "centre": [113, -30], "rayon": 2.8},
         {"id": "moutons_mbehla", "piece": "mouton", "nombre": 5, "centre": [18, 48], "rayon": 6}]
SOUNDS = [("village_pilon", [-18, 6], "mjs"), ("village_marche", [10, 12], "mj"), ("village_cristal", [9, -8], ""), ("village_cristal", [0, -86], ""), ("village_cristal", [-70, -104], "")]
GUARDS = "!ch10.etape=cretes & !ch10.etape=fort & !ch10.etape=tour & !feu_signal.rallume"

if __name__ == "__main__":
    pose(terres.PLACE, "recit_terres", "chapitre 10", TRIGGERS, {}, FIGHTS, LINES, PEOPLE, crowd=CROWD, sounds=SOUNDS, herds=HERDS, slides=SLIDES, trial=("corniche_1", "corniche", "tour_1"), folk_if={"garde_": GUARDS})
    write("data/regions/terres_recit.json", {
        "_doc": "Le chapitre 10 dans la région ([RegionStory]), écrit par tools/region/recit_terres.py ; mêmes champs que savanes_recit.json. Les feux des rois dorment jusqu'à la tour de Ngambi ; rallumée, la lumière court de crête en crête. Valeurs [D].",
        "region": terres.PLACE, "drapeau": "region.terres", "chapitre_max": 10,
        "arrivees": {"sentier_falaises": [[[0, 29.4], [0, 141]]], "mbehla": [[[0, 19.4], [0, 20], True], [[0, 8], [0, 12]], [[-13.6, .4], [-9.8, -1.4]], [[0, 6], [0, 13], True]],
                     "vallee": [[[0, 23], [102, 33]]], "bergeries": [[[0, 18.4], [113.4, -16]]], "falaises_aigles": [[[0, 29.4], [87, -52]]], "pierre_serment": [[[0, 19.4], [13, -79.8]], [[0, 4], [0, -75], True]],
                     "cretes_feux": [[[0, 29.4], [-34, 4], True]], "fort_col": [[[0, 24.6], [-117, -26]]], "tour_feu_signal": [[[0, 9], [-70, -95.6]]]},
        "flammes": True, "energie": [{"si": "!ch10.etape", "valeur": 1.0}, {"si": "feu_signal.rallume | chapitre10.fini", "valeur": 1.0}, {"si": "ch10.feux=3", "valeur": .6}, {"si": "ch10.etape", "valeur": .3}],
        "repos": {"ch10.etape": "sentier"},
        "eveil": {"si": "feu_signal.rallume", "drapeau": "region.terres.rallume", "centre": [-70, -105], "rayon": 320, "duree": 16.0},
        "couches": [{"son": "region_village", "centre": [0, 4], "plein": 24, "rayon": 56}, {"son": "region_danger", "gardes": [12, 34]}, {"son": "region_reveil", "centre": [0, 4], "plein": 60, "rayon": 150, "si": "feu_signal.rallume"}],
        "pas": {"herbe": "pas_herbe", "chemin": "pas_terre", "roche": "pas_pierre", "champ": "pas_herbe", "lit": "pas_eau"},
        "ponts": [[-64, 2.4, -40, 5.6]], "heures": {"tour_mvondo": "nuit"}}, 1)
