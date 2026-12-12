"""Mèches plates peintes (cartes) : la technique des jeux du commerce pour les cheveux.

Chaque carte est un ruban qui suit la ligne d'une mèche (racine sur le crâne, pointe au bout),
couché sur la tête (sa face regarde vers l'extérieur) ; sa texture peinte montre un paquet de
deux à quatre locks, avec la transparence entre elles et des cheveux qui s'échappent. Les cartes
se recouvrent en couches : c'est ce qui donne un volume organique, pour peu de triangles.

texture(...) peint l'atlas (une colonne par variante, la racine en v = 0) ; carte(...) bâtit un
ruban dont les sommets portent l'indice du point de la ligne (pour la peau), comme meches.tube.
"""
from __future__ import annotations

import numpy as np

from meches import arc_length, unit


def hex_rgb(value: str) -> np.ndarray:
    return np.array([int(value[i:i + 2], 16) for i in (0, 2, 4)], dtype=np.float32) / 255.0


def _smooth_noise(rng: np.random.Generator, n: int, scale: int) -> np.ndarray:
    """Bruit 1D lissé de [n] valeurs (variations sur [scale] échantillons), entre -1 et 1."""
    knots = rng.uniform(-1.0, 1.0, n // scale + 3)
    x = np.arange(n) / scale
    i = x.astype(int)
    t = x - i
    t = t * t * (3 - 2 * t)
    return knots[i] * (1 - t) + knots[i + 1] * t


def _noise2(rng: np.random.Generator, shape: tuple[int, int], cell: int) -> np.ndarray:
    """Bruit 2D lissé (grille aléatoire agrandie en bicubique), autour de 0."""
    from PIL import Image
    small = rng.uniform(0, 255, (max(shape[0] // cell, 2), max(shape[1] // cell, 2))).astype(np.uint8)
    big = Image.fromarray(small).resize((shape[1], shape[0]), Image.BICUBIC)
    return np.asarray(big, np.float32) / 127.5 - 1.0


def texture(couleur: str, reflet: str, variantes: int = 8, size: int = 1024,
            locks: tuple[int, int] = (2, 4), seed: int = 7) -> np.ndarray:
    """Atlas RGBA (valeurs 0..1) de [variantes] colonnes ; chaque colonne est un paquet de
    locks (nombre tiré dans [locks]) vu de face, racine en haut (v = 0)."""
    rng = np.random.default_rng(seed)
    ss = 2  # peint au double puis réduit : bords lissés
    h, col_w = size * ss, size * ss // variantes
    base, light = hex_rgb(couleur), hex_rgb(reflet)
    rgb = np.broadcast_to(base, (h, size * ss, 3)).astype(np.float32).copy()  # couleur sous le vide
    alpha = np.zeros((h, size * ss), np.float32)
    v = np.linspace(0.0, 1.0, h)[:, None]
    for c in range(variantes):
        x0 = c * col_w
        xs = np.arange(col_w)[None, :].astype(np.float32)
        count = int(rng.integers(locks[0], locks[1] + 1))
        centers = (np.arange(count) + 0.5 + rng.uniform(-0.2, 0.2, count)) / count * col_w
        for k in range(count):
            # Ligne du lock : ondule doucement, s'écarte un peu vers la pointe.
            wob = _smooth_noise(rng, h, h // 5) * col_w * 0.06
            spread = (centers[k] - col_w / 2) * 0.25 * v[:, 0] ** 1.5
            cx = centers[k] + wob + spread
            half = col_w / count * rng.uniform(0.36, 0.42)
            # Épaisseur : irrégulière, un peu plus fine à la pointe, bout arrondi.
            width = half * (1.0 + 0.18 * _smooth_noise(rng, h, h // 9)) * (1.0 - 0.25 * v[:, 0])
            end = rng.uniform(0.86, 0.98)
            cap = np.clip((end - v[:, 0]) / 0.03, 0.0, 1.0)
            width = width * np.sqrt(cap)
            fuzz = _noise2(rng, (h, col_w), 3 * ss) * 0.12  # bord feutré, jamais net
            t = (xs - cx[:, None]) / np.maximum(width[:, None], 1e-3) + fuzz
            inside = np.clip((1.0 - np.abs(t)) * width[:, None] / ss * 1.5, 0.0, 1.0)
            # Torsade : bourrelets en biais, plus nets au centre ; grain des cheveux feutrés.
            phase = (v[:, 0] * h / (half * 1.8)) * np.pi * (1.0 + 0.25 * _smooth_noise(rng, h, h // 6))
            twist = 0.5 + 0.5 * np.sin(phase[:, None] + t * 2.0)
            felt = _noise2(rng, (h, col_w), 6 * ss) * 0.5 + _noise2(rng, (h, col_w), 2 * ss) * 0.5
            grain = rng.normal(0.0, 1.0, (h, col_w)).astype(np.float32)
            shade = np.sqrt(np.clip(1.0 - t * t, 0.0, 1.0))  # rond du lock
            lum = 0.3 + 0.6 * shade * (0.7 + 0.3 * twist) + 0.18 * felt + 0.06 * grain
            color = base[None, None, :] + (light - base)[None, None, :] * np.clip(lum - 0.35, 0, 1)[..., None] * 1.4
            over = inside > alpha[:, x0:x0 + col_w]
            sl = rgb[:, x0:x0 + col_w]
            sl[over] = color[over]
            alpha[:, x0:x0 + col_w] = np.maximum(alpha[:, x0:x0 + col_w], inside)
        # Cheveux échappés : courts traits fins et à moitié transparents sur les bords.
        for _ in range(int(col_w * 1.2)):
            y = int(rng.integers(0, int(h * 0.9)))
            x = float(rng.uniform(0, col_w))
            ang = rng.uniform(-0.9, 0.9) + np.pi / 2
            for s in range(int(rng.integers(6, 22)) * ss):
                yy, xx = int(y + s * np.sin(ang)), int(x + s * np.cos(ang))
                if 0 <= yy < h and 0 <= xx < col_w:
                    if alpha[yy, x0 + xx] < 0.5:
                        rgb[yy, x0 + xx] = base + (light - base) * 0.6
                    alpha[yy, x0 + xx] = max(alpha[yy, x0 + xx], 0.7)
                ang += rng.normal(0, 0.15)
    img = np.concatenate([rgb, alpha[..., None]], axis=-1)
    img = img.reshape(size, ss, size, ss, 4).mean(axis=(1, 3))
    return np.clip(img, 0.0, 1.0)


def carte(points: np.ndarray, width: np.ndarray, center: np.ndarray, variante: int,
          variantes: int) -> dict:
    """Ruban de largeur [width] (par point) le long de [points], couché sur la tête de centre
    [center] : sa largeur est perpendiculaire à la mèche et au rayon de la tête. UV : u dans la
    colonne [variante] de l'atlas, v de 0 (racine) à 1 (pointe)."""
    count = len(points)
    tangent = unit(np.gradient(points, axis=0))
    radial = unit(points - center)
    side = unit(np.cross(tangent, radial))
    normal = unit(np.cross(side, tangent))
    normal = np.where((normal * radial).sum(axis=1, keepdims=True) < 0, -normal, normal)
    half = (width / 2.0)[:, None]
    pos = np.stack([points - side * half, points + side * half], axis=1).reshape(-1, 3)
    nrm = np.repeat(normal, 2, axis=0)
    s = arc_length(points)
    v = s / max(s[-1], 1e-6)
    u0, u1 = variante / variantes, (variante + 1) / variantes
    uv = np.stack([np.tile([u0, u1], count), np.repeat(v, 2)], axis=1)
    tri = []
    for i in range(count - 1):
        a, b, c, d = 2 * i, 2 * i + 1, 2 * i + 2, 2 * i + 3
        tri += [(a, c, b), (b, c, d)]
    return {"pos": pos, "nrm": nrm, "uv": uv.astype(np.float32),
            "tri": np.array(tri, dtype=np.int64), "ring": np.repeat(np.arange(count), 2)}
