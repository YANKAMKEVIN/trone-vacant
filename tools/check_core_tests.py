#!/usr/bin/env python3
"""Seuil de couverture de la logique pure (`core/`), bloquant en CI.

GDScript n'a pas de mesure de couverture de lignes dans GUT 9.7 : le seuil porte donc sur les
classes. Toute classe de `core/` doit être nommée dans au moins un fichier de `tests/`, sauf
celles de `tools/core_sans_test.txt` (testées seulement à travers le combat). Cette liste ne peut
que raccourcir : une classe nouvelle sans test, ou une classe de la liste devenue testée mais
toujours listée, fait échouer le contrôle.

Usage : tools/check_core_tests.py
"""
from __future__ import annotations

import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EXCEPTIONS = os.path.join(ROOT, "tools", "core_sans_test.txt")


def core_classes(root: str = ROOT) -> dict[str, str]:
    out: dict[str, str] = {}
    for folder, _, files in os.walk(os.path.join(root, "core")):
        for name in sorted(files):
            if name.endswith(".gd"):
                path = os.path.join(folder, name)
                with open(path, encoding="utf-8") as f:
                    m = re.search(r"^class_name (\w+)", f.read(), re.M)
                if m:
                    out[m.group(1)] = os.path.relpath(path, root)
    return out


def tested_words(root: str = ROOT) -> set[str]:
    words: set[str] = set()
    for folder, _, files in os.walk(os.path.join(root, "tests")):
        for name in files:
            if name.endswith(".gd"):
                with open(os.path.join(folder, name), encoding="utf-8") as f:
                    words.update(re.findall(r"\w+", f.read()))
    return words


def exceptions(path: str = EXCEPTIONS) -> set[str]:
    with open(path, encoding="utf-8") as f:
        return {l.strip() for l in f if l.strip() and not l.startswith("#")}


def problems(classes: dict[str, str], words: set[str], allowed: set[str]) -> list[str]:
    out: list[str] = []
    for name, path in sorted(classes.items()):
        if name not in words and name not in allowed:
            out.append(f"{path} : {name} n'est nommée par aucun test (ajouter un test)")
    for name in sorted(allowed):
        if name not in classes:
            out.append(f"core_sans_test.txt : {name} n'existe plus (retirer la ligne)")
        elif name in words:
            out.append(f"core_sans_test.txt : {name} est testée (retirer la ligne)")
    return out


def main() -> int:
    classes = core_classes()
    errors = problems(classes, tested_words(), exceptions())
    for error in errors:
        print(error, file=sys.stderr)
    if errors:
        return 1
    print(f"core/ : {len(classes)} classes, {len(exceptions())} testées seulement via le combat")
    return 0


if __name__ == "__main__":
    sys.exit(main())
