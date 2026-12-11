"""Vues de la tête et cuisson de sa texture (lot B3, docs/tech/visage.md).

- `render_view` : vue orthographique de la tête (albédo de la texture d'origine, profondeur),
  celle qu'on envoie à repeindre ;
- `bake` : texture de la nouvelle carte UV ; chaque texel prend la couleur d'origine, puis celle
  des vues repeintes qui le voient de face (poids en cosinus, test de profondeur), fondue vers
  l'origine au bord du morceau (raccord avec le corps).
"""
from __future__ import annotations

import numpy as np

from raster import bilinear, dilate, interpolate, rasterize

# Côté des vues rendues (pixels) et marge autour de la tête [D].
VIEW_PX = 2048
MARGIN = 1.12
# Angles des vues (degrés, 0 = de face, positif = la joue gauche du personnage) [D].
VIEW_YAWS = (0, 40, -40)
# Puissance du cosinus qui pondère une vue, tolérance de profondeur (m) [D].
COS_POWER = 3.0
DEPTH_EPS = 0.004
# Sous le menton, une vue repeinte ne compte que si elle garde la couleur d'origine (écart moyen
# par canal, 0 à 1) : la repeinture invente de la peau là où le modèle porte un col [D].
AGREE = 0.12
CHIN_SOFT = 0.02


def view_basis(yaw_deg: float) -> tuple[np.ndarray, np.ndarray]:
    """(droite de l'image, direction vers la caméra) pour une vue tournée de [yaw_deg]."""
    th = np.radians(yaw_deg)
    toward = np.array([np.sin(th), 0.0, np.cos(th)])
    right = np.array([np.cos(th), 0.0, -np.sin(th)])
    return right, toward


def view_frame(pos: np.ndarray) -> tuple[np.ndarray, float]:
    """Centre et demi-côté (m) du cadre commun à toutes les vues."""
    lo, hi = pos.min(axis=0), pos.max(axis=0)
    return (lo + hi) / 2, float((hi - lo).max()) * MARGIN / 2


def project(pos: np.ndarray, yaw: float, center: np.ndarray, half: float, px: int
            ) -> tuple[np.ndarray, np.ndarray]:
    """Pixels (x, y) et profondeur (plus petit = plus près) des points [pos] dans la vue."""
    right, toward = view_basis(yaw)
    q = pos - center
    xy = np.stack([(q @ right) / half * px / 2 + px / 2, -q[..., 1] / half * px / 2 + px / 2], -1)
    return xy, -(q @ toward)


def render_view(pos: np.ndarray, tri: np.ndarray, corner_uv: np.ndarray, texture: np.ndarray,
                yaw: float, center: np.ndarray, half: float, px: int = VIEW_PX,
                background: float = 0.42) -> tuple[np.ndarray, np.ndarray]:
    """Vue (px, px, 3) de l'albédo d'origine et sa profondeur (inf hors de la tête)."""
    xy, depth = project(pos[tri], yaw, center, half, px)
    tri_id, bary, zbuf = rasterize(xy, depth, px, px)
    image = np.full((px, px, 3), background, dtype=np.float32)
    hit = tri_id >= 0
    uv = np.einsum("kj,kjc->kc", bary[hit], corner_uv[tri_id[hit]])
    image[hit] = bilinear(texture, uv)
    return image, zbuf


def match_tone(painted: np.ndarray, reference: np.ndarray, where: np.ndarray) -> np.ndarray:
    """Ramène moyenne et écart de chaque canal de [painted] sur ceux de [reference] (pixels de
    la tête) : la repeinture garde la teinte de la charte, seul le détail change."""
    out = painted.copy()
    for c in range(3):
        p, r = painted[..., c][where], reference[..., c][where]
        scale = r.std() / max(p.std(), 1e-6)
        out[..., c] = (painted[..., c] - p.mean()) * np.clip(scale, 0.7, 1.4) + r.mean()
    return np.clip(out, 0.0, 1.0)


def align_shift(painted: np.ndarray, reference: np.ndarray, limit: int = 24) -> tuple[int, int]:
    """Décalage entier (dy, dx) qui recale [painted] sur [reference] (corrélation de phase)."""
    a = painted.mean(axis=2) - painted.mean()
    b = reference.mean(axis=2) - reference.mean()
    f = np.fft.fft2(b) * np.conj(np.fft.fft2(a))
    r = np.fft.ifft2(f / np.maximum(np.abs(f), 1e-9)).real
    dy, dx = np.unravel_index(np.argmax(r), r.shape)
    h, w = r.shape
    dy = dy - h if dy > h // 2 else dy
    dx = dx - w if dx > w // 2 else dx
    if abs(dy) > limit or abs(dx) > limit:
        return 0, 0
    return int(dy), int(dx)


def uv_raster(uv: np.ndarray, tri: np.ndarray, w: int, h: int, radius: np.ndarray
              ) -> tuple[np.ndarray, np.ndarray]:
    """Texels de la carte UV (couture : u jusqu'à 1,5, replié sur la texture qui se répète).
    Deux triangles sur le même texel (coques intérieures de Meshy : bouche, yeux, doublures) :
    le plus éloigné du centre de la tête, celui qu'on voit, gagne ([radius] par sommet)."""
    wide = w * 3 // 2
    xy = np.stack([uv[tri, 0] * w, uv[tri, 1] * h], -1)
    wide_id, wide_bary, _ = rasterize(xy, -radius[tri], wide, h)
    tri_id, bary = wide_id[:, :w].copy(), wide_bary[:, :w].copy()
    sub_id, sub_bary = tri_id[:, :wide - w], bary[:, :wide - w]  # vues : écrites dans tri_id
    take = (sub_id < 0) & (wide_id[:, w:] >= 0)
    sub_id[take] = wide_id[:, w:][take]
    sub_bary[take] = wide_bary[:, w:][take]
    return tri_id, bary


def agreement(sample: np.ndarray, base: np.ndarray, low: np.ndarray) -> np.ndarray:
    """Poids (0 à 1) d'un échantillon repeint : 1 au-dessus du menton ([low] = 0), puis d'autant
    plus faible que sa couleur s'écarte de l'origine."""
    gap = np.abs(sample - base).mean(axis=1)
    return (1.0 - low) + low * np.exp(-((gap / AGREE) ** 2))


def bake(uv: np.ndarray, tri: np.ndarray, pos: np.ndarray, nrm: np.ndarray, corner_uv: np.ndarray,
         fade: np.ndarray, texture: np.ndarray, size: tuple[int, int],
         views: list[tuple[float, np.ndarray, np.ndarray]], center: np.ndarray, half: float,
         head_center: np.ndarray, chin: float | None = None) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Texture (h, w, 3) de la carte [uv]. [views] : (angle, image repeinte, profondeur de la
    vue). Sous [chin] (hauteur, m), une vue ne garde que les couleurs proches de l'origine. Rend aussi les UV d'origine de chaque texel (pour cuire le masque) et la couverture."""
    w, h = size
    tri_id, bary = uv_raster(uv, tri, w, h, np.linalg.norm(pos - head_center, axis=1))
    hit = tri_id >= 0
    p = interpolate(pos, tri, tri_id, bary)[hit]
    n = interpolate(nrm, tri, tri_id, bary)[hit]
    n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
    f = interpolate(fade[:, None], tri, tri_id, bary)[hit][:, 0]
    src_uv = np.einsum("kj,kjc->kc", bary[hit], corner_uv[tri_id[hit]])
    base = bilinear(texture, src_uv)
    low = np.zeros(len(p), dtype=np.float32) if chin is None else \
        np.clip((chin - p[:, 1]) / CHIN_SOFT, 0.0, 1.0)
    acc = np.zeros_like(base)
    total = np.zeros(len(base), dtype=np.float32)
    for yaw, image, zbuf in views:
        px = image.shape[0]
        xy, depth = project(p, yaw, center, half, px)
        xi = np.clip(xy[:, 0].astype(np.int64), 0, px - 1)
        yi = np.clip(xy[:, 1].astype(np.int64), 0, px - 1)
        seen = depth <= zbuf[yi, xi] + DEPTH_EPS
        _, toward = view_basis(yaw)
        sample_uv = np.stack([xy[:, 0] / px, xy[:, 1] / px], -1)
        sample = bilinear(image, sample_uv)
        weight = np.clip(n @ toward, 0.0, 1.0) ** COS_POWER * seen * f * agreement(sample, base, low)
        acc += sample * weight[:, None]
        total += weight
    painted = acc / np.maximum(total, 1e-6)[:, None]
    alpha = np.clip(total / 0.5, 0.0, 1.0)[:, None]
    out = np.zeros((h, w, 3), dtype=np.float32)
    out[hit] = base * (1 - alpha) + painted * alpha
    src = np.zeros((h, w, 2), dtype=np.float32)
    src[hit] = src_uv
    return dilate(out, hit, 12), dilate(src, hit, 12), hit
