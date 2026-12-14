"""Contrôle de la faune ambiante (`data/monde/faune.json`, lot F1), appelé par check_data.py :
chaque région du climat a sa faune et inversement, chaque espèce a un genre connu, une bête ou
un oiseau du bestiaire existe dans `data/personnages/modeles.json`, chaque niveau de graphismes a
un plafond pour chaque genre, et chaque moment cité est un moment du climat."""
from __future__ import annotations

from typing import Callable

REL = "monde/faune.json"
KINDS = {"bete", "vol", "volee", "nuee", "poissons"}


def check_fauna(errors: list[str], load: Callable[[str, list[str]], dict]) -> None:
    fauna = load(REL, errors)
    climate = load("climat/regions.json", errors)
    models = load("personnages/modeles.json", errors)
    tiers = set(load("graphics/tiers.json", errors).get("tiers", {}))
    moments = set(climate.get("moments", []))
    species: dict = fauna.get("especes", {})
    regions: dict = fauna.get("regions", {})
    if set(regions) != set(climate.get("regions", {})):
        errors.append(f"{REL} : régions différentes du climat ({sorted(set(regions) ^ set(climate.get('regions', {})))})")
    if set(fauna.get("niveaux", {})) != tiers:
        errors.append(f"{REL} : niveaux différents des graphismes")
    for tier, caps in fauna.get("niveaux", {}).items():
        if not KINDS <= set(caps):
            errors.append(f"{REL} : niveau {tier} sans plafond pour {sorted(KINDS - set(caps))}")
    for sid, spec in species.items():
        kind = spec.get("genre")
        if kind not in KINDS:
            errors.append(f"{REL} : {sid} de genre inconnu {kind}")
        if kind in ("bete", "vol") and spec.get("modele") not in models:
            errors.append(f"{REL} : {sid} sans modèle connu ({spec.get('modele')})")
    rules = [r for rs in regions.values() for r in rs]
    rules += [r for rs in fauna.get("lieux", {}).values() if isinstance(rs, list) for r in rs]
    for rule in rules:
        if rule.get("espece") not in species:
            errors.append(f"{REL} : espèce inconnue {rule.get('espece')}")
        if not set(rule.get("moments", [])) <= moments:
            errors.append(f"{REL} : {rule.get('espece')} à un moment inconnu {rule.get('moments')}")
