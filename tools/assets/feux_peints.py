#!/usr/bin/env python3
"""Lampes et braseros des régions : retire de leurs fichiers la flamme modelée (deux cônes jaunes, un losange à
l'écran), pose un lit de braises à sa place. Le jeu y met la flamme peinte (`game/world/torch_flames.gd`), au même
endroit : `data/decor/feux.json`. Un fichier déjà traité n'est pas touché ; à relancer après une refabrication Blender.

Usage : python3 tools/assets/feux_peints.py [pièce…]"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE / "coiffure")]
from coiffure_a_part import write_glb  # noqa: E402
from glb_alleger import read_glb  # noqa: E402
from piece_glb import FINESSES, Piece  # noqa: E402

ROOT = HERE.parent.parent
TYPES = {5126: "<f4", 5120: "i1", 5122: "<i2", 5123: "<u2", 5121: "u1", 5125: "<u4"}
LARGEURS = {"VEC4": 4, "VEC3": 3, "VEC2": 2, "SCALAR": 1}
ATTRIBUTS = ("POSITION", "NORMAL", "TEXCOORD_0", "COLOR_0")
BRAISE, FER = "ff6a1e", "5a4a40"


def reglages() -> dict:
    feux = json.loads((ROOT / "data/decor/feux.json").read_text(encoding="utf-8"))
    return {nom: r for nom, r in feux.items() if isinstance(r, dict) and "dossier" in r}


def lire(gltf: dict, blob: bytes, index: int) -> np.ndarray:
    a = gltf["accessors"][index]
    vue, sorte, n = gltf["bufferViews"][a["bufferView"]], np.dtype(TYPES[a["componentType"]]), LARGEURS[a["type"]]
    debut, pas = vue.get("byteOffset", 0) + a.get("byteOffset", 0), vue.get("byteStride", sorte.itemsize * n)
    return np.ndarray((a["count"], n), sorte, blob, debut, (pas, sorte.itemsize)).copy()


def morceaux(pos: np.ndarray, tri: np.ndarray) -> np.ndarray:
    """Numéro du morceau d'un seul tenant de chaque triangle."""
    coin = np.unique(np.round(pos, 4), axis=0, return_inverse=True)[1].ravel()[tri]
    nom = np.arange(coin.max() + 1)
    while True:
        bas = nom[coin].min(1)
        avant = nom.copy()
        for k in range(3):
            np.minimum.at(nom, coin[:, k], bas)
        if (nom == avant).all():
            return nom[coin[:, 0]]


def losanges(pos: np.ndarray, uv: np.ndarray, col: np.ndarray, tri: np.ndarray) -> np.ndarray:
    """Triangles des flammes modelées : lueur chaude (pas la turquoise des cristaux), morceau de 24 triangles
    qui finit en pointe en haut comme en bas."""
    nom, garde = morceaux(pos, tri), np.zeros(len(tri), bool)
    for i in np.unique(nom):
        ici = nom == i
        s = np.unique(tri[ici])
        p, c = pos[s], col[s, :3].mean(0)
        if ici.sum() != 24 or 1 - uv[s, 1].min() < 0.5 or c[0] < 1.5 * c[2]:
            continue
        haut, bas = p[p[:, 1] > p[:, 1].max() - 1e-3], p[p[:, 1] < p[:, 1].min() + 1e-3]
        garde |= ici & bool(np.ptp(haut, 0).max() < 0.02 and np.ptp(bas, 0).max() < 0.02)
    return garde


def braises(r: dict) -> Piece:
    piece, (rayon, bas, haut) = Piece(), r["braises"]
    for x, _y, z, _taille in r["feux"]:
        feu = Piece()
        feu.tour([(rayon, bas), (0.0, haut)], 6, BRAISE, True, lueur=0.75)
        creux = 0.06 if r.get("coupe") else max(0.14, rayon * 0.6)
        if r.get("coupelle") or r.get("suspendue") or r.get("coupe"):
            feu.tour([(0.03, bas - creux), (rayon * 1.12 + 0.02, bas + 0.02)], 6, FER)
        if r.get("suspendue"):  # trois chaînes vers le crochet
            for a in 2 * np.pi * np.arange(3) / 3:
                bord = (rayon * 1.1 * np.cos(a), bas, rayon * 1.1 * np.sin(a))
                feu.barre([bord, (0, r["suspendue"], 0)], 0.008 + rayon * 0.05, 3, FER)
        if r.get("coupelle"):
            feu.barre([(0, bas - 0.1, 0), (0, bas - 0.16, -0.3)], 0.025, 4, FER)
        for p, n, u, c, t in zip(feu.pos, feu.nrm, feu.uv, feu.col, feu.tri):
            piece.pos.append(p + [x, 0, z])
            piece.nrm.append(n)
            piece.uv.append(u)
            piece.col.append(c)
            piece.tri.append(t + piece.n)
        piece.n += feu.n
    return piece


def ajoutes(piece: Piece, sortes: list[np.dtype]) -> list[np.ndarray]:
    col = np.clip(np.concatenate(piece.col), 0, 1)
    out = []
    for v, sorte in zip((np.concatenate(piece.pos), np.concatenate(piece.nrm), np.concatenate(piece.uv),
                         np.concatenate([col, np.ones((len(col), 1))], 1)), sortes):
        out.append((v if sorte.kind == "f" else np.round(v * np.iinfo(sorte).max)).astype(sorte))
    return out


def refaire(gltf: dict, blob: bytes, r: dict) -> tuple[dict, bytes, int]:
    """(gltf, blob, triangles retirés) ; tout le tampon est réécrit, sans reste de l'ancienne flamme."""
    retires, corps, vues, acces = 0, b"", [], []
    for noeud in gltf["nodes"]:
        if "mesh" not in noeud:
            continue
        maille = gltf["meshes"][noeud["mesh"]]
        for prim in maille["primitives"]:
            if set(prim["attributes"]) != set(ATTRIBUTS):
                raise ValueError(f"{maille['name']} : attributs inattendus")
            v = [lire(gltf, blob, prim["attributes"][a]) for a in ATTRIBUTS]
            tri = lire(gltf, blob, prim["indices"]).reshape(-1, 3).astype(int)
            uv, col = (x / (np.iinfo(x.dtype).max if x.dtype.kind in "ui" else 1) for x in v[2:])
            feu = losanges(v[0], uv, col, tri)
            retires += int(feu.sum())
            tri = tri[~feu]
            if noeud["name"] == "corps_matiere":
                piece = braises(r)
                neufs = ajoutes(piece, [x.dtype for x in v])
                neufs[3] = neufs[3][:, :v[3].shape[1]]
                tri = np.concatenate([tri, np.concatenate(piece.tri) + len(v[0])])
                v = [np.concatenate([a, b]) for a, b in zip(v, neufs)]
            sommets, tri = np.unique(tri, return_inverse=True)
            prim["donnees"] = [x[sommets] for x in v] + [tri.reshape(-1, 1).astype("<u2" if len(sommets) < 65536 else "<u4")]
    # Un maillage vidé (la flamme seule sur son nœud) disparaît, son nœud reste.
    pleins = [i for i, m in enumerate(gltf["meshes"]) if all(len(p["donnees"][0]) for p in m["primitives"])]
    for noeud in gltf["nodes"]:
        if "mesh" in noeud and noeud["mesh"] not in pleins:
            del noeud["mesh"]
        elif "mesh" in noeud:
            noeud["mesh"] = pleins.index(noeud["mesh"])
    gltf["meshes"] = [gltf["meshes"][i] for i in pleins]
    for prim in (p for m in gltf["meshes"] for p in m["primitives"]):
        ancien = [gltf["accessors"][i] for i in (*(prim["attributes"][a] for a in ATTRIBUTS), prim["indices"])]
        numeros = []
        for a, x in zip(ancien, prim.pop("donnees")):
            genre = next(k for k, t in TYPES.items() if np.dtype(t) == x.dtype)
            plus = {"min": x.min(0).tolist(), "max": x.max(0).tolist()} if "min" in a and a["type"] == "VEC3" else {}
            norme = {"normalized": True} if a.get("normalized") else {}
            octets = x.tobytes()
            vues.append({"buffer": 0, "byteOffset": len(corps), "byteLength": len(octets), "target": 34963 if a["type"] == "SCALAR" else 34962})
            numeros.append(len(acces))
            acces.append({"bufferView": len(vues) - 1, "componentType": genre, "count": len(x), "type": a["type"], **norme, **plus})
            corps += octets + b"\0" * (-len(octets) % 4)
        prim["attributes"], prim["indices"] = dict(zip(ATTRIBUTS, numeros)), numeros[4]
    gltf["accessors"], gltf["bufferViews"], gltf["buffers"] = acces, vues, [{"byteLength": len(corps)}]
    return gltf, corps, retires


def main() -> int:
    for nom, r in reglages().items():
        if sys.argv[1:] and nom not in sys.argv[1:]:
            continue
        for suffixe in FINESSES:
            chemin = ROOT / "assets/decor" / r["dossier"] / f"{nom}{suffixe}.glb"
            gltf, corps, retires = refaire(*read_glb(str(chemin)), r)
            if retires:
                write_glb(str(chemin), gltf, corps)
            print(chemin.name, f"-{retires} triangles" if retires else "déjà traité")
    return 0


if __name__ == "__main__":
    sys.exit(main())
