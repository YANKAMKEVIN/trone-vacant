"""Contrôle des passages des lieux (section `passages`, gestes contextuels), appelé par
check_data_monde.py : chaque passage a un geste connu de `player/gestes.json` et deux
extrémités a et b [x, z]."""
from __future__ import annotations

import json
import os
from typing import Callable


def check_passages(errors: list[str], load: Callable[[str, list[str]], dict], data_dir: str) -> None:
    gestures = load("player/gestes.json", errors).get("gestes", {})
    folder = os.path.join(data_dir, "lieux")
    for name in sorted(os.listdir(folder)):
        if not name.endswith(".json"):
            continue
        with open(os.path.join(folder, name), encoding="utf-8") as f:
            place = json.load(f)
        for g in place.get("passages", []):
            if g.get("geste") not in gestures:
                errors.append(f"lieux/{name} : passage « {g.get('id')} » au geste inconnu")
            if len(g.get("a", [])) != 2 or len(g.get("b", [])) != 2:
                errors.append(f"lieux/{name} : passage « {g.get('id')} » sans extrémités a et b [x, z]")
