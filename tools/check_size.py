#!/usr/bin/env python3
"""Garde-fou de taille : 400 lignes au plus par fichier de code (leçon de Pokemake : pas de
fichier-dieu). Vérifie les scripts GDScript, les shaders et les outils Python du dépôt, hors
modules tiers (addons/).

Usage : tools/check_size.py [--max 400] [--proches]
"""
from __future__ import annotations

import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EXTENSIONS = (".gd", ".gdshader", ".py", ".sh")
# Un fichier à moins de cette marge de la limite est signalé (sans bloquer) : à découper avant qu'il déborde.
NEAR_MARGIN = 15
SKIP_DIRS = {".git", ".godot", "addons", "build", "android", "node_modules"}


def main(argv: list[str]) -> int:
    limit = int(argv[argv.index("--max") + 1]) if "--max" in argv else 400
    over: list[tuple[int, str]] = []
    near: list[tuple[int, str]] = []
    checked = 0
    for folder, dirs, files in os.walk(ROOT):
        dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
        for name in files:
            if not name.endswith(EXTENSIONS):
                continue
            path = os.path.join(folder, name)
            with open(path, encoding="utf-8") as f:
                lines = sum(1 for _ in f)
            checked += 1
            if lines > limit:
                over.append((lines, os.path.relpath(path, ROOT)))
            elif lines >= limit - NEAR_MARGIN:
                near.append((lines, os.path.relpath(path, ROOT)))
    for lines, path in sorted(over, reverse=True):
        print(f"{path} : {lines} lignes (> {limit}) — découper en modules", file=sys.stderr)
    if near and "--proches" in argv:
        for lines, path in sorted(near, reverse=True):
            print(f"{path} : {lines} lignes, proche de {limit} — à découper", file=sys.stderr)
    if over:
        return 1
    print(f"{checked} fichiers de code, tous ≤ {limit} lignes")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
