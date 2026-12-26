#!/usr/bin/env python3
"""Pose le chapitre 6 dans la région des Lacs de brume ([recit_commun.py]) : python3 tools/region/recit_lacs.py"""
import json
import os

import lacs
from atelier import ROOT, write
from recit_commun import AUTO, pose

M = "mbanda"
TRIGGERS = {
    "chenal": ("chenal_roseaux", "arrivee", [0, 141], {}), "vers_mbanda": ("chenal_roseaux", "vers_mbanda", [0, 45], {"rayon": 3.0}),
    "patrouille": (M, "arrivee", [0, 25], {**AUTO, "rayon": 6.0}), "bintou": (M, "bintou", [9, 8.4], {"rayon": 1.6}), "foyer": (M, "foyer", [-6.6, 11.4], {"rayon": 1.3}),
    "conseil": (M, "conseil", [-32.4, -23.4], {"rayon": 3.0}), "serment": (M, "serment", [-32.4, -23.4], {"rayon": 3.0}), "lampe": (M, "lampe", [-35.6, -25.6], {"rayon": 1.4}), "tunique": (M, "tunique", [-7.6, -14], {"rayon": 1.4}),
    "pecheur": (M, "pecheur", [30, 29], {"rayon": 1.4}), "nanga": (M, "nanga", [-10.4, 1.4], {"rayon": 1.6}), "depart_camp": (M, "depart_camp", [0, -21], {"rayon": 2.0}),
    "passeur_1": (M, "passeur_1", [22.8, 21.6], {"rayon": 1.4}), "passeur_2": (M, "passeur_2", [22.8, 21.6], {"rayon": 1.4}), "remedes_1": (M, "remedes_1", [-14, 14], {"rayon": 1.4}), "remedes_2": (M, "remedes_2", [-14, 14], {"rayon": 1.4}),
    "grenier_q1": (M, "grenier_q1", [17, -8.6], {"rayon": 1.4}), "grenier_q2": (M, "grenier_q2", [17, -8.6], {"rayon": 1.4}), "cache_1": (M, "cache_1", [5, -8], {"rayon": 1.4}), "cache_a": (M, "cache_a", [-10.4, 21.4], {"rayon": 1.4}),
    "cache_b": (M, "cache_b", [-24, -17], {"rayon": 1.4}), "cache_c": (M, "cache_c", [20, -9.4], {"rayon": 1.4}), "cache_voile": (M, "cache_voile", [13.4, -6], {"rayon": 1.4}),
    "nuit_terrasses": ("rizieres_terrasses", "arrivee", [48, 8.4], {**AUTO, "rayon": 5.0}), "coumba": ("rizieres_terrasses", "coumba", [102, -41.4], {"rayon": 3.0}), "vers_ilot": ("rizieres_terrasses", "vers_ilot", [119, -56], {"rayon": 3.0}),
    "remedes": ("rizieres_terrasses", "remedes", [84, -43.4], {"rayon": 1.6}), "semences": ("rizieres_terrasses", "semences", [120, 11], {"rayon": 1.6}),
    "ilot": ("ilot_pecheurs", "arrivee", [97, -94], {**AUTO, "rayon": 4.0}), "barque": ("ilot_pecheurs", "barque", [55.6, -103], {"rayon": 2.6}),
    "puits": ("puits_eteints", "arrivee", [23, -98.4], {**AUTO, "rayon": 4.0}), "heron": ("puits_eteints", "heron", [-3.6, -98.6], {"rayon": 2.4}), "retour_mbanda": ("puits_eteints", "vers_mbanda", [-11.6, -74.6], {"rayon": 3.0}),
    "pirogue": ("puits_eteints", "pirogue", [-39.4, -101.4], {"rayon": 1.6}),
    "camp": ("grand_puits", "arrivee", [-62, -11.6], {**AUTO, "rayon": 5.0}), "souffle": ("grand_puits", "souffle", [-75, -34.6], {"rayon": 2.6}), "enclos": ("grand_puits", "enclos", [-91, -48.6], {"rayon": 3.0}),
    "colonne": ("colonne_puits", "arrivee", [-98, -59.4], {**AUTO, "rayon": 5.0}), "owona": ("colonne_puits", "owona", [-82.6, -96], {"rayon": 3.0}),
}
CARE, NIGHT, COUNCIL, OATH = "ch6.etape=soins", "ch6.etape=nuit", "ch6.etape=conseil", "ch6.etape=serment"
SEEN = "ch6.etape=mbanda & !recit.ch6_02_patrouille"
# Ces gens n'avaient pas de corps dans les petits lieux : on parlait à une place vide. Bintou, Nanga et Owona suivent leurs figures peintes.
CROWD = {
    # Ndèye à la poupe de la pirogue d'arrivée, le temps de la scène ; ensuite elle suit Sika.
    "ndeye_pirogue": ("ndeye", "ndeye", [-8, 110.15], 180, "ch6.etape=chenal", "ch6_01_reve"),
    "owona": ("owona", "owona", [1.6, 15.4], 0, SEEN), "lance_a": ("soldat_lance", "garde_essomba", [-1.6, 14.6], 10, SEEN), "lance_b": ("soldat_lance", "garde_essomba", [4.8, 14.8], -20, SEEN),
    "nanga_jour": ("nanga", "nanga", [-4.6, 19.6], 30, "ch6.etape=mbanda"), "bintou": ("bintou", "bintou", [10.4, 7.0], -60, CARE), "sadio": ("sadio", "sadio", [7.4, 11.4], 120, CARE),
    "nanga_nuit": ("nanga", "nanga", [-11.6, .2], 40, NIGHT + " | " + CARE), "nanga_conseil": ("nanga", "nanga", [-35.4, -25], 60, COUNCIL + " | " + OATH), "lance_conseil": ("soldat_lance", "garde_essomba", [-31.4, -27], 10, COUNCIL),
    "batelier_conseil": ("batelier", "batelier", [-36.6, -22.6], 80, COUNCIL), "villageois_conseil": ("villageois", "riziculteuse", [-30.4, -20.4], 200, COUNCIL), "bintou_serment": ("bintou", "bintou", [-36.4, -22.4], 90, OATH), "ebene_serment": ("ebene", "lancier_bandeau", [-34, -27.2], 20, OATH + " & ch6.ebene_deserte"),
    "pecheur": ("pecheur", "pecheur", [31, 30], -140, NIGHT), "passeur": ("passeur_lacs", "passeur_lacs", [24.6, 20.6], -100, CARE + " | " + NIGHT), "vieille": ("vieille_remedes", "vieille_remedes", [-15.4, 14.4], 100, CARE + " | " + NIGHT),
    "riziculteuse": ("riziculteuse", "riziculteuse", [18.4, -9.2], -60, CARE + " | " + NIGHT), "enfant": ("enfant_mbanda", "enfant_bleu", [6, -9], -40, NIGHT + " & !quete.lacs_cache=finie"),
    "coumba": ("coumba", "coumba", [106.6, -43.6], -100, "ch6.etape=sadio & !coumba.compagne"), "sadio_ilot": ("sadio", "sadio", [99, -98.4], 20, "ch6.etape=ilot"), "bintou_ilot": ("bintou", "bintou", [100.4, -97.4], 0, "ch6.etape=ilot"),
    "batelier_camp": ("batelier", "batelier", [-73.4, -36.4], 20, "ch6.etape=camp & lacs.choix=jour"), "ebene": ("ebene", "lancier_bandeau", [-91.4, -52.4], 20, "ch6.etape=camp"),
    "otage_a": ("villageois", "pecheuse", [-87, -55], 40, "ch6.etape=camp"), "otage_b": ("villageois", "jeune_kelenga", [-88.6, -56.4], 60, "ch6.etape=camp"), "owona_sommet": ("owona", "owona", [-78.8, -95], 84, "ch6.etape=colonne"),
}
NORTH, SOUTH, EAST, WEST = (0, 180), (180, 0), (90, 90), (-90, -90)
FIGHTS = {
    "anguilles_1": ("chenal_roseaux", [17, 111], *NORTH), "sanglier": ("chenal_roseaux", [-13, 82], *NORTH), "terrasse_1": ("rizieres_terrasses", [84, 9.4], *EAST), "terrasse_2": ("rizieres_terrasses", [94, -14], *WEST), "coumba": ("rizieres_terrasses", [108, -44], *EAST),
    "ilot_archers": ("ilot_pecheurs", [31, -101], *WEST, {"si": "ch6.etape=ilot & recit.ch6_05_fragment | ch6.etape=puits"}), "puits_anguilles": ("puits_eteints", [10, -95.4], *WEST, {"si": "ch6.etape=ilot | ch6.etape=puits"}),
    "silure": ("puits_eteints", [-34, -104], *WEST, {"si": "ch6.etape=ilot | ch6.etape=puits"}), "heron": ("puits_eteints", [-6, -98.6], *WEST),
    "camp_torches": ("grand_puits", [-71.6, -29], *NORTH), "camp_palissade": ("grand_puits", [-80, -41], *WEST), "enclos": ("grand_puits", [-95, -50.4], *WEST),
    "palier_1": ("colonne_puits", [-122, -77], *NORTH), "palier_2": ("colonne_puits", [-113, -117.5], *EAST), "palier_3": ("colonne_puits", [-77, -109], *SOUTH), "owona_brume": ("colonne_puits", [-84, -94], *WEST), "owona_jour": ("colonne_puits", [-84, -94], *WEST),
}
SLIDES = {"sanglier": (-2.9, -.6), "terrasse_1": (-1.3, 2.7), "terrasse_2": (.5, -2.0), "ilot_archers": (-.8, -2.6), "puits_anguilles": (.3, -3.5), "silure": (7.0, -4.1), "camp_torches": (-2.1, 1.1), "camp_palissade": (1.2, -1.5), "palier_1": (-2.3, 1.4), "palier_2": (1.2, 2.7), "palier_3": (2.5, -1.9)}
LINES = [
    ("lac_vue", [14, 124], 6, "ndeye", "On dirait que le ciel est tombé dans l'eau et que personne n'est venu le ramasser.", ""),
    ("lac_grand_puits", [-13, 74], 5, "sika", "Là-bas, à l'ouest. Cette tour d'ivoire… elle respire.", ""),
    ("lac_porte", [0, 36], 4, "ndeye", "Des maisons sans un seul coin. Où est-ce qu'on range ses secrets ?", ""),
    ("lac_filets", [-20, 25], 4, "sika", "Des filets, et pas un poisson. Ils pêchent la brume.", ""),
    ("lac_rizieres", [68, 14], 5, "ndeye", "Tout un escalier de miroirs. Il a fallu des mains, pour ça.", ""),
    ("lac_descente", [122, -70], 5, "coumba", "L'îlot. Marche où je marche.", "coumba.compagne"),
    ("lac_ponton", [46, -104], 5, "ndeye", "Ça flotte. Ne me demandez pas pourquoi, je ne veux pas le savoir.", "ch6.ilot_traverse"),
    ("lac_eteints", [2, -98], 5, "coumba", "Mon père soufflait dessus, le soir. Et ils répondaient.", "coumba.compagne"),
    ("lac_digue", [-52, -76], 6, "sika", "L'eau est tiède, ici. Le Grand Puits n'est pas mort.", ""),
    ("lac_cages", [-70, -22], 5, "ndeye", "Des torches en plein jour. Ils ont peur du brouillard comme d'une bête.", "ch6.etape=camp"),
    ("lac_butte", [-126, -92], 5, "coumba", "Mon père montait ce chemin tous les matins. Je ne l'ai jamais fait sans lui.", "ch6.etape=colonne"),
    ("lac_ile", [-80, 34], 6, "ndeye", "Une maison, un filet, et le silence. Je signe.", ""),
    ("lac_libre", [-14, -10], 8, "sika", "Les puits soufflent. Écoute. On dirait que le pays dort enfin.", "ch6.etape=serment & lacs.puits_rallumes"),
]
PEOPLE = [
    ("fileuse", "tisserande", [-22.4, 24.6], 120, "tisser", "mjs"), ("pecheuse_a", "pecheuse", [10.6, 24.0], 40, "tisser", "mj"), ("pileuse", "pileuse", [-9.8, 16.4], 60, "piler", "mjs"), ("riz_a", "riziculteuse", [19.4, -14.6], 100, "piler", "mj"),
    ("blesse", "batelier", [14.6, 9.6], 200, "parler", "mjsn"), ("aine", "guerisseuse", [-5.4, 13.2], 200, "parler", "sn"), ("ancien", "ancien_ekok", [-8.8, 9.4], 60, "parler", "mjsn"),
    ("porteuse", "porteuse", [[0, 40, 4], [0, 26, 0], [6, 15, 3], [8, 0, 0], [14, -8, 5], [8, 0, 0], [6, 15, 0], [0, 26, 0]], 1.0, "", "mjs"), ("passant", "batelier", [[30, 8, 5], [16, 9.6, 0], [7, 14, 3], [-6, 15, 0], [-22, 8, 5], [-6, 15, 0], [7, 14, 0], [16, 9.6, 0]], 1.1, "", "mjs"),
    ("enfant_a", "enfant_place", [[4, 19, 1.5], [-5, 17, 0], [-6, 5, 2], [0, 2, 0], [6, 4, 1], [7, 13, 0]], 2.1, "", "mjs"), ("enfant_b", "sadio", [[5, 18, 1], [-4, 18, 0], [-6, 6, 2.4], [1, 2, 0], [6, 5, 1], [8, 14, 0]], 2.1, "", "mj"),
    ("veilleur", "batelier", [[1, 30, 8], [-1, 48, 8]], .9, "veiller", "sn"), ("riz_b", "riziculteuse", [77, 14.6], 200, "reparer", "mj"), ("riz_c", "riziculteuse", [99, -9], 60, "reparer", "mj"), ("riz_d", "batelier", [[92, 13, 5], [103, 14, 0], [111, 8, 6], [103, 14, 0]], .9, "", "mjs"),
    ("pecheur_i", "pecheur", [75.6, -104.4], 160, "tisser", "mj"), ("pecheuse_i", "pecheuse", [89, -90], 200, "tisser", "mjs"),
    ("garde_a", "lancier_casque", [[-70, -24, 8], [-76, -35, 8]], .9, "veiller", "mjs"), ("garde_b", "lancier_bandeau", [-84, -37.6], 30, "veiller", "mjs"),
]
HERDS = [{"id": "herons_sud", "piece": "heron", "nombre": 4, "centre": [-30, 82], "rayon": 9}, {"id": "herons_est", "piece": "heron", "nombre": 4, "centre": [66, 40], "rayon": 9}, {"id": "herons_nord", "piece": "heron", "nombre": 3, "centre": [-30, -74], "rayon": 6}]
SOUNDS = [("village_pilon", [-10, 17], "mjs"), ("village_marche", [12, 10], "mj"), ("village_cristal", [0, 9], ""), ("village_cristal", [-98, -94], "")]
GUARDS = "!ch6.etape=camp & !ch6.etape=colonne & !ch6.etape=serment & !chapitre6.fini"


def stealth():
    """Les deux passages discrets du chapitre, à leurs nouvelles places."""
    old = lambda p: {k: v for k, v in json.load(open(os.path.join(ROOT, f"data/recit/discretion/{p}.json"), encoding="utf-8")).items() if k != "_doc"}
    ilot, camp = old("ilot_pecheurs"), old("grand_puits")
    for passage, rounds, hides, start, end in (
            (ilot, [[[85.4, -104], [85.4, -91]], [[79, -91], [79, -103]]], [[91.8, -101], [82, -102.8]], [98, -93.6], [67, -99]),
            (camp, [[[-85, -16], [-85, -26]], [[-91, -30], [-91, -19]]], [[-79, -23], [-90, -20]], [-63, -13.4], [-98.6, -28.8])):
        for guard, walk in zip(passage["gardes"], rounds):
            guard["ronde"] = walk
        for spot, at in zip(passage["cachettes"], hides):
            spot.update(position=at, rayon=1.2)
        passage["depart"] = start
        passage["sortie"].update(position=end, rayon=2.4)
    return [ilot, camp]


if __name__ == "__main__":
    pose(lacs.PLACE, "recit_lacs", "chapitre 6", TRIGGERS, {}, FIGHTS, LINES, PEOPLE, crowd=CROWD, companions=[{"id": "ndeye", "si": "!chapitre6.fini"}], sounds=SOUNDS, herds=HERDS, slides=SLIDES, trial=("anguilles_1", "terrasse_1", "silure"), folk_if={"garde_": GUARDS, "blesse": "!ch6.etape | " + CARE + " | " + NIGHT})
    write("data/recit/discretion/lacs_region.json", {"_doc": "Écrit par tools/region/recit_lacs.py : les deux passages discrets du chapitre 6 dans la région, jamais actifs ensemble. Valeurs [D].", "passages": stealth()}, 1)
    write("data/regions/lacs_recit.json", {
        "_doc": "Le chapitre 6 dans la région ([RegionStory]), écrit par tools/region/recit_lacs.py ; mêmes champs que savanes_recit.json. Les puits soufflent à peine ; le choix de la Brume les rallume tous, celui du Jour les laisse dormir jusqu'au serment. Valeurs [D].",
        "region": lacs.PLACE, "drapeau": "region.lacs", "chapitre_max": 6,
        "arrivees": {"chenal_roseaux": [[[0, 26.4], [0, 141]]], "mbanda": [[[0, 20.4], [0, 25]], [[0, 6], [0, 18]], [[-1.6, -5], [-11, -9.6]], [[-1.6, -3], [-11, -9.6]]], "rizieres_terrasses": [[[0, 27.6], [48, 8.4]]], "ilot_pecheurs": [[[0, 24], [98, -93.6]]],
                     "puits_eteints": [[[0, 25.6], [23, -98.4]]], "grand_puits": [[[0, 26.6], [-62, -11.6]]], "colonne_puits": [[[0, 23.6], [-98, -59.4]]]},
        "flammes": True, "energie": [{"si": "!ch6.etape", "valeur": 1.0}, {"si": "lacs.puits_rallumes | ch6.etape=serment | chapitre6.fini", "valeur": 1.0}, {"si": "ch6.etape", "valeur": .32}],
        "repos": {"ch6.etape": "chenal"},
        "eveil": {"si": "lacs.puits_rallumes | ch6.etape=serment", "drapeau": "region.lacs.rallume", "centre": [-98, -94], "rayon": 320, "duree": 15.0},
        "couches": [{"son": "region_village", "centre": [0, 9], "plein": 24, "rayon": 56}, {"son": "region_danger", "gardes": [12, 34]}, {"son": "region_reveil", "centre": [0, 9], "plein": 60, "rayon": 150, "si": "lacs.puits_rallumes"}],
        "pas": {"herbe": "pas_herbe", "chemin": "pas_terre", "roche": "pas_pierre", "champ": "pas_herbe", "lit": "pas_eau"},
        "ponts": [[-34, -25, -18, -11], [18, 20, 35, 33], [34, -106, 56, -100]], "heures": {}}, 1)
