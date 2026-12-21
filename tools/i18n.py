#!/usr/bin/env python3
"""Traductions du jeu (docs/tech/traduction.md) : le français est la source, chaque autre langue a
sa table `data/i18n/<langue>/<chemin du fichier>.json` ({ « texte français » : « traduction » }),
et les textes du code (`I18n.t("…")`) vont dans `data/i18n/<langue>/_code.json`.

Usage :
  tools/i18n.py                 contrôle (CI) : aucune traduction manquante, vide ou orpheline,
                                et les mêmes {jetons} / %s des deux côtés
  tools/i18n.py --maj           réécrit les tables dans l'ordre des sources : ajoute les textes
                                manquants avec "" à remplir, retire les orphelins (affichés)
  tools/i18n.py --stats         nombre de textes et de caractères par dossier
  tools/i18n.py --manquants     liste les textes à traduire (fichier, texte)
"""
from __future__ import annotations

import fnmatch
import json
import os
import re
import sys
from collections import Counter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "data")
I18N = os.path.join(DATA, "i18n")
CODE_DIRS = ("core", "game")
CODE_TABLE = "_code.json"
SHOWN_TABLE = "_affichage.json"
CALL = re.compile(r'I18n\.t\(\s*"((?:[^"\\]|\\.)*)"')
# Contrôle des textes en dur : un libellé de bouton ou d'étiquette doit passer par I18n.t("…")
# (littéral, que l'outil lit) ; un I18n.t(<expression>) échappe à l'outil, sauf ceux de la liste.
HARD = re.compile(r'(?:UiStyle\.(?:button|label)|\.text\s*=)\s*\(?\s*"([^"\\]*[A-Za-zÀ-ÿ]{2}[^"\\]*)"')
DYNAMIC = re.compile(r"I18n\.t\(\s*([^\")\s][^\n]*)")
DYNAMIC_OK = ("PauseRules.text(", "StoryDirector.GAME_TITLE")  # textes de data/ (traduits) ou déjà en table
TOKENS = re.compile(r"\{[^{}]*\}|%[-+0-9.]*[sdif%]")


def rules() -> dict:
    with open(os.path.join(I18N, "regles.json"), encoding="utf-8") as f:
        return json.load(f)


class Rules:
    def __init__(self, raw: dict) -> None:
        self.files = raw["fichiers_exclus"]
        self.keys = set(raw["cles_exclues"])
        self.key_patterns = [re.compile(p) for p in raw["motifs_cles_exclues"]]
        self.values = [re.compile(p) for p in raw["motifs_valeurs_exclues"]]
        self.langs = [l for l in raw["langues"] if l != raw["source"]]
        self.shown = set(raw.get("cles_a_l_affichage", []))
        self.sections = set(raw.get("sections_texte", []))

    def file_excluded(self, rel: str) -> bool:
        return any(fnmatch.fnmatch(rel, g) for g in self.files)

    def key_excluded(self, key: str) -> bool:
        return key in self.keys or any(p.search(key) for p in self.key_patterns)

    def translatable(self, text: str, section: bool = False) -> bool:
        if not text.strip() or (not section and any(p.search(text) for p in self.values)):
            return False
        return re.search(r"[A-Za-zÀ-ÿ]", text) is not None


def walk(value, key: str, r: Rules, out: list[str] | None, shown: list[str],
         section: bool = False) -> None:
    """Textes traduisibles de [value] dans l'ordre du fichier (même règle que core/i18n) ; les
    clés « à l'affichage » vont dans [shown], même sous une clé exclue (out = None)."""
    if isinstance(value, dict):
        for k, v in value.items():
            if k in r.shown:
                walk(v, k, r, shown, shown)
            elif not r.key_excluded(k) and out is not None:
                walk(v, k, r, out, shown, section or k in r.sections)
            elif isinstance(v, (dict, list)):
                walk(v, k, r, None, shown)
    elif isinstance(value, list):
        for v in value:
            walk(v, key, r, out, shown, section)
    elif isinstance(value, str) and out is not None and r.translatable(value, section):
        out.append(value)


def unique(items: list[str]) -> list[str]:
    return list(dict.fromkeys(items))


def data_sources(r: Rules, shown: list[str]) -> dict[str, list[str]]:
    out: dict[str, list[str]] = {}
    for folder, dirs, files in os.walk(DATA):
        dirs.sort()
        for name in sorted(files):
            if not name.endswith(".json"):
                continue
            rel = os.path.relpath(os.path.join(folder, name), DATA).replace(os.sep, "/")
            if r.file_excluded(rel):
                continue
            with open(os.path.join(folder, name), encoding="utf-8") as f:
                texts: list[str] = []
                walk(json.load(f), "", r, texts, shown)
            if texts:
                out[rel] = unique(texts)
    return out


def code_sources() -> list[str]:
    texts: list[str] = []
    for d in CODE_DIRS:
        for folder, dirs, files in os.walk(os.path.join(ROOT, d)):
            dirs.sort()
            for name in sorted(files):
                if name.endswith(".gd"):
                    with open(os.path.join(folder, name), encoding="utf-8") as f:
                        for m in CALL.finditer(f.read()):
                            texts.append(json.loads('"' + m.group(1) + '"'))
    return unique(texts)


def code_files():
    for d in CODE_DIRS:
        for folder, dirs, files in os.walk(os.path.join(ROOT, d)):
            dirs.sort()
            for name in sorted(files):
                if name.endswith(".gd"):
                    yield os.path.join(folder, name)


def hardcoded(files=None) -> list[str]:
    """Libellés affichés en dur (sans I18n.t) et I18n.t à argument non littéral hors liste."""
    out: list[str] = []
    for path in (files if files is not None else code_files()):
        rel = os.path.relpath(path, ROOT)
        with open(path, encoding="utf-8") as f:
            lines = f.read().splitlines()
        for n, line in enumerate(lines, 1):
            code = line.split("#", 1)[0]
            for m in HARD.finditer(code):
                if "I18n" not in code[:m.start()] and not m.group(1).startswith("["):
                    out.append(f"{rel}:{n} : texte en dur « {m.group(1)[:50]} » (passer par I18n.t)")
            for m in DYNAMIC.finditer(code):
                if not m.group(1).startswith(DYNAMIC_OK):
                    out.append(f"{rel}:{n} : I18n.t(<expression>) : l'outil ne voit pas le texte "
                               "(écrire I18n.t(\"…\") à l'appel)")
    return out


def sources(r: Rules) -> dict[str, list[str]]:
    shown: list[str] = []
    out = data_sources(r, shown)
    out[CODE_TABLE] = code_sources()
    out[SHOWN_TABLE] = unique(shown)
    return out


def table_path(lang: str, rel: str) -> str:
    return os.path.join(I18N, lang, rel)


def load_table(lang: str, rel: str) -> dict[str, str]:
    path = table_path(lang, rel)
    if not os.path.exists(path):
        return {}
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def tables(lang: str) -> list[str]:
    base = os.path.join(I18N, lang)
    out: list[str] = []
    for folder, _, files in os.walk(base):
        for name in files:
            if name.endswith(".json"):
                out.append(os.path.relpath(os.path.join(folder, name), base).replace(os.sep, "/"))
    return sorted(out)


def tokens(text: str) -> Counter:
    return Counter(TOKENS.findall(text))


def check(r: Rules) -> int:
    src = sources(r)
    errors: list[str] = hardcoded()
    for lang in r.langs:
        for rel, texts in src.items():
            table = load_table(lang, rel)
            for t in texts:
                tr = table.get(t)
                if not isinstance(tr, str) or not tr.strip():
                    errors.append(f"{lang}/{rel} : manquant « {t[:70]} »")
                elif tokens(t) != tokens(tr):
                    errors.append(f"{lang}/{rel} : jetons différents dans « {t[:60]} » → « {tr[:60]} »")
            for t in table:
                if t not in texts:
                    errors.append(f"{lang}/{rel} : orphelin « {t[:70]} » (texte source changé ou retiré)")
        for rel in tables(lang):
            if rel not in src:
                errors.append(f"{lang}/{rel} : table sans fichier source")
    for e in errors[:200]:
        print(e, file=sys.stderr)
    if errors:
        print(f"\n{len(errors)} problème(s) de traduction. Corriger : python3 tools/i18n.py --maj, "
              "puis remplir les \"\" (règle dans CLAUDE.md).", file=sys.stderr)
        return 1
    n = sum(len(t) for t in src.values())
    print(f"Traductions complètes : {n} textes × {len(r.langs)} langue(s) ({', '.join(r.langs)})")
    return 0


def update(r: Rules) -> int:
    src = sources(r)
    for lang in r.langs:
        for rel, texts in src.items():
            old = load_table(lang, rel)
            new = {t: old.get(t, "") for t in texts}
            for t, tr in old.items():
                if t not in new and tr:
                    print(f"orphelin retiré {lang}/{rel} : « {t} » → « {tr} »")
            if new != old or list(new) != list(old):
                path = table_path(lang, rel)
                os.makedirs(os.path.dirname(path), exist_ok=True)
                with open(path, "w", encoding="utf-8") as f:
                    json.dump(new, f, ensure_ascii=False, indent=1)
                    f.write("\n")
        for rel in tables(lang):
            if rel not in src:
                os.remove(table_path(lang, rel))
                print(f"table retirée {lang}/{rel}")
    return 0


def missing(r: Rules) -> int:
    for lang in r.langs:
        for rel, texts in sources(r).items():
            table = load_table(lang, rel)
            for t in texts:
                if not str(table.get(t, "")).strip():
                    print(f"{lang}/{rel}\t{t}")
    return 0


def stats(r: Rules) -> int:
    per: Counter = Counter()
    chars: Counter = Counter()
    for rel, texts in sources(r).items():
        group = "/".join(rel.split("/")[:2]) if "/" in rel else rel
        per[group] += len(texts)
        chars[group] += sum(len(t) for t in texts)
    for g, n in sorted(chars.items(), key=lambda x: -x[1]):
        print(f"{g:40} {per[g]:6} textes {n:8} caractères")
    print(f"{'total':40} {sum(per.values()):6} textes {sum(chars.values()):8} caractères")
    return 0


def main(argv: list[str]) -> int:
    r = Rules(rules())
    if "--maj" in argv:
        return update(r)
    if "--stats" in argv:
        return stats(r)
    if "--manquants" in argv:
        return missing(r)
    return check(r)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
