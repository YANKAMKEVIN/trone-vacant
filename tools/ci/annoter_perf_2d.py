#!/usr/bin/env python3
"""Résume build/perf_2d.json (+ perf_2d_fuite.json) en annotations GitHub `::notice`.

Lisibles par l'API REST (check-runs/<id>/annotations) sans télécharger d'artefact.
Usage : python3 tools/ci/annoter_perf_2d.py [dossier_build]  (défaut : build)
"""
import json
import sys
from pathlib import Path

CLES = ("noeuds", "texture_mo", "chargement_ms")


def lire(chemin: Path):
    try:
        return json.loads(chemin.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return None


def lignes(rapport, fuite):
    out = []
    lieux = (rapport or {}).get("lieux", [])
    if lieux:
        pires = ["pire %s=%s (%s %s)" % (k, max(l[k] for l in lieux),
                 *[(m["lieu"], m["moment"]) for m in [max(lieux, key=lambda l: l[k])]][0]) for k in CLES]
        out.append("niveau=%s lieux=%d ; %s" % (rapport.get("niveau"), len(lieux), " ; ".join(pires)))
        for k in CLES:
            top = sorted(lieux, key=lambda l: -l[k])[:5]
            out.append("top5 %s : %s" % (k, ", ".join("%s/%s=%s" % (l["lieu"], l["moment"], l[k]) for l in top)))
    else:
        out.append("perf_2d.json absent ou vide")
    if fuite:
        out.append("fuite apres %s changements : noeuds=%s objets=%s orphelins=%s" % (
            fuite.get("changements"), fuite.get("noeuds"), fuite.get("objets"), fuite.get("orphelins")))
    else:
        out.append("perf_2d_fuite.json absent")
    return out


def main():
    dossier = Path(sys.argv[1] if len(sys.argv) > 1 else "build")
    for ligne in lignes(lire(dossier / "perf_2d.json"), lire(dossier / "perf_2d_fuite.json")):
        print("::notice title=perf_2d::" + ligne)


if __name__ == "__main__":
    main()
