#!/usr/bin/env python3
"""Torchère des Monts et du camp de l'Aube (assets/decor/monts/torchere*.glb) : socle de pierre taillée, mât de
bois lié de corde, panier de fer ouvert sur ses braises. La flamme n'est pas dans le modèle : le jeu y pose la
flamme peinte des torches (`game/world/torch_flames.gd`).

Usage : python3 tools/assets/torchere.py"""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE)]
from piece_glb import Piece, exporter  # noqa: E402

DOSSIER = HERE.parent.parent / "assets/decor/monts"
PIERRE, BOIS, CORDE, FER, BRAISE, CHARBON = "8f8474", "6b4630", "b08a55", "5a4a40", "ff6a1e", "1d1614"
# Mesures du modèle ; les régions le posent à la moitié (mât de 1,2 m) [D].
RIM = 2.42
BARREAUX = {2: 8, 1: 6, 0: 0}


def pied(y: np.ndarray) -> np.ndarray:
    return np.clip(0.62 + 0.5 * y, 0.55, 1.0)


def batir(p: Piece, finesse: int) -> None:
    cotes = (4, 6, 8)[finesse]
    socle = [(0.34, -0.9), (0.28, 0.2), (0.17, 0.32), (0.0, 0.33)]
    p.tour(socle if finesse else [socle[0], socle[2]], (4, 6, 6)[finesse], PIERRE, True, 0.3, pied)
    p.barre([(0, 0.25, 0), (0.012, 1.1, 0.01), (0, 2.0, 0)][:: 1 if finesse else 2], 0.07, cotes, BOIS, lambda y: np.clip(0.5 + 0.35 * y, 0, 1))
    if finesse:
        for y in (0.62, 1.55):
            p.tour([(0.078, y - 0.07), (0.1, y), (0.078, y + 0.07)], cotes, CORDE)
    p.tour([(0.06, 1.94), (0.19, 2.08), (0.215, 2.16)] if finesse else [(0.07, 1.94), (0.28, RIM)], cotes, FER)
    p.tour([(0.2, 2.13), (0.0, 2.27)], (4, 6, 8)[finesse], BRAISE, True, lueur=0.75)
    for i in range(BARREAUX[finesse]):
        a = 2 * np.pi * i / BARREAUX[finesse]
        d, t = np.array([np.cos(a), 0, np.sin(a)]), np.array([-np.sin(a), 0, np.cos(a)]) * 0.017
        lignes = [d * r + [0, y, 0] for r, y in ((0.2, 2.1), (0.262, 2.28), (0.255, RIM + 0.03), (0.3, RIM + 0.1))]
        pos = np.concatenate([[q - t, q + t] for q in lignes])
        n = len(lignes)
        p.ajouter(pos, np.tile(d + [0, -0.15, 0], (2 * n, 1)), [t for k in range(n - 1) for t in ((2 * k, 2 * k + 1, 2 * k + 3), (2 * k, 2 * k + 3, 2 * k + 2))], FER)
    if finesse:
        for r, y in ((0.262, 2.26), (0.258, RIM)):
            p.tour([(r, y - 0.022), (r + 0.004, y + 0.022)], cotes, FER)
        for i in range(3):  # bûches noircies qui dépassent du panier
            a = 0.5 + 2.1 * i
            p.barre([(0.14 * np.cos(a), 2.14, 0.14 * np.sin(a)), (-0.07 * np.cos(a), 2.46, -0.07 * np.sin(a))], [0.045, 0.03], 4, CHARBON)


if __name__ == "__main__":
    print(exporter("torchere", DOSSIER, batir))
