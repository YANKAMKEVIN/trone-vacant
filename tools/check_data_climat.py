"""Contrôle du climat (« Climats et milieux » v1) et de son rendu, appelé par check_data.py :
quatre moments par région, états et zones connus, un rendu par météo, des réglages par niveau."""
from __future__ import annotations

import os

from check_data_json import read_json

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "data")


def load(rel: str, errors: list[str]) -> dict:
    path = os.path.join(DATA, rel)
    try:
        data = read_json(path)
    except (OSError, ValueError) as exc:
        errors.append(f"{rel} : illisible ({exc})")
        return {}
    if not isinstance(data, dict):
        errors.append(f"{rel} : la racine doit être un objet")
        return {}
    return data


CLIMATE_MOMENTS = ["matin", "jour", "soir", "nuit"]
CLIMATE_LIGHT = {"soleil", "energie", "elevation", "ambiance", "ciel_haut", "ciel_bas"}


def check_climate(errors: list[str]) -> None:
    """Climat (« Climats et milieux » v1) : quatre moments par région, états et zones connus."""
    regions = load("climat/regions.json", errors)
    states = {k for k in load("climat/etats.json", errors) if not k.startswith("_")
              and k != "feu_distance"}
    zones = set(load("climat/deplacement.json", errors).get("zones", {}))
    if regions.get("moments") != CLIMATE_MOMENTS:
        errors.append("climat/regions.json : moments attendus " + ", ".join(CLIMATE_MOMENTS))
    for rid, r in regions.get("regions", {}).items():
        for part in ("lumiere", "meteo", "ambiance"):
            missing = set(CLIMATE_MOMENTS) - set(r.get(part, {}))
            if missing:
                errors.append(f"climat/regions.json : {rid} sans {part} pour {sorted(missing)}")
        for moment, light in r.get("lumiere", {}).items():
            if CLIMATE_LIGHT - set(light):
                errors.append(f"climat/regions.json : {rid}, {moment} : lumière incomplète")
        if isinstance(r.get("etat"), dict) and r["etat"].get("id") not in states:
            errors.append(f"climat/regions.json : {rid} : état inconnu")
        for place, m in r.get("milieux", {}).items():
            if m.get("etat", "") and m["etat"] not in states:  # "" = aucun état (clairière)
                errors.append(f"climat/regions.json : {rid}/{place} : état inconnu")
            for z in m.get("zones", []):
                if z not in zones:
                    errors.append(f"climat/regions.json : {rid}/{place} : zone inconnue {z}")
    check_climate_rendering(errors, regions)
    encounters = load("battle/rencontres.json", errors)
    for eid, e in encounters.items():
        if isinstance(e, dict) and e.get("etat_terrain") and e["etat_terrain"] not in states:
            errors.append(f"battle/rencontres.json : {eid} : état de terrain inconnu")


def check_climate_rendering(errors: list[str], regions: dict) -> None:
    """Rendu du climat (lot 2) : chaque météo a son rendu, chaque niveau ses réglages, chaque
    lieu à climat une région connue."""
    render = load("climat/rendu.json", errors)
    known = render.get("meteo", {})
    families = {"pluie", "nappes", "volutes", "grains", "lucioles", "eclairs", "voile"}
    for wid, spec in known.items():
        if spec.get("famille") not in families:
            errors.append(f"climat/rendu.json : {wid} : famille inconnue")
    tiers = set(load("graphics/tiers.json", errors).get("tiers", {}))
    if set(render.get("niveaux", {})) != tiers:
        errors.append("climat/rendu.json : niveaux ≠ ceux de graphics/tiers.json")
    for rid, r in regions.get("regions", {}).items():
        used = [w for ws in r.get("meteo", {}).values() for w in ws]
        used += [w for m in r.get("milieux", {}).values() for w in m.get("meteo", [])]
        for w in used:
            if w not in known:
                errors.append(f"climat/rendu.json : météo « {w} » de {rid} sans rendu")
    for name in sorted(os.listdir(os.path.join(DATA, "lieux"))):
        block = load(f"lieux/{name}", errors).get("climat") if name.endswith(".json") else None
        if block and block.get("region") not in regions.get("regions", {}):
            errors.append(f"lieux/{name} : région du climat inconnue")
    zones = set(load("climat/deplacement.json", errors).get("zones", {}))
    for name in sorted(os.listdir(os.path.join(DATA, "lieux"))):
        if not name.endswith(".json"):
            continue
        for area in load(f"lieux/{name}", errors).get("zones_climat", []):
            if area.get("zone") not in zones:
                errors.append(f"lieux/{name} : zone de déplacement inconnue {area.get('zone')}")
            if "rayon" not in area and len(area.get("taille", [])) != 2:
                errors.append(f"lieux/{name} : zone {area.get('zone')} sans taille ni rayon")
