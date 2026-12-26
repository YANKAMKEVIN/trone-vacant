#!/usr/bin/env python3
"""Textures calculées des Monts Voilés, sans génération ni source extérieure (dessin par le calcul) :

- `assets/decor/monts/textures/roche_fracturee.jpg` et son relief `_normal.jpg` : granit gris cassé en
  éclats de tailles mêlées (pans inclinés, quelques failles), sans motif qui se répète à l'œil ;
- `assets/decor/monts/textures/mer_nuages.jpg` : bancs de nuages vus du dessus ; rouge = hauteur,
  vert = lumière rasante, bleu = détail fin.

Toutes se répètent sans couture. Usage : python3 tools/assets/roche_et_nuages.py"""
import os
import numpy as np
from PIL import Image

OUT = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "decor", "monts", "textures")


def noise(size, cells, seed, octaves=5, gain=0.5):
    """Bruit de valeur répétable, entre 0 et 1."""
    rng = np.random.default_rng(seed)
    total, amp, norm = np.zeros((size, size)), 1.0, 0.0
    for _ in range(octaves):
        grid = rng.random((cells, cells))
        t = np.arange(size) / size * cells
        i = t.astype(int)
        u = t - i
        u = u * u * u * (u * (u * 6 - 15) + 10)
        j = (i + 1) % cells
        a = grid[np.ix_(i, i)] * (1 - u)[None, :] + grid[np.ix_(i, j)] * u[None, :]
        b = grid[np.ix_(j, i)] * (1 - u)[None, :] + grid[np.ix_(j, j)] * u[None, :]
        total += amp * (a * (1 - u)[:, None] + b * u[:, None])
        norm += amp
        amp *= gain
        cells *= 2
    return total / norm


def shards(size, nx, ny, seed, warp, tilt):
    """Éclats : cellules allongées, chacune un pan incliné. Rend (hauteur, distance au bord, teinte)."""
    rng = np.random.default_rng(seed)
    px, py = rng.random((ny, nx)), rng.random((ny, nx))
    gx, gy = rng.normal(0, tilt, (ny, nx)), rng.normal(0, tilt, (ny, nx))
    base, tone = rng.random((ny, nx)), rng.random((ny, nx))
    yy, xx = np.mgrid[0:size, 0:size] / size
    x = (xx + warp[0]) * nx
    y = (yy + warp[1]) * ny
    ix, iy = np.floor(x).astype(int), np.floor(y).astype(int)
    best = np.full((size, size), 9.0)
    second = best.copy()
    height, shade = np.zeros((size, size)), np.zeros((size, size))
    for dy in range(-1, 2):
        for dx in range(-1, 2):
            cx, cy = ix + dx, iy + dy
            k = (cy % ny, cx % nx)
            ox, oy = cx + px[k] - x, cy + py[k] - y
            d = np.maximum(np.abs(ox + 0.35 * oy), np.abs(oy)) * 0.6 + np.hypot(ox, oy) * 0.4
            closer = d < best
            second = np.where(closer, best, np.minimum(second, d))
            height = np.where(closer, base[k] - gx[k] * ox - gy[k] * oy, height)
            shade = np.where(closer, tone[k], shade)
            best = np.where(closer, d, best)
    return height, second - best, shade


def blur(a, radius):
    f = np.fft.fft2(a)
    k = np.fft.fftfreq(a.shape[0]) * a.shape[0]
    g = np.exp(-(k[None, :] ** 2 + k[:, None] ** 2) * 2 * (np.pi * radius / a.shape[0]) ** 2)
    return np.real(np.fft.ifft2(f * g))


def slopes(h):
    return (np.roll(h, -1, 1) - np.roll(h, 1, 1)) / 2, (np.roll(h, -1, 0) - np.roll(h, 1, 0)) / 2


def save(name, array):
    path = os.path.join(OUT, name)
    Image.fromarray((np.clip(array, 0, 1) * 255).astype(np.uint8)).save(path, quality=88)
    print(path, os.path.getsize(path) // 1024, "Ko")


def rock(size=1024):
    warp = [(noise(size, 5, s) - 0.5) * 0.16 + (noise(size, 24, s + 9, 3) - 0.5) * 0.022 for s in (1, 2)]
    big, gap, tone = shards(size, 3, 2, 11, warp, 0.5)
    mid, gap2, tone2 = shards(size, 8, 5, 12, warp, 0.55)
    small, gap3, tone3 = shards(size, 23, 15, 13, warp, 0.6)
    # Les petits éclats ne cassent la roche que par endroits : de grands pans restent lisses.
    broken = np.clip((noise(size, 4, 21, 3) - 0.46) * 6, 0, 1)
    h = blur(big, 1.5) * 1.0 + blur(mid, 1.2) * 0.42 + blur(small, 1.0) * 0.15 * broken + noise(size, 16, 31) * 0.16
    gx, gy = slopes(h * size / 11)
    n = np.dstack([-gx, -gy, np.ones_like(h)])
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    light = np.clip(n @ np.array([-0.42, -0.72, 0.55]), 0, 1)
    hollow = np.clip((h - blur(h, 14)) * 2.2 + 0.5, 0, 1)
    grain = noise(size, 48, 41, 4)
    value = 0.24 + 0.33 * light + 0.18 * hollow + 0.08 * tone + 0.06 * tone2 + 0.12 * (grain - 0.5)
    faults = np.clip(1 - gap2 / 0.05, 0, 1) * np.clip((noise(size, 6, 51, 3) - 0.47) * 8, 0, 1)
    faults = np.maximum(faults, np.clip(1 - gap / 0.028, 0, 1) * 0.9)
    value *= 1 - 0.55 * blur(faults, 0.8)
    warm = np.array([1.03, 1.0, 0.95])
    cold = np.array([0.93, 0.99, 1.08])
    mix = np.clip(noise(size, 3, 61, 4) * 1.6 - 0.3 + 0.3 * (light - 0.5), 0, 1)[..., None]
    lichen = np.clip((noise(size, 9, 71, 5) - 0.6) * 7, 0, 1)[..., None] * 0.28
    rgb = value[..., None] * (warm * mix + cold * (1 - mix))
    rgb = rgb * (1 - lichen) + value[..., None] * np.array([1.12, 1.04, 0.74]) * lichen
    save("roche_fracturee.jpg", rgb)
    save("roche_fracturee_normal.jpg", np.dstack([n[..., 0], -n[..., 1], n[..., 2]]) * 0.5 + 0.5)


def domes(size, cells, seed, warp):
    """Dômes de nuage serrés : la hauteur du plus haut de chaque point."""
    rng = np.random.default_rng(seed)
    px, py = rng.random((cells, cells)), rng.random((cells, cells))
    big = 0.55 + 0.5 * rng.random((cells, cells))
    yy, xx = np.mgrid[0:size, 0:size] / size
    x, y = (xx + warp[0]) * cells, (yy + warp[1]) * cells
    ix, iy = np.floor(x).astype(int), np.floor(y).astype(int)
    top = np.zeros((size, size))
    for dy in range(-2, 3):
        for dx in range(-2, 3):
            k = ((iy + dy) % cells, (ix + dx) % cells)
            d2 = (ix + dx + px[k] - x) ** 2 + (iy + dy + py[k] - y) ** 2
            top = np.maximum(top, np.sqrt(np.clip(big[k] ** 2 - d2, 0, None)))
    return top


def clouds(size=1024):
    warp = [(noise(size, 6, s, 2) - 0.5) * 0.05 for s in (101, 102)]
    swell = noise(size, 3, 111, 3)
    h = 0.7 * swell
    for i, (cells, amp) in enumerate(((6, 0.5), (13, 0.3), (27, 0.16), (56, 0.07))):
        # Un dôme par-dessus l'autre ; les creux entre bancs restent calmes.
        h = h + amp * blur(domes(size, cells, 120 + i, warp), 5.0 / (1 + i)) * np.clip(swell * 2.2 - 0.35, 0.15, 1)
    h = (h - h.min()) / np.ptp(h)
    gx, gy = slopes(blur(h, 2.0) * size / 11)
    light = np.clip(0.6 - 0.2 * gx - 0.26 * gy + 0.9 * (h - blur(h, 30)), 0, 1)
    save("mer_nuages.jpg", np.dstack([h, light, noise(size, 40, 141, 4)]))


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    rock()
    clouds()
