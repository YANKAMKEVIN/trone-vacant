"""Contrôle de la Maîtrise (`data/progression/maitrise.json`) : branches, crans et effets."""
from __future__ import annotations

import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PATH = os.path.join(ROOT, "data", "progression", "maitrise.json")
EFFECTS = {"technique", "arme", "stat", "impregnation"}
STATS = {"pv", "force", "esprit", "defense", "volonte", "vitesse"}
REL = "progression/maitrise.json"


def check_mastery(errors: list[str], battle: dict) -> None:
    """Chaque cran : id unique, coût ≥ 1, effet connu qui renvoie à une donnée qui existe."""
    try:
        with open(PATH, encoding="utf-8") as f:
            data = json.load(f)
    except (OSError, json.JSONDecodeError) as exc:
        errors.append(f"{REL} : illisible ({exc})")
        return
    seen: set[str] = set()
    for bid, b in data.get("branches", {}).items():
        fighter = b.get("combattant")
        if fighter not in battle["combattants"]:
            errors.append(f"{REL} : {bid} → combattant « {fighter} » inconnu")
        if not b.get("crans"):
            errors.append(f"{REL} : {bid} sans crans")
        for c in b.get("crans", []):
            cid = c.get("id", "")
            if not cid or cid in seen:
                errors.append(f"{REL} : {bid} → cran « {cid} » vide ou en double")
            seen.add(cid)
            if not isinstance(c.get("cout"), int) or c["cout"] < 1:
                errors.append(f"{REL} : {cid} → cout entier ≥ 1 attendu")
            e = c.get("effet", {})
            kind = e.get("type")
            if kind not in EFFECTS:
                errors.append(f"{REL} : {cid} → effet « {kind} » inconnu")
            elif kind == "technique" and e.get("technique") not in battle["techniques"]:
                errors.append(f"{REL} : {cid} → technique « {e.get('technique')} » inconnue")
            elif kind == "stat" and e.get("stat") not in STATS:
                errors.append(f"{REL} : {cid} → caractéristique « {e.get('stat')} » inconnue")
            elif kind == "impregnation" and e.get("impregnation") not in battle["impregnations"]:
                errors.append(f"{REL} : {cid} → imprégnation « {e.get('impregnation')} » inconnue")
            elif kind == "arme" and not any(e.get("arme") in f.get("armes", [])
                                             for f in battle["combattants"].values()):
                errors.append(f"{REL} : {cid} → arme « {e.get('arme')} » portée par personne")
