#!/usr/bin/env python3
"""Effets peints du combat (lot A4) : images peintes en blanc sur fond noir (`art/effets/*.jpg`,
générées puis choisies) → images blanches sur fond transparent dans `assets/fx/` (WebP).

La luminance devient la transparence : le noir disparaît, le blanc reste opaque, et la couleur de
chaque famille teinte l'image dans le jeu ([FxPainted]). Les bords sont fondus (aucun trait coupé
au bord du quad) et la taille est ramenée à celle de `TAILLES`.

Usage : tools/assets/effets_peints.py [dossier source, défaut art/effets]
"""
from __future__ import annotations

import os
import sys

import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "assets", "fx")
# Nom → (largeur, hauteur, fondu des bords en part de la taille, gamma de la transparence,
# cadrage : « carre » serre l'image sur la forme (gerbes), « bande » serre seulement en hauteur
# (traits couchés : v en travers du trait), « aucun » garde l'image entière).
TAILLES: dict[str, tuple[int, int, float, float, str]] = {
    "eclat": (256, 256, 0.08, 1.0, "carre"),
    "etincelle": (128, 128, 0.1, 1.0, "carre"),
    "flamme": (256, 256, 0.08, 0.9, "carre"),
    "goutte": (128, 128, 0.1, 1.0, "carre"),
    "poussiere": (256, 256, 0.12, 1.2, "carre"),
    "brume": (256, 256, 0.15, 1.2, "carre"),
    "lueur": (128, 128, 0.15, 1.0, "carre"),
    "trait_lame": (512, 128, 0.06, 0.9, "bande"),
    "onde": (512, 128, 0.0, 1.0, "bande"),
    "colonne": (256, 512, 0.0, 1.0, "aucun"),
    "tissage": (512, 256, 0.0, 1.0, "aucun"),
    "eclair": (512, 128, 0.0, 0.8, "bande"),
    "sceau": (512, 512, 0.04, 1.0, "carre"),
}
MARGE = 0.08


def frame(img: Image.Image, mode: str) -> Image.Image:
    """Serre l'image autour de ce qui est peint (plus clair que le fond), avec une marge."""
    if mode == "aucun":
        return img
    lum = np.asarray(img.convert("L"), dtype=np.float32)
    mask = lum > np.percentile(lum, 8) + 24.0
    ys, xs = np.nonzero(mask)
    if len(xs) == 0:
        return img
    w, h = img.size
    x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()
    if mode == "bande":
        x0, x1 = 0, w - 1
        pad = int((y1 - y0) * MARGE * 2)
        return img.crop((0, max(0, y0 - pad), w, min(h, y1 + pad + 1)))
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    half = max(x1 - x0, y1 - y0) * (0.5 + MARGE)
    return img.crop((int(cx - half), int(cy - half), int(cx + half), int(cy + half)))


def convert(src: str, w: int, h: int, edge: float, gamma: float, mode: str) -> Image.Image:
    img = frame(Image.open(src).convert("RGB"), mode).resize((w, h), Image.LANCZOS)
    lum = np.asarray(img, dtype=np.float32) @ np.array([0.299, 0.587, 0.114], dtype=np.float32) / 255.0
    # Le noir du fond peut être un peu gris : on le ramène à zéro.
    floor = np.percentile(lum, 8)
    alpha = np.clip((lum - floor) / max(1e-3, 1.0 - floor), 0.0, 1.0) ** gamma
    if edge > 0.0:
        ys = np.linspace(0.0, 1.0, h)[:, None]
        xs = np.linspace(0.0, 1.0, w)[None, :]
        d = np.minimum(np.minimum(xs, 1.0 - xs), np.minimum(ys, 1.0 - ys))
        alpha *= np.clip(d / edge, 0.0, 1.0)
    rgba = np.zeros((h, w, 4), dtype=np.uint8)
    rgba[..., :3] = 255
    rgba[..., 3] = (alpha * 255.0 + 0.5).astype(np.uint8)
    return Image.fromarray(rgba, "RGBA")


def main() -> int:
    src_dir = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "art", "effets")
    os.makedirs(OUT, exist_ok=True)
    done = 0
    for name, (w, h, edge, gamma, mode) in TAILLES.items():
        src = os.path.join(src_dir, name + ".jpg")
        if not os.path.exists(src):
            print(f"absent : {name}")
            continue
        out = os.path.join(OUT, name + ".webp")
        convert(src, w, h, edge, gamma, mode).save(out, "WEBP", quality=88, method=6)
        print(f"{name} : {w}×{h}, {os.path.getsize(out) // 1024} Ko")
        done += 1
    print(f"{done} effets peints")
    return 0


if __name__ == "__main__":
    sys.exit(main())
