#!/usr/bin/env python3
"""Contrôle du registre des droits (CI) : chaque fichier de `assets/` doit être couvert par une
ligne de `docs/droits/registre.md` (règle 11 du CLAUDE.md : un asset entre dans `assets/` seulement
avec sa ligne). Une ligne désigne ses fichiers par des chemins entre apostrophes inverses :
`assets/dossier/*.webp`, `assets/x/{a,b,c}.glb`, `assets/x/<région>_<moment>.webp`, `assets/x/**`,
ou un dossier (`assets/x/`). `*` et `<…>` valent « n'importe quoi », `{a,b}` et `{1..3}` s'étendent.

Ne comptent pas : les fichiers que Godot fabrique (`.import`, `.uid`), les fichiers cachés.
Un fichier non couvert fait échouer le contrôle : ajouter sa ligne au registre (outil, compte,
date, statut). Une ligne qui ne désigne plus aucun fichier est signalée (avertissement, non bloquante).

Usage : tools/check_droits.py [--liste]   (--liste : affiche aussi les lignes sans fichier)
"""
from __future__ import annotations

import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REGISTRE = os.path.join(ROOT, "docs", "droits", "registre.md")
IGNORED_SUFFIXES = (".import", ".uid")


def expand_braces(pattern: str) -> list[str]:
    m = re.search(r"\{([^{}]*)\}", pattern)
    if not m:
        return [pattern]
    inner = m.group(1)
    rng = re.fullmatch(r"(\d+)\.\.(\d+)", inner)
    options = [str(i) for i in range(int(rng.group(1)), int(rng.group(2)) + 1)] if rng else inner.split(",")
    out: list[str] = []
    for opt in options:
        out += expand_braces(pattern[: m.start()] + opt.strip() + pattern[m.end():])
    return out


def to_globs(token: str) -> list[str]:
    token = token.strip().rstrip(".,;")
    token = re.sub(r"<[^<>]*>", "*", token)
    globs = []
    for g in expand_braces(token):
        if g.endswith("/"):
            g += "**"
        globs.append(g)
    return globs


def registry_patterns(text: str) -> list[str]:
    patterns: list[str] = []
    for token in re.findall(r"`([^`\n]*assets/[^`\n]*)`", text):
        for part in re.split(r"\s+(?:et|ou)\s+|\s*\+\s*", token):
            part = part.strip()
            if part.startswith("assets/"):
                patterns += to_globs(part)
    return patterns


def asset_files() -> list[str]:
    files = []
    for base, dirs, names in os.walk(os.path.join(ROOT, "assets")):
        dirs[:] = [d for d in dirs if not d.startswith(".")]
        for n in names:
            if n.startswith(".") or n.endswith(IGNORED_SUFFIXES):
                continue
            files.append(os.path.relpath(os.path.join(base, n), ROOT).replace(os.sep, "/"))
    return sorted(files)


def _regex(pattern: str) -> re.Pattern[str]:
    """`**` traverse les dossiers, `*` reste dans un dossier."""
    out = ""
    i = 0
    while i < len(pattern):
        if pattern.startswith("**", i):
            out += ".*"
            i += 2
        elif pattern[i] == "*":
            out += "[^/]*"
            i += 1
        else:
            out += re.escape(pattern[i])
            i += 1
    return re.compile(out + r"\Z")


def uncovered(files: list[str], patterns: list[str]) -> list[str]:
    regexes = [_regex(p) for p in patterns]
    return [f for f in files if not any(r.match(f) for r in regexes)]


def unused(files: list[str], patterns: list[str]) -> list[str]:
    return sorted({p for p in patterns if not any(_regex(p).match(f) for f in files)})


def main(argv: list[str]) -> int:
    with open(REGISTRE, encoding="utf-8") as fh:
        patterns = registry_patterns(fh.read())
    files = asset_files()
    missing = uncovered(files, patterns)
    for p in unused(files, patterns) if "--liste" in argv else []:
        print(f"AVERTISSEMENT ligne sans fichier : {p}")
    if missing:
        by_dir: dict[str, int] = {}
        for f in missing:
            by_dir[os.path.dirname(f)] = by_dir.get(os.path.dirname(f), 0) + 1
        for d, n in sorted(by_dir.items()):
            print(f"ERREUR {n} fichier(s) sans ligne au registre des droits dans {d}/ "
                  f"(ex. {os.path.basename(next(f for f in missing if os.path.dirname(f) == d))})")
        print(f"check_droits : {len(missing)} fichier(s) sur {len(files)} sans droit enregistré "
              "(docs/droits/registre.md, section 3)")
        return 1
    print(f"check_droits : {len(files)} fichiers de assets/ couverts par {len(patterns)} motifs du registre")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
