"""Contrôles des données du récit appelés par check_data.py : chapitres et Chroniques
(chaque chapitre, visage, scène et secret cité existe ; une scène citée par « recit.<id> »
est vue une seule fois, sinon son drapeau n'est jamais posé)."""
from __future__ import annotations

import os
from typing import Callable

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SCENES = os.path.join(ROOT, "data", "recit", "scenes")


def check_chronicles(errors: list[str], load: Callable[[str, list[str]], dict]) -> None:
    chapters = load("recit/chapitres.json", errors).get("chapitres", [])
    ids = [c.get("id") for c in chapters]
    if not ids or len(set(ids)) != len(ids):
        errors.append("recit/chapitres.json : chapitres absents ou en double")
    people = load("recit/personnages.json", errors).get("personnages", {})
    secrets = load("recit/secrets.json", errors).get("secrets", {})
    data = load("chroniques/chroniques.json", errors)
    rel = "chroniques/chroniques.json"
    conditions: list[str] = []
    for chapter, paragraphs in data.get("recit", {}).items():
        if chapter not in ids:
            errors.append(f"{rel} : chapitre inconnu « {chapter} »")
        conditions += [str(p.get("si", "")) for p in paragraphs]
    for face in data.get("visages", []):
        if face.get("id") not in people:
            errors.append(f"{rel} : visage inconnu « {face.get('id')} »")
        conditions += [str(line.get("si", "")) for line in face.get("lignes", [])]
    for condition in conditions:
        for part in condition.replace("|", "&").split("&"):
            flag = part.strip().lstrip("!").split("=")[0]
            if flag.startswith("recit."):
                _check_scene(errors, rel, flag[6:], load)
            elif flag.startswith("secret.") and flag[7:] not in secrets:
                errors.append(f"{rel} : secret inconnu « {flag} »")


def _check_scene(errors: list[str], rel: str, scene: str, load: Callable) -> None:
    if not os.path.exists(os.path.join(SCENES, scene + ".json")):
        errors.append(f"{rel} : scène inconnue « {scene} »")
    elif load(f"recit/scenes/{scene}.json", errors).get("une_fois", True) is False:
        errors.append(f"{rel} : « {scene} » se rejoue, son drapeau recit.{scene} n'est jamais posé")
