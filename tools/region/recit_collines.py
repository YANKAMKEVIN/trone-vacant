#!/usr/bin/env python3
"""Pose le chapitre 7 dans la région des Collines de fer ([recit_commun.py]) : python3 tools/region/recit_collines.py"""
import collines
from atelier import write
from recit_commun import AUTO, pose

def moved(at, dx, dz):
    """Le milieu d'un groupe n'est pas le centre de son terrain : on glisse celui-ci pour que le groupe barre le chemin."""
    return [round(at[0] + dx, 1), round(at[1] + dz, 1)]


PIT = lambda t: [round(v, 1) for v in collines.at_pit(t)[:2]]
CX, CZ = collines.CX, collines.CZ
MOUTH = [CX, round(collines.MINE[1] + 2.6, 1)]
TRIGGERS = {
    "piste": ("piste_scories", "arrivee", [0, 141], {}),
    "sombe": ("sombe", "arrivee", [0, 37], {**AUTO, "rayon": 4.0}),
    "abena": ("sombe", "abena", [12, 11], {**AUTO, "rayon": 5.0}),
    "forge": ("sombe", "forge", [0, -8], {**AUTO, "rayon": 6.0}),
    "reserve": ("sombe", "reserve", [-16.5, -4.5], {}),
    "mineuse": ("sombe", "mineuse", [14.6, 3.0], {}),
    "doyen": ("sombe", "doyen", [-4.4, -8.4], {}),
    "depart": ("sombe", "depart", [4.4, -8.4], {}),
    "serment": ("sombe", "serment", [3, 9], {**AUTO, "rayon": 6.0}),
    "forge_commune": ("sombe", "forge_commune", [0, -11.4], {}),
    "mines": ("mines_pente", "arrivee", [62, 2], {**AUTO, "rayon": 5.0}),
    "eboulement": ("mines_pente", "eboulement", [CX - 6.5, CZ + 5.5], {}),
    "mine_profonde": ("mines_pente", "vers_mine_profonde", MOUTH, {"rayon": 1.1}),
    "crete": ("crete_paratonnerres", "arrivee", [-40, 3.4], {**AUTO, "rayon": 4.0}),
    "sommet": ("crete_paratonnerres", "sommet", [-117, -13], {"rayon": 3.0}),
    "herbe": ("crete_paratonnerres", "herbe", [-67.4, -25.4], {"rayon": 1.6}),
    "minerai": ("crete_paratonnerres", "minerai", [-90, -38.6], {"rayon": 1.6}),
    "fourneau": ("grand_fourneau", "arrivee", [0, -75], {**AUTO, "rayon": 3.6}),
    "grande_porte": ("grand_fourneau", "grande_porte", [0, -100.6], {"rayon": 1.2}),
    "galerie": ("grand_fourneau", "galerie", [-9.6, -99.4], {}),
    "registre": ("grand_fourneau", "registre", [-10.6, -91], {}),
    "plaque": ("grand_fourneau", "plaque", [-5, -90], {}),
}
OWN = [  # la cage du chevalement : le fond de la fosse et le bord, sans remonter toute la spirale
    {"id": "cage_fond", "position": [CX + 2.5, CZ + 8.2], "rayon": 1.2, "verbe": "MONTER", "recit": "ch7_cage_fond", "si": "combat.lezards_1 | !ch7.etape"},
    {"id": "cage_bord", "position": [61.4, 17.2], "rayon": 1.2, "verbe": "DESCENDRE", "recit": "ch7_cage_bord", "si": "combat.lezards_1 | !ch7.etape"},
]
ACTORS = {
    "tchakounte": ("sombe", "tchakounte", [-3.4, -11.4], 20, {}),
    "abena_forge": ("sombe", "abena_forge", [14.6, 12.4], -110, {}),
    "abena_place": ("sombe", "abena_place", [3.4, -11.4], -20, {}),
    "kalla": ("sombe", "kalla", [6.0, -9.6], -50, {}),
    "kalla_mines": ("mines_pente", "kalla", [66.4, 4.6], -120, {}),
    "abena_crete": ("crete_paratonnerres", "abena", [-43.6, 6.6], -48, {}),  # tournée vers qui monte la rejoindre
}
CROWD = {
    # L'intendant garde en récit le corps qu'il a au combat du Colosse (`combattants.json`).
    "bile": ("bile", "garde_essomba", [-2.6, 28.6], 10, "ch7.etape=descente"),
    "apprenti": ("apprenti", "mineur", [-4.6, 27.6], 60, "ch7.etape=descente"),
    "apprenti_soir": ("apprenti", "mineur", [14.0, 10.0], -100, "ch7.etape=soir"),
    "apprenti_forge": ("apprenti", "mineur", [1.4, -9.6], 160, "ch7.etape=forge"),
    "garde_bile": ("garde_lance", "lancier_casque", [-0.2, 27.4], -10, "ch7.etape=descente"),
    "doyen_place": ("tchakounte", "tchakounte", [4.4, 27.0], -40, "ch7.etape=descente"),
    "doyen_nuit": ("tchakounte", "tchakounte", [-4.4, -9.8], 0, "ch7.etape=nuit"),
    "abena_nuit": ("abena", "abena", [4.4, -9.8], 0, "ch7.etape=nuit"),
    "mineuse_nuit": ("mineuse", "mineuse", [15.8, 2.2], -60, "ch7.etape=nuit"),
    "serment_doyen": ("tchakounte", "tchakounte", [-1.0, 5.8], 20, "ch7.etape=serment"),
    "serment_abena": ("abena", "abena", [2.8, 5.0], 0, "ch7.etape=serment"),
    "serment_kalla": ("kalla", "kalla", [5.2, 6.4], -50, "ch7.etape=serment"),
    "serment_apprenti": ("apprenti", "mineur", [-3.2, 7.2], 70, "ch7.etape=serment"),
}
WEST, EAST, NORTH = (-90, -90), (90, 90), (0, 180)
FIGHTS = {
    "hyenes_1": ("piste_scories", [28, 116], *NORTH), "hyenes_2": ("piste_scories", [-21.4, 87], *NORTH),
    "gardes_mines": ("mines_pente", moved(PIT(.2), 0, 1.4), 60, 120), "lezards_1": ("mines_pente", moved(PIT(.52), 2, 0), 170, 10), "lezards_2": ("mines_pente", moved(PIT(.8), 2, -1.8), -100, -80), "mineurs": ("mines_pente", [CX, CZ + 1], -90, -90),
    "crete_1": ("crete_paratonnerres", [-73.4, -15], *NORTH), "crete_2": ("crete_paratonnerres", [-94, -35], *WEST), "crete_retour": ("crete_paratonnerres", [-117, -13], 90, 90),
    "convoi": ("grand_fourneau", [0, -82], *NORTH), "assaut_1": ("grand_fourneau", [0, -82], *NORTH), "assaut_2": ("grand_fourneau", [0, -82], *NORTH), "garnison": ("grand_fourneau", [0, -92], *NORTH),
}
LINES = [
    ("fer_vue", [16, 128], 6, "tidiane", "Regarde là-bas, la crête. La foudre y marche toute seule, d'une aiguille à l'autre.", ""),
    ("fer_scories", [-12, 99], 6, "nafi", "Tout ce noir, c'est ce que le fer laisse derrière lui. Des collines entières.", ""),
    ("fer_porte", [1, 50], 5, "tidiane", "Ils frappent, et personne ne chante. Une ville de forgerons qui se tait.", "ch7.etape & !ch7.gibet=decroche"),
    ("fer_coulee", [18, -20], 6, "nafi", "La fonte descend jusqu'ici. Et tout ce qu'ils en font repart en lances.", "ch7.etape & !ch7.gibet=decroche"),
    ("fer_wagon", [58, 6], 5, "nafi", "Le wagon ne touche pas son rail ! Tidiane, il ne le touche pas !", ""),
    ("fer_fosse", PIT(.35), 6, "kame", "Un gradin par génération. On marche sur les années des autres.", ""),
    ("fer_aimant", [-60, 4], 6, "tidiane", "Ma lance tire vers cette pierre. Elle tire, je te dis.", ""),
    ("fer_cretes", [-106, -25], 6, "abena", "Six aiguilles. Mon père disait : une par roi qui a su écouter l'orage.", "ch7.etape"),
    ("fer_cables", [-84, -84], 7, "nafi", "Ça bourdonne dans mes dents, ces câbles.", ""),
    ("fer_aiguiseurs", [-70, 71], 7, "tidiane", "Des pierres creusées par les lames. Combien d'hommes ont affûté ici ?", ""),
    ("fer_pont", [22, -62], 5, "kame", "Le feu passe dessous. Ne t'arrête pas au milieu, Nafi.", ""),
    ("fer_cour", [-1, -52], 7, "tidiane", "Le Grand Fourneau. On dirait qu'il respire.", ""),
    ("fer_rallume", [2, 24], 8, "kame", "Écoute. Ils chantent en frappant. Ils chantent tous.", "ch7.gibet=decroche"),
]
PEOPLE = [
    ("forgeron_a", "forgeron", [-20.4, 6.0], 20, "reparer", "mjs"), ("forgeron_b", "forgeronne", [15.8, -14.8], 200, "reparer", "mj"), ("forgeron_c", "forgeron", [-19.0, 25.6], 150, "reparer", "js"),
    ("tresseuse", "mineuse", [-10.8, 16.6], 40, "tisser", "mj"), ("vendeuse", "forgeronne", [20.6, 8.6], 200, "vendre", "mjs"),
    ("porteur", "porteuse", [[10, 33, 4], [8, 20, 0], [-6, 12, 3], [-18, -2, 0], [-14, -14, 5], [-18, -2, 0], [-6, 12, 0], [8, 20, 0]], 1.0, "", "mjs"),
    ("ouvrier", "mineur", [[34, 3, 6], [22, 1, 0], [10, -6, 4], [0, -11, 6], [10, -6, 0], [22, 1, 0]], 1.05, "", "mjs"),
    ("ancien", "ancien_kelenga", [10.8, 7.4], 230, "parler", "mjs"), ("ancienne", "guerisseuse", [8.4, 10.6], 160, "parler", "js"),
    ("enfant_a", "enfant_place", [[-8, 18, 1.5], [-13, 8, 0], [-10, -2, 2], [-2, 14, 0], [6, 17, 1], [0, 21, 0]], 2.1, "", "mjs"),
    ("enfant_b", "enfant_bleu", [[-7, 19, 1], [-12, 9, 0], [-9, -1, 2.4], [-1, 15, 0], [7, 18, 1], [1, 22, 0]], 2.1, "", "mj"),
    ("garde_sud", "lancier_casque", [[4.4, 38, 9], [-4.4, 38, 9]], .9, "veiller", "mjsn"), ("garde_nord", "lancier_bandeau", [[4.4, -24.5, 8], [-4.4, -24.5, 8]], .9, "veiller", "mjsn"),
    ("garde_gibet", "lancier_veteran", [4.2, 4.6], 0, "veiller", "mjsn"),
    ("mineur_a", "mineur", [66.5, -3.4], 210, "reparer", "mjs"), ("mineur_b", "mineur", [[58, 9, 5], [60, 1, 0], [66, -9, 6], [60, 1, 0]], .95, "", "mjs"), ("mineuse_bord", "mineuse", [57.4, 11.0], 70, "piler", "mj"),
    ("veilleur", "forgeron", [[2, 20, 7], [-8, 4, 5], [2, -8, 7], [10, 6, 4]], .9, "veiller", "n"),
]
SOUNDS = [("village_pilon", [-20, 6], "mjs"), ("village_pilon", [15, -14], "mj"), ("village_marche", [20, 8], "mj"), ("village_cristal", [-117, -13], ""), ("village_cristal", [CX, CZ - 9], "")]


def scene(name, line, place, choice, at):
    end = [{"aller": "fin"}, {"etiquette": "fin"}]
    write(f"data/recit/scenes/{name}.json", {"_doc": "Région : la cage du chevalement relie le fond de la fosse et le bord ([D]).", "lieu": collines.PLACE, "une_fois": False, "id": name, "etapes": [
        {"dit": "kame", "texte": line}, {"choix": [{"texte": choice, "aller": "va"}, {"texte": "Rester ici", "aller": "fin"}]}, {"etiquette": "va"},
        {"lieu": collines.PLACE, "position": at, "orientation": 0.0, "sur_place": True}, *end]}, 2)


if __name__ == "__main__":
    pose(collines.PLACE, "recit_collines", "chapitre 7", TRIGGERS, ACTORS, FIGHTS, LINES, PEOPLE, OWN, CROWD, SOUNDS, ("hyenes_1", "gardes_mines", "crete_1"),
         folk_if={"garde_": "!chapitre7.fini & !ch7.gibet=decroche"})
    scene("ch7_cage_fond", "(Le câble vibre. Là-haut, la grande roue attend.)", collines.PLACE, "Remonter au bord", [60, 5])
    scene("ch7_cage_bord", "(Vingt mètres de noir sous la cage.)", collines.PLACE, "Descendre au fond", [CX + 1, CZ + 5])
    write("data/regions/collines_recit.json", {
        "_doc": "Le chapitre 7 dans la région ([RegionStory]), écrit par tools/region/recit_collines.py ; mêmes champs que savanes_recit.json. La foudre captive (turquoise) dort tant que le gibet est debout ; les forges, elles, ne s'éteignent jamais. eau.cede : le gibet tombe. Valeurs [D].",
        "region": collines.PLACE, "drapeau": "region.collines", "chapitre_max": 7,
        "arrivees": {"piste_scories": [[[0, 31], [0, 141]], [[0, -28.5], [0, 48]]],
                     "sombe": [[[6, 4.6], [12, 10]], [[0, -6], [0, -6], True], [[2.5, 4], [3, 10]], [[0, 17], [0, 36]], [[-17, -3], [-32, 2]], [[17, -3], [32, 2]], [[0, -17], [0, -25]]],
                     "mines_pente": [[[0, -29.5], [59, 3]], [[0, 29.5], [CX, CZ - 3]]],
                     "crete_paratonnerres": [[[29.5, 0], [-38, 3]]],
                     "grand_fourneau": [[[0, 13.5], [0, -73]], [[-8.6, -9], [-9.6, -97]], [[0, -9.6], [0, -98]]]},
        "flammes": True, "energie": [{"si": "!ch7.etape", "valeur": 1.0}, {"si": "ch7.gibet=decroche | chapitre7.fini", "valeur": 1.0}, {"si": "ch7.etape", "valeur": .22}],
        "repos": {"ch7.etape": "piste"},
        "eveil": {"si": "ch7.gibet=decroche", "drapeau": "region.collines.rallume", "centre": [0, 3], "rayon": 300, "duree": 14.0},
        "eau": {"si": "ch7.gibet=decroche", "avant": [], "apres": [], "cede": "gibet", "duree": 6.0},
        "couches": [{"son": "region_village", "centre": [0, 4], "plein": 24, "rayon": 56}, {"son": "region_danger", "gardes": [12, 34]}, {"son": "region_reveil", "centre": [0, 4], "plein": 60, "rayon": 150, "si": "ch7.gibet=decroche"}],
        "pas": {"herbe": "pas_terre", "chemin": "pas_terre", "roche": "pas_pierre", "champ": "pas_terre", "lit": "pas_pierre"},
        "ponts": [[collines.PONT[0] - 8, collines.PONT[1] - 1.6, collines.PONT[0] + 8, collines.PONT[1] + 1.6]], "heures": {"mine_profonde": "jour", "coeur_fourneau": "nuit"}}, 1)
