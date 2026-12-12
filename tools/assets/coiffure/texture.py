"""Textures des coiffures HD (docs/tech/coiffure.md), peintes par le calcul (numpy, sans crédit).

- [meches] : la peau d'une mèche, u autour du tube, v le long ; [torons] torons enroulés en hélice
  (une torsade par tuile : le tube de meches.py suit la même hélice), sillons sombres entre eux,
  fibres fines qui suivent chaque toron, quelques frisottis clairs. Se répète dans les deux sens.
- [ras] : cheveux ras crépus (dessous d'une coiffure, tempes dégradées) : petites boucles serrées,
  se répète dans les deux sens.
Couleurs en hexadécimal sRGB : [base] (le gros de la mèche) et [reflet] (fibres claires).
"""
from __future__ import annotations

import numpy as np


def hex_rgb(value: str) -> np.ndarray:
    value = value.lstrip("#")
    return np.array([int(value[i:i + 2], 16) for i in (0, 2, 4)], dtype=np.float64) / 255.0


def _wrap_noise(size: tuple[int, int], cells: tuple[int, int], rng: np.random.Generator) -> np.ndarray:
    """Bruit de valeur lissé qui se répète (grille [cells], interpolation douce)."""
    h, w = size
    grid = rng.random((cells[0], cells[1]))
    y = np.linspace(0, cells[0], h, endpoint=False)
    x = np.linspace(0, cells[1], w, endpoint=False)
    y0, x0 = np.floor(y).astype(int), np.floor(x).astype(int)
    fy, fx = y - y0, x - x0
    fy, fx = fy * fy * (3 - 2 * fy), fx * fx * (3 - 2 * fx)
    y1, x1 = (y0 + 1) % cells[0], (x0 + 1) % cells[1]
    a = grid[y0][:, x0]
    b = grid[y0][:, x1]
    c = grid[y1][:, x0]
    d = grid[y1][:, x1]
    top = a + (b - a) * fx[None, :]
    bottom = c + (d - c) * fx[None, :]
    return top + (bottom - top) * fy[:, None]


def meches(base: str, reflet: str, torons: int, size: tuple[int, int] = (512, 256),
           seed: int = 7) -> np.ndarray:
    """Texture d'une mèche (h × w × 3, 0 à 1) : [torons] torons, une torsade par tuile."""
    rng = np.random.default_rng(seed)
    h, w = size
    v, u = np.meshgrid(np.linspace(0, 1, h, endpoint=False), np.linspace(0, 1, w, endpoint=False),
                       indexing="ij")
    count = max(torons, 1)
    # Phase le long du toron : la même hélice que le tube (une torsade par tuile, meches.tube).
    phase = count * (u - v / count) if torons else count * u
    # 1 au sommet d'un toron, 0 au sillon ; une mèche ronde (0 toron) n'a pas de sillon.
    ridge = 0.5 + 0.5 * np.cos(2.0 * np.pi * phase) if torons else np.full_like(u, 0.8)
    # Fibres : rayures fines parallèles au toron, troublées par un bruit qui se répète.
    trouble = _wrap_noise(size, (8, 4), rng) * 0.6
    across = (u + v) * 37.0 + trouble * 3.0 if torons else u * 23.0 + trouble * 3.0
    fibres = 0.5 + 0.5 * np.cos(2.0 * np.pi * across)
    grain = _wrap_noise(size, (64, 32), rng)
    light = 0.35 + 0.65 * ridge ** 0.8
    light *= 0.82 + 0.18 * fibres
    light *= 0.85 + 0.3 * grain
    mix = np.clip((ridge - 0.55) * 1.6, 0, 1) * (0.4 + 0.6 * fibres) * grain
    col = hex_rgb(base)[None, None, :] * light[..., None]
    col = col + (hex_rgb(reflet) - hex_rgb(base))[None, None, :] * (mix * 0.55)[..., None]
    groove = np.clip(1.0 - ridge * 3.0, 0, 1)
    col *= (1.0 - 0.45 * groove)[..., None]
    return np.clip(col, 0, 1)


def ras(base: str, reflet: str, size: int = 256, boucles: int = 900, seed: int = 11) -> np.ndarray:
    """Cheveux ras crépus (size × size × 3) : petites boucles serrées, qui se répètent."""
    rng = np.random.default_rng(seed)
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float64)
    light = np.full((size, size), 0.55)
    radius = size / 40.0
    for _ in range(boucles):
        cx, cy = rng.random(2) * size
        r = radius * (0.6 + 0.8 * rng.random())
        dx = (xx - cx + size / 2) % size - size / 2
        dy = (yy - cy + size / 2) % size - size / 2
        d = np.sqrt(dx * dx + dy * dy)
        ring = np.exp(-((d - r) ** 2) / (0.35 * r * r)) * (d < 2.2 * r)
        light = np.maximum(light, 0.45 + 0.55 * ring * (0.6 + 0.4 * rng.random()))
        light -= 0.12 * np.exp(-(d ** 2) / (0.3 * r * r)) * (d < r)
    grain = _wrap_noise((size, size), (32, 32), rng)
    light = np.clip(light * (0.85 + 0.3 * grain), 0.2, 1.0)
    mix = np.clip((light - 0.75) * 2.5, 0, 1)
    col = hex_rgb(base)[None, None, :] * light[..., None]
    col = col + (hex_rgb(reflet) - hex_rgb(base))[None, None, :] * (mix * 0.5)[..., None]
    return np.clip(col, 0, 1)
