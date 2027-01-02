#!/usr/bin/env python3
"""Pose le chapitre 8 dans la région de la Forêt des Racines, sans dupliquer une scène : déclencheurs, personnages, combats, habitants.

    python3 tools/region/recit_foret.py

Même méthode que [recit_savanes.py] : les entrées des dix petits lieux, à leurs nouvelles places ; les portes à écran noir disparaissent."""
import json

import recit_savanes as outil

AUTO = {"arrivee": None, "auto": True}
# id : (lieu d'origine, id d'origine, position, changements)
TRIGGERS = {
    "lisiere": ("lisiere", "arrivee", [0, 141], {}),
    "ekok": ("ekok", "arrivee", [0, 38], {**AUTO, "rayon": 3.4}),
    "conseil": ("ekok", "conseil", [2, 9], {**AUTO, "rayon": 6.0}),
    "nuit": ("ekok", "nuit", [1, 10], {}),
    "serment": ("ekok", "serment", [1, 9], {}),
    "ma_ekobo": ("ekok", "ma_ekobo", [9.4, -14.4], {}),
    "enfant": ("ekok", "enfant", [-6.6, 10.6], {}),
    "enfant_nuit": ("ekok", "enfant_nuit", [-6.6, 10.6], {}),
    "foyer": ("ekok", "foyer", [6, 5], {}),
    "gue": ("ekok", "gue", [-33.5, 44.6], {"rayon": .9}),
    "jarres": ("ekok", "jarres", [-19.4, 1.2], {}),
    "femme_grenier": ("ekok", "femme_grenier", [16.6, -5.4], {}),
    "yande": ("couvert", "yande", [58, 5], {"rayon": 3.2}),
    "nid": ("couvert", "nid", [45, -42], {"rayon": 2.4}),
    "camp": ("camp_rebelle", "arrivee", [108, -22], {**AUTO, "rayon": 4.0}),
    "blesses": ("camp_rebelle", "blesses", [112.6, -22.6], {}),
    "kassoum": ("camp_rebelle", "kassoum", [117.5, -30.5], {}),
    "guerisseuse": ("camp_rebelle", "guerisseuse", [110.6, -28.6], {}),
    "guet": ("camp_rebelle", "guet", [122.6, -30.2], {}),
    "fromager": ("vieux_fromager", "arrivee", [96, 56], {**AUTO, "rayon": 4.0}),
    "arche": ("vieux_fromager", "arche", [101, 74.6], {}),
    "gardien": ("vieux_fromager", "gardien", [95.4, 66.6], {}),
    "autel": ("vieux_fromager", "autel", [92.4, 77.6], {}),
    "ravin": ("ravin_rouge", "arrivee", [-52, -1.6], {**AUTO, "rayon": 4.0}),
    "fond": ("ravin_rouge", "fond", [-117, -28.6], {"rayon": 4.0}),
    "barrage": ("ravin_rouge", "barrage", [-130.8, -22], {"rayon": 1.0}),
    "bord": ("ravin_rouge", "bord", [-46.4, -5.4], {"rayon": .9}),
    "ecorces": ("ravin_rouge", "ecorces", [-71.4, 9.4], {"rayon": .9}),
    "montee": ("montee", "arrivee", [1.4, -36], {**AUTO, "rayon": 4.0}),
    "bois": ("bois_sacre", "arrivee", [-50.5, -109.6], {**AUTO, "rayon": 4.5}),
    "reddition": ("clairiere_armes", "arrivee", [52, -110.6], {**AUTO, "rayon": 5.0}),
    "brulee": ("lisiere_brulee", "arrivee", [-82, 113], {}),
}
OWN = [
    {"id": "matin", "position": [-3, 9], "rayon": 16.0, "auto": True, "recit": "ch8_region_matin", "si": "ch8.etape=couvert & !recit.ch8_region_matin"},
    {"id": "matin_camp", "position": [114, -28], "rayon": 16.0, "auto": True, "recit": "ch8_region_camp", "si": "ch8.etape=fromager & !recit.ch8_region_camp"},
    {"id": "aube", "position": [1, 10], "rayon": 16.0, "auto": True, "recit": "ch8_region_aube", "si": "ch8.etape=ravin & !recit.ch8_region_aube"},
    # Racines-chemins : ouvertes quand Sika a passé l'arche du vieux fromager.
    *[{"id": f"chemin_{n}", "position": at, "rayon": 1.0, "verbe": "PASSER", "recit": f"ch8_arche_{n}", "si": "recit.ch8_06_lien"}
      for n, at in (("ekok", [-19.2, -28.6]), ("fromager", [101, 74.6]), ("sommet", [2, -107.6]), ("ravin", [-118, -39.6]))],
]
ACTORS = {
    "ma_ekobo": ("ekok", "ma_ekobo", [9.4, -14.4], -40, {"corps": "ma_ekobo"}),
    "bakary": ("ekok", "bakary", [-3.2, 30.4], 20, {}),
    "zoa": ("ekok", "zoa", [-1.2, 29.4], 5, {"corps": "capitaine_essomba", "si": "ch8.etape=lisiere"}),
    "enfant": ("ekok", "enfant", [-6.6, 10.6], -58, {"corps": "enfant_bleu"}),
    "yande": ("ekok", "yande", [5.0, 9.0], -100, {"corps": "yande"}),
    "femme_grenier": ("ekok", "femme_grenier", [16.6, -5.4], -60, {"corps": "pileuse"}),
    "kassoum": ("camp_rebelle", "kassoum", [117.5, -30.5], 132, {"corps": "kassoum"}),  # face à l'entrée du camp
    "guerisseuse": ("camp_rebelle", "guerisseuse", [110.6, -28.6], 30, {"corps": "guerisseuse"}),
    "gardien": ("vieux_fromager", "gardien", [95.4, 66.6], 60, {"corps": "ancien_ekok"}),
    "bakary_brulee": ("lisiere_brulee", "bakary", [-82, 103], 0, {}),
}
CROWD = {
    "rencontre_yande": ("yande", "yande", [60, 7], -110, "ch8.etape=couvert", "ch8_04_yande"),
    "brulee_yande": ("yande", "yande", [-79, 109], -100, "ch8.etape=bakary", "ch8_12_bakary"),
    "ekok_lance_a": ("soldat_lance", "lancier_bandeau", [-6.4, 28.0], 40, "ch8.etape=lisiere", ""),
    "ekok_lance_b": ("soldat_lance", "lancier_casque", [3.6, 28.8], -30, "ch8.etape=lisiere", ""),
    "mere": ("mere_ekok", "guerisseuse", [-7.8, 11.6], -50, "ch8.pas>=3 & !ch8.pas>=5", ""),
    "conseil_zoa": ("zoa", "capitaine_essomba", [-1.8, 4.2], 160, "ch8.etape=conseil", ""),
    "conseil_ekobo": ("ma_ekobo", "ma_ekobo", [4.4, 3.6], -150, "ch8.etape=conseil", ""),
    "conseil_ancien": ("ancien", "ancien_ekok", [-4.2, 6.2], 110, "ch8.etape=conseil", ""),
    "conseil_kassoum": ("kassoum", "kassoum", [6.4, 8.6], -90, "ch8.etape=conseil", ""),
    "serment_ekobo": ("ma_ekobo", "ma_ekobo", [2.4, 4.6], 170, "ch8.etape=serment", ""),
    "serment_yande": ("yande", "yande", [4.8, 6.8], -110, "ch8.etape=serment", ""),
    # Au camp, Yandé répond à Kassoum de près : un corps posé le temps de la scène (seuls deux compagnons suivent).
    "camp_yande": ("yande", "yande", [115.13, -28.57], 51, "ch8.etape=camp", "ch8_05_camp"),
    # Le messager du fleuve parle à Kassoum ; filmer Sika à sa place perd le sujet de la rumeur.
    "camp_piroguier": ("piroguier", "batelier", [115.9, -28.9], -45, "ch8.etape=camp", "ch8_05_blesses"),
    "serment_ancien": ("ancien", "ancien_ekok", [-2.4, 5.4], 130, "ch8.etape=serment", ""),
    # Le sommet : Zoa attend sur son terrain de combat ; Bakary n'entre qu'une fois Zoa vaincu.
    "bois_zoa": ("zoa", "capitaine_essomba", [-55.6, -110.6], -101, "ch8.etape=montee & ch8.choix=bois", ""),
    "bois_bakary": ("bakary", "bakary", [-56.4, -100.6], -20, "ch8.etape=montee & ch8.choix=bois & acte.foret_racines.zoa_vaincu", ""),
    # Ses hommes entrent derrière lui et saisissent le capitaine : l'arrestation se voit.
    "clairiere_homme_a": ("soldat_lance", "garde_essomba", [53.4, -101.4], 170, "ch8.etape=montee & ch8.choix=paix & acte.foret_racines.zoa_vaincu", ""),
    "clairiere_homme_b": ("soldat_lance", "garde_essomba", [55.8, -101.0], 170, "ch8.etape=montee & ch8.choix=paix & acte.foret_racines.zoa_vaincu", ""),
    "bois_homme_a": ("soldat_lance", "garde_essomba", [-57.6, -99.6], 170, "ch8.etape=montee & ch8.choix=bois & acte.foret_racines.zoa_vaincu", ""),
    "bois_homme_b": ("soldat_lance", "garde_essomba", [-55.4, -99.2], 170, "ch8.etape=montee & ch8.choix=bois & acte.foret_racines.zoa_vaincu", ""),
    "clairiere_zoa": ("zoa", "capitaine_essomba", [57.4, -112.2], 101, "ch8.etape=montee & ch8.choix=paix", ""),
    "clairiere_kassoum": ("kassoum", "kassoum", [50.4, -107.2], -54, "ch8.etape=montee & ch8.choix=paix", ""),
    "clairiere_bakary": ("bakary", "bakary", [54.6, -102.4], -13, "ch8.etape=montee & ch8.choix=paix & acte.foret_racines.zoa_vaincu", ""),
    "camp_blesse": ("jeune_rebelle", "jeune_ekok", [113.8, -21.6], -120, "ch8.pas>=5 & !ch8.pas>=8", ""),
}
FIGHTS = {  # lieu d'origine, centre, orientation, regard
    "singes": ("lisiere", [19, 106], 0, 180), "fourmis": ("lisiere", [-11, 72], 0, 180),
    "yande": ("couvert", [62, 7], 90, 90), "traqueurs": ("couvert", [91, -6.6], 90, 90), "serpents": ("couvert", [87.4, 39], 180, 0), "calao": ("couvert", [44, -40], 0, 180),
    "couleuvre": ("vieux_fromager", [102, 67], 180, 0),
    "poste": ("ravin_rouge", [-86, -2.8], -90, -90), "barrage": ("ravin_rouge", [-122, -33], -90, 90), "betes_nuit": ("ravin_rouge", [-86, -1], 0, 180),
    "torches_bas": ("montee", [-8.4, -56], 0, 180), "archers_haut": ("montee", [3.4, -88], 0, 180), "archers_bas": ("montee", [-8.4, -56], 0, 180), "torches_haut": ("montee", [3.4, -88], 0, 180),
    "zoa": ("bois_sacre", [-56, -111], -90, -90), "zoa_leurre": ("bois_sacre", [-56, -111], -90, -90),
    "bakary": ("lisiere_brulee", [-82, 104], 0, 180),
}
LINES = [
    ("for_entree", [6, 128], 6, "coumba", "Trois étages de feuilles. Le ciel, ici, il faut le mériter.", ""),
    ("for_descente", [4, 88], 6, "ndeye", "Ces lampes sont vivantes. La tige boit la terre, et la calebasse éclaire.", ""),
    ("for_seve", [5, 24], 6, "sika", "La sève brille à peine. Comme si l'arbre retenait son souffle.", "ch8.etape & !ch8.source=liberee"),
    ("for_passerelle", [26, 3], 6, "coumba", "Ils marchent là-haut comme nous en bas. Je vais avoir le vertige pour eux.", ""),
    ("for_fourche", [72, 24], 6, "ndeye", "Écoute. Plus un oiseau, d'un seul coup.", "ch8.etape=fromager"),
    ("for_ravin", [-68, 4], 6, "coumba", "La terre saigne. C'est de la rouille, mais tout de même.", ""),
    ("for_lit", [-100, -13], 6, "ndeye", "Un lit de rivière, et pas une goutte. Quelqu'un a fait ça.", "!ch8.source=liberee"),
    ("for_boucle", [-116, -80], 7, "sika", "D'ici, on entend la forêt entière respirer.", ""),
    ("for_sommet", [2, -100], 5, "ndeye", "À gauche, le bois sacré. À droite, la clairière. Personne ne monte ici par hasard.", ""),
    ("for_pont", [-46, 115], 5, "coumba", "Un pont qui pousse tout seul. Chez nous, on aurait mis dix ans.", ""),
    ("for_reddition", [94, -82], 7, "ndeye", "Un sentier de rebelles. Yandé l'aurait pris les yeux fermés.", ""),
    ("for_eau", [-28, 40], 7, "sika", "L'eau est revenue au gué. On l'entend jusqu'aux cases.", "ch8.source=liberee"),
]
PEOPLE = [
    ("pileuse_a", "pileuse", [-19.6, 13.6], 90, "piler", "mjs"), ("pileuse_b", "tisserande", [-18.0, 13.6], 270, "piler", "mjs"),
    ("tresseuse", "guerisseuse", [19.4, 14.6], 200, "tisser", "mjs"), ("tresseur", "jeune_ekok", [21.0, 13.4], 230, "tisser", "mj"),
    ("porteuse", "porteuse", [[-33, 40, 5], [-22, 30, 0], [-10, 20, 0], [-9, 8, 4], [-10, 20, 0], [-22, 30, 0]], 1.0, "", "mjs"),
    ("ancien", "ancien_ekok", [8.0, 6.6], 220, "parler", "mjs"), ("jeune", "jeune_ekok", [6.6, 7.6], 160, "parler", "js"),
    ("enfant_a", "enfant_place", [[-10, 4, 1.5], [-9, -7, 0], [-3, -13, 2], [6, -10, 0], [11, 0, 1], [6, 11, 0], [-3, 12, 0]], 2.1, "", "mjs"),
    ("enfant_b", "enfant_bleu", [[-9, 5, 1], [-8, -8, 0], [-2, -14, 2.4], [7, -9, 0], [10, 1, 1], [5, 10, 0], [-4, 11, 0]], 2.1, "", "mj"),
    ("greniere", "vendeuse", [18.6, 18.8], 210, "vendre", "mj"), ("reparateur", "jeune_ekok", [-21.6, -6.2], 80, "reparer", "js"),
    ("puiseur", "jeune_ekok", [-31.0, 42.6], 220, "puiser", "mj"), ("marcheuse", "tisserande", [[30, 3, 5], [16, 5, 0], [9, 12, 3], [2, 24, 0], [0, 36, 5], [2, 24, 0], [9, 12, 0], [16, 5, 0]], 1.1, "", "mjs"),
    ("veilleur_sud", "jeune_ekok", [[3.4, 39, 9], [-3.8, 39, 9]], .9, "veiller", "sn"), ("veilleur_nord", "jeune_ekok", [[4, -29, 9], [-3, -29, 9]], .9, "veiller", "n"),
    ("conteuse", "guerisseuse", [8.6, 3.4], 270, "parler", "n"),
    ("rebelle_a", "jeune_ekok", [120.4, -22.0], 200, "veiller", "mjsn"), ("rebelle_b", "tisserande", [115.4, -34.4], 20, "reparer", "mjs"),
    ("rebelle_c", "jeune_ekok", [[104, -17, 8], [109, -13, 0], [112, -18, 6], [109, -13, 0]], .9, "veiller", "mjsn"),
]
MOMENTS = {"m": "matin", "j": "jour", "s": "soir", "n": "nuit"}


def main():
    load, write = outil.load, outil.write
    places = {t[0] for t in TRIGGERS.values()}
    old = {p: load(f"data/recit/declencheurs/{p}.json") for p in places}
    find = lambda place, kind, name: next(e for e in old[place][kind] if e["id"] == name)
    triggers = [{**outil.merged(find(p, "declencheurs", n), at, ch), "id": key} for key, (p, n, at, ch) in TRIGGERS.items()] + OWN
    actors = [{**outil.merged(find(p, "acteurs", n), at, ch), "id": key, "orientation_deg": turn} for key, (p, n, at, turn, ch) in ACTORS.items()]
    actors += [{"id": k, "personnage": who, "corps": body, "position": at, "orientation_deg": turn, "si": si, **({"pendant": scene} if scene else {})} for k, (who, body, at, turn, si, scene) in CROWD.items()]
    # L'indice décrit des hommes qui surveillent le village, pas la forêt.
    actors += [{"id": f"garde_eau_{i}", "personnage": "soldat_lance", "corps": body,
                "position": at, "orientation_deg": yaw, "arme": "lance", "geste": "garder_reserve", "geste_pendant_dialogue": True,
                "si": "ch8.pas>=3 & !ch8.pas>=10 & !ch8.source=liberee"}
               for i, body, at, yaw in [(1, "lancier_bandeau", [-19.8, -1.7], -110),
                                        (2, "lancier_casque", [-19.8, 4.1], -75)]]
    lines = [{k: v for k, v in (("id", i), ("position", at), ("rayon", r), ("dit", who), ("texte", text), ("si", si)) if v != ""} for i, at, r, who, text, si in LINES]
    write("data/recit/declencheurs/foret_region.json",
          "Écrit par tools/region/recit_foret.py : le chapitre 8 posé dans la région, d'après les dix lieux d'origine. en_marchant : répliques de route [D].",
          {"declencheurs": triggers, "acteurs": actors, "en_marchant": lines})
    fights, at_glade = [], load("data/battle/placements/clairiere_armes.json")["rencontres"]
    for key, (place, centre, yaw, look) in FIGHTS.items():
        entry = next(e for e in load(f"data/battle/placements/{place}.json")["rencontres"] if e["id"] == key)
        fights.append({**entry, "regard_deg": float(look), "terrain": {**entry["terrain"], "centre": [float(c) for c in centre], "yaw_deg": float(yaw)}})
    # Zoa attend au bois ou à la clairière : même nom de groupe dans la scène, la condition choisit la place.
    for entry in [f for f in fights if f["id"] in ("zoa", "zoa_leurre")]:
        entry["si"] = "ch8.choix=bois"
        glade = next(e for e in at_glade if e["id"] == entry["id"])
        fights.append({**glade, "si": "ch8.choix=paix", "regard_deg": 90.0, "terrain": {**glade["terrain"], "centre": [60.0, -113.0], "yaw_deg": 90.0}})
    for key, name in (("reg_singes", "singes"), ("reg_traqueurs", "traqueurs"), ("reg_poste", "poste")):
        fights.append({**next(f for f in fights if f["id"] == name), "id": key, "si": "!ch8.etape"})
    write("data/battle/placements/foret_region.json",
          "Écrit par tools/region/recit_foret.py : combats du chapitre 8 sur les paliers de la région ; reg_* : départ d'essai hors de l'histoire. Valeurs [D].", {"rencontres": fights})
    folk = []
    for name, body, at, turn, act, when in PEOPLE:
        moving = isinstance(at[0], list)
        folk.append({"id": name, "corps": body, **({"trajet": at, "allure": turn} if moving else {"position": at, "orientation_deg": turn}), **({"geste": act} if act else {}),
                     **({"suit": True, "poli": False} if name.startswith("enfant") else {}), "moments": [MOMENTS[c] for c in when], **({"si": "ch8.pas>=5 | !ch8.etape"} if name.startswith("rebelle") else {})})
    day = ["matin", "jour", "soir"]
    write("data/monde/habitants/foret_region.json", "Écrit par tools/region/recit_foret.py : la vie d'Ekok et du camp ([VillageLife]). Valeurs [D].",
          {"habitants": folk, "troupeaux": [], "voiliers": [], "sons": [{"son": "village_pilon", "position": [-18.8, 13.6], "moments": day}, {"son": "village_marche", "position": [19, 17], "moments": ["matin", "jour"]},
                                                                      {"son": "village_cristal", "position": [0, -2]}, {"son": "village_cristal", "position": [101, 77]}]})
    print(len(triggers), "déclencheurs,", len(actors), "acteurs,", len(fights), "combats,", len(folk), "habitants")


if __name__ == "__main__":
    main()
