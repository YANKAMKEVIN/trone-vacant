"""Contrôle des provinces (`data/provinces/`) et des crans (`data/allegeance/crans.json`) :
camps et proches connus dans chaque acte, seuil, peur cachée, refus ; et chaque événement
« acte », « indice », « serment », « seconde_chance » ou « peur_reglee » du récit vise une province et un acte qui existent."""
from __future__ import annotations

import os
from typing import Callable

TIER_IDS = ["hostile", "mefiant", "neutre", "favorable", "jure"]


def check_allegiance(errors: list[str], load: Callable[[str, list[str]], dict], data_dir: str) -> None:
    tiers = load("allegeance/crans.json", errors).get("crans", [])
    if [t.get("id") for t in tiers] != TIER_IDS:
        errors.append(f"allegeance/crans.json : les crans doivent être {TIER_IDS}")
    mins = [t.get("min", 0) for t in tiers]
    if mins != sorted(mins):
        errors.append("allegeance/crans.json : « min » doit croître")
    provinces = {}
    folder = os.path.join(data_dir, "provinces")
    for name in sorted(os.listdir(folder)) if os.path.isdir(folder) else []:
        if name.endswith(".json"):
            rel = f"provinces/{name}"
            provinces[name[:-5]] = _check_province(errors, rel, load(rel, errors), name[:-5])
    _check_story(errors, load, data_dir, provinces)


def _check_province(errors: list[str], rel: str, p: dict, pid: str) -> dict:
    if p.get("id") != pid:
        errors.append(f"{rel} : id différent du nom du fichier")
    camps = {c.get("id") for c in p.get("camps", [])}
    close = {c.get("id") for c in p.get("proches", [])}
    if len(camps) < 1:
        errors.append(f"{rel} : il faut au moins un camp")
    acts = {}
    for act in p.get("actes", []):
        aid = act.get("id")
        if not aid or aid in acts:
            errors.append(f"{rel} : acte sans id ou en double ({aid})")
        acts[aid] = act
        for c in act.get("camps", {}):
            if c not in camps:
                errors.append(f"{rel} : acte {aid}, camp inconnu {c}")
        for c in act.get("proches", {}):
            if c not in close:
                errors.append(f"{rel} : acte {aid}, proche inconnu {c}")
        if not act.get("phrase"):
            errors.append(f"{rel} : acte {aid} sans phrase pour « Ce qui a compté »")
    for aid in p.get("refus_froid_si", []):
        if aid not in acts:
            errors.append(f"{rel} : refus_froid_si vise un acte inconnu {aid}")
    if not {"poli", "froid"} <= set(p.get("refus", {})):
        errors.append(f"{rel} : refus poli et froid attendus")
    if not isinstance(p.get("seuil_serment"), (int, float)):
        errors.append(f"{rel} : seuil_serment manquant")
    return {"actes": set(acts), "indices": set(p.get("peur", {}).get("indices", [])),
            "proches": {str(r.get("id")) for r in p.get("proches", []) if isinstance(r, dict)}}


def _check_story(errors: list[str], load: Callable[[str, list[str]], dict], data_dir: str,
                 provinces: dict) -> None:
    folder = os.path.join(data_dir, "recit", "scenes")
    for name in sorted(os.listdir(folder)):
        if not name.endswith(".json"):
            continue
        for step in load(f"recit/scenes/{name}", errors).get("etapes", []):
            event = step.get("evenement") if isinstance(step, dict) else None
            if event not in ("acte", "indice", "serment", "seconde_chance", "peur_reglee", "choix_frere"):
                continue
            pid = step.get("province")
            if pid not in provinces:
                errors.append(f"recit/scenes/{name} : province inconnue {pid}")
            elif event == "acte" and step.get("acte") not in provinces[pid]["actes"]:
                errors.append(f"recit/scenes/{name} : acte inconnu {step.get('acte')}")
            elif event == "indice" and step.get("indice") not in provinces[pid]["indices"]:
                errors.append(f"recit/scenes/{name} : indice inconnu {step.get('indice')}")
            elif event in ("seconde_chance", "peur_reglee") and event not in provinces[pid]["actes"]:
                errors.append(f"recit/scenes/{name} : {event} sans acte « {event} » dans la province {pid}")
            elif event == "choix_frere" and (step.get("proche") not in provinces[pid]["proches"]
                                             or not step.get("drapeau")):
                errors.append(f"recit/scenes/{name} : choix_frere sans proche connu ni drapeau")
