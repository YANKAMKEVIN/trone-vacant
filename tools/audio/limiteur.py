#!/usr/bin/env python3
"""Limiteur doux pour les sons bridés par leur crête (docs/tech/mixage.md).

Un son à l'attaque très sèche ne peut pas monter à son niveau visé sans saturer : sa crête
touche −1 dBTP bien avant. Cet outil retouche seulement ces fichiers (liste calculée par
`niveaux.limiter_plan` à partir de data/audio/mixage.json et data/audio/niveaux.json) : un
limiteur à anticipation (ffmpeg `alimiter`, suréchantillonné ×4 pour viser la crête réelle,
sans changement de niveau ni décalage dans le temps) rabote la crête de quelques décibels, puis
le fichier est réencodé à la même place. Aucun fichier nouveau.

Ensuite : `python3 tools/audio/mesure_niveaux.py --corriger` remonte leurs volume_db.

Usage :
  python3 tools/audio/limiteur.py            montre ce qui serait retouché
  python3 tools/audio/limiteur.py --appliquer retouche les fichiers
Prérequis : ffmpeg avec libvorbis.
"""
from __future__ import annotations

import argparse
import json
import os
import shutil
import subprocess
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import niveaux as nv  # noqa: E402

RATE = 44100
OVERSAMPLE = 4
QUALITY = 5  # libvorbis, comme l'import (tools/audio/importer.py)
TRIES = 6


def _timing(res: str) -> tuple[float, float]:
    """Anticipation et relâchement (ms) : courts pour un coup, plus longs pour une musique ou
    une boucle (pour ne pas faire « pomper » le fond)."""
    if "/musique/" in res or "/monde/" in res:
        return 5.0, 200.0
    return 0.5, 5.0  # coup : rafale de quelques ms, le relâchement court épargne le corps


def limit_file(src: str, dst: str, limit_db: float, attack: float, release: float) -> None:
    limit = min(max(10 ** (limit_db / 20.0), 0.0625), 1.0)
    af = (f"aresample={RATE * OVERSAMPLE},"
          f"alimiter=limit={limit:.6f}:attack={attack}:release={release}:asc=1:level=0:latency=1,"
          f"aresample={RATE}")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", src, "-af", af, "-c:a", "libvorbis",
                    "-q:a", str(QUALITY), "-map_metadata", "-1", dst], check=True)


def apply(res: str, plan: dict, mesure: dict, max_db: float) -> dict:
    """Rabote la crête du fichier jusqu'à ce que l'écart crête − niveau tienne `ecart_max`
    (le niveau baisse un peu avec la crête : on resserre tant qu'il le faut), sans jamais
    raboter plus de `max_db` sous la crête d'origine. Rend la nouvelle mesure."""
    path = nv.res_to_path(res)
    fam = {"mesure": plan["mesure"]}
    floor = mesure["crete_dbtp"] - max_db
    limit_db = max(nv.file_level(mesure, fam) + plan["ecart_max"], floor)
    attack, release = _timing(res)
    with tempfile.TemporaryDirectory() as tmp:
        orig = os.path.join(tmp, "orig.ogg")
        out = os.path.join(tmp, "out.ogg")
        shutil.copyfile(path, orig)
        for _ in range(TRIES):
            limit_file(orig, out, limit_db, attack, release)
            got = nv.measure(out)
            over = got["crete_dbtp"] - nv.file_level(got, fam) - plan["ecart_max"]
            if over <= 0.05 or limit_db <= floor:
                break
            limit_db = max(limit_db - over - 0.1, floor)
        if abs(got["duree_s"] - mesure.get("duree_s", got["duree_s"])) > 0.02:
            raise RuntimeError(f"{res} : la durée a changé ({got['duree_s']} s)")
        shutil.copyfile(out, path)
    got["sha1"] = nv.sha1(path)
    return got


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawTextHelpFormatter)
    ap.add_argument("--appliquer", action="store_true", help="retoucher les fichiers")
    ap.add_argument("--max", type=float, default=6.0, help="réduction de crête maximale (dB)")
    args = ap.parse_args()
    with open(os.path.join(nv.DATA, nv.MESURES), encoding="utf-8") as f:
        mesures = json.load(f)["fichiers"]
    plan = nv.limiter_plan(nv.inventory(), mesures, nv.load_json(nv.MIXAGE))
    for res, p in sorted(plan.items()):
        m = mesures[res]
        gap = m["crete_dbtp"] - nv.file_level(m, p)
        line = (f"{res.replace('res://assets/audio/', ''):42} crête {m['crete_dbtp']:5.1f}"
                f"  écart crête−niveau {gap:4.1f} → {p['ecart_max']:4.1f}")
        if args.appliquer:
            got = apply(res, p, m, args.max)
            line += (f"  | crête {got['crete_dbtp']:5.1f}, écart {got['crete_dbtp'] - nv.file_level(got, p):4.1f},"
                     f" intégré {m['lufs_i']} → {got['lufs_i']}, momentané {m['lufs_m_max']} → {got['lufs_m_max']}")
        print(line)
    print(f"{len(plan)} fichier(s){' retouché(s)' if args.appliquer else ' à retoucher'}",
          file=sys.stderr)
    if args.appliquer and plan:
        print("ensuite : python3 tools/audio/mesure_niveaux.py --corriger", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
