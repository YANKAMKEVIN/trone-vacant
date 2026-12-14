#!/usr/bin/env python3
"""Pose une marche peinte de face et de dos (deux rangées de N images sur fond gris uni : en haut
de face, en bas de dos ; la 1re image de chaque rangée est la pose debout) dans les rangées
« bas » (0) et « haut » (3) d'une planche 2D à N colonnes (`data/deux_d/figures.json`).

Même détourage, même échelle et même ligne de sol que `profil_marche.py` : la plus grande image
tient la hauteur des images de face d'origine, pieds sur la ligne de sol d'origine. Les rangées
de profil ne bougent pas.

Usage : tools/assets/face_dos.py DEUX_RANGEES.png PLANCHE.webp SORTIE.webp [--images=5]
        [--coupe=Y]  (ordonnée qui sépare les deux rangées ; par défaut la rangée de fond la plus
                      vide autour du milieu)
"""
from __future__ import annotations

import os
import sys
import tempfile

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))
from profil_marche import ROWS, cells, ground_and_height  # noqa: E402

ROW_DOWN, ROW_UP = 0, 3


def split_row(img: Image.Image) -> int:
    """Ordonnée de la rangée la plus proche du fond uni, dans le tiers central de l'image."""
    a = np.asarray(img.convert("RGB")).astype(int)
    bg = np.median(a[:8].reshape(-1, 3), axis=0)
    off = (np.abs(a - bg).sum(axis=2) > 40).mean(axis=1)
    lo, hi = img.height // 3, img.height * 2 // 3
    return lo + int(np.argmin(off[lo:hi]))


def build(src: str, sheet_path: str, count: int, cut: int | None) -> Image.Image:
    sheet = Image.open(sheet_path).convert("RGBA")
    fw, fh = sheet.width // count, sheet.height // ROWS
    ground, tallest = ground_and_height(sheet, count)
    img = Image.open(src).convert("RGB")
    y = cut if cut is not None else split_row(img)
    out = sheet.copy()
    with tempfile.TemporaryDirectory() as tmp:
        for row, box in ((ROW_DOWN, (0, 0, img.width, y)), (ROW_UP, (0, y, img.width, img.height))):
            part = os.path.join(tmp, f"rangee_{row}.png")
            img.crop(box).save(part)
            for c, cell in enumerate(cells(part, count, None, fw, fh, ground, tallest)):
                out.paste(Image.new("RGBA", (fw, fh), (0, 0, 0, 0)), (c * fw, row * fh))
                out.paste(cell, (c * fw, row * fh))
    return out


def main(argv: list[str]) -> int:
    pos = [a for a in argv if not a.startswith("--")]
    if len(pos) != 3:
        print(__doc__)
        return 2
    count = next((int(a.split("=", 1)[1]) for a in argv if a.startswith("--images=")), 5)
    cut = next((int(a.split("=", 1)[1]) for a in argv if a.startswith("--coupe=")), None)
    build(pos[0], pos[1], count, cut).save(pos[2], quality=90, method=6)
    print(f"planche : {pos[2]}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
