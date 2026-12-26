#!/usr/bin/env python3
"""Pose les chapitres 11 et 12 (et les passages au camp des chapitres 13 et 14) dans la région du gué : python3 tools/region/recit_gue.py"""
import gue
from atelier import write
from recit_commun import AUTO, pose

E, O, G, C, C13, C14 = "rive_est", "rive_ouest", "gue_deux_rives", "camp_aube", "camp_aube.ch13", "camp_aube.ch14"
ENTRY = [92, -72]
TRIGGERS = {
    "message": (E, "arrivee", [121, 137], {}), "bascule": (E, "vers_gue", [45, 29], {**AUTO, "rayon": 5.0}), "rumeur": (O, "arrivee", [-119, -137], {}), "gue_porte": (O, "vers_gue", [-46, -16], {**AUTO, "rayon": 5.0}),
    "gue": (G, "arrivee", [-36, 8], {**AUTO, "rayon": 6.0}), "duel_kame": (G, "duel_kame", [8, 4.6], {}), "duel_sika": (G, "duel_sika", [-8, 4.6], {}), "kouassi": (G, "kouassi", [2, 4.6], {}), "nuit": (G, "nuit", [40, 21.6], {}), "vers_camp": (G, "vers_camp", [40, 25], {"rayon": 2.6}),
    "camp": (C, "arrivee", ENTRY, {}), "table_carte": (C, "table_carte", [92, -101.4], {"rayon": 2.4}), "bakary": (C, "bakary", ENTRY, {}), "mariam_ratee": (C, "mariam_ratee", ENTRY, {}), "fin": (C, "fin", [92, -82], {"rayon": 5.0}), "ch13": (C, "ch13", [92, -90], {"rayon": 4.0}),
    "freres": (C13, "freres", ENTRY, {}), "conseil_arrivee": (C14, "conseil_arrivee", ENTRY, {}), "conseil": (C14, "conseil", [77, -70.4], {"rayon": 3.0}),
}
ACTORS = {"messager_fin": (C, "messager_fin", [90.6, -84.4], -149.7, {}), "sekou_camp": (C13, "sekou", [90, -76.4], -155.6, {}), "ela_retour": (C13, "ela_retour", [88.4, -74.7], -126.9, {}), "boue_retour": (C13, "boue_retour", [95.4, -75.1], 132.4, {}), "koffi_camp": (C13, "koffi", [95.6, -80], 200, {}), "yao_camp": (C13, "yao", [88.4, -80.4], 160, {})}
DUEL_O, NUIT = "ch11.etape=duel_sika | ch11.etape=cle", "ch11.etape=nuit"
# Ces gens n'avaient pas de corps dans les petits lieux : on parlait à une place vide.
CROWD = {
    "ahou_conseil": ("ahou", "ahou", [94.6, -73.8], 110, "chapitre13.fini & !ch14.etape & unite.veilleuses", "ch14_01_conseil"),
    "bakary_camp": ("bakary", "bakary", [92.6, -81.0], 157, "ch12.mariam=faite", "ch12_bakary_camp"),
    "messager": ("messager", "messager", [119, 134.6], 30, "ch11.etape=rive_est & !recit.ch11_01_message"), "refugie": ("refugie", "berger_terres", [-117, -134.6], 210, "ch11.etape=rive_ouest & !recit.ch11_02_rumeur"),
    "sika_rive": ("sika", "alma_adulte", [-8, 4.6], 90, "ch11.etape=duel_kame"), "ndeye_rive": ("ndeye", "ndeye", [-11, 6.8], 90, "ch11.etape=duel_kame | " + DUEL_O), "kame_rive": ("kame", "kame_adulte", [8, 4.6], -90, DUEL_O), "tidiane_rive": ("tidiane", "tidiane_adulte", [11, 6.8], -90, DUEL_O),
    "kame_berge": ("kame", "kame_adulte", [25.6, 6.0], -90, "ch11.etape=gue"), "tidiane_berge": ("tidiane", "tidiane_adulte", [27.8, 7.7], -90, "ch11.etape=gue"),
    # Le cercle du feu et Alma face à Kouassi : des corps posés, car deux compagnons seulement suivent le héros.
    "alma_nuit": ("sika", "alma_adulte", [41.55, 25.75], -64, NUIT), "tidiane_nuit": ("tidiane", "tidiane_adulte", [38.3, 25.7], 68, NUIT), "ndeye_nuit": ("ndeye", "ndeye", [38.4, 24.2], 117, NUIT), "nafi_nuit": ("nafi", "nafi", [39.35, 26.85], 19, NUIT), "coumba_nuit": ("coumba", "coumba", [40.75, 26.9], -22, NUIT),
    "alma_gue": ("sika", "alma_adulte", [0.7, 6.2], 90, "ch11.etape=kouassi"),
    "kouassi": ("kouassi", "kouassi", [15, 4.6], -90, "ch11.etape=kouassi"), "lance_a": ("soldat_lance", "garde_essomba", [18, 6.4], -90, "ch11.etape=kouassi"), "lance_b": ("soldat_lance", "lancier_casque", [18, 2.6], -90, "ch11.etape=kouassi"),
}
NORTH, SOUTH, EAST, WEST = (0, 180), (180, 0), (90, 90), (-90, -90)
FIGHTS = {
    "eclaireurs_est": (E, [87, 95], *NORTH), "chacals_est": (E, [69, 65], *NORTH), "grenier_chacals": (E, [113, 87], *EAST), "eclaireurs_ouest": (O, [-86, -82], *SOUTH), "abri_chacals": (O, [-111, -70], *WEST),
    "jumeaux_kame": (G, [0, 4.6], *WEST), "jumeaux_sika": (G, [0, 4.6], *EAST), "kouassi": (G, [0, 4.6], *EAST),
}
SLIDES = {"eclaireurs_est": (.7, 1.4), "chacals_est": (-1.3, 1.2), "grenier_chacals": (-6, 4), "eclaireurs_ouest": (3, -.5), "abri_chacals": (5, -3.2)}
TWO = "alma.nommee"
LINES = [
    ("gue_piste", [104, 116], 6, "tidiane", "Un homme qui court pour de l'argent et qui n'a pas de poussière aux pieds. Garde ça en tête.", "ch11.etape=rive_est"),
    ("gue_anneau", [60, 56], 6, "nafi", "Ces deux cornes de pierre, là-bas… C'est une porte ?", "ch11.etape=rive_est"),
    ("gue_anneau_2", [52, 44], 5, "kame", "C'était un anneau. Mon père disait qu'il attend toujours son autre moitié.", "ch11.etape=rive_est"),
    ("gue_descente", [-104, -114], 6, "coumba", "L'orage tourne et ne tombe pas. Les bêtes n'aiment pas ça. Moi non plus.", "ch11.etape=rive_ouest"),
    ("gue_vue", [-70, -56], 6, "sika", "(L'autre moitié de l'anneau est restée en face. Comme la mienne.)", "ch11.etape=rive_ouest"),
    ("gue_arc", [-20, 5], 8, "sika", "Regarde. Il s'est refermé. Personne ne l'a touché.", TWO),
    ("gue_montee", [64, -32], 6, "kame", "Père chassait sur cette butte. On voit la capitale quand le ciel est propre.", TWO),
    ("gue_bac", [0, -99], 8, "tidiane", "Le vieux bac. Les planches tiennent parce qu'elles n'ont pas le choix.", ""),
    ("gue_tertre", [-74, 108], 6, "sika", "Des pierres de passeurs. Un nom par crue. La dernière n'est pas finie.", ""),
    ("gue_crete", [126, -30], 6, "kame", "D'ici, on les verra venir une journée avant.", TWO),
]
PEOPLE = [
    ("camp_cuisine", "pileuse", [86, -86.6], 230, "piler", "mjs"), ("camp_couture", "tisserande", [104.6, -99], -60, "tisser", "mjs"), ("camp_forge", "forgeron", [84.4, -106], 40, "reparer", "mj"), ("camp_ancien", "ancien_kelenga", [80, -86], 100, "parler", "mjsn"), ("camp_ancienne", "guerisseuse", [80.6, -91], 60, "parler", "js"),
    ("camp_recrue_a", "eleve_ecole", [104, -88], 90, "veiller", "mj"), ("camp_recrue_b", "jeune_kelenga", [102, -85], 60, "veiller", "mj"), ("camp_garde_a", "deserteur_a", [88.6, -68], 10, "veiller", "mjsn"), ("camp_garde_b", "deserteur_b", [95.4, -68], -10, "veiller", "mjsn"),
    ("camp_porteuse", "porteuse", [[104, -72, 4], [92, -78, 0], [84, -84, 3], [86, -98, 4], [84, -84, 0], [92, -78, 0]], 1.0, "", "mjs"), ("camp_marche", "batelier", [[78, -74, 5], [90, -78, 0], [106, -90, 4], [101, -104, 5], [106, -90, 0], [90, -78, 0]], 1.1, "", "mjs"),
    ("enfant_a", "enfant_place", [[86, -78, 1.5], [98, -80, 0], [100, -90, 2], [96, -97, 0], [87, -92, 1]], 2.1, "", "mjs"), ("enfant_b", "enfant_bleu", [[85, -79, 1], [97, -81, 0], [101, -91, 2.4], [97, -98, 0], [86, -93, 1]], 2.1, "", "mj"),
    ("camp_guet", "deserteur_c", [[127, -44, 8], [130, -38, 8]], .9, "veiller", "mjsn"),
]
HERDS = [{"id": "herons_nord", "piece": "heron", "nombre": 4, "centre": [-30, -70], "rayon": 6}, {"id": "herons_sud", "piece": "heron", "nombre": 4, "centre": [30, 74], "rayon": 6}]
SOUNDS = [("village_pilon", [86, -86], "mjs"), ("village_marche", [96, -84], "mj"), ("village_cristal", [31, 0], ""), ("village_cristal", [-31, 0], "")]
CAMP = "ch12.etape | !ch11.etape"

if __name__ == "__main__":
    pose(gue.PLACE, "recit_gue", "chapitres 11 et 12", TRIGGERS, ACTORS, FIGHTS, LINES, PEOPLE, crowd=CROWD, sounds=SOUNDS, herds=HERDS, slides=SLIDES, folk_if={"camp_": CAMP, "enfant": CAMP})
    ON = TWO + " | !ch11.etape"
    write("data/regions/gue_recit.json", {
        "_doc": "Les chapitres 11 et 12, et les passages au camp des chapitres 13 et 14, dans la région ([RegionStory]), écrit par tools/region/recit_gue.py ; mêmes champs que savanes_recit.json. L'anneau royal dort, brisé, une moitié sur chaque rive ; quand la clé est entière, l'arc d'aube le referme au-dessus du gué. Valeurs [D].",
        "region": gue.PLACE, "drapeau": "region.gue",
        "arrivees": {E: [[[0, 29.4], [121, 137]], [[.2, -26.6], [44, 26]]], O: [[[0, 31], [-119, -137], True], [[0, -29], [-42, -6]]],
                     G: [[[0, -24], [-42, -6]], [[0, 6], [8, 4.6], True], [[0, -6], [-8, 4.6], True], [[0, 3], [2, 4.6], True], [[-4.2, 15.6], [40, 21.6]], [[0, 24.6], [38, 12]]], C: [[[0, 12], ENTRY], [[0, 9.5], ENTRY]]},
        "flammes": True, "energie": [{"si": ON, "valeur": 1.0}, {"si": "ch11.etape", "valeur": .2}], "repos": {"ch11.etape": "rive_est"},
        "eveil": {"si": TWO, "drapeau": "region.gue.rallume", "centre": [0, 4], "rayon": 320, "duree": 14.0},
        "eau": {"si": ON, "avant": [], "apres": [], "vient": "arc_aube", "duree": 5.0},
        "couches": [{"son": "region_village", "centre": gue.decor.CAMP, "plein": 20, "rayon": 52}, {"son": "region_danger", "gardes": [12, 34]}, {"son": "region_reveil", "centre": [0, 4], "plein": 30, "rayon": 110, "si": ON}],
        "pas": {"herbe": "pas_herbe", "chemin": "pas_terre", "roche": "pas_pierre", "champ": "pas_herbe", "lit": "pas_eau"},
        "ponts": [[-40, -102, 40, -97]], "heures": {}}, 1)
