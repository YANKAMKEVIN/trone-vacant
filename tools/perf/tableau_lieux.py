#!/usr/bin/env python3
"""Tableau Markdown des triangles par lieu, trié du plus lourd au plus léger, d'après la mesure de
`tools/perf/mesure_lieux.gd` (JSON). L'écart est celui au budget du niveau mesuré (data/perf/budget.json).
Une mesure, pas un contrôle : le code de sortie est toujours 0.

Usage : tools/perf/tableau_lieux.py [mesure.json] [--avant=ancienne.json]   (défaut : build/perf/triangles.json)
"""
from __future__ import annotations

import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PEOPLE = ("heros", "compagnons", "recit", "figurants", "faune", "ennemis")


def number(value: int, sign: bool = False) -> str:
    """12345 -> « 12 345 » ; avec `sign`, « +12 345 »."""
    return format(value, "+," if sign else ",").replace(",", " ")


def moment(row: dict) -> str:
    """« prologue, fete (nuit) » : chapitre, fait du récit, éclairage."""
    chapter = "prologue" if row["chapitre"] == 0 else f"ch. {row['chapitre']}"
    words = ", ".join(w for w in (chapter, row["moment"]) if w)
    return f"{words} [{row['eclairage']}]" if row["eclairage"] else words


def table(rows: list[dict], budget: int, before: dict[str, int] | None = None) -> list[str]:
    head = ["lieu", "moment le plus chargé", "décor", *PEOPLE, "personnages", "total", "écart au budget"]
    if before is not None:
        head.insert(-1, "total avant")
    out = ["| " + " | ".join(head) + " |", "|---|---|" + "---:|" * (len(head) - 2)]
    for row in sorted(rows, key=lambda r: (-r["total"], r["lieu"])):
        cells = [row["lieu"], moment(row), number(row["decor"])]
        cells += [number(row[k]) for k in PEOPLE]
        cells += [number(sum(row[k] for k in PEOPLE)), number(row["total"])]
        if before is not None:
            cells.append(number(before[row["lieu"]]) if row["lieu"] in before else "—")
        cells.append(number(row["total"] - budget, sign=True))
        out.append("| " + " | ".join(cells) + " |")
    return out


def load(path: str) -> dict:
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def main(argv: list[str]) -> int:
    before = next((a.split("=", 1)[1] for a in argv if a.startswith("--avant=")), None)
    paths = [a for a in argv if not a.startswith("--")]
    measure = load(paths[0] if paths else os.path.join(ROOT, "build", "perf", "triangles.json"))
    budget = load(os.path.join(ROOT, "data", "perf", "budget.json"))["tiers"][measure["niveau"]]["triangles"]
    old = {r["lieu"]: r["total"] for r in load(before)["lieux"]} if before else None
    over = sum(1 for r in measure["lieux"] if r["total"] > budget)
    print(f"Niveau {measure['niveau']}, budget {number(budget)} triangles : "
          f"{over} lieux sur {len(measure['lieux'])} au-dessus.\n")
    print("\n".join(table(measure["lieux"], budget, old)))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
