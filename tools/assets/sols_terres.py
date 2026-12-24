#!/usr/bin/env python3
"""Sols des Hautes Terres : ceux des Savanes ramenés au froid (herbe olive, terre grise, ardoise), et la neige soufflée. python3 tools/assets/sols_terres.py"""
import os

import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/decor")
FROM, TO = f"{ROOT}/savanes/textures", f"{ROOT}/hautes_terres/textures"


def tone(source, name, low, high, keep=.18):
    a = np.asarray(Image.open(f"{FROM}/{source}.jpg").convert("RGB")).astype(float)
    light = a @ [.3, .59, .11]
    p, q = np.percentile(light, (2, 98))
    t = np.clip((light - p) / (q - p), 0, 1)[..., None]
    c = np.array(low) * (1 - t) + np.array(high) * t
    Image.fromarray(np.clip(c * (1 - keep) + keep * a * (c.mean() / a.mean()), 0, 255).astype("u1")).save(f"{TO}/{name}.jpg", quality=86)


def snow():
    rng = np.random.default_rng(5)

    def grain(s):
        a = gaussian_filter(rng.standard_normal((512, 512)), s, mode="wrap")
        return a / a.std()

    v = (.5 + .06 * grain((3, 14)) + .05 * grain(1.2) + .05 * grain(30))[..., None]
    c = np.array([149, 170, 198]) * (1 - v) + np.array([190, 200, 213]) * v
    Image.fromarray(np.clip(c * .94 + 3 * rng.standard_normal((512, 512, 1)), 0, 255).astype("u1")).save(f"{TO}/neige.jpg", quality=88)


if __name__ == "__main__":
    os.makedirs(TO, exist_ok=True)
    tone("herbe_seche", "herbe_altitude", (52, 58, 34), (168, 164, 104))
    tone("laterite", "terre_grise", (74, 68, 62), (172, 160, 146))
    tone("strates", "roche_ardoise", (44, 48, 56), (150, 154, 160))
    snow()
    TO = f"{ROOT}/lacs/textures"  # berges d'argile moussue des Lacs
    os.makedirs(TO, exist_ok=True)
    tone("strates", "berge_argile", (78, 80, 48), (186, 172, 126))
