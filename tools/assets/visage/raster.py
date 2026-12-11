"""Rastérisation logicielle (numpy) pour le lot B3 « héros de près » (docs/tech/visage.md).

Deux usages, sans carte graphique ni Blender :
- rendre une vue orthographique d'une tête (couleur d'albédo, profondeur) ;
- parcourir les texels d'une nouvelle carte UV (cuisson) en retrouvant, pour chacun, le
  triangle et les coordonnées barycentriques qui le portent.
"""
from __future__ import annotations

import numpy as np


def rasterize(xy: np.ndarray, depth: np.ndarray | None, w: int, h: int
              ) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Triangles [xy] (n, 3, 2) en pixels → (identifiant de triangle (h, w), -1 si vide ;
    barycentriques (h, w, 3) ; profondeur (h, w)). Sans [depth], le dernier triangle gagne
    (carte UV : les îles ne se chevauchent pas)."""
    tri_id = np.full((h, w), -1, dtype=np.int64)
    bary = np.zeros((h, w, 3), dtype=np.float32)
    zbuf = np.full((h, w), np.inf, dtype=np.float32)
    for i in range(len(xy)):
        a, b, c = xy[i]
        x0 = max(int(np.floor(min(a[0], b[0], c[0]))), 0)
        x1 = min(int(np.ceil(max(a[0], b[0], c[0]))), w - 1)
        y0 = max(int(np.floor(min(a[1], b[1], c[1]))), 0)
        y1 = min(int(np.ceil(max(a[1], b[1], c[1]))), h - 1)
        if x1 < x0 or y1 < y0:
            continue
        den = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
        if abs(den) < 1e-12:
            continue
        gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
        l0 = ((b[1] - c[1]) * (gx - c[0]) + (c[0] - b[0]) * (gy - c[1])) / den
        l1 = ((c[1] - a[1]) * (gx - c[0]) + (a[0] - c[0]) * (gy - c[1])) / den
        l2 = 1.0 - l0 - l1
        eps = -1e-4
        inside = (l0 >= eps) & (l1 >= eps) & (l2 >= eps)
        if not inside.any():
            continue
        sub_id = tri_id[y0:y1 + 1, x0:x1 + 1]
        sub_b = bary[y0:y1 + 1, x0:x1 + 1]
        sub_z = zbuf[y0:y1 + 1, x0:x1 + 1]
        if depth is not None:
            z = l0 * depth[i, 0] + l1 * depth[i, 1] + l2 * depth[i, 2]
            inside &= z < sub_z
            sub_z[inside] = z[inside]
        else:
            sub_z[inside] = 0.0
        sub_id[inside] = i
        sub_b[inside] = np.stack([l0, l1, l2], -1)[inside]
    return tri_id, bary, zbuf


def bilinear(image: np.ndarray, uv: np.ndarray) -> np.ndarray:
    """Lit [image] (h, w, c) en flottants aux coordonnées glTF [uv] (…, 2) : origine en haut à
    gauche, répétition hors de [0, 1]."""
    h, w = image.shape[:2]
    x = (uv[..., 0] % 1.0) * w - 0.5
    y = (uv[..., 1] % 1.0) * h - 0.5
    x0 = np.floor(x).astype(np.int64)
    y0 = np.floor(y).astype(np.int64)
    fx = (x - x0)[..., None]
    fy = (y - y0)[..., None]
    x0m, x1m = x0 % w, (x0 + 1) % w
    y0m, y1m = y0 % h, (y0 + 1) % h
    top = image[y0m, x0m] * (1 - fx) + image[y0m, x1m] * fx
    bottom = image[y1m, x0m] * (1 - fx) + image[y1m, x1m] * fx
    return top * (1 - fy) + bottom * fy


def interpolate(values: np.ndarray, tri: np.ndarray, tri_id: np.ndarray, bary: np.ndarray
                ) -> np.ndarray:
    """Valeur par sommet [values] (v, c) interpolée sur chaque pixel couvert (zéro ailleurs)."""
    out = np.zeros(tri_id.shape + (values.shape[1],), dtype=np.float32)
    hit = tri_id >= 0
    corners = values[tri[tri_id[hit]]]  # (k, 3, c)
    out[hit] = np.einsum("kj,kjc->kc", bary[hit], corners)
    return out


def dilate(image: np.ndarray, filled: np.ndarray, steps: int = 8) -> np.ndarray:
    """Étend les texels remplis sur leurs voisins vides (évite les liserés au filtrage)."""
    img = image.copy()
    done = filled.copy()
    for _ in range(steps):
        acc = np.zeros_like(img)
        cnt = np.zeros(done.shape, dtype=np.float32)
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            shifted = np.roll(np.roll(img, dy, 0), dx, 1)
            ok = np.roll(np.roll(done, dy, 0), dx, 1)
            acc[ok] += shifted[ok]
            cnt[ok] += 1
        new = (~done) & (cnt > 0)
        img[new] = acc[new] / cnt[new][:, None]
        done |= new
    return img
