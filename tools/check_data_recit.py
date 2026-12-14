"""Contrôles des données du récit appelés par check_data.py : chapitres et Chroniques
(chaque chapitre, visage, mot du lexique, scène et secret cité existe ; une scène citée par « recit.<id> »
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
    conditions: list[tuple[str, str]] = []
    for chapter, paragraphs in data.get("recit", {}).items():
        if chapter not in ids:
            errors.append(f"{rel} : chapitre inconnu « {chapter} »")
        conditions += [(rel, str(p.get("si", ""))) for p in paragraphs]
    for face in data.get("visages", []):
        if face.get("id") not in people:
            errors.append(f"{rel} : visage inconnu « {face.get('id')} »")
        conditions += [(rel, str(line.get("si", ""))) for line in face.get("lignes", [])]
    lex_rel = "chroniques/lexique.json"
    lexicon = load(lex_rel, errors)
    kinds = lexicon.get("categories", {})
    seen: set[str] = set()
    for word in lexicon.get("entrees", []):
        wid = word.get("id")
        if wid in seen:
            errors.append(f"{lex_rel} : mot en double « {wid} »")
        seen.add(wid)
        if word.get("categorie") not in kinds:
            errors.append(f"{lex_rel} : « {wid} » sans catégorie connue")
        if not word.get("lignes"):
            errors.append(f"{lex_rel} : « {wid} » sans ligne")
        conditions += [(lex_rel, str(line.get("si", ""))) for line in word.get("lignes", [])]
    for where, condition in conditions:
        for part in condition.replace("|", "&").split("&"):
            flag = part.strip().lstrip("!").split("=")[0]
            if flag.startswith("recit."):
                _check_scene(errors, where, flag[6:], load)
            elif flag.startswith("secret.") and flag[7:] not in secrets:
                errors.append(f"{where} : secret inconnu « {flag} »")


def _check_scene(errors: list[str], rel: str, scene: str, load: Callable) -> None:
    if not os.path.exists(os.path.join(SCENES, scene + ".json")):
        errors.append(f"{rel} : scène inconnue « {scene} »")
    elif load(f"recit/scenes/{scene}.json", errors).get("une_fois", True) is False:
        errors.append(f"{rel} : « {scene} » se rejoue, son drapeau recit.{scene} n'est jamais posé")
