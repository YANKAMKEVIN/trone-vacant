#!/usr/bin/env python3
"""Sol de la forêt : litière brun-rouge (monts_aiguilles, éclairci) et nappes de mousse (source_herbe), raccord parfait. Sans crédit."""
import os

import numpy as np
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../..")
N = 1024


def load(path):
    return np.asarray(Image.open(os.path.join(ROOT, "assets/decor", path)).convert("RGB").resize((N, N), Image.LANCZOS), float) / 255


def tile_noise(seed, waves, power):
    """Bruit qui se répète : somme d'ondes de périodes entières."""
    rng, (y, x) = np.random.default_rng(seed), np.mgrid[0:N, 0:N] / N * 6.283185307
    out = np.zeros((N, N))
    for _ in range(90):
        a, b = rng.integers(-waves, waves + 1, 2)
        out += np.cos(a * x + b * y + rng.uniform(0, 6.283185307)) / (1 + math_len(a, b)) ** power
    return (out - out.mean()) / out.std()


def math_len(a, b):
    return float(np.hypot(a, b))


litter = np.clip(load("chapitre1/textures/monts_aiguilles.jpg") ** .72 * np.array([1.62, 1.22, .92]), 0, 1)
moss = np.clip(load("chapitre3/textures/source_herbe.jpg") * np.array([1.0, .92, .55]), 0, 1)
k = tile_noise(5, 9, .6) + .5 * tile_noise(6, 34, .3) + 2.2 * (litter.mean(2) - litter.mean())
k = np.clip((k - .35) / .7, 0, 1)[..., None]
out = litter * (1 - k) + moss * k
Image.fromarray((out * 255).astype("u1")).save(os.path.join(ROOT, "assets/decor/foret/textures/litiere.jpg"), quality=86)
