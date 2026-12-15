#!/usr/bin/env python3
"""Découpe une planche de bustes (6 colonnes x 2 lignes, fond blanc) en une planche de
12 expressions détourées (4 colonnes x 3 lignes, fond transparent) pour les dialogues 2D.

Usage : python3 tools/art/decouper_bustes.py SOURCE.png SORTIE.webp [--cellule=512]

L'ordre des cases est celui de data/deux_d/portraits.json (« expressions »). Chaque buste est
détouré (fond blanc relié aux bords), puis tous gardent la même échelle (celle du plus grand) et
le même pied : tête à la même hauteur d'une expression à l'autre. Planche <= 2048 px et 400 Ko.
"""
import sys

import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage

SRC_COLS, SRC_ROWS = 6, 2
OUT_COLS, OUT_ROWS = 4, 3


def cut(cell: Image.Image) -> Image.Image:
    a = np.array(cell.convert("RGB"))
    near = a.min(axis=2) > 234
    lab, _ = ndimage.label(near)
    edge = set(lab[0, :]) | set(lab[-1, :]) | set(lab[:, 0]) | set(lab[:, -1])
    edge.discard(0)
    bg = ndimage.binary_dilation(np.isin(lab, list(edge)), iterations=1)
    fg, _ = ndimage.label(~bg)  # ne garder que le plus grand buste : pas d'éclat du voisin
    sizes = ndimage.sum(np.ones_like(fg), fg, index=range(1, fg.max() + 1))
    keep = 1 + int(np.argmax(sizes)) if len(sizes) else 0
    alpha = np.where(fg == keep, 255, 0).astype(np.uint8)
    alpha = np.array(Image.fromarray(alpha).filter(ImageFilter.GaussianBlur(1.1)))
    return Image.fromarray(np.dstack([a, alpha]), "RGBA")


def _largest_only(cell: Image.Image) -> Image.Image:
    arr = np.array(cell)
    lab, n = ndimage.label(arr[:, :, 3] > 200)
    if n > 1:
        sizes = ndimage.sum(np.ones_like(lab), lab, index=range(1, n + 1))
        keep = ndimage.binary_dilation(lab == 1 + int(np.argmax(sizes)), iterations=4)
        arr[~keep, 3] = 0
    return Image.fromarray(arr, "RGBA")


def main() -> None:
    src, out = sys.argv[1], sys.argv[2]
    size = 512
    for arg in sys.argv[3:]:
        if arg.startswith("--cellule="):
            size = int(arg.split("=")[1])
    sheet = Image.open(src).convert("RGB")
    cw, ch = sheet.width // SRC_COLS, sheet.height // SRC_ROWS
    busts = []
    for i in range(SRC_COLS * SRC_ROWS):
        x, y = (i % SRC_COLS) * cw, (i // SRC_COLS) * ch
        busts.append(cut(sheet.crop((x + 6, y + 6, x + cw - 6, y + ch - 6))))
    boxes = [b.getchannel("A").point(lambda v: 255 if v > 40 else 0).getbbox() for b in busts]
    top = max(bb[3] - bb[1] for bb in boxes)  # plus grand buste : fixe l'échelle commune
    wide = max(bb[2] - bb[0] for bb in boxes)
    # La case épouse le plus grand buste : peu de vide, et la planche tient dans 2048 px.
    size = min(size, int(2040 / (OUT_ROWS * (top / wide) * 1.02)), 2048 // OUT_COLS)
    scale = size * 0.98 / wide
    cell_h = int(top * scale) + 6
    sheet_out = Image.new("RGBA", (size * OUT_COLS, cell_h * OUT_ROWS), (0, 0, 0, 0))
    for i, (bust, bb) in enumerate(zip(busts, boxes)):
        crop = bust.crop(bb)
        crop = crop.resize((round(crop.width * scale), round(crop.height * scale)), Image.LANCZOS)
        if crop.width > size:
            crop = crop.crop(((crop.width - size) // 2, 0, (crop.width - size) // 2 + size, crop.height))
        cell = Image.new("RGBA", (size, cell_h), (0, 0, 0, 0))
        cell.alpha_composite(crop, ((size - crop.width) // 2, cell_h - crop.height))  # pied commun
        cell = _largest_only(cell)  # le rognage d'une épaule trop large peut laisser un éclat
        sheet_out.alpha_composite(cell, ((i % OUT_COLS) * size, (i // OUT_COLS) * cell_h))
    for quality in (88, 82, 76, 70, 64, 58, 52, 46, 40):
        sheet_out.save(out, "WEBP", quality=quality, method=6)
        import os
        if os.path.getsize(out) <= 400 * 1024:
            break
    print(out, sheet_out.size, os.path.getsize(out) // 1024, "Ko, qualité", quality)


if __name__ == "__main__":
    main()
