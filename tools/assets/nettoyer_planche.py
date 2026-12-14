#!/usr/bin/env python3
"""Nettoie une planche 2D détourée (`assets/deux_d/figures/*.webp`) :

- liseré : les pixels du bord (à demi transparents) gardent la couleur du fond clair d'origine
  et dessinent un trait pâle autour du corps sur un décor sombre. Leur couleur est remplacée par
  celle des pixels pleins voisins, et le bord est rogné d'un pixel ;
- --trous : les zones de fond clair restées pleines à l'intérieur du corps (entre le bras et le
  torse) deviennent transparentes (clair, peu saturé, d'au moins 30 px d'un seul tenant) ;
- --fins : aussi les poches plus petites (2 px : boucle de corde, doigts) et le liseré clair qui les
  borde, sous la tête seulement (les yeux restent) ; planche de marche de quatre rangées ;
  jamais sur un vêtement crème ou blanc (la tunique serait mangée : --trous suffit).

Usage : tools/assets/nettoyer_planche.py PLANCHE.webp [SORTIE.webp] [--trous] [--fins]
"""
from __future__ import annotations

import sys

import numpy as np
from PIL import Image, ImageFilter

# Seuils [D] : bord = alpha sous 235 ; fond clair = valeur au-dessus de 205, saturation sous 0,1.
EDGE, LIGHT, GREY = 235, 205, 0.10
MIN_HOLE = 30
# Petites poches [D] : taille, écart entre couleurs, liseré, part de la rangée prise par la tête.
SMALL_HOLE, SMALL_SPREAD, SMALL_HALO, ROWS, HEAD = 2, 45, 110, 4, 0.25
HALO_SPREAD, SMALL_LIGHT = 58, 150


def box(a: np.ndarray, r: int = 2) -> np.ndarray:
    """Flou en boîte (2r+1) d'un tableau 2D, bords répétés."""
    p = np.pad(a, r, mode="edge")
    c = p.cumsum(0).cumsum(1)
    c = np.pad(c, ((1, 0), (1, 0)))
    k = 2 * r + 1
    s = c[k:, k:] - c[:-k, k:] - c[k:, :-k] + c[:-k, :-k]
    return s / (k * k)


def bleed(rgba: np.ndarray) -> np.ndarray:
    """Couleur des pixels pleins étalée sur le bord (moyenne pondérée par l'opacité)."""
    a = (rgba[:, :, 3] >= EDGE).astype(np.float32)
    rgb = rgba[:, :, :3].astype(np.float32)
    out = rgba.copy()
    acc = rgb * a[:, :, None]
    weight = a.copy()
    for _ in range(3):
        acc = np.dstack([box(acc[:, :, i]) for i in range(3)])
        weight = box(weight)
    edge = (rgba[:, :, 3] > 0) & (rgba[:, :, 3] < EDGE) & (weight > 1e-3)
    col = acc / np.maximum(weight, 1e-3)[:, :, None]
    out[:, :, :3][edge] = np.clip(col[edge], 0, 255).astype(np.uint8)
    return out


def holes(rgba: np.ndarray) -> np.ndarray:
    """Fond clair enfermé dans le corps → transparent."""
    from collections import deque
    rgb = rgba[:, :, :3].astype(np.float32) / 255.0
    mx, mn = rgb.max(axis=2), rgb.min(axis=2)
    sat = (mx - mn) / np.maximum(mx, 1e-3)
    mask = (mx * 255 > LIGHT) & (sat < GREY) & (rgba[:, :, 3] > 0)
    seen = np.zeros(mask.shape, bool)
    out = rgba.copy()
    h, w = mask.shape
    for y0, x0 in zip(*np.where(mask)):
        if seen[y0, x0]:
            continue
        comp, q = [], deque([(y0, x0)])
        seen[y0, x0] = True
        while q:
            y, x = q.popleft()
            comp.append((y, x))
            for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                ny, nx = y + dy, x + dx
                if 0 <= ny < h and 0 <= nx < w and mask[ny, nx] and not seen[ny, nx]:
                    seen[ny, nx] = True
                    q.append((ny, nx))
        if len(comp) >= MIN_HOLE:
            ys, xs = zip(*comp)
            out[list(ys), list(xs), 3] = 0
    return out


def small_holes(rgba: np.ndarray) -> np.ndarray:
    """Petites poches de fond sous la tête, avec le dégradé clair qui les entoure → transparent."""
    from scipy import ndimage
    rgb = rgba[:, :, :3].astype(np.float32)
    mx, mn = rgb.max(axis=2), rgb.min(axis=2)
    full = rgba[:, :, 3] > 0
    pale = (mx - mn < SMALL_SPREAD) & full
    row = rgba.shape[0] // ROWS
    below = (np.arange(rgba.shape[0]) % row) > row * HEAD
    core, n = ndimage.label(pale & (mn > SMALL_LIGHT) & below[:, None])
    sizes = np.bincount(core.ravel(), minlength=n + 1)
    seeds = (core > 0) & (sizes[core] >= SMALL_HOLE)
    fringe = (mx - mn < HALO_SPREAD) & (mn > SMALL_HALO) & full
    halo = ndimage.binary_dilation(seeds, iterations=10, mask=fringe | seeds)
    out = rgba.copy()
    out[:, :, 3][seeds | halo] = 0
    return out


def clean(path: str, out_path: str, with_holes: bool, fine: bool = False) -> None:
    rgba = np.asarray(Image.open(path).convert("RGBA")).copy()
    if with_holes:
        rgba = holes(rgba)
    if fine:
        rgba = small_holes(rgba)
    rgba = bleed(rgba)
    alpha = Image.fromarray(rgba[:, :, 3]).filter(ImageFilter.MinFilter(3))
    rgba[:, :, 3] = np.asarray(alpha)
    Image.fromarray(rgba, "RGBA").save(out_path, "WEBP", quality=90, method=6)


def main(argv: list[str]) -> int:
    args = [a for a in argv[1:] if not a.startswith("--")]
    if not args:
        print(__doc__)
        return 2
    clean(args[0], args[1] if len(args) > 1 else args[0], "--trous" in argv, "--fins" in argv)
    print(f"{args[-1]} nettoyée")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
