#!/usr/bin/env python3
"""Pose le chapitre 5 dans la région des Hautes Savanes, sans dupliquer une scène.

    python3 tools/region/recit_savanes.py

Lit les déclencheurs, acteurs et combats des six petits lieux d'origine et les replace sur le terrain :
écrit data/recit/declencheurs/savanes_region.json et data/battle/placements/savanes_region.json. Seules
changent les places, et les conditions qui imposaient un ordre entre l'est (le camp) et l'ouest (le vent)."""
import json
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../..")
OPEN = "ch5.pas>=4 & !chapitre5.fini"  # après le feu de Pa Tiémoko : l'est et l'ouest sont ouverts

# id d'origine : (lieu, position, changements). Absent d'ici : la porte à écran noir disparaît.
TRIGGERS = {
    "col": ("col_des_vents", "arrivee", [0, 141], {}),
    "convoi": ("kelenga", "arrivee", [0, 39], {"arrivee": None, "auto": True, "rayon": 3.2}),
    "conseil": ("kelenga", "conseil", [2, 7.5], {"arrivee": None, "auto": True, "rayon": 6.0}),
    "nuit": ("kelenga", "nuit", [2, 7.5], {}),
    "serment": ("kelenga", "serment", [2, 7.5], {}),
    "assiatou": ("kelenga", "assiatou", [11.0, -6.4], {}),
    "assiatou_fort": ("kelenga", "assiatou_fort", [11.0, -6.4], {}),
    "assiatou_promesse": ("kelenga", "assiatou_promesse", [11.0, -6.4], {}),
    "koffi": ("kelenga", "koffi", [-4.6, 9.8], {}),
    "tiemoko": ("kelenga", "tiemoko", [8.4, 3.4], {}),
    "foyer": ("kelenga", "foyer", [6.2, 3.4], {}),
    "fronde_seuil": ("kelenga", "fronde_seuil", [12.6, -11.0], {}),
    "enfant": ("kelenga", "enfant", [-3.0, -11.0], {}),
    "kadi": ("kelenga", "kadi", [-21.4, 12.4], {}),
    "kadi_retour": ("kelenga", "kadi_retour", [-21.4, 12.4], {}),
    "puits": ("kelenga", "puits", [-7.0, 7.4], {}),
    "puits_retour": ("kelenga", "puits_retour", [-7.0, 7.4], {}),
    "lamine": ("kelenga", "lamine", [3.6, 13.4], {}),
    "nafi": ("piste_termitieres", "nafi", [104.6, 10.4], {}),
    "nafi_tour": ("piste_termitieres", "nafi_tour", [104.6, 10.4], {}),
    "traces": ("piste_termitieres", "traces", [117.4, -16.0], {}),
    "fronde_gue": ("piste_termitieres", "fronde_gue", [109.6, -34.0], {}),
    "taniere": ("piste_termitieres", "taniere", [75, 34], {"rayon": 4.0}),
    "camp": ("camp_deserteurs", "arrivee", [105.4, -45.6], {"arrivee": None, "auto": True, "rayon": 4.5}),
    "falaises": ("falaises_vent", "arrivee", [-79.5, 23.5], {"arrivee": None, "auto": True, "rayon": 5.0, "si": OPEN}),
    "inscription": ("falaises_vent", "inscription", [-101.6, 6.4], {"si": OPEN}),
    "lance_brisee": ("falaises_vent", "lance_brisee", [-93.6, -4.4], {"si": OPEN}),
    "cristal": ("falaises_vent", "cristal", [-118.6, -39.0], {}),
    "epreuve": ("falaises_vent", "epreuve", [-130.8, -13.0], {"rayon": 3.0, "si": OPEN + " & secret.savanes_inscription"}),
    "abords": ("abords_grenier", "arrivee", [0, -82], {"arrivee": None, "auto": True, "rayon": 5.0}),
    "grande_porte": ("abords_grenier", "grande_porte", [0, -101.4], {"si": "ch5.pas>=9 & !chapitre5.fini"}),
    "caves": ("abords_grenier", "caves", [-31.4, -112], {}),
}
ACTORS = {
    "assiatou": ("kelenga", "assiatou", [11.0, -6.4], 115, {"si": "ch5.pas>=2 & !ch5.etape=conseil & !ch5.etape=serment", "geste": "veiller"}),
    "koffi": ("kelenga", "koffi", [-4.6, 9.8], -90, {"si": "!ch5.etape=conseil & !ch5.etape=serment & !ch5.etape=nuit"}),
    "tiemoko": ("kelenga", "tiemoko", [8.4, 3.4], 180, {"si": "ch5.pas>=3 & !recit.ch5_03_feu"}),
    "enfant": ("kelenga", "enfant", [-3.0, -11.0], 0, {}),
    "kadi": ("kelenga", "kadi", [-21.4, 12.4], -60, {"si": "!ch5.etape=conseil"}),
    "femme_puits": ("kelenga", "femme_puits", [-7.0, 7.4], 60, {}),
    "lamine": ("kelenga", "lamine", [3.6, 13.4], 180, {}),
    "nafi": ("piste_termitieres", "nafi", [104.6, 10.4], 60, {}),
    "tiemoko_falaises": ("falaises_vent", "tiemoko", [-82.0, 25.6], -50, {"si": OPEN + " & recit.ch5_03_feu & !secret.savanes_inscription & !recit.ch5_06_epreuve"}),
}
# Combat : lieu d'origine, centre, orientation, regard, changements.
FIGHTS = {
    "hyenes_col": ("col_des_vents", [27, 82], 0, 150, {}),
    "abri_hyenes": ("col_des_vents", [-74, 90], 0, 120, {}),
    "hyenes_piste": ("piste_termitieres", [117, -25], 0, 180, {}),
    "tour_de_guet": ("piste_termitieres", [99, 4], 0, 180, {}),
    "la_borgne": ("piste_termitieres", [75, 40], 0, 0, {}),
    "camp": ("camp_deserteurs", [100, -52], 0, 180, {}),
    "champ_lance": ("falaises_vent", [-97, 4], 90, 90, {"si": OPEN + " & !recit.ch5_06_epreuve"}),
    "falaises": ("falaises_vent", [-131, -12], 90, 180, {}),
    "abords": ("abords_grenier", [0, -93], 0, 180, {}),
}
# Une phrase tous les 30 à 40 secondes de route : on regarde, on ne donne pas d'ordre.
LINES = [
    ("reg_col", [-4, 128], 5, "tidiane", "Regarde-moi ça. Tout le pays, d'un seul coup d'œil.", ""),
    ("reg_belvedere", [-31, 111], 5, "kame", "Le grand bâtiment, tout au nord. C'est là que part leur mil.", ""),
    ("reg_mil", [6, 58], 6, "ela", "Le mil est haut. Et pourtant, ils ont faim.", "!chapitre5.fini"),
    ("reg_deux_routes", [-10, -1], 6, "kame", "Les pillards à l'est. Les falaises à l'ouest. Je peux commencer par l'une ou l'autre.", "ch5.pas>=4 & !recit.ch5_05_camp & !recit.ch5_06_epreuve"),
    ("reg_puits_rendu", [-8, 12], 4, "ela", "Écoute la pompe. Ce cristal-là ne partira pas au Grenier.", "quete.puits=finie & !chapitre5.fini"),
    ("reg_vent_appris", [-80, 18], 5, "kame", "Même en courant, je sens où la rafale va me porter.", "deblocage.vent & !chapitre5.fini"),
    ("reg_village_libere", [3, 12], 5, "tidiane", "Les mêmes maisons. Et pourtant, on n'entend plus le même village.", "region.savanes.rallume"),
    ("reg_crete", [-56, 103], 5, "boue", "Un sentier de chèvres. On contourne, ou on se bat ?", ""),
    ("reg_tour", [-28, 27], 5, "kame", "Les voiles tournent à peine. Il leur manque quelque chose.", "ch5.etape & !recit.ch5_11_massamba"),
    ("reg_pont", [63, 0], 5, "tidiane", "Un pont qui tient dans le vide. Je préfère ne pas regarder dessous.", ""),
    ("reg_ravin", [74, 14], 5, "ela", "L'eau est partie. Il reste la forme de l'eau.", ""),
    ("reg_termites", [91, 16], 5, "boue", "Des villes de terre. Les plus vieilles du royaume, disait ma mère.", ""),
    ("reg_baobab", [-48, 60], 7, "tidiane", "Celui-là était déjà vieux quand le premier roi est né.", ""),
    ("reg_champ", [-88, 27], 4, "kame", "Des pointes de lance, sous l'herbe. On marche sur une bataille.", ""),
    ("reg_terrasse", [-108, -32], 6, "ela", "Écoute. Ici, le vent a presque une voix.", ""),
    ("reg_sommet", [-131, -4], 5, "kame", "D'ici, on voit le village entier. Et la corde qui descend vers le Grenier.", ""),
    ("reg_caves", [-50, -84], 6, "boue", "Personne ne garde ce côté. C'est trop beau.", "!chapitre5.fini"),
    ("reg_retour", [40, -72], 6, "tidiane", "Le Grenier vu de l'est. Quatre murs, une porte, et beaucoup de lances.", "!chapitre5.fini"),
]


# Déclencheurs propres à la région : la nuit passée au foyer, et la lucarne au bout de la corde des falaises.
OWN = [
    # Entré par une autre porte : la scène se joue quand même.
    {"id": "convoi_place", "position": [0, 0], "rayon": 33.0, "auto": True, "recit": "ch5_02_convoi", "si": "ch5.etape=col & !recit.ch5_02_convoi"},
    {"id": "matin", "position": [7, 4], "rayon": 14.0, "auto": True, "recit": "ch5_03_matin", "si": "recit.ch5_03_feu & ch5.etape=piste & !recit.ch5_03_matin"},
    {"id": "lucarne", "position": [-15, -107], "rayon": 1.2, "verbe": "OUVRIR", "recit": "ch5_porte_region_lucarne", "si": "ch5.pas>=9 & !chapitre5.fini"},
]


# Présents dans les grandes scènes : on voit qui parle. id : (qui, corps, position, orientation, si, geste).
CROWD = {
    "convoi_soldat": ("soldat_lance", "lancier_casque", [1.6, 35.4], 65, "ch5.etape=col", "veiller"),
    "convoi_ancien": ("ancien", "ancien_kelenga", [-.3, 34.6], -115, "ch5.etape=col", "demander"),
    "feu_enfant": ("enfant_kelenga", "enfant_kelenga", [4.7, 4.9], -135, "ch5.etape=soir", ""),
    "conseil_nafi": ("nafi", "nafi", [-2.3, 5.8], -60, "ch5.etape=conseil", ""),
    "nuit_nafi": ("nafi", "nafi", [1.2, 6.0], -150, "ch5.etape=nuit", ""),
    "serment_nafi": ("nafi", "nafi", [-2.3, 6.0], -57, "ch5.etape=serment", ""),
    "conseil_koffi": ("koffi", "koffi", [4.9, 5.0], 130, "ch5.etape=conseil", ""),
    "conseil_ancien": ("ancien", "ancien_kelenga", [-1.4, 5.1], -75, "ch5.etape=conseil", ""),
    "conseil_jeune": ("jeune", "pileuse", [-3.4, 7.5], -100, "ch5.etape=conseil", ""),
    "conseil_assiatou": ("assiatou", "assiatou", [1.7, 4.3], 180, "ch5.etape=conseil", ""),
    "conseil_kadi": ("kadi", "kadi", [3.4, 4.0], 165, "ch5.etape=conseil & quete.potiere=finie", ""),
    "conseil_chef": ("chef_deserteurs", "deserteur_chef", [6.3, 8.0], 85, "ch5.etape=conseil", ""),
    "conseil_bouba": ("bouba", "deserteur_a", [6.9, 9.4], 70, "ch5.etape=conseil", ""),
    "nuit_koffi": ("koffi", "koffi", [3.6, 5.4], 145, "ch5.etape=nuit", ""),
    "serment_assiatou": ("assiatou", "assiatou", [1.7, 4.6], 180, "ch5.etape=serment", ""),
    "serment_koffi": ("koffi", "koffi", [4.6, 5.2], 135, "ch5.etape=serment", ""),
    "serment_tiemoko": ("tiemoko", "tiemoko", [-1.2, 5.2], -145, "ch5.etape=serment", ""),
    "serment_issa": ("issa", "issa", [.7, 7.8], 180, "ch5.etape=serment & ch5.issa=delivre", ""),
    # Tidiane suit Kamé : sans corps de scène il s'arrête devant Assiatou et bouche son cadre.
    "serment_tidiane": ("tidiane", "tidiane_adulte", [3.5, 9.3], 28, "ch5.etape=serment", ""),
    "conseil_tidiane": ("tidiane", "tidiane_adulte", [3.2, 9.6], 22, "ch5.etape=conseil", ""),
    "camp_chef": ("chef_deserteurs", "deserteur_chef", [100.8, -49.4], -120, "ch5.etape=camp", "attendre"),
    "tiemoko_epreuve": ("tiemoko", "tiemoko", [-127.4, -10.0], 45, OPEN + " & secret.savanes_inscription & !recit.ch5_06_epreuve", "veiller"),
    "epreuve_soldat": ("soldat_lance", "lancier_casque", [-134.0, -16.6], -138, OPEN + " & secret.savanes_inscription & !combat.falaises", "veiller"),
    "camp_bouba": ("bouba", "deserteur_a", [103.0, -49.0], -170, "ch5.etape=camp", "attendre"),
}


def load(path):
    return json.load(open(os.path.join(ROOT, path), encoding="utf-8"))


def merged(entry, position, changes):
    out = {**entry, "position": position}
    for key, value in changes.items():
        out.pop(key, None)
        if value is not None:
            out[key] = value
    return out


def write(path, doc, lists):
    rows = ["{", '  "_doc": ' + json.dumps(doc, ensure_ascii=False) + ","]
    for n, (key, entries) in enumerate(lists.items()):
        rows.append(f'  "{key}": [')
        rows += ["    " + json.dumps(e, ensure_ascii=False) + ("," if i < len(entries) - 1 else "") for i, e in enumerate(entries)]
        rows.append("  ]" + ("," if n < len(lists) - 1 else ""))
    open(os.path.join(ROOT, path), "w", encoding="utf-8").write("\n".join(rows) + "\n}\n")


def main():
    old = {p: load(f"data/recit/declencheurs/{p}.json") for p in {t[0] for t in TRIGGERS.values()}}
    find = lambda place, kind, name: next(e for e in old[place][kind] if e["id"] == name)
    triggers = [{**merged(find(p, "declencheurs", n), at, ch), "id": key} for key, (p, n, at, ch) in TRIGGERS.items()] + OWN
    actors = [{**merged(find(p, "acteurs", n), at, ch), "id": key, "orientation_deg": turn} for key, (p, n, at, turn, ch) in ACTORS.items()]
    for key, (who, body, at, turn, si, act) in CROWD.items():
        actors.append({"id": key, "personnage": who, "corps": body, "position": at, "orientation_deg": turn, "si": si, **({"combat": "camp"} if key.startswith("camp_") else {}), **({"geste": act} if act else {})})
    lines = [{k: v for k, v in (("id", i), ("position", at), ("rayon", r), ("dit", who), ("texte", text), ("si", si)) if v != ""} for i, at, r, who, text, si in LINES]
    write("data/recit/declencheurs/savanes_region.json",
          "Écrit par tools/region/recit_savanes.py : le chapitre 5 posé dans la région, d'après les six lieux d'origine. Ordre libre entre l'est et l'ouest. en_marchant : répliques de route [D].",
          {"declencheurs": triggers, "acteurs": actors, "en_marchant": lines})
    fights = []
    for key, (place, centre, yaw, look, ch) in FIGHTS.items():
        entry = next(e for e in load(f"data/battle/placements/{place}.json")["rencontres"] if e["id"] == key)
        entry = {**entry, **ch, "regard_deg": float(look), "terrain": {**entry["terrain"], "centre": [float(c) for c in centre], "yaw_deg": float(yaw)}}
        fights.append(entry)
    # Départ d'essai, hors de l'histoire : les mêmes places, sans condition de récit.
    for key, name in (("reg_hyenes", "hyenes_col"), ("reg_lanciers", "champ_lance"), ("reg_borgne", "la_borgne"), ("reg_camp", "camp"), ("reg_abords", "abords")):
        entry = {**next(f for f in fights if f["id"] == name), "id": key, "si": "!ch5.etape"}
        entry.pop("sur_demande", None)
        fights.append(entry)
    write("data/battle/placements/savanes_region.json",
          "Écrit par tools/region/recit_savanes.py : combats du chapitre 5 sur les paliers de la région ; reg_* : départ d'essai hors de l'histoire. Valeurs [D].",
          {"rencontres": fights})
    print(len(triggers), "déclencheurs,", len(actors), "acteurs,", len(fights), "combats,", len(lines), "répliques")


if __name__ == "__main__":
    main()
