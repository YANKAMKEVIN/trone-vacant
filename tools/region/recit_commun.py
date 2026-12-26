"""Pose un chapitre dans sa région, sans dupliquer une scène : les entrées des petits lieux d'origine, à leurs nouvelles places.

Une région nouvelle donne des tables (mêmes formes que dans [recit_foret.py]) à [func pose] : elle écrit déclencheurs, combats et habitants."""
import recit_savanes as outil

AUTO = {"arrivee": None, "auto": True}
MOMENTS = {"m": "matin", "j": "jour", "s": "soir", "n": "nuit"}


def flags_of(rule):
    """Drapeaux les plus simples qui tiennent chaque cas de la condition [param rule]."""
    cases = []
    for case in str(rule or "").split("|"):
        words = [w.strip() for w in case.split("&") if w.strip() and not w.strip().startswith("!")]
        cases.append({w.split("=")[0]: w.split("=")[1] if "=" in w else "true" for w in words})
    return cases


def holds(rule, flags):
    def one(word):
        name, _, value = word.lstrip("!").partition("=")
        return (name in flags and (not value or flags[name] == value)) != word.startswith("!")
    return not rule or any(all(one(w.strip()) for w in case.split("&")) for case in rule.split("|"))


def doubles(trigger, actor):
    """Un déclencheur `pnj` pose déjà un corps : vrai si [param actor] est la même personne, tout près, au même moment."""
    who = trigger["pnj"] if isinstance(trigger["pnj"], str) else trigger["id"]
    gap = sum((a - b) ** 2 for a, b in zip(actor["position"], trigger["position"])) ** .5
    return gap < 3.2 and (who == actor["personnage"] or actor["personnage"] == "villageois" or trigger["pnj"] is True) and any(holds(actor.get("si"), f) for f in flags_of(trigger.get("si")))


def pose(place, tool, chapter, triggers, actors, fights, lines, people, own=(), crowd=None, sounds=(), trial=(), herds=(), folk_if=None, twins=None, slides=None, trial_if=None, extras=None, companions=None):
    """triggers : id → (lieu, id d'origine, [x, z], changements) ; actors : id → (lieu, id, [x, z], orientation, changements) ;
    fights : id → (lieu, centre, orientation, regard[, changements]) : dans une région, un groupe se poste loin du héros ; son étape peut donc
    commencer sous ses yeux, d'où un `si` élargi à l'étape d'avant ; twins : combats posés à deux endroits, id → (condition, (lieu, centre, orientation, regard, condition)) ;
    slides : id → (dx, dz), le terrain glisse pour que le milieu du groupe barre le chemin (`test_region_guards.gd` donne l'écart) ;
    extras : corps du récit sans tenue d'emprunt ; companions : compagnons de route hors équipe ([{id, si}]) ;
    trial : combats du départ d'essai, hors de l'histoire ; folk_if : préfixe d'habitant → condition."""
    load, write, words = outil.load, outil.write, f"Écrit par tools/region/{tool}.py : "
    old = {p: load(f"data/recit/declencheurs/{p}.json") for p in {t[0] for t in [*triggers.values(), *actors.values()]}}

    def find(p, kind, name):
        return next(e for e in old[p][kind] if e["id"] == name)

    out = [{**outil.merged(find(p, "declencheurs", n), at, ch), "id": key} for key, (p, n, at, ch) in triggers.items()] + list(own)
    who = [{**outil.merged(find(p, "acteurs", n), at, ch), "id": key, "orientation_deg": turn} for key, (p, n, at, turn, ch) in actors.items()]
    who += [{"id": k, "personnage": name, "corps": body, "position": at, "orientation_deg": turn, "si": si, **({"pendant": rest[0]} if rest else {})} for k, (name, body, at, turn, si, *rest) in (crowd or {}).items()]
    # extras : corps du récit sans tenue d'emprunt, id → (personnage, [x, z], orientation, condition).
    who += [{"id": k, "personnage": name, "position": at, "orientation_deg": turn, "si": si} for k, (name, at, turn, si) in (extras or {}).items()]
    for t in out:
        if t.get("pnj") and any(doubles(t, a) for a in who):
            del t["pnj"]
    known = load("data/recit/personnages.json")
    known = known.get("personnages", known)
    strangers = {a["personnage"] for a in who} | {row[3] for row in lines}
    if strangers - set(known):
        raise SystemExit(f"personnage inconnu (data/recit/personnages.json) : {sorted(strangers - set(known))}")
    said = [{k: v for k, v in (("id", i), ("position", at), ("rayon", r), ("dit", w), ("texte", text), ("si", si)) if v != ""} for i, at, r, w, text, si in lines]
    write(f"data/recit/declencheurs/{place}.json", words + f"{chapter} posé dans la région, d'après les lieux d'origine. en_marchant : répliques de route [D].",
          {"declencheurs": out, **({"compagnons": list(companions)} if companions else {}), "acteurs": who, "en_marchant": said})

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
