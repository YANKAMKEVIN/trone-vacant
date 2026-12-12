#!/usr/bin/env python3
"""Pose un cycle de marche peint de profil (une rangée de N images tournées vers la DROITE, sur
fond gris uni) dans la planche 2D d'un personnage (`data/deux_d/figures.json`).

La planche sortie a N colonnes : la rangée « droite » reçoit le cycle, « gauche » son miroir ;
les rangées de face et de dos gardent leurs images, chacune répétée pour tenir le même rythme
(un cycle pour deux pas). Toutes les images du cycle ont la même échelle (la plus grande tient la
hauteur des images de face) et les pieds sur la ligne de sol de la planche d'origine.

Usage : tools/assets/profil_marche.py BANDE.png PLANCHE.webp SORTIE.webp [--images=8] [--coupes=X1,...]
"""
from __future__ import annotations

import os
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))
from decouper_planche import views  # noqa: E402

ROWS = 4
ROW_LEFT, ROW_RIGHT = 1, 2
# Seuil et fondu du détourage (écart au gris du fond, somme RVB) [D].
CUT, FADE = 30, 40


def cutout(strip: Image.Image, box: tuple[int, int, int, int], bg: tuple[int, int, int]) -> Image.Image:
    """Une image du cycle, détourée : alpha selon l'écart au gris du fond."""
    rgb = np.asarray(strip.convert("RGB").crop(box)).astype(int)
    dist = np.abs(rgb - np.array(bg)).sum(axis=2)
    alpha = np.clip((dist - CUT) * 255 // FADE, 0, 255).astype(np.uint8)
    out = np.dstack([rgb.astype(np.uint8), alpha])
    return Image.fromarray(out, "RGBA")


def body_center(img: Image.Image) -> int:
    """Abscisse du tronc (haut du corps, sans les jambes ni la cape qui flotte) : le corps ne
    tremble pas d'une image à l'autre, seules les jambes bougent."""
    a = np.asarray(img.getchannel("A"))[: img.height * 2 // 5] > 128
    xs = np.where(a.any(axis=0))[0]
    return int((xs[0] + xs[-1]) // 2) if len(xs) else img.width // 2


def ground_and_height(sheet: Image.Image, cols: int) -> tuple[int, int]:
    """Ligne des pieds et plus grande hauteur des images de face (px, dans une case)."""
    fw, fh = sheet.width // cols, sheet.height // ROWS
    bottom, tallest = 0, 0
    for c in range(cols):
        bb = sheet.crop((c * fw, 0, (c + 1) * fw, fh)).getchannel("A").point(lambda a: 255 if a > 40 else 0).getbbox()
        if bb:
            bottom = max(bottom, bb[3])
            tallest = max(tallest, bb[3] - bb[1])
    return bottom, tallest


def build(strip_path: str, sheet_path: str, count: int, cuts: list[int] | None) -> Image.Image:
    sheet = Image.open(sheet_path).convert("RGBA")
    old_cols = 4
    fw, fh = sheet.width // old_cols, sheet.height // ROWS
    ground, tallest = ground_and_height(sheet, old_cols)
    strip = Image.open(strip_path)
    boxes, bg = views(strip_path, count, cuts)
    if len(boxes) != count:
        raise SystemExit(f"{len(boxes)} images trouvées, {count} attendues")
    frames = [cutout(strip, b, bg) for b in boxes]
    scale = tallest / max(f.height for f in frames)
    out = Image.new("RGBA", (fw * count, fh * ROWS), (0, 0, 0, 0))
    per = count // old_cols
    for r in range(ROWS):
        if r in (ROW_LEFT, ROW_RIGHT):
            continue
        for c in range(count):
            src = c // per
            out.paste(sheet.crop((src * fw, r * fh, (src + 1) * fw, (r + 1) * fh)), (c * fw, r * fh))
    for c, f in enumerate(frames):
        img = f.resize((max(1, round(f.width * scale)), max(1, round(f.height * scale))), Image.LANCZOS)
        x = fw // 2 - body_center(img)
        y = ground - img.height
        right = Image.new("RGBA", (fw, fh), (0, 0, 0, 0))
        right.paste(img, (x, y), img)
        out.paste(right, (c * fw, ROW_RIGHT * fh))
        out.paste(right.transpose(Image.FLIP_LEFT_RIGHT), (c * fw, ROW_LEFT * fh))
    return out


def main(argv: list[str]) -> int:
    cuts = [int(v) for a in argv if a.startswith("--coupes=") for v in a.split("=", 1)[1].split(",")]
    count = next((int(a.split("=", 1)[1]) for a in argv if a.startswith("--images=")), 8)
    argv = [a for a in argv if not a.startswith("--")]
    if len(argv) < 4:
        print(__doc__)
        return 2
    out = build(argv[1], argv[2], count, cuts or None)
    out.save(argv[3], "WEBP", quality=90, method=6)
    print(f"{argv[3]} : {out.width}×{out.height}, {count} images par direction")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
