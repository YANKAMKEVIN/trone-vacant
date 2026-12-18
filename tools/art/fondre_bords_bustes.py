#!/usr/bin/env python3
"""Fond les bords coupés net des bustes (planches 4 × 3 de assets/deux_d/bustes/).

Le générateur tronque une épaule au bord de sa case : on y voyait une arête droite à l'écran.
Usage : python3 tools/art/fondre_bords_bustes.py  (idempotent : un bord déjà fondu est laissé).
"""
import glob
import sys

import numpy as np
from PIL import Image

COLUMNS, ROWS = 4, 3
FADE = 44          # largeur du fondu (px)
HARD_SHARE = 0.08  # part de la hauteur opaque sur la colonne extrême : au-delà, c'est une coupe


def fade_cell(cell: np.ndarray) -> bool:
    height, width = cell.shape
    solid = cell > 128
    # Première et dernière colonne visibles : après le fondu elles sont pâles, on ne recommence pas.
    used = np.where((cell > 16).any(axis=0))[0]
    if not len(used):
        return False
    changed = False
    x = np.arange(width, dtype=float)
    for edge, ramp in ((used[0], (x - used[0]) / FADE), (used[-1], (used[-1] - x) / FADE)):
        if solid[:, edge].sum() <= height * HARD_SHARE:
            continue
        weight = np.clip(ramp, 0.0, 1.0)
        weight = weight * weight * (3.0 - 2.0 * weight)
        cell[:] = (cell * weight[None, :]).astype(np.uint8)
        changed = True
    return changed


def main() -> int:
    for path in sorted(glob.glob("assets/deux_d/bustes/*.webp")):
        image = np.array(Image.open(path).convert("RGBA"))
        height, width = image.shape[0] // ROWS, image.shape[1] // COLUMNS
        changed = False
        for row in range(ROWS):
            for column in range(COLUMNS):
                box = image[row * height:(row + 1) * height, column * width:(column + 1) * width, 3]
                changed |= fade_cell(box)
        if changed:
            Image.fromarray(image).save(path, quality=90, method=6, exact=True)
            print("fondu :", path)
    return 0


if __name__ == "__main__":
    sys.exit(main())
