#!/usr/bin/env python3
"""Pose les chapitres 1 et 2 dans la région des Monts Voilés ([recit_commun.py]) : python3 tools/region/recit_monts.py"""
import monts
from atelier import write
from recit_commun import AUTO, pose

S, R, C, K, F, H, G, P = "sentier_brumes", "ecole_monts", "cour_armes", "cercle_rois", "foret_brumes", "cretes", "forge_sommet", "passe_basse"
HEART = {**AUTO, "rayon": 6.0}
NEAR = {"rayon": 1.6}
TRIGGERS = {
    "montee": (S, "montee", [0, 141], {}), "porte_ecole": (S, "porte_ecole", [0, 46], {"rayon": 3.0}), "retour": (S, "retour", [0, 141], {}), "porte_ecole_ch2": (S, "porte_ecole_ch2", [0, 46], {"rayon": 3.0}),
    **{n: (R, n, [0, 21], HEART) for n in ("berger", "aveu", "marchand", "ramata", "ngando", "veille", "depart")},
    "saut": (R, "saut", [27, -15.4], {**AUTO, "rayon": 4.0}), "sentier_foret": (R, "sentier_foret", [-22, 16.6], {"rayon": 3.0}), "porte_refuge": (R, "porte_refuge", [-15.4, 4], {"rayon": 1.5}),
    "ela_veille": (R, "ela_veille", [9, 13], NEAR), "tidiane_1": (R, "tidiane_1", [-9, 14], {**NEAR, "orientation_deg": -90}), "tidiane_2": (R, "tidiane_2", [-9, 14], {**NEAR, "orientation_deg": -90}), "tidiane_3": (R, "tidiane_3", [-9, 14], {**NEAR, "orientation_deg": -90}), "sekou_veille": (R, "sekou_veille", [-3.6, 3.6], NEAR),
    "lecons": (C, "lecons", [35.6, 12.6], {**AUTO, "rayon": 5.0}), "maitrise": (C, "maitrise", [35.6, 12.6], {**AUTO, "rayon": 5.0}),
    "cercle": (K, "arrivee", [0, -51.4], {**AUTO, "rayon": 5.0}), "veine": (K, "veine", [0, -62], NEAR), "inscription": (K, "inscription", [4.8, -69], NEAR), "commandement": (K, "commandement", [0, -51.4], {**AUTO, "rayon": 5.0}),
    "foret": (F, "foret", [-36, 19.6], {**AUTO, "rayon": 5.0}), "retour_foret": (F, "retour", [-111.8, 3], {"rayon": 3.0}), "epreuve": (F, "epreuve", [-36, 19.6], {**AUTO, "rayon": 5.0}), "clairiere": (F, "clairiere", [-103, 27.4], {"rayon": 3.0}),
    "cretes": (H, "cretes", [55, 2.6], {**AUTO, "rayon": 5.0}), "sommet": (H, "sommet", [84.6, -104.6], {"rayon": 3.0}),
    "forge": (G, "forge", [-79.2, -77.6], {**AUTO, "rayon": 1.8}), "charbon_1": (G, "charbon_1", [-105.8, -93.8], NEAR), "charbon_2": (G, "charbon_2", [-56.4, -104], NEAR), "charbon_3": (G, "charbon_3", [-51.2, -34], NEAR), "ngando_feu": (G, "ngando", [-79, -77.6], {"rayon": 2.0}),
    "passe": (P, "passe", [57, 25.6], {**AUTO, "rayon": 5.0}), "arene": (P, "arene", [105.6, 104], {"rayon": 3.0}), "fin": (P, "fin", [108, 131], {**AUTO, "rayon": 5.0}),
}
ACTORS = {
    "sekou_ecole": (R, "sekou_ecole", [-3, 13], 160, {}), "berger": (R, "berger", [2, 14], 170, {}), "marchand": (R, "marchand", [3, 16], 190, {}), "sekou_soir": (R, "sekou_soir", [-3, 17], 160, {}), "tidiane_soir": (R, "tidiane_soir", [2.4, 20], 200, {}),
    "sekou_falaise": (R, "sekou_falaise", [31.4, -18.4], -40, {}), "ramata_ecole": (R, "ramata_ecole", [3.4, 16], 190, {}), "ngando_ecole": (R, "ngando_ecole", [3.4, 16], 190, {}), "ela_aidee": (R, "ela_aidee", [9.6, 11.8], 190, {}), "boue_veille": (R, "boue_veille", [11, 12.6], 200, {}),
    "tidiane_veille": (R, "tidiane_veille", [-9, 14], -90, {}), "sekou_depart": (R, "sekou_depart", [-3, 14], 160, {}), "ela_depart": (R, "ela_depart", [3, 13.4], 190, {}), "boue_depart": (R, "boue_depart", [4.6, 14.4], 200, {}), "ngando_depart": (R, "ngando_depart", [1, 12.6], 180, {}),
    "tidiane_depart": (R, "tidiane_depart", [-17, 20], -120, {}), "sekou_cour": (C, "sekou_cour", [38.6, 15.4], 60, {}), "tidiane_cour": (C, "tidiane_cour", [43, 12.6], -90, {}), "sekou_ch2": (C, "sekou_ch2", [38.6, 15.4], 60, {}),
    "sekou_cercle": (K, "sekou_ch2", [-4, -56.6], -140, {}), "ela_cercle": (K, "ela_ch2", [3.4, -56.4], 200, {}), "boue_cercle": (K, "boue_ch2", [4.8, -57.4], 200, {}), "tidiane_cercle": (K, "tidiane_ch2", [0, -66], 180, {}),
    "tidiane_foret": (F, "tidiane_foret", [-34, 17.4], -90, {}), "ramata_cretes": (H, "ramata", [88, -111.4], 160, {}), "ngando_forge": (G, "ngando_forge", [-80.4, -76.4], -45, {"corps": "ngando"}),
    "tchami": (P, "tchami", [109.6, 121], 0, {}), "sekou_passe": (P, "sekou_passe", [105.4, 129], 40, {}),
}
for name in ("ngando_ecole", "ngando_depart"):
    ACTORS[name][4]["corps"] = "ngando"
NORTH, SOUTH, EAST, WEST = (0, 180), (180, 0), (90, 90), (-90, -90)
FIGHTS = {
    "poteau": (C, [43, 11], *EAST), "tidiane_1": (C, [43, 11], *EAST), "tidiane_2": (C, [43, 11], *EAST), "maitrise": (C, [43, 11], *EAST), "apprentis": (R, [0, 17], *NORTH), "exercice": (K, [0, -61], *NORTH),
    "eclaireurs_1": (F, [-64, 30], *WEST), "eclaireurs_2": (F, [-93, 38], *WEST), "eclaireurs_3": (F, [-112, -5], *NORTH), "leopard": (F, [-108, 18], *WEST), "chasse": (F, [-93, 35.8], *WEST),
    "aigles_1": (H, [71, -11.4], *EAST), "aigles_2": (H, [75, -84], *NORTH), "ramata": (H, [87, -108], *NORTH), "sangliers_1": (G, [-97, -87], *WEST), "sangliers_2": (G, [-63, -97], *EAST), "feu": (G, [-78, -74], *NORTH),
    "chasseurs_1_engages": (P, [86, 66], *SOUTH), "chasseurs_1_abri": (P, [86, 66], *SOUTH), "chasseurs_2_engages": (P, [98, 91], *SOUTH), "chasseurs_2_abri": (P, [98, 91], *SOUTH), "tchami_engages": (P, [109, 116], *SOUTH), "tchami_abri": (P, [109, 116], *SOUTH),
}
SLIDES = {"eclaireurs_1": (-.8, -1.2), "aigles_1": (1.4, 1.3), "aigles_2": (-1.9, 1.3), "sangliers_1": (1.1, -1.7), "chasseurs_1_engages": (2.4, -.4), "chasseurs_1_abri": (2.4, -.4), "chasseurs_2_engages": (1.7, -1.3), "chasseurs_2_abri": (1.7, -1.3), "sanglier": (-3.0, -1.2)}
# Deux groupes de loups portent le même nom dans deux lieux : la forêt au chapitre 1, le sentier au chapitre 2.
TWINS = {"loups": ("ch1.etape=epreuve", (S, [14, 104], *NORTH, "ch2.etape=retour"))}
FIGHTS["loups"] = (F, [-93, 35.8], *WEST)
FIGHTS["sanglier"] = (S, [-10, 81], *NORTH)
YOUNG, GROWN = "!chapitre1.fini", "chapitre1.fini"
LINES = [
    ("mon_steles", [22, 113], 6, "kame", "(Des pierres debout. Un trait bleu dort au milieu. Il n'a plus la force d'avoir peur.)", "ch1.etape=montee"),
    ("mon_nuages", [-11, 88], 5, "kame", "(Il n'y a plus rien, en bas. Rien que du blanc. Peut-être que le monde s'est arrêté là.)", "ch1.etape=montee"),
    ("mon_retour", [24, 113], 6, "kame", "Sept ans que je monte ce chemin. Mes jambes le connaissent mieux que moi.", "ch2.etape=retour"),
    ("mon_foret", [-52, 28], 5, "tidiane", "Si Sékou l'apprend, je dirai que tu m'as assommé. Avec ton balai.", "ch1.etape=foret"),
    ("mon_foret_nuit", [-52, 28], 5, "kame", "(La torche siffle. Autour, la forêt retient son souffle.)", "ch1.etape=epreuve"),
    ("mon_cercle", [3, -38], 5, "kame", "Le vent ne passe pas, ici. Il attend.", ""),
    ("mon_pont", [78, -33], 4, "kame", "Quarante planches, d'après Sékou. J'en compte trente-huit.", GROWN),
    ("mon_cretes", [80, -96], 5, "kame", "Tout le royaume est sous ces nuages. Et eux, ils sont quelque part dessous.", GROWN),
    ("mon_forge", [-30, -43], 5, "kame", "Pas de fumée au sommet. Ngando n'a rien allumé depuis mon premier hiver.", "ch2.etape=forge"),
    ("mon_passe", [76, 47], 5, "tidiane", "Les murs se resserrent. À leur place, c'est là que je nous attendrais.", "ch2.etape=passe"),
    ("mon_anneau", [28, -16], 5, "kame", "Sékou dit que ces anneaux poussaient les nuages, autrefois. Maintenant, ils les regardent passer.", GROWN),
    ("mon_lisiere", [-62, 85], 6, "kame", "Un anneau de plus, tout seul dans les arbres. Qui gardait-il ?", ""),
]
PEOPLE = [
    ("eleve_a", "eleve_ecole", [47, 8.6], 130, "veiller", "mj"), ("eleve_b", "eleve_ecole", [38.6, 17], 60, "veiller", "mj"), ("cuisiniere", "pileuse", [12.6, 25], 230, "piler", "mjs"), ("tisserande", "tisserande", [-13.4, 26.4], 130, "tisser", "mj"),
    ("ancien", "ancien_kelenga", [-22, 6.8], 60, "parler", "mjs"), ("ancienne", "guerisseuse", [-21.8, 9.6], 110, "parler", "js"), ("veilleur", "eleve_ecole", [[1, 38, 8], [-1, 48, 8]], .9, "veiller", "sn"),
    ("porteuse", "porteuse", [[0, 38, 3], [0, 26, 0], [9, 21, 4], [15, 9, 4], [9, 21, 0], [0, 26, 0]], 1.0, "", "mjs"), ("eleve_c", "jeune_kelenga", [[-16, 20, 4], [-6, 24, 0], [6, 24, 3], [12, 12, 4], [0, 8, 2]], 1.2, "", "mj"),
    ("enfant_a", "enfant_place", [[5, 26, 1.5], [-5, 25, 0], [-9, 18, 2], [-5, 10, 0], [5, 10, 1], [9, 18, 0]], 2.1, "", "mjs"), ("enfant_b", "enfant_bleu", [[6, 25, 1], [-4, 26, 0], [-9, 19, 2.4], [-4, 9, 0], [6, 11, 1], [9, 19, 0]], 2.1, "", "mj"),
]
SOUNDS = [("village_pilon", [12, 25], "mjs"), ("village_marche", [0, 20], "mj"), ("village_cristal", [0, -62], ""), ("village_cristal", [36, -21], ""), ("village_cristal", [88, -114], "")]
ON = "ch1.veine | chapitre1.fini"

if __name__ == "__main__":
    pose(monts.PLACE, "recit_monts", "chapitres 1 et 2", TRIGGERS, ACTORS, FIGHTS, LINES, PEOPLE, sounds=SOUNDS, slides=SLIDES, twins=TWINS, trial=("sanglier", "aigles_1", "sangliers_1"), trial_if="chapitre2.fini & !ch2.etape")
    write("data/regions/monts_recit.json", {
        "_doc": "Les chapitres 1 et 2 dans la région ([RegionStory]), écrit par tools/region/recit_monts.py ; mêmes champs que savanes_recit.json. Les stèles dorment jusqu'à ce que Kamé balaie le Cercle des Rois : la veine se réveille et le souffle gagne les Monts. Valeurs [D].",
        "region": monts.PLACE, "drapeau": "region.monts", "chapitre_max": 2,
        "arrivees": {S: [[[0, 27], [0, 141], True]], R: [[[0, 8], [0, 22]], [[0, 10], [0, 22]], [[0, 11.5], [0, 22]], [[-6.5, -4], [-13, 6.2]], [[6, -4], [25, 13.6]], [[0, -11], [26, -15]]], C: [[[0, 7], [35, 13]]], K: [[[0, 6], [0, -51.4]]],
                     F: [[[0, 22], [-36, 19.6]]], H: [[[0, 28], [54, 3.4]]], G: [[[0, 28], [-59.4, -57.6]]], P: [[[0, -28], [56.4, 25.2]], [[0, 26], [108, 131], True]]},
        "flammes": True, "energie": [{"si": "deblocage.feu | chapitre2.fini", "valeur": 1.0}, {"si": ON, "valeur": .75}, {"si": "!ch1.etape", "valeur": 1.0}, {"si": "ch1.etape", "valeur": .22}],
        "repos": {"ch1.etape": "montee", "ch2.etape": "retour"},
        "eveil": {"si": "ch1.veine", "drapeau": "region.monts.rallume", "centre": [0, -62], "rayon": 320, "duree": 14.0},
        "couches": [{"son": "region_village", "centre": [0, 16], "plein": 24, "rayon": 56}, {"son": "region_danger", "gardes": [12, 34]}, {"son": "region_reveil", "centre": [0, -62], "plein": 30, "rayon": 120, "si": ON}],
        "pas": {"herbe": "pas_herbe", "chemin": "pas_terre", "roche": "pas_pierre", "champ": "pas_herbe", "lit": "pas_pierre"},
        "ponts": [[76.6, -60, 79.4, -36], [22, -81.4, 46, -78.6]], "heures": {}}, 1)
