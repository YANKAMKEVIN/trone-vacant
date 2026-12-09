#!/usr/bin/env python3
"""Contrôle des données (`data/`) avant les tests : chaque JSON se lit, et les fichiers connus
respectent leur schéma (clés obligatoires, références entre fichiers).

Usage : tools/check_data.py
"""
from __future__ import annotations

import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "data")
TIER_KEYS = {"label", "render_scale", "msaa", "fxaa", "shadow_size", "soft_shadows",
             "positional_shadows", "glow", "fog", "lod_threshold", "max_fps"}
BUDGET_KEYS = {"frame_ms_p95", "draw_calls", "triangles", "shadow_lights"}


def load(rel: str, errors: list[str]) -> dict:
    path = os.path.join(DATA, rel)
    try:
        with open(path, encoding="utf-8") as f:
            data = json.load(f)
    except (OSError, json.JSONDecodeError) as exc:
        errors.append(f"{rel} : illisible ({exc})")
        return {}
    if not isinstance(data, dict):
        errors.append(f"{rel} : la racine doit être un objet")
        return {}
    return data


def check_graphics(errors: list[str]) -> set[str]:
    tiers = load("graphics/tiers.json", errors)
    ids = set(tiers.get("tiers", {}))
    if set(tiers.get("order", [])) != ids:
        errors.append("graphics/tiers.json : order et tiers ne listent pas les mêmes niveaux")
    for tier, values in tiers.get("tiers", {}).items():
        missing = TIER_KEYS - set(values)
        if missing:
            errors.append(f"graphics/tiers.json : {tier} sans {sorted(missing)}")
    devices = load("graphics/devices.json", errors)
    for rule in devices.get("rules", []):
        if rule.get("tier") not in ids:
            errors.append(f"graphics/devices.json : {rule.get('prefix')} → niveau inconnu")
    for key in ("android_default", "desktop_default"):
        if devices.get(key) not in ids:
            errors.append(f"graphics/devices.json : {key} inconnu")
    return ids


def check_budget(errors: list[str], tiers: set[str]) -> None:
    budget = load("perf/budget.json", errors)
    for tier in tiers:
        missing = BUDGET_KEYS - set(budget.get("tiers", {}).get(tier, {}))
        if missing:
            errors.append(f"perf/budget.json : {tier} sans {sorted(missing)}")
    if budget.get("reference", {}).get("tier") not in tiers:
        errors.append("perf/budget.json : niveau de référence inconnu")


def check_places(errors: list[str]) -> set[str]:
    places = set()
    for name in sorted(os.listdir(os.path.join(DATA, "lieux"))):
        if not name.endswith(".json"):
            continue
        place = load(f"lieux/{name}", errors)
        if place.get("id") != name[:-5]:
            errors.append(f"lieux/{name} : id ≠ nom du fichier")
        for key in ("size", "spawn"):
            if key not in place:
                errors.append(f"lieux/{name} : {key} absent")
        places.add(place.get("id", ""))
    return places


def check_references(errors: list[str], places: set[str]) -> None:
    for folder in ("bot", "debug_start"):
        for name in sorted(os.listdir(os.path.join(DATA, folder))):
            if name.endswith(".json"):
                data = load(f"{folder}/{name}", errors)
                if data.get("place") not in places:
                    errors.append(f"{folder}/{name} : lieu « {data.get('place')} » inconnu")
    for name in sorted(os.listdir(os.path.join(DATA, "bot"))):
        if name.endswith(".json") and not os.path.exists(os.path.join(DATA, "debug_start", name)):
            errors.append(f"bot/{name} : pas de départ direct debug_start/{name}")


def check_props(errors: list[str]) -> None:
    for name in sorted(os.listdir(os.path.join(DATA, "lieux"))):
        if not name.endswith(".json"):
            continue
        place = load(f"lieux/{name}", errors)
        models = [p.get("model", "") for p in place.get("props", [])]
        models.append(place.get("columns", {}).get("model", "res://"))
        models += [s.get("albedo", "") for s in place.get("surfaces", {}).values()]
        models += [h.get("texture", "") for h in place.get("hangings", [])]
        for model in models:
            if model == "res://":
                continue
            if not str(model).startswith("res://") or not os.path.exists(os.path.join(ROOT, model[6:])):
                errors.append(f"lieux/{name} : fichier « {model} » introuvable")


def check_locomotion(errors: list[str]) -> None:
    loco = load("player/locomotion.json", errors)
    model = str(loco.get("model", ""))
    if not model.startswith("res://") or not os.path.exists(os.path.join(ROOT, model[6:])):
        errors.append(f"player/locomotion.json : modèle « {model} » introuvable")
    if set(loco.get("clips", {})) != {"idle", "walk", "run"}:
        errors.append("player/locomotion.json : clips doit lister idle, walk et run")
    for gait in ("walk", "run"):
        stride = loco.get("stride", {}).get(gait, {})
        if not all(float(stride.get(k, 0)) > 0 for k in ("distance", "duration")):
            errors.append(f"player/locomotion.json : foulée « {gait} » incomplète")


def main() -> int:
    errors: list[str] = []
    count = 0
    for folder, _, files in os.walk(DATA):
        for name in files:
            if name.endswith(".json"):
                load(os.path.relpath(os.path.join(folder, name), DATA), errors)
                count += 1
    tiers = check_graphics(errors)
    check_budget(errors, tiers)
    check_references(errors, check_places(errors))
    check_locomotion(errors)
    check_props(errors)
    for error in errors:
        print(error, file=sys.stderr)
    if errors:
        return 1
    print(f"{count} fichiers de données valides")
    return 0


if __name__ == "__main__":
    sys.exit(main())
