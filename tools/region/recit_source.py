#!/usr/bin/env python3
"""Pose les chapitres 3 et 4 dans la région de la Source ([recit_commun.py]) : python3 tools/region/recit_source.py"""
import json
import os

import source
from atelier import ROOT, write
from recit_commun import AUTO, pose

R, R4, B, B4, T, G, G4, P, P4, K, D = "cour_novices", "cour_novices.ch4", "bassin_source", "bassin_source.ch4", "terrasses_source", "gorge_echos", "gorge_echos.ch4", "chemin_pelerins", "chemin_pelerins.ch4", "kossa", "digue_kossa"
NEAR, SOON = {"rayon": 2.0}, {**AUTO, "rayon": 5.0}
TRIGGERS = {
    "reve": (R, "reve", [-58, -30], {}), "exercice": (R, "exercice", [-44.5, -43.2], {**AUTO, "rayon": 1.8}), "fouille": (R, "fouille", [-35, -13], SOON), "autel": (R, "autel", [-42.4, -47], {"rayon": 3.0}), "mensonge": (R, "mensonge", [-57, -30], SOON),
    "foyer": (R, "foyer", [-45, -28], {"rayon": 2.6}), "porte_soins": (R, "porte_soins", [-20.4, -32], {"rayon": 1.8}), "eau_1": (R, "eau_1", [-35.4, -40], NEAR), "eau_2": (R, "eau_2", [-35.4, -40], NEAR),
    "depart": (R4, "depart", [-45, -21.4], SOON), "vers_chapitre5": ("cour_novices.ch5", "vers_chapitre5", [-45, -30], {"si": "chapitre4.fini & ch4.etape=fin & !ch5.etape"}),
    "cle": (B, "cle", [-45, -81], {**AUTO, "rayon": 4.0}), "maitrise": (B4, "maitrise", [-45, -81], {**AUTO, "rayon": 4.0}),
    "ruches_1": (T, "ruches_1", [-92, -28.6], NEAR), "rucher": (T, "rucher", [-106.6, -11.4], {"rayon": 2.0}), "ruches_2": (T, "ruches_2", [-92, -28.6], NEAR),
    "gorge": (G, "gorge", [-59.6, -9], SOON), "soin": (G, "soin", [-98, 92], {"rayon": 4.0}), "belvedere": (G, "belvedere", [-65.8, 79.6], NEAR), "fougeres": (G, "fougeres", [-56.6, 45], {"rayon": 2.0}),
    "retour": (G4, "retour", [-98, 95], {}), "sommet": (G4, "sommet", [-60, -8], {"rayon": 4.0}),
    "chemin": (P, "chemin", [-33.6, -9.6], SOON), "soldats": (P, "soldats", [23, 14.6], {"rayon": 4.0}), "retour_cour": (P, "retour", [-29, -1.6], {"rayon": 4.0}), "pont": (P, "pont", [43.2, 54.8], {"rayon": 1.8}),
    "siege": (P4, "siege", [-33.6, -9.6], {}), "ewane": (P4, "ewane", [34.6, 34], {"rayon": 4.0}),
    "kossa": (K, "arrivee", [97, 87], SOON), "foyer_kossa": (K, "foyer", [103.6, 76], {"rayon": 2.6}), "cheffe_kossa": (K, "cheffe_kossa", [88.4, 57.6], NEAR), "mere_kossa": (K, "mere_kossa", [84, 71.6], NEAR), "adjo": (K, "adjo", [110.4, 79.4], NEAR), "villageois": (K, "villageois", [112.6, 65], NEAR),
    "rempart": (K, "rempart", [97, 47.6], SOON), "pirogue_1": (K, "pirogue_1", [91, 86], NEAR), "pirogue_2": (K, "pirogue_2", [91, 86], NEAR), "riz_1": (K, "riz_1", [105, 85.4], NEAR), "riz_paniers": (K, "riz_paniers", [113, 74], NEAR), "riz_grenier": (K, "riz_grenier", [108.4, 50], NEAR),
    "nim_1": (K, "nim_1", [91.6, 47.6], NEAR), "nim_2": (K, "nim_2", [91.6, 47.6], NEAR),
    "marais": (D, "marais", [98, 33], SOON), "grand_varan": (D, "grand_varan", [89.4, -42], {"rayon": 4.0}), "breche": (D, "breche", [98, -56], {"rayon": 3.0}), "nim": (D, "nim", [112.4, 15.4], {"rayon": 1.8}), "pirogue": (D, "pirogue", [117.4, 14.8], {"rayon": 1.8}),
}
A = lambda who: {"corps": who}
ACTORS = {
    "ndeye_reveil": (R, "ndeye_reveil", [-60, -32.4], -129, {}), "ahou_exercice": (R, "ahou_exercice", [-43, -40.6], 180, {}), "ndeye_exercice": (R, "ndeye_exercice", [-47.4, -40], 180, {}), "tano_exercice": (R, "tano_exercice", [-40, -39], 200, {}), "ndeye_gorge": (R, "ndeye_gorge", [-56, -17], 130, {}),
    "owona_porte": (R, "owona_porte", [-39.4, -18], 60, {}), "aya_porte": (R, "aya_porte", [-41.6, -20], 60, A("mere_aya")), "aya_soir": (R, "aya_soir", [-55, -30.8], -90, A("mere_aya")), "aya_cour": (R, "aya_cour", [-52, -20.6], 100, A("mere_aya")),
    "aya_bassin": (B, "aya_bassin", [-45, -85.6], 180, A("mere_aya")), "aya_maitrise": (B4, "aya_bassin", [-45, -85.6], 180, A("mere_aya")), "ndeye_bassin": (B4, "ndeye_bassin", [-47.4, -80.6], 160, {}), "tano_bassin": (B4, "tano_bassin", [-42.8, -80.4], 200, {}), "messager_bassin": (B4, "messager_bassin", [-41, -82.6], 220, A("messager")),
    **{f"{n}_depart": (R4, f"{n}_depart", at, turn, A(body) if body else {}) for n, at, turn, body in (("aya", [-46.6, -25], 10, "mere_aya"), ("ndeye", [-43.2, -24], -10, ""), ("tano", [-47.6, -22.6], 60, ""), ("ahou", [-42.2, -22], -60, ""), ("nene", [-43.6, -20.4], -140, "nene"))},
    "veilleuse_terrasses": (T, "veilleuse_terrasses", [-91.4, -27], 170, A("veilleuse")), "ndeye_fond": (G4, "ndeye_gorge", [-96.4, 91.6], 200, {}), "tano_fond": (G4, "tano_gorge", [-99.6, 91.8], 160, {}),
    "ahou_siege": (P4, "ahou_siege", [-36, -8.4], 60, {}), "nene_siege": (P4, "nene_siege", [-31.4, -11.6], -30, A("nene")), "tano_siege": (P4, "tano_siege", [-33.4, -5.6], 30, {}), "ndeye_siege": (P4, "ndeye_siege", [-36.4, -11.6], 60, {}), "veilleuse_pont": (P, "veilleuse_pont", [40.6, 55.4], 90, A("veilleuse")),
    "cheffe_soir": (K, "cheffe_soir", [94.4, 50.6], 0, A("cheffe_kossa")), "soldat_1": (K, "soldat_1", [99, 55], 180, (A("garde_essomba") | {"combat": "soldats_kossa"})), "soldat_2": (K, "soldat_2", [101, 57], 190, (A("lancier_casque") | {"combat": "soldats_kossa", "personnage": "soldat_lance_b"})), "enfant_soir": (K, "enfant", [92.6, 52], 40, A("enfant_place")),
}
SICK, OPEN = "ch4.etape=fievre_kossa | ch4.etape=digue", "recit.ch4_03_kossa & !recit.ch4_05_rempart"
COMPANIONS = [{'id': 'ndeye', 'si': 'ch4.etape=kossa | ch4.etape=fievre_kossa | ch4.etape=digue'}, {'id': 'tano', 'si': 'ch4.etape=kossa | ch4.etape=fievre_kossa | ch4.etape=digue'}]
# Ces gens n'avaient pas de corps dans les petits lieux : on parlait à une place vide.
CROWD = {
    "porteur": ("porteur_eau", "batelier", [-33.6, -42], -30, "!ch4.etape"), "cheffe": ("cheffe_kossa", "cheffe_kossa", [87.2, 56.4], 40, "ch4.etape=kossa | " + SICK), "mere_malade": ("mere_kossa", "mere_kossa", [82.8, 71.2], -100, "ch4.etape=kossa | " + SICK),
    "adjo": ("adjo", "vieille_remedes", [111.6, 80.2], 55, "ch4.etape=kossa | " + SICK), "malade": ("villageois", "jeune_ekok", [113.8, 65.4], -90, "ch4.etape=kossa | " + SICK), "pecheur_kossa": ("pecheur_kossa", "pecheur", [89.8, 87], 130, OPEN),
    "semeuse": ("femme_riz", "pecheuse", [104.4, 87], 170, OPEN), "guerisseuse_kossa": ("guerisseuse_kossa", "guerisseuse", [90.4, 46.6], 40, OPEN),
}
NORTH, SOUTH, EAST, WEST = (0, 180), (180, 0), (90, 90), (-90, -90)
FIGHTS = {
    **{n: (R, [-43, -37], *SOUTH) for n in ("ndeye", "tano", "ahou", "owona", "owona_montree")},
    "chiens": (G, [-83, 47], *SOUTH), "singes": (G, [-117, 47], *WEST), "meute_1": (G, [-98, 95], *SOUTH), "meute_2": (G, [-98, 95], *SOUTH), "chiens_retour": (G4, [-83, 47], *NORTH),
    "source_chiens": (P, [-20, 38], *SOUTH), "belvedere_singes": (P, [46, -8], *EAST), "siege_1": (P4, [-13, 9], *EAST), "siege_2": (P4, [24, 14], *EAST), "ewane": (P4, [32, 42], *SOUTH),
    "soldats_kossa": (K, [97, 54], *SOUTH), "varans_1": (D, [99, 4], *NORTH), "varans_2": (D, [86, -29], *NORTH), "grand_varan": (D, [95, -47], *NORTH),
}
SLIDES = {"chiens": (0.2, 1.9), "singes": (1.7, -3.9), "chiens_retour": (-1.9, -0.8), "source_chiens": (3.1, -1.0), "belvedere_singes": (-1.9, -0.3), "siege_1": (-1.6, 1.6), "siege_2": (1.5, 1.2), "varans_2": (-1.5, 3.1)}
CHILD, GROWN = "!chapitre3.fini", "chapitre3.fini"
LINES = [
    ("sou_bassin", [-45, -58], 5, "sika", "(L'eau chante, là-haut. Les novices n'ont pas le droit. Elle chante quand même.)", "ch3.etape=bassin"),
    ("sou_terrasses", [-76, -34], 5, "ndeye", "Ne mets pas ta main dans la paille. Les ruches comptent les doigts.", CHILD),
    ("sou_gorge", [-78, 14], 5, "tano", "Écho ! … Il répond toujours en retard. Comme Ndèye.", "ch3.etape=gorge"),
    ("sou_singes", [-124, 28], 6, "sika", "Le vieux chemin des ruches. On y voit la gorge avant qu'elle vous voie.", GROWN),
    ("sou_chemin", [-28, 1], 4, "sika", "(L'eau des autels est lourde. Les pèlerins, eux, la boivent sans la regarder.)", "ch3.etape=chercheurs"),
    ("sou_vallee", [36, 26], 5, "sika", "(En bas, des toits sur l'eau. Kossa. Aya dit que la rivière a mangé le pont.)", CHILD),
    ("sou_retour", [-83, 30], 6, "tano", "Sept ans, et cette montée n'a pas rapetissé.", "ch4.etape=gorge"),
    ("sou_eboulis", [-72, 109], 6, "ndeye", "Les pierres ont fini par céder. On peut redescendre à Kossa à pied.", "ch4.etape"),
    ("sou_rizieres", [20, 112], 6, "ndeye", "Le riz est vert, l'eau est belle. Et personne dans les champs.", "ch4.etape=fievre_kossa | ch4.etape=digue"),
    ("sou_marais", [91, 20], 5, "tano", "Ça bouge, dans les roseaux. Quelque chose de long.", "ch4.etape=digue"),
    ("sou_digue", [88, -38], 5, "sika", "L'eau est brune. C'est elle qui donne la fièvre, pas les gens.", "ch4.etape=digue"),
    ("sou_lac", [120, -66], 6, "sika", "Tout un lac retenu par des mains et de l'osier.", GROWN),
    ("sou_siege", [2, 20], 5, "ndeye", "Ils montent par deux. Garde la pente, je garde ton dos.", "ch4.etape=siege"),
]
PEOPLE = [
    ("novice_a", "novice", [-38, -33], 200, "parler", "mj"), ("novice_b", "novice", [-39.6, -35], 40, "parler", "mj"), ("novice_c", "novice", [-52, -39], 100, "piler", "mj"), ("veilleuse_a", "veilleuse", [-33.6, -21], 200, "veiller", "mjs"), ("veilleuse_b", "veilleuse", [-49.4, -78.4], 20, "veiller", "mjsn"),
    ("veilleuse_c", "veilleuse", [[-60, -34, 4], [-45, -46, 3], [-30, -34, 4], [-45, -22, 0]], .8, "", "mjs"), ("veilleuse_d", "nene", [[-22, -34, 6], [-30, -30, 0], [-38, -30, 3], [-30, -30, 0]], .9, "", "mj"), ("jardiniere_a", "veilleuse", [-88, -36], 180, "reparer", "mj"), ("jardiniere_b", "novice", [-104, -13], 90, "reparer", "mj"), ("jardiniere_c", "novice", [-109, -20.4], 200, "reparer", "mjs"),
    ("enfant_a", "novice", [[-52, -24, 1.5], [-46, -20, 0], [-38, -26, 2], [-44, -34, 0], [-52, -32, 1]], 2.0, "", "mjs"), ("enfant_b", "enfant_bleu", [[-51, -23, 1], [-45, -19.6, 0], [-37.4, -27, 2.4], [-44, -35, 0], [-53, -31, 1]], 2.0, "", "mj"), ("pelerin_a", "pelerin", [[-34, -10, 6], [-27, 1, 0], [-17, 7.6, 8], [-27, 1, 0]], .8, "", "mjs"), ("pelerin_b", "pelerin", [22, 11], -40, "parler", "mjs"),
    ("kossa_pileuse", "pileuse", [106.8, 72], 60, "piler", "mjs"), ("kossa_tisse", "pecheuse", [89.6, 80], 200, "tisser", "mjs"), ("kossa_ancien", "ancien_ekok", [93.4, 64], 90, "parler", "mjsn"), ("kossa_ancienne", "guerisseuse", [102.6, 64.4], -90, "parler", "mjs"), ("kossa_pecheur", "pecheur", [108, 86], 150, "tisser", "mj"),
    ("kossa_porteuse", "porteuse", [[97, 88, 4], [91, 78, 0], [90, 62, 3], [97, 50, 4], [90, 62, 0], [91, 78, 0]], 1.0, "", "mjs"), ("kossa_riz_a", "riziculteuse", [66, 100.6], 200, "reparer", "mj"), ("kossa_riz_b", "riziculteuse", [36, 107.4], 160, "reparer", "mj"), ("kossa_riz_c", "batelier", [133.6, 40], 90, "reparer", "mj"),
    ("enfant_k1", "enfant_place", [[93, 74, 1.5], [104, 81, 0], [109, 71, 2], [107, 60, 0], [92, 59, 1]], 2.0, "", "mjs"), ("enfant_k2", "enfant_bleu", [[92, 73, 1], [103, 82, 0], [110, 72, 2.4], [106, 59, 0], [91, 60, 1]], 2.0, "", "mj"), ("kossa_veilleur", "batelier", [[97, 47, 8], [98, 34, 8]], .9, "veiller", "sn"),
]
HERDS = [{"id": "herons_sud", "piece": "heron", "nombre": 4, "centre": [30, 96], "rayon": 8}, {"id": "herons_marais", "piece": "heron", "nombre": 4, "centre": [74, 8], "rayon": 8}, {"id": "herons_lac", "piece": "heron", "nombre": 3, "centre": [90, -76], "rayon": 5}]
SOUNDS = [("village_pilon", [106, 72], "mjs"), ("village_marche", [96, 76], "mj"), ("village_cristal", [-45, -92], ""), ("village_cristal", [-108, 97], "")]


def stealth():
    """La Cour fouillée, à ses nouvelles places : du seuil sud à l'autel."""
    old = {k: v for k, v in json.load(open(os.path.join(ROOT, "data/recit/discretion/cour_novices.json"), encoding="utf-8")).items() if k != "_doc"}
    old["gardes"][0].update(ronde=[[-41, -40], [-41, -21]])
    for spot, at in zip(old["cachettes"], ([-34.6, -23.4], [-48.6, -33])):
        spot.update(position=at, rayon=1.3)
    old["depart"] = [-35, -13]
    old["sortie"].update(position=[-42.4, -46.4], rayon=2.0)
    return [old]


if __name__ == "__main__":
    pose(source.PLACE, "recit_source", "chapitres 3 et 4", TRIGGERS, ACTORS, FIGHTS, LINES, PEOPLE, crowd=CROWD, companions=COMPANIONS, extras={"ndeye_rempart": ("ndeye", [92.9, 50.5], 235, "ch4.etape=rempart"), "tano_rempart": ("tano", [91.6, 50.9], 240, "ch4.etape=rempart")}, sounds=SOUNDS, herds=HERDS, slides=SLIDES, trial=("chiens_retour", "varans_1", "belvedere_singes"), trial_if="chapitre4.fini & !ch4.etape",
         folk_if={"novice": "!ch3.etape=fouille & !ch4.etape=siege", "enfant_a": "!ch3.etape=fouille & !ch4.etape=siege & !ch3.etape=mensonge", "enfant_b": "!ch3.etape=fouille & !ch4.etape=siege & !ch3.etape=mensonge", "pelerin": "!ch3.etape=fouille & !ch4.etape=siege", "kossa_riz": "!ch4.etape", "enfant_k": "!ch4.etape=rempart"})
    write("data/recit/discretion/source_region.json", {"_doc": "Écrit par tools/region/recit_source.py : la Cour fouillée (chapitre 3) dans la région. Valeurs [D].", "passages": stealth()}, 1)
    DRY = "kossa.digue_reparee | !ch4.etape"
    write("data/regions/source_recit.json", {
        "_doc": "Les chapitres 3 et 4 dans la région ([RegionStory]), écrit par tools/region/recit_source.py ; mêmes champs que savanes_recit.json. eau : l'éboulement du sentier d'en bas tient tout le chapitre 3 ; la brèche de la digue coule jusqu'à la réparation, puis les claies la ferment et les glyphes reprennent. Valeurs [D].",
        "region": source.PLACE, "drapeau": "region.source", "chapitre_max": 4,
        "arrivees": {R: [[[0, -10], [-45, -44]], [[-7, 0], [-57, -30]], [[12, 4], [-23, -31]], [[0, 6.4], [-45, -22]], [[2, 12.5], [-35, -13]]], B: [[[0, 8.5], [-45, -80]]], T: [[[12, 8], [-64, -32]]], G: [[[0, 28], [-59, -11]], [[.5, -24], [-98, 95]]],
                     P: [[[0, 30], [-34, -10]]], K: [[[0, 16], [97, 87]], [[0, -14], [97, 47]], [[0, -15.6], [97, 47]]], D: [[[0, 27.6], [98, 34]]]},
        "flammes": True, "energie": [{"si": DRY, "valeur": 1.0}, {"si": "ch4.etape", "valeur": .35}],
        "repos": {"ch3.etape": "reve", "ch4.etape": "retour"},
        "eveil": {"si": "kossa.digue_reparee", "drapeau": "region.source.rallume", "centre": [98, -60], "rayon": 340, "duree": 15.0},
        "eau": [{"si": DRY, "avant": ["breche"], "apres": [], "vient": "claies_breche", "duree": 4.0}, {"si": "ch4.etape | !ch3.etape", "avant": [], "apres": [], "cede": "eboulis", "duree": 6.0}],
        "couches": [{"son": "region_village", "centre": [98, 68], "plein": 20, "rayon": 50}, {"son": "region_village", "centre": [-45, -30], "plein": 18, "rayon": 46}, {"son": "region_danger", "gardes": [12, 34]}, {"son": "region_reveil", "centre": [-45, -92], "plein": 16, "rayon": 60}],
        "pas": {"herbe": "pas_herbe", "chemin": "pas_terre", "roche": "pas_pierre", "champ": "pas_herbe", "lit": "pas_eau"},
        "ponts": [], "heures": {}}, 1)
