#!/usr/bin/env python3
"""Ressources inutilisées de l'appli 2D (`assets/deux_d`) : une image que ni le code, ni les
données, ni les scènes ne nomment alourdit l'APK sans rien montrer. Contrôle aussi qu'aucun
`.import` ne reste sans sa source. Une image est « utilisée » si son chemin, son nom de fichier
ou son nom sans extension (mot entier) apparaît dans un texte du dépôt.

Usage : tools/check_unused_2d.py [--liste]
"""
from __future__ import annotations

import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "assets", "deux_d")
SOURCES = ("data", "game", "core", "tests", "tools", "project.godot", "export_presets.cfg")
TEXT = (".gd", ".json", ".tscn", ".tres", ".py", ".sh", ".cfg", ".md", ".godot")
IMAGES = (".webp", ".png", ".jpg", ".jpeg")


def corpus() -> str:
    parts: list[str] = []
    for top in SOURCES:
        path = os.path.join(ROOT, top)
        if os.path.isfile(path):
            parts.append(open(path, encoding="utf-8", errors="ignore").read())
            continue
        for folder, _, files in os.walk(path):
            for name in files:
                if name.endswith(TEXT) and name != "check_unused_2d.py":
                    with open(os.path.join(folder, name), encoding="utf-8", errors="ignore") as f:
                        parts.append(f.read())
    return "\n".join(parts)


def unused(text: str) -> list[str]:
    words = set(re.findall(r"[A-Za-z0-9_]+", text))
    out: list[str] = []
    for folder, _, files in os.walk(ASSETS):
        for name in sorted(files):
            if not name.lower().endswith(IMAGES):
                continue
            if name in text or os.path.splitext(name)[0] in words:
                continue
            out.append(os.path.relpath(os.path.join(folder, name), ROOT))
    return sorted(out)


def orphan_imports() -> list[str]:
    out: list[str] = []
    for folder, _, files in os.walk(ASSETS):
        for name in files:
            if name.endswith(".import") and not os.path.exists(os.path.join(folder, name[:-7])):
                out.append(os.path.relpath(os.path.join(folder, name), ROOT))
    return sorted(out)


def main(argv: list[str]) -> int:
    lost = unused(corpus())
    orphans = orphan_imports()
    for path in lost:
        print(f"{path} : image jamais nommée (supprimer ou référencer)", file=sys.stderr)
    for path in orphans:
        print(f"{path} : .import sans source", file=sys.stderr)
    if lost or orphans:
        return 1
    print("assets/deux_d : aucune image inutilisée, aucun .import orphelin")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
