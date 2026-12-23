#!/usr/bin/env python3
"""Sols des Hautes Savanes, calculés sans génération : herbe sèche, latérite, lit de sable, strates.

    python3 tools/assets/sols_savanes.py        # écrit assets/decor/savanes/textures/*.jpg (1024 px)

Chaque texture part d'un relief périodique (bruits, cailloux, fissures, brins), éclairé puis coloré :
elle se raccorde donc exactement à elle-même, dans les deux sens."""
import math
import os

import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import distance_transform_edt, gaussian_filter

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/decor/savanes/textures")
N = 1024
Y, X = np.mgrid[0:N, 0:N]


def noise(rng, scale, slope=2.0, stretch=(1.0, 1.0)):
    """Bruit périodique, de moyenne 0 et d'écart 1 ; `scale` : nombre de motifs par côté."""
    f = np.fft.fft2(rng.standard_normal((N, N)))
    fy, fx = np.meshgrid(np.fft.fftfreq(N) * N * stretch[1], np.fft.fftfreq(N) * N * stretch[0], indexing="ij")
    r = np.hypot(fx, fy)
    out = np.fft.ifft2(f * np.where(r > 0, 1 / (1 + (r / scale) ** slope), 0)).real
    return (out - out.mean()) / out.std()


def blur(a, s):
    return gaussian_filter(a, s, mode="wrap")


def cells(rng, count, jitter=1.0):
    """Distance à la frontière la plus proche d'un pavage de Voronoï périodique, et numéro de la pièce."""
    pts = rng.uniform(0, N, (count, 2))
    best, second, who = np.full((N, N), 1e9), np.full((N, N), 1e9), np.zeros((N, N), int)
    for k, (px, py) in enumerate(pts):
        dx, dy = np.abs(X - px), np.abs(Y - py)
        d = np.hypot(np.minimum(dx, N - dx), np.minimum(dy, N - dy) * jitter)
        near = d < best
        second = np.where(near, best, np.minimum(second, d))
        best, who = np.where(near, d, best), np.where(near, k, who)
    return second - best, who


def pebbles(rng, count, small, large):
    """Cailloux posés : hauteur bombée, masque, et teinte par caillou."""
    h, tone = np.zeros((N, N)), np.zeros((N, N))
    for _ in range(count):
        cx, cy, r = rng.uniform(0, N), rng.uniform(0, N), small + (large - small) * rng.random() ** 3
        a, squash = rng.uniform(0, math.pi), rng.uniform(.55, .95)
        span = int(r * 1.5) + 2
        ix, iy = np.arange(int(cx) - span, int(cx) + span), np.arange(int(cy) - span, int(cy) + span)
        gx, gy = np.meshgrid(ix - cx, iy - cy)
        u, v = gx * math.cos(a) + gy * math.sin(a), (-gx * math.sin(a) + gy * math.cos(a)) / squash
        t = np.arctan2(v, u)
        edge = r * (1 + .10 * np.sin(3 * t + cx) + .07 * np.sin(5 * t + cy))
        dome = np.clip(1 - (np.hypot(u, v) / edge) ** 2, 0, 1) ** .5 * r * .55
        sel = np.ix_(iy % N, ix % N)
        over = dome > h[sel]
        h[sel] = np.where(over, dome, h[sel])
        tone[sel] = np.where(over, rng.uniform(-1, 1), tone[sel])
    return h, tone


def strokes(rng, count, long, width, clump=None):
    """Brins couchés, dessinés deux fois plus grands puis réduits : (épaisseur 0 à 1, clarté)."""
    im = Image.new("L", (N * 2, N * 2), 0)
    d = ImageDraw.Draw(im)
    for _ in range(count):
        x, y = rng.uniform(0, 2 * N, 2)
        if clump is not None and clump[int(y / 2) % N, int(x / 2) % N] < rng.uniform(-1.2, 1.2):
            continue
        a, s = rng.normal(-.9, .55), long * rng.uniform(.5, 1.4)
        bend = rng.normal(0, .35)
        pts = [(x + math.cos(a + bend * t) * s * t * 2, y + math.sin(a + bend * t) * s * t * 2) for t in (0, .33, .66, 1)]
        tone = int(rng.uniform(90, 255))
        for ox in (-2 * N, 0, 2 * N):
            for oy in (-2 * N, 0, 2 * N):
                if min(p[0] for p in pts) + ox < 2 * N and max(p[0] for p in pts) + ox > 0 and min(p[1] for p in pts) + oy < 2 * N and max(p[1] for p in pts) + oy > 0:
                    d.line([(p[0] + ox, p[1] + oy) for p in pts], fill=tone, width=width, joint="curve")
    return np.asarray(im.resize((N, N), Image.LANCZOS), float) / 255


def shade(h, strength):
    """Lumière rasante douce du nord-ouest et creux assombris."""
    gx, gy = np.roll(h, -1, 1) - np.roll(h, 1, 1), np.roll(h, -1, 0) - np.roll(h, 1, 0)
    lit = 1 + strength * (-gx - gy) * .5
    hollow = np.clip((blur(h, 9) - h) * .05, -.12, .35)
    return np.clip(lit, .55, 1.45) * (1 - hollow)


def ramp(t, colors):
    c = np.array([[int(k[i:i + 2], 16) for i in (0, 2, 4)] for k in colors], float)
    t = np.clip(t, 0, 1) * (len(c) - 1)
    i = np.minimum(t.astype(int), len(c) - 2)
    f = (t - i)[..., None]
    return c[i] * (1 - f) + c[i + 1] * f


def even(rgb):
    """Retire les grandes taches : seule, une tuile ne doit pas se reconnaître de loin."""
    low = np.stack([blur(rgb[..., k], 120) for k in range(3)], 2)
    return rgb * (.35 + .65 * rgb.mean((0, 1)) / low)


def save(name, rgb):
    os.makedirs(OUT, exist_ok=True)
    Image.fromarray(np.clip(even(rgb), 0, 255).astype("u1")).save(os.path.join(OUT, name + ".jpg"), quality=86)
    print(name)


def laterite():
    rng = np.random.default_rng(5)
    base = noise(rng, 5, 2.2)
    fine = noise(rng, 90, 2.0)
    crack, _ = cells(rng, 70)
    wide = np.clip(1 - crack / 3.0, 0, 1) * (blur(noise(rng, 6), 3) > .85)
    stone, tone = pebbles(rng, 520, 2, 11)
    h = 5 * base + 1.1 * fine + stone * 1.3 - 5 * blur(wide, .8)
    c = ramp(.5 + .09 * base + .07 * fine, ["936a4d", "a57a58", "b68a66", "c69d79"])
    rock = ramp(.5 + .4 * tone, ["806250", "a08068", "c0a083"])
    m = np.clip(stone * 1.2, 0, 1)[..., None]
    straw = strokes(rng, 1500, 15, 3)[..., None]
    c = c * (1 - m) + rock * m
    c = c * (1 - straw * .42) + np.array([206, 174, 120]) * straw * .42
    save("laterite", c * shade(h, .13)[..., None] * (1 - .30 * blur(wide, .8))[..., None])


def dry_grass():
    rng = np.random.default_rng(9)
    base, clump = noise(rng, 5, 2.4), blur(noise(rng, 14), 6)
    clump /= clump.std()
    fine = noise(rng, 80)
    c = ramp(.45 + .16 * base + .07 * fine, ["7a5232", "95683f", "ad8250", "c39a63"])
    h = 3 * base + fine
    for k, (count, width, tones) in enumerate(((9000, 4, ["6f5c30", "927c42", "ad9550"]), (7000, 3, ["8f7836", "b59a52", "d6bd74"]), (3000, 3, ["b39a50", "dcc47e", "f0dfa4"]))):
        s = strokes(rng, count, 30 - 4 * k, width, clump * .8 + .25)
        on = np.clip(s * 1.6, 0, 1)[..., None]
        c = c * (1 - on) + ramp(s, tones) * on
        h = np.maximum(h, h.mean() + 3 + 2 * k + s * 4) * (s > .05) + h * (s <= .05)
    stone, tone = pebbles(rng, 160, 2, 9)
    m = np.clip(stone, 0, 1)[..., None]
    c = c * (1 - m) + ramp(.5 + .4 * tone, ["7a6152", "a08672"]) * m
    save("herbe_seche", c * shade(h + stone, .07)[..., None])


def river_sand():
    rng = np.random.default_rng(14)
    base, warp = noise(rng, 4, 2.4), noise(rng, 5, 2.6)
    wave = np.sin(TAU * (Y / N * 13 + .55 * warp + .25 * np.sin(TAU * X / N * 2)))
    stone, tone = pebbles(rng, 420, 2, 16)
    h = 2.2 * wave + 2 * base + .6 * noise(rng, 120) + stone * 1.4
    c = ramp(.5 + .13 * base + .10 * wave, ["b48a62", "cda57a", "e2c197", "efd6b2"])
    m = np.clip(stone * 1.2, 0, 1)[..., None]
    c = c * (1 - m) + ramp(.5 + .45 * tone, ["6f6260", "9b8980", "c9b6a4"]) * m
    save("lit_sable", c * shade(h, .13)[..., None])


def strata():
    """Falaise : bancs de roche horizontaux, usés, fendus à la verticale ; v est la hauteur."""
    rng = np.random.default_rng(21)
    warp = noise(rng, 3, 2.6, (1.0, 2.0)) * .012 + noise(rng, 14, 2.2) * .004
    v = (Y / N + warp) % 1.0
    edges = np.sort(np.concatenate([[0], (np.arange(1, 11) + rng.uniform(-.3, .3, 10)) / 11]))
    bank = np.searchsorted(edges, v, side="right") - 1
    top = np.append(edges, 1.0)
    inside = (v - top[bank]) / (top[bank + 1] - top[bank])
    hard = rng.uniform(0, 1, 11)[bank]
    joint = np.zeros((N, N))
    for k in range(11):
        xs = rng.uniform(0, N, rng.integers(3, 7))
        d = np.min([np.minimum(np.abs(X + 9 * warp * 200 - q) % N, N - np.abs(X + 9 * warp * 200 - q) % N) for q in xs], 0)
        joint = np.where(bank == k, np.clip(1 - d / 7, 0, 1), joint)
    rough = noise(rng, 16, 2.2, (1.0, 1.3))
    h = 14 * hard + 9 * np.clip(np.minimum(inside, 1 - inside) * 6, 0, 1) - 9 * joint + 2.5 * rough + noise(rng, 110)
    c = ramp(.12 + .55 * hard + .09 * rough + .1 * noise(rng, 5), ["7a4a3a", "98604a", "b57d60", "cd9b78", "e0bd99"])
    stain = np.clip(blur(noise(rng, 26, 2.0, (1.0, .22)), 2.5) - 1.1, 0, 1)
    save("strates", c * shade(blur(h, 1.0), .10)[..., None] * (1 - .35 * stain - .3 * joint)[..., None])


TAU = math.tau
if __name__ == "__main__":
    laterite(); dry_grass(); river_sand(); strata()
