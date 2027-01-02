#!/usr/bin/env python3
"""Pose le chapitre 9 dans la région du Grand Fleuve ([recit_commun.py]) : python3 tools/region/recit_fleuve.py"""
import fleuve
from atelier import write
from recit_commun import AUTO, pose

HEART = {**AUTO, "rayon": 6.0}
TRIGGERS = {
    "piste": ("piste_limon", "arrivee", [0, 141], {}),
    "vers_itondo": ("piste_limon", "vers_itondo", [0, 50], {"rayon": 3.0}),
    "festin": ("itondo", "festin", [0, 15], HEART), "veillee": ("itondo", "veillee", [0, 15], HEART), "funerailles": ("itondo", "funerailles", [0, 15], HEART),
    "foyer": ("itondo", "foyer", [4.8, 11.4], {"rayon": 1.3}), "dormir": ("itondo", "dormir", [4.8, 11.4], {"rayon": 1.3}),
    "sahko": ("itondo", "sahko", [-5.0, 2.0], {}), "akwa": ("itondo", "akwa", [-5.6, 11.6], {}),
    "passeur": ("itondo", "passeur", [24.6, 17.0], {}), "fleuve": ("itondo", "fleuve", [25.0, -11.6], {}),
    "ekwalla": ("itondo", "ekwalla", [23.4, -6.4], {}), "etonde": ("itondo", "etonde", [-5.0, 2.0], {}),
    "mangrove": ("mangrove", "arrivee", [-45, 1.8], {**AUTO, "rayon": 5.0}),
    "akwa_racines": ("mangrove", "akwa", [-109, -9], {"rayon": 3.0}),
    "pirogue_royale": ("mangrove", "pirogue_royale", [-67.4, 35.6], {"rayon": 1.8}),
    "vers_iles": ("mangrove", "vers_iles", [-90, -34], {"rayon": 3.0}),
    "iles": ("iles_basses", "arrivee", [-88, -40], {**AUTO, "rayon": 5.0}),
    "fromager": ("iles_basses", "fromager", [-85.4, -62.6], {"rayon": 1.8}),
    "mere_akwa": ("iles_basses", "mere_akwa", [-69.4, -59.8], {"rayon": 1.8, "pnj": False}),
    "vers_gue": ("iles_basses", "vers_gue", [-42, -91], {"rayon": 3.0}),
    "gue": ("gue_hippopotames", "arrivee", [-37, -93.4], {**AUTO, "rayon": 4.0}),
    "silure": ("gue_hippopotames", "silure", [-19.6, -99.4], {"rayon": 1.6}),
    "epreuve": ("gue_hippopotames", "epreuve", [-9.6, -96.4], {"rayon": 2.4}),
    "gue_fini": ("gue_hippopotames", "vers_itondo", [6.6, -68], {"rayon": 3.0}),
    "embuscade": ("ile_paletuviers", "embuscade", [-101, 74], {**AUTO, "rayon": 6.0}),
    "aveu": ("salines", "aveu", [66, 29.6], {**AUTO, "rayon": 5.0}),
    "ndjock": ("salines", "ndjock", [83.6, 33.4], {}), "vannes": ("salines", "vannes", [99, 39.6], {}), "depart": ("salines", "depart", [84.4, 25.6], {}),
    "assaut": ("peage_pointe", "assaut", [86, 13], {**AUTO, "rayon": 4.0}), "marchands": ("peage_pointe", "marchands", [86, 13], {**AUTO, "rayon": 4.0}),
    "tour": ("peage_pointe", "tour", [101, -35], {"rayon": 3.0}), "yao": ("peage_pointe", "yao", [91, -41.4], {"rayon": 2.0}),
    "modou": ("tour_chaine", "modou", [110, -36.6], {**AUTO, "rayon": 5.0}),
    "digue": ("vannes", "arrivee", [107, 47.6], {**AUTO, "rayon": 5.0}), "glyphes": ("vannes", "glyphes", [102, 112.4], {"rayon": 3.0}),
}
ACTORS = {
    "etonde_aveu": ("salines", "etonde_aveu", [65, 26.8], 128.7, {}),
    "ndjock_aveu": ("salines", "ndjock_aveu", [66.4, 31], 52.6, {}),
    "pecheur_aveu": ("salines", "pecheur_aveu", [61, 26.8], -128.7, {}),
    "pecheur_assaut": ("peage_pointe", "pecheur_assaut", [88, 14.4], 121.6, {}),
}
SOIR, NUIT, SERMENT = "ch9.etape=soir", "ch9.etape=nuit", "ch9.etape=serment"
# Ces gens n'avaient pas de corps dans les petits lieux : on parlait à une place vide. Ils ont leur tenue ici.
CROWD = {
    "etonde_jour": ("etonde", "etonde", [-5.0, 0.6], -140, "ch9.etape=itondo | ch9.etape=soir | ch9.etape=nuit | ch9.etape=serment"),
    "villageois_a": ("villageois", "pecheur", [3.4, 17.0], 190, "ch9.etape=itondo"), "villageois_b": ("villageois", "pecheuse", [-3.2, 16.8], 160, "ch9.etape=itondo"),
    "sahko": ("sahko", "marchand", [-6.4, 2.6], -110, "ch9.etape=itondo | " + SOIR), "akwa_soir": ("akwa", "akwa", [-6.6, 12.6], -140, SOIR),
    "pa_eboa_soir": ("pa_eboa", "pa_eboa", [25.0, 18.6], 10, SOIR), "ekwalla_soir": ("ekwalla", "ekwalla", [23.0, 18.6], 40, SOIR),
    "pa_eboa_nuit": ("pa_eboa", "pa_eboa", [6.4, 12.6], 130, NUIT), "ekwalla_nuit": ("ekwalla", "ekwalla", [4.6, 8.4], 170, NUIT),
    "ekwalla_serment": ("ekwalla", "ekwalla", [23.4, -7.8], 0, SERMENT + " & !ch9.ekwalla_parle"),
    "akwa_racines": ("akwa", "akwa", [-111, -8.6], -80, "ch9.etape=mangrove & ch9.akwa_escorte & !recit.ch9_04_akwa"),
    "mere_akwa": ("mere_akwa", "pecheuse", [-68.2, -58.4], 130, "ch9.etape=iles"), "akwa_iles": ("akwa", "akwa", [-66.6, -59.6], 110, "ch9.etape=iles & combat.akwa"),
    "eboa_gue": ("pa_eboa", "pa_eboa", [-39.4, -90.4], 120, "ch9.etape=gue"), "ekwalla_ile": ("ekwalla", "ekwalla", [-98.6, 75.4], 100, "ch9.etape=embuscade"), "eboa_ile": ("pa_eboa", "pa_eboa", [-99.4, 76.4], 130, "ch9.etape=embuscade"),
    "ekwalla_sel": ("ekwalla", "ekwalla", [68.4, 27.4], 100, "ch9.etape=aveu"), "ndjock": ("ndjock", "ndjock", [84.6, 34.4], -140, "ch9.etape=salines"), "ekwalla_vannes": ("ekwalla", "ekwalla", [100.2, 38.6], -100, "ch9.etape=salines"),
    # L'embuscade : Modou et ses deux gardes ont un corps pendant la scène ; ils cèdent la place à leurs doubles de combat.
    "modou_ile": ("modou", "modou", [-105.2, 68.4], -140, "ch9.etape=embuscade", "ch9_08_embuscade"),
    "garde_a": ("garde_lance", "garde_essomba", [-106, 64], -160, "ch9.etape=embuscade", "ch9_08_embuscade"), "garde_b": ("garde_lance", "garde_essomba", [-109.8, 67.6], -120, "ch9.etape=embuscade", "ch9_08_embuscade"),
    "modou_tour": ("modou", "modou", [113.6, -37.6], 90, "ch9.etape=tour", "ch9_11_tour"),
    "yao_cour": ("yao", "yao", [91.8, -42.6], 180, "ch9.etape=peage"), "yao_tour": ("yao", "yao", [108.6, -42.2], 150, "ch9.etape=tour"),
}
NORTH, SOUTH, EAST, WEST = (0, 180), (180, 0), (90, 90), (-90, -90)
FIGHTS = {
    "crocos_berge": ("piste_limon", [18, 113], *NORTH), "moustiques": ("piste_limon", [-5, 85], *NORTH),
    "mangrove_1": ("mangrove", [-73, 9], *WEST), "mangrove_2": ("mangrove", [-95, -18], *NORTH), "racines": ("mangrove", [-114, -10], *WEST), "akwa": ("mangrove", [-114, -10], *WEST),
    "iles_berge": ("iles_basses", [-82, -51], *NORTH), "grand_crocodile": ("iles_basses", [-54, -81], *EAST),
    "hippos": ("gue_hippopotames", [-24, -98], *EAST, {"si": "ch9.etape=iles | ch9.etape=gue"}), "silure_fleuve": ("gue_hippopotames", [-24, -98], *EAST), "gue_epreuve": ("gue_hippopotames", [-3, -92], *EAST),
    "embuscade": ("ile_paletuviers", [-102, 70], *NORTH), "sel_ndjock": ("salines", [80, 34], *EAST),
    "ponton_1": ("peage_pointe", [87, 3], *NORTH, {"si": "fleuve.choix=briser_chaine & !ch9.etape=tour & !ch9.etape=serment"}), "ponton_2": ("peage_pointe", [90.6, -28], *NORTH), "cour_yao": ("peage_pointe", [91, -33], *NORTH), "modou_tour": ("tour_chaine", [111, -37], *EAST),
    "vannes_1": ("vannes", [117, 62], *SOUTH), "vannes_2": ("vannes", [121, 86], *SOUTH), "vannes": ("vannes", [100, 112], *WEST),
}
SLIDES = {"cour_yao": (-2.7, 0.0), "crocos_berge": (1.6, -0.6), "moustiques": (-1.8, 2.2), "mangrove_1": (1.0, -2.1), "mangrove_2": (-3.9, 0.1), "racines": (1.5, -2.1), "iles_berge": (-2.0, -1.3), "grand_crocodile": (1.2, 1.3), "hippos": (0.2, 1.7), "ponton_1": (-3.1, -0.3), "ponton_2": (-2.7, -0.1), "vannes_1": (2.5, -1.5), "vannes_2": (3.0, 0.5)}
LINES = [
    ("fle_vue", [16, 126], 6, "tidiane", "Des coques de pirogues sur les toits. Ils dorment sous leurs bateaux.", ""),
    ("fle_quai", [0, 36], 5, "nafi", "Le village flotte ! … Non. Il fait semblant.", ""),
    ("fle_coeur", [7, 1], 6, "abena", "L'eau monte toute seule et elle tient. Mon père n'aurait jamais cru ça.", ""),
    ("fle_perle", [-19, 11], 5, "kame", "La grande perle est pâle. On dirait qu'elle attend quelque chose.", "ch9.etape & !ch9.etape=serment"),
    ("fle_mangrove", [-64, 11], 6, "nafi", "Les arbres ont des jambes. Ne me dites pas qu'ils marchent la nuit.", ""),
    ("fle_vase", [-94, -11], 6, "tidiane", "Pose le pied où l'eau est claire. Là où elle dort, elle garde.", ""),
    ("fle_iles", [-64, -70], 7, "abena", "On ne construit rien ici. La crue reprend tout, tous les ans.", ""),
    ("fle_gue", [-30, -97], 5, "kame", "Le courant tire. Restez dans mes pas.", ""),
    ("fle_sel", [66, 30], 8, "nafi", "De la neige rose ! Tidiane, tu m'avais dit que la neige était blanche.", "!ch9.etape=aveu"),
    ("fle_ponton", [86, 14], 6, "tidiane", "Quarante pas de maillons en travers du fleuve. Chacun pèse un homme.", ""),
    ("fle_digue", [119, 74], 6, "abena", "Une main sur cette roue, et tout le pays en bas a de l'eau. Ou n'en a plus.", ""),
    ("fle_ile", [-96, 74], 7, "kame", "Personne ne vient ici. Pas une trace, pas un feu.", "!ch9.etape=embuscade"),
    ("fle_libre", [0, 30], 8, "nafi", "Regarde les perles, elles dansent ! La chaîne n'est plus là, et elles le savent.", "ch9.etape=serment"),
]
PEOPLE = [
    ("pecheuse_a", "pecheuse", [-18.4, 20.6], 20, "tisser", "mjs"), ("pecheur_a", "pecheur", [25.4, -11.8], 150, "tisser", "mj"), ("vendeuse_a", "vendeuse", [-24.0, 12.0], 30, "vendre", "mjs"), ("vendeuse_b", "pecheuse", [-19.0, 11.2], -20, "vendre", "mj"),
    ("pileuse", "pileuse", [-24.6, -4.0], 90, "piler", "mjs"), ("conteur", "ancien_kelenga", [6.6, 13.2], 230, "parler", "sn"), ("aine", "guerisseuse", [7.0, 9.8], 300, "parler", "mjs"),
    ("porteuse", "porteuse", [[0, 44, 4], [0, 30, 0], [-4, 14, 3], [-14, 14, 0], [-20, 14, 5], [-14, 14, 0], [-4, 14, 0], [0, 30, 0]], 1.0, "", "mjs"),
    ("passant", "pecheur", [[24, 10, 6], [15, 10.8, 0], [6, 1, 4], [0, -9, 0], [0, -20, 6], [0, -9, 0], [6, 1, 0], [15, 10.8, 0]], 1.1, "", "mjs"),
    ("enfant_a", "enfant_place", [[4, 14, 1.5], [-5, 12, 0], [-7, 5, 2], [-4, -1, 0], [5, 0, 1], [7, 7, 0]], 2.1, "", "mjs"), ("enfant_b", "enfant_bleu", [[5, 13, 1], [-4, 13, 0], [-6, 6, 2.4], [-3, 0, 0], [6, 1, 1], [8, 8, 0]], 2.1, "", "mj"),
    ("saunier_a", "saunier", [73.8, 36.2], 60, "reparer", "mj"), ("sauniere", "sauniere", [89.6, 45.0], 200, "piler", "mj"), ("saunier_b", "saunier", [[66, 32, 5], [78, 30, 0], [90, 36, 6], [78, 30, 0]], 1.0, "", "mjs"), ("sauniere_b", "sauniere", [98.6, 34.8], 130, "tisser", "js"),
    ("veilleur", "pecheur", [[1, 26, 8], [-1, 40, 8]], .9, "veiller", "sn"), ("garde_chaine_a", "lancier_casque", [[104, -33, 8], [96, -26, 8]], .9, "veiller", "mjsn"), ("garde_chaine_b", "lancier_bandeau", [84.6, -28.6], 30, "veiller", "mjsn"),
]
SOUNDS = [("village_marche", [-21, 14], "mj"), ("village_pilon", [-24, -4], "mjs"), ("village_cristal", [0, 6], ""), ("village_cristal", [111, -44], ""), ("village_pilon", [89, 45], "mj")]
TRUE = True

if __name__ == "__main__":
    pose(fleuve.PLACE, "recit_fleuve", "chapitre 9", TRIGGERS, ACTORS, FIGHTS, LINES, PEOPLE, crowd=CROWD, sounds=SOUNDS, slides=SLIDES, trial=("crocos_berge", "mangrove_1", "iles_berge"), folk_if={"garde_": "!ch9.etape=peage & !ch9.etape=tour & !ch9.etape=salle & !ch9.etape=serment & !chapitre9.fini"})
    write("data/regions/fleuve_recit.json", {
        "_doc": "Le chapitre 9 dans la région ([RegionStory]), écrit par tools/region/recit_fleuve.py ; mêmes champs que savanes_recit.json. Les perles d'eau pâlissent tant que la chaîne barre le fleuve ; elle tombe avec la fin du péage. Valeurs [D].",
        "region": fleuve.PLACE, "drapeau": "region.fleuve", "chapitre_max": 9,
        "arrivees": {"piste_limon": [[[0, 29.4], [0, 141]]], "itondo": [[[0, 19.4], [0, 18.6]]],
                     "mangrove": [[[0, 27], [-42, 0.6]]], "iles_basses": [[[0, 24.6], [-89, -38]]], "gue_hippopotames": [[[0, 25.6], [-39, -92.4]]],
                     "ile_paletuviers": [[[0, 22], [-97, 74], TRUE]], "salines": [[[0, 18.4], [63, 28.4]], [[0, -12], [96, 37.6], TRUE]],
                     "peage_pointe": [[[0, 26], [85.4, 16]]], "tour_chaine": [[[0, 9], [104, -35]]], "vannes": [[[0, 27], [105, 45.6]]]},
        "flammes": True, "energie": [{"si": "!ch9.etape", "valeur": 1.0}, {"si": "ch9.etape=serment | chapitre9.fini", "valeur": 1.0}, {"si": "ch9.etape", "valeur": .4}],
        "repos": {"ch9.etape": "piste"},
        "eveil": {"si": "ch9.etape=serment", "drapeau": "region.fleuve.rallume", "centre": [112, -66], "rayon": 320, "duree": 15.0},
        "eau": {"si": "ch9.etape=serment", "avant": [], "apres": [], "cede": "chaine", "duree": 6.0},
        "couches": [{"son": "region_village", "centre": [0, 6], "plein": 24, "rayon": 56}, {"son": "region_danger", "gardes": [12, 34]}, {"son": "region_reveil", "centre": [0, 6], "plein": 60, "rayon": 150, "si": "ch9.etape=serment"}],
        "pas": {"herbe": "pas_herbe", "chemin": "pas_terre", "roche": "pas_pierre", "champ": "pas_herbe", "lit": "pas_eau"},
        "ponts": [[-29, -41, 46, 47], [83, -22, 94, 13]], "heures": {}}, 1)
