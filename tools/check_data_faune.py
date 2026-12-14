"""Contrôle de la faune ambiante (`data/monde/faune.json`, lot F1), appelé par check_data.py :
chaque région du climat a sa faune et inversement, chaque espèce a un genre connu, une bête ou
un oiseau du bestiaire existe dans `data/personnages/modeles.json`, chaque niveau de graphismes a
un plafond pour chaque genre, et chaque moment cité est un moment du climat. Voix (lot F3,
`data/monde/faune_voix.json`) : espèce connue, geste permis pour son genre, son connu dont le
fichier existe déjà dans le jeu."""
from __future__ import annotations

from pathlib import Path
from typing import Callable

REL = "monde/faune.json"
VOICES = "monde/faune_voix.json"
ROOT = Path(__file__).resolve().parent.parent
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
    check_voices(errors, species, load(VOICES, errors))


def check_voices(errors: list[str], species: dict, voices: dict) -> None:
    sounds: dict = voices.get("sons", {})
    events: dict = voices.get("evenements", {})
    for sid, sound in sounds.items():
        path = str(sound.get("fichier", ""))
        if not path.startswith("res://") or not (ROOT / path[6:]).is_file():
            errors.append(f"{VOICES} : son {sid} sans fichier dans le jeu ({path})")
    for sid, spec in voices.get("especes", {}).items():
        if sid not in species:
            errors.append(f"{VOICES} : espèce inconnue {sid}")
            continue
        kind = species[sid].get("genre")
        for event, entry in spec.items():
            if event not in events.get(kind, []):
                errors.append(f"{VOICES} : {sid} ({kind}) sans geste {event}")
            if entry.get("son") not in sounds:
                errors.append(f"{VOICES} : {sid}.{event} au son inconnu {entry.get('son')}")
