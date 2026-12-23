#!/usr/bin/env python3
"""Ajuste les coiffes (tools/blender/coiffes.py) à chaque crâne, d'après son maillage : taille par axe et
décalage, écrits dans `accessoires` de data/personnages/modeles.json. À l'œil, bandeaux flottants et casques
sur les yeux étaient passés (23 décembre 2026).

Usage : python3 tools/region/ajuste_coiffes.py [--ecrire]"""
import json
import os
import re
import sys

import numpy as np

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets"))
from glb_alleger import accessor_array, read_glb  # noqa: E402

MODELES = "data/personnages/modeles.json"
# Pièce : demi-axes intérieurs (x, avant-arrière), hauteur de son bord bas devant, recul de son centre,
# hauteur de la coupole (0 : un anneau, épais de `haut`), `pose` : bord au-dessus des sourcils.
PIECES = {
    "bandeau": {"rx": .098, "rz": .120, "bas": .111, "recul": .02, "coupole": 0, "haut": .07},
    "casque": {"rx": .1166, "rz": .1404, "bas": .112, "recul": .02, "coupole": .17},
    "calotte": {"rx": .100, "rz": .121, "bas": .164, "recul": .02, "coupole": .115, "pose": .040},
    "cheche": {"rx": .099, "rz": .120, "bas": .072, "recul": .02, "coupole": .155},
    "chapeau": {"rx": .112, "rz": .112, "bas": .200, "recul": .02, "coupole": .13, "pose": .062},
}
# Haut des sourcils au-dessus de l'os de la tête (m), relevé de face, squelette au repos.
SOURCILS = {"kouassi": .086, "garde_essomba": .108, "tano": .160, "sekou": .100}
AIR = .004


def crane(corps: str) -> np.ndarray:
    """Points de la tête (x, y, z vers l'avant), l'os à l'origine."""
    gltf, blob = read_glb(f"assets/personnages/{corps}/{corps}.glb")
    out = []
    for node in gltf["nodes"]:
        if "mesh" not in node or "skin" not in node:
            continue
        skin = gltf["skins"][node["skin"]]
        names = [gltf["nodes"][k].get("name", "") for k in skin["joints"]]
        bind = accessor_array(gltf, blob, skin["inverseBindMatrices"]).reshape(-1, 4, 4).transpose(0, 2, 1)
        head = next(i for i, n in enumerate(names) if n.endswith("Head"))
        heads = [i for i, n in enumerate(names) if "Head" in n]
        for prim in gltf["meshes"][node["mesh"]]["primitives"]:
            a = prim["attributes"]
            pos, joints, w = (accessor_array(gltf, blob, a[k]) for k in ("POSITION", "JOINTS_0", "WEIGHTS_0"))
            held = (w * np.isin(joints, heads)).sum(1) / np.maximum(w.sum(1), 1e-6) > .6
            out.append((bind[head] @ np.c_[pos[held], np.ones(held.sum())].T).T[:, :3])
    return np.concatenate(out)


def ajuste(piece: str, corps: str) -> tuple[list[float], list[float]]:
    p, points = PIECES[piece], crane(corps)
    base = SOURCILS[corps] + p.get("pose", .008)
    top = points[:, 1].max()
    high = top + .012 - base if p["coupole"] else 0
    zone = points[(points[:, 1] > base) & (points[:, 1] < (top + 1 if high else base + p["haut"]))]
    # Une coupole se resserre en montant : chaque point est ramené à ce qu'il demande au bord.
    grow = 1 / np.sqrt(np.maximum(1 - ((zone[:, 1] - base) / high) ** 2, .02)) if high else np.ones(len(zone))
    middle = (zone[:, 2].min() + zone[:, 2].max()) / 2
    half = max(abs(zone[:, 2] - middle).max(), .05)
    wide = max(abs(zone[:, 0]).max(), .05)
    reach = np.sqrt((zone[:, 0] / wide) ** 2 + ((zone[:, 2] - middle) / half) ** 2) * grow
    k = np.percentile(reach, 99.5)
    sx, sz = (wide * k + AIR) / p["rx"], (half * k + AIR) / p["rz"]
    # Une coupole garde ses proportions quand le crâne lui laisse de la place.
    sy = max(high / p["coupole"], (sx + sz) / 2) if high else (sx + sz) / 2
    return [round(float(v), 3) for v in (sx, sy, sz)], \
        [0, round(float(base - p["bas"] * sy), 3), round(-float(middle + p["recul"] * sz), 3)]  # le corps regarde vers -z


def main() -> None:
    text = open(MODELES, encoding="utf-8").read()
    for who, entry in json.loads(text).items():
        if not isinstance(entry, dict):
            continue
        body = entry.get("corps", who)
        for spec in entry.get("accessoires", []):
            if spec["os"] != "Head" or spec["piece"] not in PIECES or body not in SOURCILS:
                continue
            size, shift = ajuste(spec["piece"], body)
            print(who, spec["piece"], size, shift)
            old = json.dumps(spec, ensure_ascii=False)
            new = json.dumps({**spec, "taille": size, "decalage": shift}, ensure_ascii=False)
            start = re.search(r'"%s": *\{' % re.escape(who), text).start()
            assert old in text[start:], f"{who} : accessoire introuvable tel quel"
            text = text[:start] + text[start:].replace(old, new, 1)
    if "--ecrire" in sys.argv:
        open(MODELES, "w", encoding="utf-8").write(text)


if __name__ == "__main__":
    main()
