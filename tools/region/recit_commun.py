"""Pose un chapitre dans sa région, sans dupliquer une scène : les entrées des petits lieux d'origine, à leurs nouvelles places.

Une région nouvelle donne des tables (mêmes formes que dans [recit_foret.py]) à [func pose] : elle écrit déclencheurs, combats et habitants."""
import recit_savanes as outil

AUTO = {"arrivee": None, "auto": True}
MOMENTS = {"m": "matin", "j": "jour", "s": "soir", "n": "nuit"}


def pose(place, tool, chapter, triggers, actors, fights, lines, people, own=(), crowd=None, sounds=(), trial=(), herds=(), folk_if=None, twins=None, slides=None, trial_if=None):
    """triggers : id → (lieu, id d'origine, [x, z], changements) ; actors : id → (lieu, id, [x, z], orientation, changements) ;
    fights : id → (lieu, centre, orientation, regard[, changements]) : dans une région, un groupe se poste loin du héros ; son étape peut donc
    commencer sous ses yeux, d'où un `si` élargi à l'étape d'avant ; twins : combats posés à deux endroits, id → (condition, (lieu, centre, orientation, regard, condition)) ;
    slides : id → (dx, dz), le terrain glisse pour que le milieu du groupe barre le chemin (`test_region_guards.gd` donne l'écart) ;
    trial : combats du départ d'essai, hors de l'histoire ; folk_if : préfixe d'habitant → condition."""
    load, write, words = outil.load, outil.write, f"Écrit par tools/region/{tool}.py : "
    old = {p: load(f"data/recit/declencheurs/{p}.json") for p in {t[0] for t in [*triggers.values(), *actors.values()]}}

    def find(p, kind, name):
        return next(e for e in old[p][kind] if e["id"] == name)

    out = [{**outil.merged(find(p, "declencheurs", n), at, ch), "id": key} for key, (p, n, at, ch) in triggers.items()] + list(own)
    who = [{**outil.merged(find(p, "acteurs", n), at, ch), "id": key, "orientation_deg": turn} for key, (p, n, at, turn, ch) in actors.items()]
    who += [{"id": k, "personnage": name, "corps": body, "position": at, "orientation_deg": turn, "si": si} for k, (name, body, at, turn, si) in (crowd or {}).items()]
    known = load("data/recit/personnages.json")
    known = known.get("personnages", known)
    strangers = {a["personnage"] for a in who} | {row[3] for row in lines}
    if strangers - set(known):
        raise SystemExit(f"personnage inconnu (data/recit/personnages.json) : {sorted(strangers - set(known))}")
    said = [{k: v for k, v in (("id", i), ("position", at), ("rayon", r), ("dit", w), ("texte", text), ("si", si)) if v != ""} for i, at, r, w, text, si in lines]
    write(f"data/recit/declencheurs/{place}.json", words + f"{chapter} posé dans la région, d'après les lieux d'origine. en_marchant : répliques de route [D].",
          {"declencheurs": out, "acteurs": who, "en_marchant": said})

    def fight(key, p, centre, yaw, look, more=None, variant=0):
        """`variant` : un même poste peut avoir deux rencontres, de jour et de nuit."""
        entry = [e for e in load(f"data/battle/placements/{p}.json")["rencontres"] if e["id"] == key][variant]
        centre = [round(c + d, 1) for c, d in zip(centre, (slides or {}).get(key, (0, 0)))]
        return {**entry, "regard_deg": float(look), "terrain": {**entry["terrain"], "centre": [float(c) for c in centre], "yaw_deg": float(yaw)}, **(more or {})}

    met = []
    for key, spec in fights.items():
        for i in range(sum(e["id"] == key for e in load(f"data/battle/placements/{spec[0]}.json")["rencontres"])):
            met.append(fight(key, *spec[:4], spec[4] if len(spec) > 4 else None, i))
    for key, (first, spec) in (twins or {}).items():
        next(f for f in met if f["id"] == key)["si"] = first
        met.append({**fight(key, *spec[:4]), "si": spec[4]})
    base = {f["id"]: f for f in met}
    stage = chapter.split()[-1]
    met += [{**{k: v for k, v in base[name].items() if k != "sur_demande"}, "id": "reg_" + name, "si": trial_if or f"!ch{stage}.etape"} for name in trial]
    write(f"data/battle/placements/{place}.json", words + f"combats du {chapter} sur les paliers de la région ; reg_* : départ d'essai hors de l'histoire. Valeurs [D].", {"rencontres": met})
    folk = []
    for name, body, at, turn, act, when in people:
        moving = isinstance(at[0], list)
        rule = next((si for head, si in (folk_if or {}).items() if name.startswith(head)), None)
        folk.append({"id": name, "corps": body, **({"trajet": at, "allure": turn} if moving else {"position": at, "orientation_deg": turn}), **({"geste": act} if act else {}),
                     **({"suit": True, "poli": False} if name.startswith("enfant") else {}), "moments": [MOMENTS[c] for c in when], **({"si": rule} if rule else {})})
    write(f"data/monde/habitants/{place}.json", words + "la vie de la région ([VillageLife]). Valeurs [D].",
          {"habitants": folk, "troupeaux": list(herds), "voiliers": [], "sons": [{k: v for k, v in (("son", s), ("position", at), ("moments", [MOMENTS[c] for c in when] if when else None)) if v} for s, at, when in sounds]})
    print(len(out), "déclencheurs,", len(who), "acteurs,", len(met), "combats,", len(folk), "habitants")
