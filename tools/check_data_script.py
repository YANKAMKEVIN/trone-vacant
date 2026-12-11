"""Moments écrits d'avance d'un combat (`rencontres.json` → `script`) : effet connu, un
déclencheur (tour, avant_defaite, tombe ou a_terre), un ennemi du combat pour tombe et a_terre,
inabattable pour a_terre (le Colosse du chapitre 7 s'agenouille)."""
from __future__ import annotations

TRIGGERS = ("tour", "avant_defaite", "tombe", "a_terre")


def check_script(errors: list[str], eid: str, encounter: dict, effects: dict) -> None:
    enemies = encounter.get("ennemis", [])
    enemy_ids = [f.get("id") for f in enemies]
    for m in encounter.get("script", []):
        where = f"battle/rencontres.json : {eid} → moment {m.get('id')}"
        if m.get("effet") and m["effet"] not in effects:
            errors.append(f"{where} : effet inconnu")
        if not any(m.get(t) is not None and m.get(t) is not False for t in TRIGGERS):
            errors.append(f"{where} sans tour, avant_defaite, tombe ni a_terre")
        for key in ("tombe", "a_terre"):
            if m.get(key) and m[key] not in enemy_ids:
                errors.append(f"{where} : {key} « {m[key]} » absent du combat")
        if m.get("a_terre") and not any(f.get("id") == m["a_terre"] and f.get("inabattable")
                                        for f in enemies):
            errors.append(f"{where} : a_terre sur un ennemi qui n'est pas inabattable")
