"""Lecture stricte d'un JSON de `data/` : une clé écrite deux fois est une erreur (le moteur ne
garde que la dernière, et le premier réglage devient lettre morte sans rien dire)."""
from __future__ import annotations

import json


def unique_keys(pairs: list[tuple]) -> dict:
    keys = [key for key, _ in pairs]
    twice = sorted({key for key in keys if keys.count(key) > 1})
    if twice:
        raise ValueError(f"clé(s) en double : {twice}")
    return dict(pairs)


def read_json(path: str):
    with open(path, encoding="utf-8") as f:
        return json.load(f, object_pairs_hook=unique_keys)
