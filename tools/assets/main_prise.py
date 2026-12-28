#!/usr/bin/env python3
"""Doigts qui se ferment, sans génération : poids et articulations des quatre doigts refaits.

Le squelette Mixamo « sans doigts » ne garde qu'une chaîne (Index1 à 3) pour toute la main. Sur Essomba elle était
tassée sur deux centimètres et à peine pesée : la main restait ouverte derrière le sabre. Ici chaque os prend la place
d'une vraie phalange, et les quatre doigts la suivent ensemble. Les pistes des clips sont des rotations : elles
restent telles quelles. Le repos des trois os est droit (sans torsion), comme les clips le supposent.

Usage : python3 tools/assets/main_prise.py <id>   (réglages : data/personnages/mains.json, `modele`)"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path[:0] = [str(HERE), str(HERE / "coiffure")]
import coiffure_hd as hd  # noqa: E402
import corps_etonde as ce  # noqa: E402
from coiffure_a_part import write_glb  # noqa: E402
from couronne import doux  # noqa: E402
from glb_alleger import accessor_array, read_glb  # noqa: E402

DOIGTS = ("HandIndex1", "HandIndex2", "HandIndex3")


def os_de(gltf: dict) -> dict[str, tuple[int, int]]:
    """Nom court de l'os → (rang dans le squelette, nœud)."""
    return {gltf["nodes"][n]["name"].replace(":", "_").removeprefix("mixamorig_"): (k, n)
            for k, n in enumerate(gltf["skins"][0]["joints"])}


def matrices(gltf: dict, blob: bytes) -> np.ndarray:
    return accessor_array(gltf, blob, gltf["skins"][0]["inverseBindMatrices"]).reshape(-1, 4, 4).transpose(0, 2, 1)


def poids(y: np.ndarray, r: dict) -> np.ndarray:
    """(n, 5) : avant-bras, main, trois phalanges, selon la place [y] le long de la main."""
    f = r["fondu"]
    pas = [doux(y, *r["paume"])] + [doux(y, p - f, p + f) for p in r["phalanges"]]
    reste = [np.ones_like(y)] + pas
    return np.stack([a - b for a, b in zip(reste, pas + [np.zeros_like(y)])], 1)


def refaire(corps: dict, inverses: np.ndarray, os_: dict, r: dict) -> np.ndarray:
    """Écrit les poids dans [corps] et le repos des doigts dans [inverses] ; rend les sommets touchés."""
    touche = np.zeros(len(corps["pos"]), bool)
    pos = np.concatenate([corps["pos"], np.ones((len(corps["pos"]), 1))], 1)
    for cote in ("Left", "Right"):
        rangs = [os_[cote + nom][0] for nom in ("ForeArm", "Hand", *DOIGTS)]
        main = np.linalg.inv(inverses[rangs[1]])
        ici = corps["w"][:, rangs].sum(1) > 0.5
        y = (pos @ inverses[rangs[1]].T)[:, 1]
        ici &= y > r["paume"][0]
        corps["w"][ici] = 0
        corps["w"][np.ix_(ici, rangs)] = poids(y[ici], r)
        touche |= ici
        for rang, place in zip(rangs[2:], r["phalanges"]):
            repos = main.copy()
            repos[:3, 3] = (main @ [0, place, 0, 1])[:3]
            inverses[rang] = np.linalg.inv(repos)
    return touche


def noeuds(gltf: dict, os_: dict, r: dict) -> None:
    for cote in ("Left", "Right"):
        avant = 0.0
        for nom, place in zip(DOIGTS, r["phalanges"]):
            n = gltf["nodes"][os_[cote + nom][1]]
            n["translation"], n["rotation"] = [0.0, place - avant, 0.0], [0.0, 0.0, 0.0, 1.0]
            avant = place


def main(nom: str) -> int:
    r = json.loads((ROOT / "data/personnages/mains.json").read_text(encoding="utf-8"))["mains"][nom]["modele"]
    chemin = ROOT / "assets/personnages" / nom / f"{nom}.glb"
    gltf, blob = read_glb(str(chemin))
    noeud = gltf["nodes"][hd.body_index(gltf)]
    prim = gltf["meshes"][noeud["mesh"]]["primitives"][0]
    corps, inverses, os_ = ce.lire(gltf, blob, noeud), matrices(gltf, blob).copy(), os_de(gltf)
    touche = refaire(corps, inverses, os_, r)
    noeuds(gltf, os_, r)
    sortie = bytearray(blob)
    gltf["meshes"][noeud["mesh"]]["primitives"] = [hd._primitive(gltf, sortie, corps, prim["material"])]
    gltf["skins"][0]["inverseBindMatrices"] = hd._acc(
        gltf, sortie, inverses.transpose(0, 2, 1).reshape(-1, 16).astype(np.float32), "MAT4", 5126, None)
    gltf, propre = hd.compact(gltf, bytes(sortie))
    write_glb(str(chemin), gltf, propre)
    print(json.dumps({"sommets": int(touche.sum()), "triangles": len(corps["tri"])}))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
