#!/usr/bin/env python3
"""Assemble la bande de gestes lue par planche_combat.py à partir de cases prises dans
plusieurs peintures (Trône vacant 2D) : une pose ratée se repeint seule, les autres restent.

Usage : bande_gestes.py RECETTE.json BANDE.png
Recette : {"gestes": [{"source": "a.png", "grille": [3, 2], "case": 0, "echelle": 1.0}, …]}
`case` compte de gauche à droite puis de haut en bas. `echelle` accorde la taille des corps
entre deux peintures. Les filets clairs entre les cases sont retirés, tous les pieds posés sur
la même ligne et tous les fonds ramenés au même gris.
"""
import json
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

GREY = 216        # gris commun du fond : assez clair pour que nettoyer_planche.py vide les poches
TRIM = 0.012      # part de la case retirée au bord : les filets entre les cases
GAP = 60          # vide entre deux gestes (pixels)
SOLID = 70        # écart au fond (somme des trois canaux) : corps ou arme
FOOT = 24         # vide sous les pieds


def cell(source: str, grid: list[int], index: int) -> np.ndarray:
    """La case [index] de la peinture, sans ses filets."""
    img = np.asarray(Image.open(source).convert("RGB"))
    cols, rows = grid
    w, h = img.shape[1] / cols, img.shape[0] / rows
    c, r = index % cols, index // cols
    mx, my = int(w * TRIM), int(h * TRIM)
    return img[int(r * h) + my:int((r + 1) * h) - my, int(c * w) + mx:int((c + 1) * w) - mx]


def on_grey(img: np.ndarray) -> np.ndarray:
    """Le fond devient exactement [GREY] ; les couleurs du corps ne bougent pas."""
    edge = np.concatenate([img[:8].reshape(-1, 3), img[-8:].reshape(-1, 3)])
    ground = np.median(edge, axis=0)
    far = np.clip((np.abs(img - ground).sum(axis=2) - 12.0) / 48.0, 0.0, 1.0)[:, :, None]
    return np.clip(img + (1.0 - far) * (GREY - ground), 0, 255).astype(np.uint8)


def figure(img: np.ndarray) -> np.ndarray:
    """Le geste seul : la plus grande tache et ce qui la touche, marges coupées."""
    solid = np.abs(img.astype(int) - GREY).sum(axis=2) > SOLID
    labels, n = ndimage.label(ndimage.binary_dilation(solid, iterations=3))
    if n == 0:
        raise SystemExit("case vide")
    sizes = np.bincount(labels.ravel())
    sizes[0] = 0
    body = labels == int(np.argmax(sizes))
    ys, xs = np.where(body)
    if xs.min() == 0 or ys.min() == 0 or xs.max() == body.shape[1] - 1 or ys.max() == body.shape[0] - 1:
        raise SystemExit("un geste touche le bord de sa case : il est coupé")
    out = np.where(body[:, :, None], img, GREY).astype(np.uint8)
    return out[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def build(recipe: dict) -> Image.Image:
    cuts = []
    for pose in recipe["gestes"]:
        cut = Image.fromarray(figure(on_grey(cell(pose["source"], pose["grille"], pose["case"]))))
        k = float(pose.get("echelle", 1.0))
        cuts.append(cut.resize((round(cut.width * k), round(cut.height * k)), Image.LANCZOS))
    height = max(c.height for c in cuts) + FOOT * 2
    strip = Image.new("RGB", (sum(c.width + GAP for c in cuts) + GAP, height), (GREY,) * 3)
    x = GAP
    for cut in cuts:
        strip.paste(cut, (x, height - FOOT - cut.height))
        x += cut.width + GAP
    return strip


def main(argv: list[str]) -> int:
    if len(argv) != 2:
        print(__doc__)
        return 1
    with open(argv[0], encoding="utf-8") as f:
        build(json.load(f)).save(argv[1])
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
