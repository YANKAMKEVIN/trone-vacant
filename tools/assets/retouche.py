#!/usr/bin/env python3
"""Retouche locale d'une planche 2D : dans un rectangle d'une case, les pixels pâles et peu
saturés (halo laissé par un « fantôme » du générateur sur des cheveux, une lame) prennent la
teinte moyenne [param vers] en gardant leur modelé. La rangée miroir (rangée 1 des planches de
combat) reçoit la même retouche, rectangle retourné.

Usage : tools/assets/retouche.py PLANCHE.webp --colonnes=6 --rangees=2 --case=5
        --zone=X0,Y0,X1,Y1 --vers=R,G,B [--miroir] [--seuil=70]
"""
from __future__ import annotations

import sys

import numpy as np
from PIL import Image


def retouch(px: np.ndarray, box: tuple[int, int, int, int], target: np.ndarray, floor: int) -> None:
    x0, y0, x1, y1 = box
    sub = px[y0:y1, x0:x1]
    rgb = sub[:, :, :3]
    mx, mn = rgb.max(axis=2), rgb.min(axis=2)
    pale = (sub[:, :, 3] > 40) & (mx > floor) & ((mx - mn) < 0.3 * np.maximum(mx, 1))
    if not pale.any():
        return
    lum = rgb.mean(axis=2)
    ref = lum[pale].mean()
    shade = (lum / max(ref, 1.0))[:, :, None]
    rgb[pale] = np.clip(target[None, :] * shade[pale], 0, 255)


def main(argv: list[str]) -> int:
    o = {a.split("=")[0]: a.split("=", 1)[1] for a in argv if a.startswith("--") and "=" in a}
    paths = [a for a in argv if not a.startswith("--")]
    if len(paths) != 1 or "--zone" not in o or "--vers" not in o:
        print(__doc__)
        return 2
    img = Image.open(paths[0]).convert("RGBA")
    px = np.asarray(img).astype(np.float32).copy()
    cols, rows = int(o.get("--colonnes", "6")), int(o.get("--rangees", "2"))
    cw, ch = img.width // cols, img.height // rows
    case = int(o["--case"])
    x0, y0, x1, y1 = (int(v) for v in o["--zone"].split(","))
    target = np.array([float(v) for v in o["--vers"].split(",")])
    floor = int(o.get("--seuil", "70"))
    retouch(px, (case * cw + x0, y0, case * cw + x1, y1), target, floor)
    if "--miroir" in argv:
        retouch(px, (case * cw + cw - x1, ch + y0, case * cw + cw - x0, ch + y1), target, floor)
    Image.fromarray(px.astype(np.uint8), "RGBA").save(paths[0], "WEBP", quality=90, method=6)
    print(f"{paths[0]} : case {case} retouchée")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
