#!/usr/bin/env python3
"""Contrôle du mixage (CI, sans ffmpeg) : chaque son des données joue dans la plage de sa
famille (data/audio/mixage.json), aucun ne dépasse la crête permise, les rapports entre
familles tiennent, et chaque fichier de assets/audio a une mesure à jour dans
data/audio/niveaux.json (empreinte identique). Un son changé ou ajouté sans nouvelle mesure
est refusé : lancer `python3 tools/audio/mesure_niveaux.py` puis, si besoin, `--corriger`.

Usage : tools/check_audio.py
Détail : docs/tech/mixage.md.
"""
from __future__ import annotations

import json
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "audio"))
import niveaux as nv  # noqa: E402

FAMILY_KEYS = {"mesure", "cible_lufs", "tolerance_lu"}
MEASURES = {"integre", "crete_momentanee"}


def check_schema(mixage: dict, entries: list[dict]) -> list[str]:
    errors: list[str] = []
    ids = {e["id"] for e in entries}
    for name, fam in mixage.get("familles", {}).items():
        missing = FAMILY_KEYS - fam.keys()
        if missing:
            errors.append(f"famille {name} : clés manquantes {sorted(missing)}")
        elif fam["mesure"] not in MEASURES:
            errors.append(f"famille {name} : mesure « {fam['mesure']} » inconnue")
    for section in ("ecarts", "exceptions"):
        for ident in mixage.get(section, {}):
            if ident not in ids:
                errors.append(f"{section} : « {ident} » ne désigne aucun son des données")
    for ident, exc in mixage.get("exceptions", {}).items():
        if "plancher_lufs" not in exc or not exc.get("raison"):
            errors.append(f"exceptions : « {ident} » sans plancher_lufs ou sans raison")
    fams = mixage.get("familles", {})
    for r in mixage.get("rapports", []):
        for key in ("famille", "reference"):
            if r.get(key) not in fams:
                errors.append(f"rapports : famille « {r.get(key)} » inconnue")
    return errors


def check_files(mesures: dict, entries: list[dict]) -> list[str]:
    errors: list[str] = []
    for e in entries:
        for res in e["fichiers"]:
            if not os.path.exists(nv.res_to_path(res)):
                errors.append(f"{e['id']} ({e['source']}) : fichier absent {res}")
    for base, _dirs, files in os.walk(nv.AUDIO_ASSETS):
        for name in files:
            if not name.endswith((".ogg", ".wav", ".mp3")):
                continue
            path = os.path.join(base, name)
            res = "res://" + os.path.relpath(path, nv.ROOT).replace(os.sep, "/")
            m = mesures.get(res)
            if m is None:
                errors.append(f"{res} : jamais mesuré (python3 tools/audio/mesure_niveaux.py)")
            elif m.get("sha1") != nv.sha1(path):
                errors.append(f"{res} : changé depuis sa mesure "
                              "(python3 tools/audio/mesure_niveaux.py)")
    for res in mesures:
        if not os.path.exists(nv.res_to_path(res)):
            errors.append(f"{nv.MESURES} : mesure d'un fichier disparu {res}")
    return errors


def main() -> int:
    mixage = nv.load_json(nv.MIXAGE)
    mesures = nv.load_json(nv.MESURES).get("fichiers", {})
    entries = nv.inventory()
    errors = check_schema(mixage, entries) + check_files(mesures, entries)
    if not errors:
        errors = nv.check(entries, mesures, mixage)
    for err in errors:
        print(f"ERREUR {err}")
    if errors:
        print(f"check_audio : {len(errors)} erreur(s) — docs/tech/mixage.md")
        return 1
    means = nv.family_means(entries, mesures, mixage)
    print(f"check_audio : {len(entries)} sons dans leur plage, aucune crête au-dessus de "
          f"{mixage['crete_max_dbtp']} dBTP ({json.dumps(means, ensure_ascii=False)})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
