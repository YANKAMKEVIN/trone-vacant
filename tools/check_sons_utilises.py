#!/usr/bin/env python3
"""Sons du catalogue que rien ne déclenche (CI, sans Godot). Un son de `data/audio/audio.json`
(`sons`, `musiques`) ou de `data/climat/sons.json` (`boucles`, `ponctuels`) doit être nommé quelque
part : une donnée (`data/`, hors définitions et hors `mixage.json`, qui les liste tous) ou une chaîne
du code (`game/`, `core/`). Sinon il alourdit le jeu sans jamais sonner.

`tools/sons_non_declenches.json` liste les exceptions connues, avec la raison. Elle ne peut que
raccourcir : une entrée devenue inutile (son déclenché, ou retiré du catalogue) fait échouer le contrôle,
et une entrée neuve est refusée au-delà de la taille `plafond` du fichier.
Usage : tools/check_sons_utilises.py [--liste]
"""
from __future__ import annotations

import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEFINITIONS = {
    "data/audio/audio.json": ("sons", "musiques"),
    "data/climat/sons.json": ("boucles", "ponctuels"),
}
IGNORED = {"data/audio/mixage.json"}


def load(rel: str) -> dict:
    with open(os.path.join(ROOT, rel), encoding="utf-8") as fh:
        return json.load(fh)


def catalogue() -> dict[str, str]:
    ids: dict[str, str] = {}
    for rel, groups in DEFINITIONS.items():
        doc = load(rel)
        for group in groups:
            for ident in doc[group]:
                ids.setdefault(ident, f"{rel}:{group}")
    return ids


def _strings(node: object, out: set[str]) -> None:
    if isinstance(node, dict):
        for value in node.values():
            _strings(value, out)
    elif isinstance(node, list):
        for value in node:
            _strings(value, out)
    elif isinstance(node, str):
        out.add(node)


def references() -> set[str]:
    """Toutes les chaînes qui peuvent nommer un son, hors définitions du catalogue."""
    found: set[str] = set()
    for folder, _, files in os.walk(os.path.join(ROOT, "data")):
        for name in files:
            if not name.endswith(".json"):
                continue
            path = os.path.join(folder, name)
            rel = os.path.relpath(path, ROOT).replace(os.sep, "/")
            if rel in IGNORED:
                continue
            doc = load(rel)
            if rel in DEFINITIONS:
                doc = {k: v for k, v in doc.items() if k not in DEFINITIONS[rel] and not k.startswith("_")}
            else:
                doc = {k: v for k, v in doc.items() if not k.startswith("_")} if isinstance(doc, dict) else doc
            _strings(doc, found)
    quoted = re.compile(r"""["']([A-Za-z0-9_]+)["']""")
    for top in ("game", "core"):
        for folder, _, files in os.walk(os.path.join(ROOT, top)):
            for name in files:
                if name.endswith(".gd"):
                    with open(os.path.join(folder, name), encoding="utf-8", errors="ignore") as fh:
                        found.update(quoted.findall(fh.read()))
    return found


def check() -> list[str]:
    ids = catalogue()
    used = references()
    exceptions = load("tools/sons_non_declenches.json")
    allowed = {e["id"] for e in exceptions["sons"]}
    errors: list[str] = []
    unused = {i for i in ids if i not in used}
    for ident in sorted(unused - allowed):
        errors.append(f"son « {ident} » ({ids[ident]}) : déclenché nulle part (le brancher, le retirer, ou le justifier dans tools/sons_non_declenches.json)")
    for ident in sorted(allowed - unused):
        errors.append(f"exception « {ident} » inutile : ce son est déclenché ou n'existe plus (la retirer de tools/sons_non_declenches.json)")
    if len(exceptions["sons"]) > int(exceptions["plafond"]):
        errors.append(f"sons_non_declenches.json : {len(exceptions['sons'])} entrées pour un plafond de {exceptions['plafond']} (la liste ne peut que raccourcir)")
    for entry in exceptions["sons"]:
        if not str(entry.get("raison", "")).strip():
            errors.append(f"exception « {entry.get('id')} » sans raison")
    return errors


def main(argv: list[str]) -> int:
    if "--liste" in argv:
        used = references()
        for ident, where in sorted(catalogue().items()):
            if ident not in used:
                print(f"{ident}\t{where}")
        return 0
    errors = check()
    for err in errors:
        print(f"ERREUR {err}")
    if not errors:
        print(f"check_sons_utilises : {len(catalogue())} sons du catalogue, tous déclenchés ou justifiés")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
