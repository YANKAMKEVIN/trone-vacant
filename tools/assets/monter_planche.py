#!/usr/bin/env python3
"""Monte la planche de marche 5 × 4 d'un personnage 2D à partir d'une image peinte (cases égales,
fond blanc), quand le générateur a donné de bonnes poses mais pas dans l'ordre, ou pas toutes.

Recette JSON (`tools/assets/planches_2d/<figure>.json`) :
- `source`, `colonnes`, `rangees` : l'image et sa grille ; `retouches` (facultatif) : une autre image ;
- `bas`, `gauche`, `droite`, `haut` : cinq poses (debout, pas, passage, autre pas, autre passage).
  Une pose est `[rangée, colonne]`, plus, au besoin, `"miroir"` (toute la pose), `"jambes_miroir"`
  (le buste reste, les jambes sous l'ourlet passent de l'autre côté) ou `"debout"` (la jambe
  d'appui, doublée en miroir : les deux pieds à plat). `"droite": "miroir"` reprend la gauche.
- `ourlet` : hauteur (part de la case) où finit le vêtement, pour les deux retouches de jambes ;
  `axe` : milieu du corps de face (part de la case) ; `appui` : « gauche » ou « droite » de l'image.

Usage : tools/assets/monter_planche.py RECETTE.json SORTIE.webp
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "art"))
from planche_2d import CELL_H, CELL_W, FOOT_MARGIN, cut_background  # noqa: E402

ROWS = ("bas", "gauche", "droite", "haut")


def body_only(cell: Image.Image) -> Image.Image:
    """Le personnage seul : les bouts du voisin qui entrent dans la case disparaissent."""
    a = np.array(cell)
    marks, count = ndimage.label(a[:, :, 3] > 40, structure=np.ones((3, 3)))
    if count > 1:
        sizes = ndimage.sum(np.ones(marks.shape), marks, range(1, count + 1))
        a[:, :, 3][marks != int(np.argmax(sizes)) + 1] = 0
    return Image.fromarray(a)


def hem_of(a: np.ndarray, level: int) -> np.ndarray:
    """Bas du vêtement, colonne par colonne : le trait le plus sombre près de la hauteur donnée."""
    band = a[level - 22:level + 14, :, :3].astype(int).sum(axis=2) + (a[level - 22:level + 14, :, 3] < 128) * 999
    line = level - 22 + band.argmin(axis=0)
    return ndimage.median_filter(line, size=15)


def legs_changed(cell: Image.Image, hem: float, axis: float, stand: str) -> Image.Image:
    a = np.array(cell)
    h, w = a.shape[:2]
    line = hem_of(a, int(h * hem))
    ys = np.arange(h)[:, None]
    top, legs = a.copy(), a.copy()
    top[:, :, 3][ys > line] = 0
    legs[:, :, 3][ys <= line + 1] = 0
    # Les jambes montent un peu sous le vêtement : pas de jour quand l'ourlet n'est pas symétrique.
    for x in range(w):
        y = int(line[x]) + 4
        if a[y, x, 3] > 128:
            legs[y - 34:y, x] = a[y, x]
    # Seules les vraies jambes (elles descendent jusqu'aux pieds), pas un bout de main ou de bord.
    marks, count = ndimage.label(legs[:, :, 3] > 40, structure=np.ones((3, 3)))
    for i in range(1, count + 1):
        if np.nonzero((marks == i).any(axis=1))[0].max() < h * 0.85:
            legs[:, :, 3][marks == i] = 0
    mid = int(w * axis)
    flipped = np.zeros_like(legs)
    for x in range(w):
        if 0 <= 2 * mid - x < w:
            flipped[:, x] = legs[:, 2 * mid - x]
    # Au-dessus de l'ourlet, les jambes restent cachées derrière le vêtement.
    for part in (legs, flipped):
        part[:, :, 3][(ys <= line - 3) & (top[:, :, 3] < 250)] = 0
    out = Image.new("RGBA", (w, h))
    if stand:
        keep = legs.copy()
        if stand == "gauche":
            keep[:, mid:, 3] = 0
            flipped[:, :mid + 1, 3] = 0
        else:
            keep[:, :mid, 3] = 0
            flipped[:, mid:, 3] = 0
        out.alpha_composite(Image.fromarray(keep))
    out.alpha_composite(Image.fromarray(flipped))
    out.alpha_composite(Image.fromarray(top))
    return out


def main(argv: list[str]) -> int:
    if len(argv) != 2:
        print(__doc__)
        return 2
    recipe = json.loads(Path(argv[0]).read_text())
    img = cut_background(Image.open(recipe["source"]))
    cols, rows = int(recipe["colonnes"]), int(recipe["rangees"])
    cw, ch = img.width / cols, img.height / rows

    def pose(spec: list) -> Image.Image:
        r, c = spec[0], spec[1]
        cell = body_only(img.crop((round(c * cw), round(r * ch), round((c + 1) * cw), round((r + 1) * ch))))
        if "jambes_miroir" in spec or "debout" in spec:
            stand = recipe["appui"] if "debout" in spec else ""
            cell = legs_changed(cell, recipe["ourlet"], recipe["axe"], stand)
        return cell.transpose(Image.Transpose.FLIP_LEFT_RIGHT) if "miroir" in spec else cell

    grid = {}
    for name in ROWS:
        if recipe[name] == "miroir":
            grid[name] = [p.transpose(Image.Transpose.FLIP_LEFT_RIGHT) for p in grid["gauche"]]
        else:
            grid[name] = [pose(s) for s in recipe[name]]
    boxes = {n: [p.getchannel("A").point(lambda v: 255 if v > 40 else 0).getbbox() for p in grid[n]] for n in ROWS}
    tallest = max(b[3] - b[1] for n in ROWS for b in boxes[n])
    widest = max(b[2] - b[0] for n in ROWS for b in boxes[n])
    scale = min((CELL_H - FOOT_MARGIN - 8) / tallest, (CELL_W - 8) / widest)
    sheet = Image.new("RGBA", (CELL_W * len(grid["bas"]), CELL_H * 4))
    for r, name in enumerate(ROWS):
        for c, p in enumerate(grid[name]):
            f = p.crop(boxes[name][c])
            f = f.resize((round(f.width * scale), round(f.height * scale)), Image.Resampling.LANCZOS)
            # La tête reste au même endroit d'une image à l'autre : le corps ne tremble pas.
            head = np.array(f)[:int(f.height * 0.16), :, 3] > 60
            center = int(np.nonzero(head.any(axis=0))[0].mean()) if name in ("bas", "haut") else f.width // 2
            x = min(max(c * CELL_W + CELL_W // 2 - center, c * CELL_W), (c + 1) * CELL_W - f.width)
            sheet.alpha_composite(f, (x, (r + 1) * CELL_H - FOOT_MARGIN - f.height))
    sheet.save(argv[1], quality=92, method=6)
    print(f"{argv[1]} : {sheet.width} × {sheet.height}, échelle {scale:.3f}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
