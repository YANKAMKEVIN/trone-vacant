"""Contrôle de la carte du royaume (`data/monde/carte.json`), appelé par check_data.py : chaque
région de la carte est une région du climat et inversement, chaque route relie deux régions
connues, chaque chapitre de 0 à 14 a une région, chaque lieu jouable (hors bancs d'essai) est
rattaché à une région, et celle-ci est la même que la région de son climat quand il en a une.
Vérifie aussi les passages des lieux (check_data_gestes.py) et la faune (check_data_faune.py)."""
from __future__ import annotations

import os
from typing import Callable

from check_data_faune import check_fauna
from check_data_gestes import check_passages

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REL = "monde/carte.json"
RIVES = {"ouest", "est", "fleuve"}
HEROS = {"kame", "sika", "les_deux"}
TYPES = {"route", "piste", "fleuve"}


def _inside(point: object, size: dict) -> bool:
    return (isinstance(point, list) and len(point) == 2
            and 0 <= point[0] <= size.get("largeur", 0) and 0 <= point[1] <= size.get("hauteur", 0))


def check_world_map(errors: list[str], load: Callable[[str, list[str]], dict], data_dir: str) -> None:
    check_passages(errors, load, data_dir)
    check_fauna(errors, load)
    carte = load(REL, errors)
    climate = set(load("climat/regions.json", errors).get("regions", {}))
    regions: dict = carte.get("regions", {})
    size: dict = carte.get("repere", {})
    if set(regions) != climate:
        errors.append(f"{REL} : régions différentes du climat ({sorted(set(regions) ^ climate)})")
    chapters: set[int] = set()
    for rid, region in regions.items():
        if region.get("rive") not in RIVES or region.get("heros") not in HEROS:
            errors.append(f"{REL} : {rid} sans rive ou héros valide")
        if not _inside(region.get("position"), size):
            errors.append(f"{REL} : {rid} hors du repère")
        chapters.update(region.get("chapitres", []))
    if chapters != set(range(15)):
        errors.append(f"{REL} : chapitres sans région {sorted(set(range(15)) - chapters)}")
    for rid, mark in carte.get("reperes", {}).items():
        if mark.get("region") not in regions or not _inside(mark.get("position"), size):
            errors.append(f"{REL} : repère {rid} invalide")
    ids: set[str] = set()
    for road in carte.get("routes", []):
        rid = road.get("id")
        if rid in ids:
            errors.append(f"{REL} : route {rid} en double")
        ids.add(rid)
        if road.get("type") not in TYPES or road.get("de") not in regions or road.get("a") not in regions:
            errors.append(f"{REL} : route {rid} invalide")
    _check_places(errors, carte.get("lieux", {}), regions, load, data_dir)


def _check_places(errors: list[str], places: dict, regions: dict,
                  load: Callable[[str, list[str]], dict], data_dir: str) -> None:
    folder = os.path.join(data_dir, "lieux")
    for name in sorted(os.listdir(folder)):
        pid = name.removesuffix(".json")
        if not name.endswith(".json") or pid.startswith("banc_"):
            continue
        region = places.get(pid)
        if region not in regions:
            errors.append(f"{REL} : le lieu {pid} n'est rattaché à aucune région")
            continue
        climate = load(f"lieux/{name}", errors).get("climat", {})
        if isinstance(climate, dict) and climate.get("region") not in (None, region):
            errors.append(f"{REL} : {pid} est dans {region} sur la carte, {climate.get('region')} au climat")
    for pid in places:
        if not os.path.exists(os.path.join(folder, pid + ".json")):
            errors.append(f"{REL} : lieu inconnu {pid}")
