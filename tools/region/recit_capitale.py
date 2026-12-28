#!/usr/bin/env python3
"""Pose les chapitres 12, 13 et 14 (ce qui se joue dehors) dans la région d'Ekondo : python3 tools/region/recit_capitale.py"""
import json
import os

import capitale
from atelier import ROOT, write
from recit_commun import AUTO, pose

F, FI, T, J12, J13 = "faubourg_teinturiers", "faubourg_teinturiers.ch12_issa", "toits_ekondo", "jardins_fleuve.ch12", "jardins_fleuve.ch13"
S, B, P, C, C14 = "plaine_siege", "breche_sud", "porte_fleuve", "grande_cour.ch14", "grande_cour.ch14_palais"
TX, TZ = capitale.T[:2]
JX, JZ = capitale.J[:2]
TRIGGERS = {
    "patrouille": (F, "arrivee", [-99, 83], {}), "awa": (F, "awa", [-113, 82], {"rayon": 2.0}), "carte": (F, "carte", [-98, 85], {"rayon": 2.4}), "issa_ch12": (FI, "issa_ch12", [-105, 74], {"rayon": 1.6}),
    "toits": (T, "arrivee", [TX, TZ + 9], {}), "lucarne": (T, "lucarne", [TX, TZ - 10.2], {}),
    "fleuve_ch12": (J12, "fleuve_ch12", [JX, JZ + 8], {}), "porte_ch13": (J13, "porte_ch13", [JX, JZ - 9.6], {}), "escalier_ch13": (J13, "escalier_ch13", [JX, JZ + 10.2], {"rayon": 2.0}),
    "plaine": (S, "plaine", [0, 113], {}), "breche": (B, "breche", [-42, 54], {}), "porte": (P, "porte", [92, -11.6], {}), "jonction": (C, "jonction", [0, -65], {}),
    "palais_raccord": (C14, "palais_raccord", [0, -66], {**AUTO, "rayon": 8.0}), "palais_portes": (C14, "palais_portes", [0, -93.4], {"rayon": 2.4}), "palais_retour": (C14, "palais_retour", [0, -93.4], {"rayon": 2.4}), "aube": (C14, "aube", [0, -72], {}), "couronnement": (C14, "couronnement", [0, -66], {}),
}
ACTORS = {
    "mariam_evasion": (J12, "mariam_evasion", [54.4, -97.8], -138.4, {}),
    "sekou_couronnement": (C14, "sekou_couronnement", [2, -69], 146.3, {}),
    "koffi_couronnement": (C14, "koffi_couronnement", [-6, -69], -116.6, {}),
    "yao_couronnement": (C14, "yao_couronnement", [6, -69], 116.6, {}),
    "teinturiere": (F, "teinturiere", [-114.6, 82.6], 80, {}), "issa": (FI, "issa_ch12", [-106, 73], 40, {}),
    "bakary_palais": (C14, "bakary_palais", [-2.6, -69], 170, {}), "awa_palais": (C14, "awa_palais", [2.4, -91], 0, {}), "etonde_aube": (C14, "etonde_aube", [3.4, -74.4], 200, {}), "bakary_couronnement": (C14, "bakary_couronnement", [-4, -70.6], 150, {}), "awa_couronnement": (C14, "awa_couronnement", [4, -70.6], 210, {}),
}
SIEGE, BREACH = "ch14.etape=plaine", "ch14.etape=breche"
DEAR = {k: k for k in ["ela", "boue", "ndeye", "nafi", "coumba", "abena", "yande", "ekwalla", "tamo", "awa", "koffi", "yao"]} | {"tidiane": "tidiane_adulte"}
CROWD = {
    "bakary_plaine": ("bakary", "bakary", [9, 104], 30, "ch14.etape=plaine & bakary.change_de_camp", "ch14_02_plaine"),
    "etonde_porte": ("etonde", "etonde", [95.4, -9.6], 100, "ch14.etape=porte & serment.grand_fleuve=jure", "ch14_04_porte"),
    **{"cher_" + k: (k, c, [3.4, -62.6], 130, "fin.etre_cher=%s | fin.etre_cher_blesse=%s" % (k, k), "ch14_05_jonction") for k, c in DEAR.items()},
    "garde_patrouille": ("garde_lance", "garde_essomba", [-104.4, 79.6], 123, "ch12.etape=rallier", "ch12_awa_01_patrouille"),
    "modou": ("modou", "modou", [0, 69], 0, SIEGE), "lance_p0": ("soldat_lance", "garde_essomba", [-4, 66], 0, SIEGE), "lance_p1": ("soldat_lance", "lancier_casque", [4, 66], 0, SIEGE), "lance_p2": ("soldat_lance", "lancier_bouclier", [-8, 64.6], 0, SIEGE), "lance_p3": ("soldat_lance", "lancier_bouclier", [8, 64.6], 0, SIEGE),
    "lance_b0": ("soldat_lance", "lancier_bouclier", [-44, 34], 0, BREACH), "lance_b1": ("soldat_lance", "garde_essomba", [-38, 34], 0, BREACH), "kouassi_tour": ("kouassi", "kouassi", [92, -28], 0, "ch14.etape=porte"),
}
NORTH, SOUTH, EAST, WEST = (0, 180), (180, 0), (90, 90), (-90, -90)
FIGHTS = {
    "patrouille_faubourg": (F, [-108, 82], *WEST), "plaine_centre": (S, [0, 98], *NORTH), "modou": (S, [0, 75], *NORTH), "breche": (B, [-41, 40], *NORTH), "breche_renfort": (B, [-41, 40], *NORTH), "bakary": (B, [-41, 40], *NORTH),
    "montee": (P, [92, -16], *NORTH), "kouassi_siege": (P, [92, -22], *NORTH), "kouassi_seule": (P, [92, -22], *NORTH),
}
FREE = "chapitre14.fini"
LINES = [
    ("eko_vue", [0, 122], 6, "sika", "L'anneau tourne encore. Même éteint, il tourne.", "ch12.etape"),
    ("eko_porte", [0, 58], 6, "kame", "La grande porte. Je l'ai passée une fois, porté sur les épaules de mon père.", FREE),
    ("eko_marche", [0, 16], 7, "sika", "Le marché sent la mangue et le cuivre chaud. Ça, au moins, personne n'a pu le confisquer.", FREE),
    ("eko_roues", [0, -18], 6, "kame", "Les roues montent le fleuve jusqu'au palais. Petit, je croyais qu'elles tournaient le monde.", FREE),
    ("eko_cour", [-8, -72], 5, "sika", "C'est ici que tu chantais faux.", FREE), ("eko_jardins", [50, -93], 5, "sika", "(La porte du fleuve. La dernière fois, il faisait nuit, et on courait.)", FREE),
    ("eko_port", [99, -84], 6, "kame", "La chaîne est baissée. Que les pirogues passent.", FREE), ("eko_faubourg", [-90, 83], 6, "sika", "Indigo, pourpre, or. Les couleurs du palais naissent hors de ses murs.", ""), ("eko_breche", [-34, 68], 6, "kame", "On rebâtira ce pan de mur. Ou on y mettra une porte.", FREE),
]
TOWN = "!ch14.etape=plaine & !ch14.etape=breche & !ch14.etape=porte & !ch14.etape=jonction & !ch14.etape=palais & !ch14.palais=aube"
PEOPLE = [
    ("ville_etal_a", "vendeuse", [-16.4, 6], 90, "parler", "mjs"), ("ville_etal_b", "marchand", [16.4, 6], -90, "parler", "mjs"), ("ville_etal_c", "saunier", [14.4, -3], -120, "parler", "mj"), ("ville_etal_d", "vendeuse", [-10.4, 22.4], 30, "parler", "mjs"), ("ville_client_a", "porteuse", [-12, 5], -90, "parler", "mj"), ("ville_client_b", "paysan", [11.6, 7], 90, "parler", "mjs"),
    ("ville_porteuse", "porteuse", [[0, 44, 3], [0, 26, 0], [-6, 12, 4], [0, -8, 0], [0, -20, 4], [0, -8, 0], [6, 12, 0], [0, 26, 0]], 1.0, "", "mjs"), ("ville_passant_a", "batelier", [[-8, 4, 3], [-34, 3, 0], [-56, -3, 5], [-34, 3, 0]], 1.1, "", "mjs"), ("ville_passant_b", "marchand", [[8, 4, 3], [38, 1, 0], [70, -12, 5], [38, 1, 0]], 1.1, "", "mjs"),
    ("ville_ancien", "ancien_kelenga", [-7, 0.4], 60, "parler", "mjsn"), ("ville_ancienne", "guerisseuse", [-4.6, -.6], -60, "parler", "js"), ("ville_forge", "forgeron", [44, 6], 200, "reparer", "mj"), ("ville_tisse", "tisserande", [-40, 8.4], 160, "tisser", "mjs"), ("ville_pile", "pileuse", [-60, 17], 200, "piler", "mjs"),
    ("teint_a", "tisserande", [-115, 77], 230, "tisser", "mjs"), ("teint_b", "pecheuse", [-104.6, 90], 150, "piler", "mj"), ("teint_c", "ma_ekobo", [-102, 74.4], 60, "piler", "mjs"),
    ("enfant_a", "enfant_place", [[-6, 12, 1.5], [6, 14, 0], [9, 2, 2], [0, -4, 0], [-8, 3, 1]], 2.1, "", "mjs"), ("enfant_b", "enfant_bleu", [[-7, 11, 1], [5, 13.4, 0], [9.6, 1, 2.4], [1, -5, 0], [-7, 2, 1]], 2.1, "", "mj"),
    ("garde_a", "lancier_casque", [-4.4, 52.4], 0, "veiller", "mjsn"), ("garde_b", "lancier_casque", [4.4, 52.4], 0, "veiller", "mjsn"), ("garde_c", "garde_essomba", [-5, -92], 0, "veiller", "mjsn"), ("garde_d", "garde_essomba", [5, -92], 0, "veiller", "mjsn"), ("garde_e", "lancier_tambour", [[86, -26, 8], [98, -14, 8]], .9, "veiller", "mjsn"),
    ("aube_a", "deserteur_a", [-7, 108], 180, "veiller", "jsn"), ("aube_b", "deserteur_b", [7, 108], 180, "veiller", "jsn"), ("aube_c", "eleve_ecole", [-10, 105], 180, "veiller", "jsn"), ("aube_d", "garde_terres", [10, 105], 180, "veiller", "jsn"), ("aube_e", "veilleuse", [-13, 110], 170, "veiller", "jsn"), ("aube_f", "deserteur_c", [13, 110], 190, "veiller", "jsn"),
]
HERDS = [{"id": "herons_port", "piece": "heron", "nombre": 4, "centre": [106, -52], "rayon": 5}]
SOUNDS = [("village_marche", [0, 7], "mjs"), ("village_pilon", [-60, 17], "mjs"), ("village_cristal", [0, -92], ""), ("village_cristal", [-17, -25], ""), ("village_cristal", [17, -25], "")]


def stealth():
    """Les toits (chapitre 12) et les jardins (chapitre 13), à leurs nouvelles places : mêmes rondes, déplacées d'un bloc."""
    out = []
    for name, dx, dz in (("toits_ekondo", TX, TZ), ("jardins_fleuve", JX, JZ)):
        old = {k: v for k, v in json.load(open(os.path.join(ROOT, f"data/recit/discretion/{name}.json"), encoding="utf-8")).items() if k != "_doc"}
        move = lambda p: [round(p[0] + dx, 1), round(p[1] + dz, 1)]
        for guard in old["gardes"]:
            guard["ronde"] = [move(p) for p in guard["ronde"]]
        for spot in old["cachettes"]:
            spot.update(position=move(spot["position"]), rayon=1.2)
        old["depart"] = move(old["depart"])
        old["sortie"].update(position=move(old["sortie"]["position"]), rayon=2.0)
        out.append(old)
    return out


if __name__ == "__main__":
    pose(capitale.PLACE, "recit_capitale", "chapitres 12 à 14", TRIGGERS, ACTORS, FIGHTS, LINES, PEOPLE, crowd=CROWD, sounds=SOUNDS, herds=HERDS,
         folk_if={"ville_": TOWN, "teint_": TOWN, "enfant": TOWN, "garde_": "ch12.etape & " + TOWN, "aube_": SIEGE})
    # Les mêmes corps restent au sol après leur scène, exclusivement en 3D.
    actors_file = "data/recit/declencheurs/capitale_region.json"
    with open(os.path.join(ROOT, actors_file)) as stream:
        actors_data = json.load(stream)
    for actor in actors_data["acteurs"]:
        if actor["id"].startswith("cher_"):
            who = actor["personnage"]
            actor["si_3d_apres"] = "recit.ch14_05_jonction & fin.issue=prix_fort & fin.etre_cher=" + who
            if who == "tidiane":
                aliases = ["tidiane", "tidiane_guerrier", "tidiane_eleve"]
                actor["si_3d"] = " | ".join(key + "=" + name for key in ["fin.etre_cher", "fin.etre_cher_blesse"] for name in aliases)
                actor["si_3d_apres"] = " | ".join("recit.ch14_05_jonction & fin.issue=prix_fort & fin.etre_cher=" + name for name in aliases)
        elif actor["id"] == "etonde_porte":
            actor["si_3d_apres"] = "recit.ch14_04_porte & ch14.etonde=tombee"
    write(actors_file, actors_data, 1)
    write("data/recit/discretion/capitale_region.json", {"_doc": "Écrit par tools/region/recit_capitale.py : les toits (chapitre 12) et les jardins (chapitre 13) dans la région, jamais actifs ensemble. Valeurs [D].", "passages": stealth()}, 1)
    AWAKE = "ch14.palais=aube | ch14.palais=epilogue | ch14.palais=fin | chapitre14.fini"
    write("data/regions/capitale_recit.json", {
        "_doc": "Ce que les chapitres 12 à 14 jouent dehors, dans la région ([RegionStory]), écrit par tools/region/recit_capitale.py ; mêmes champs que savanes_recit.json. La science des rois dort depuis la nuit du coup d'État (anneau, monolithes, palais à peine visibles) ; à l'aube, après le duel, elle se rallume depuis la cour. Valeurs [D].",
        "region": capitale.PLACE, "drapeau": "region.capitale",
        "arrivees": {F: [[[0, 17], [-99, 83]]], T: [[[0, 9], [TX, TZ + 9]]], "jardins_fleuve": [[[0, 8], [JX, JZ + 8]], [[0, -9.6], [JX, JZ - 9.6]]], S: [[[0, 20], [0, 113]]], B: [[[0, 12], [-42, 54], True]], P: [[[0, 9], [92, -11.6], True]],
                     "grande_cour": [[[0, 8], [0, -65], True], [[0, 4], [0, -72], True], [[0, 9], [0, -66], True], [[0, -9], [0, -90.4], True]]},
        "flammes": True, "energie": [{"si": AWAKE, "valeur": 1.0}, {"si": "ch12.etape | ch13.etape | ch14.etape", "valeur": .1}], "repos": {"ch14.etape": "plaine", "ch12.etape": "rallier"},
        "eveil": {"si": "ch14.palais=aube", "drapeau": "region.capitale.rallume", "centre": [0, -80], "rayon": 340, "duree": 18.0},
        "couches": [{"son": "region_village", "centre": [0, 7], "plein": 24, "rayon": 64}, {"son": "region_danger", "gardes": [12, 34]}, {"son": "region_reveil", "centre": [0, -84], "plein": 30, "rayon": 110, "si": AWAKE}],
        "pas": {"herbe": "pas_herbe", "chemin": "pas_terre", "roche": "pas_pierre", "champ": "pas_herbe", "lit": "pas_eau"},
        "ponts": [], "heures": {}}, 1)
