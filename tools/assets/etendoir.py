#!/usr/bin/env python3
"""Étendoir du faubourg des teinturiers (assets/decor/capitale/etendoir*.glb) : trois pagnes tissés pendus à une
perche. Les motifs (losanges et triangles gravés des murs d'Ekondo, rayures) sont découpés dans le maillage, une
couleur franche par fil : ni texture, ni dégradé flou. Une seule épaisseur : la matière éclaire les deux faces.

Usage : python3 tools/assets/etendoir.py"""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE)]
from piece_glb import Piece, exporter  # noqa: E402

DOSSIER = HERE.parent.parent / "assets/decor/capitale"
BOIS, CORDE = "6b4630", "b08a55"
INDIGO, NUIT, IVOIRE, POURPRE, OCRE, BRIQUE = "4c5c88", "2e3856", "d9cbaa", "6a4260", "b08a4e", "8c4c38"
PERCHE = 4.2
LARGE, LONG = 2.5, 3.0
COLONNES = {2: 7, 1: 5, 0: 3}
# Chaque pagne, de haut en bas : (motif, part de la longueur, fond, dessin).
PAGNES = [
    [("uni", 0.14, INDIGO, None), ("uni", 0.03, IVOIRE, None), ("losange", 0.17, NUIT, IVOIRE), ("uni", 0.03, IVOIRE, None),
     ("uni", 0.17, INDIGO, None), ("uni", 0.03, IVOIRE, None), ("losange", 0.17, NUIT, IVOIRE), ("uni", 0.03, IVOIRE, None),
     ("uni", 0.16, INDIGO, None), ("uni", 0.07, NUIT, None)],
    [("uni", 0.12, POURPRE, None), ("triangle", 0.14, POURPRE, OCRE), ("uni", 0.04, OCRE, None), ("uni", 0.16, POURPRE, None),
     ("losange", 0.2, POURPRE, OCRE), ("uni", 0.16, POURPRE, None), ("uni", 0.04, OCRE, None), ("triangle", 0.14, OCRE, POURPRE)],
    [("uni", 0.1, OCRE, None), ("uni", 0.05, BRIQUE, None), ("uni", 0.05, OCRE, None), ("uni", 0.05, BRIQUE, None), ("losange", 0.18, OCRE, BRIQUE),
     ("uni", 0.05, BRIQUE, None), ("uni", 0.1, OCRE, None), ("triangle", 0.15, OCRE, INDIGO), ("uni", 0.05, INDIGO, None),
     ("uni", 0.15, OCRE, None), ("uni", 0.07, BRIQUE, None)],
]


def tombe(u: np.ndarray, v: np.ndarray, k: int) -> np.ndarray:
    """Point du pagne [k] : u de 0 à 1 en largeur, v de 0 (perche) à 1 (bas) ; des plis qui s'ouvrent vers le bas."""
    x = -4.25 + 3.0 * k + LARGE * u
    pli = np.sin(u * 13 + k * 2.1) * 0.075 + np.sin(u * 5.3 - k + v * 1.5) * 0.09
    creux = 0.05 * np.sin(np.pi * u) * (1 - v)
    return np.stack([x + 0.03 * np.sin(v * 4 + k) * v, PERCHE + 0.085 - creux - LONG * v, 0.02 + pli * np.sqrt(np.maximum(v, 0)) * 1.15], -1)


def tendu(u: np.ndarray, v: np.ndarray, k: int, n: int) -> np.ndarray:
    """[tombe] tendu entre ses [n] colonnes : deux rangs voisins se touchent partout, sans jour entre eux."""
    i = np.clip(np.floor(u * n), 0, n - 1)
    t = (u * n - i)[..., None]
    return tombe(i / n, v, k) * (1 - t) + tombe((i + 1) / n, v, k) * t


def normale(u: np.ndarray, v: np.ndarray, k: int) -> np.ndarray:
    e = 1e-3
    return np.cross(tombe(u, v + e, k) - tombe(u, v - e, k), tombe(u + e, v, k) - tombe(u - e, v, k))


def poser(p: Piece, k: int, colonnes: int, uv: np.ndarray, tri: list, couleur: str) -> None:
    u, v = uv[:, 0], uv[:, 1]
    nrm = normale(u, v, k)
    nrm = np.where(nrm[:, 2:] < 0, -nrm, nrm)
    fond = np.sin(u * 13 + k * 2.1)  # creux des plis plus sombres
    p.ajouter(tendu(u, v, k, colonnes), nrm, tri, couleur, ton=0.8 + 0.2 * fond)


def pagne(p: Piece, k: int, finesse: int) -> None:
    n = COLONNES[finesse]
    haut = 0.0
    total = sum(b[1] for b in PAGNES[k])
    for motif, part, fond, dessin in PAGNES[k]:
        bas = haut + part / total
        u0, u1 = np.arange(n) / n, (np.arange(n) + 1) / n
        m, milieu = (u0 + u1) / 2, (haut + bas) / 2
        if motif == "uni" or (finesse == 0 and motif == "triangle"):
            u = np.arange(n + 1) / n
            uv = np.concatenate([np.stack([u, np.full(n + 1, haut)], 1), np.stack([u, np.full(n + 1, bas)], 1)])
            poser(p, k, n, uv, [t for i in range(n) for t in ((i, i + 1, n + 2 + i), (i, n + 2 + i, n + 1 + i))], fond)
        for i in range(n) if motif != "uni" and not (finesse == 0 and motif == "triangle") else []:
            a, b, c = u0[i], u1[i], m[i]
            if motif == "triangle":
                poser(p, k, n, np.array([(a, haut), (b, haut), (a, bas), (c, haut), (b, bas)]), [(0, 3, 2), (3, 1, 4)], fond)
                poser(p, k, n, np.array([(c, haut), (a, bas), (b, bas)]), [(0, 1, 2)], dessin)
            else:
                losange = np.array([(c, haut), (b, milieu), (c, bas), (a, milieu)])
                poser(p, k, n, losange, [(0, 1, 2), (0, 2, 3)], dessin)
                for x, y in ((a, haut), (b, haut), (b, bas), (a, bas)):
                    poser(p, k, n, np.array([(x, y), (c, y), (x, milieu)]), [(0, 1, 2)], fond)
                if finesse:  # cœur du losange, au fil du fond
                    coeur = np.array([c, milieu]) + (losange - [c, milieu]) * 0.42
                    q = tendu(coeur[:, 0], coeur[:, 1], k, n)
                    for cote in (0.006, -0.006):
                        p.ajouter(q + [0, 0, cote], np.tile([0, 0, np.sign(cote)], (4, 1)), [(0, 1, 2), (0, 2, 3)], fond)
        haut = bas
    if finesse:  # franges
        pas = 2 * n
        for i in range(pas):
            a, b = (i + 0.12) / pas, (i + 0.88) / pas
            poser(p, k, n, np.array([(a, 1.0), (b, 1.0), ((a + b) / 2, 1.045)]), [(0, 1, 2)], PAGNES[k][-1][2])


def batir(p: Piece, finesse: int) -> None:
    cotes = (4, 6, 8)[finesse]
    for i, x in enumerate((-4.5, -1.5, 1.5, 4.5)):
        ligne = [(x, -0.4, 0), (x + 0.03 * (-1) ** i, 2.0, 0.02), (x, 4.42, 0)]
        p.barre(ligne[:: 1 if finesse else 2], [0.1, 0.09, 0.075][:: 1 if finesse else 2], cotes, BOIS, lambda y: np.clip(0.6 + 0.12 * y, 0, 1))
        if finesse:
            debut = len(p.pos)
            p.tour([(0.082, 4.06), (0.13, 4.2), (0.082, 4.33)], cotes, CORDE)
            p.pos[debut:] = [q + [x, 0, 0] for q in p.pos[debut:]]  # la ligature entoure son mât
    p.barre([(-4.8, PERCHE, 0), (0, PERCHE + 0.03, 0), (4.8, PERCHE, 0)][:: 1 if finesse else 2], 0.06, (4, 6, 6)[finesse], BOIS)
    for k in range(3):
        pagne(p, k, finesse)


if __name__ == "__main__":
    print(exporter("etendoir", DOSSIER, batir))
