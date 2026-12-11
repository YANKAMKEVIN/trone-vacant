#!/usr/bin/env python3
"""Découpe une planche de modèle (trois vues sur fond gris uni : face, profil, dos) en trois
images carrées sur le même fond, prêtes pour la conversion image vers 3D (vues multiples).

Les vues sont trouvées par les colonnes qui s'écartent du fond ; chaque vue est centrée dans un
carré de même taille pour toutes (même échelle), avec une marge de 6 % [D].

Usage : tools/assets/decouper_planche.py PLANCHE.png DOSSIER_SORTIE [noms=face,profil,dos] [--coupes=X1,X2]
--coupes : abscisses (px) qui séparent les vues quand une queue en touche une autre (varan, crocodile).
"""
from __future__ import annotations

import os
import sys

import numpy as np
from PIL import Image


def views(path: str, count: int = 3, cuts: list[int] | None = None) -> list[tuple[int, int, int, int]]:
    img = np.asarray(Image.open(path).convert("RGB")).astype(int)
    bg = np.median(np.concatenate([img[:8].reshape(-1, 3), img[-8:].reshape(-1, 3)]), axis=0)
    mask = np.abs(img - bg).sum(axis=2) > 40
    cols = mask.sum(axis=0) > 3
    runs, start = [], None
    for x, on in enumerate(list(cols) + [False]):
        if on and start is None:
            start = x
        elif not on and start is not None:
            runs.append([start, x])
            start = None
    if cuts:
        edges = [0] + cuts + [mask.shape[1]]
        runs = []
        for a, b in zip(edges, edges[1:]):
            xs = np.where(cols[a:b])[0]
            runs.append([a + int(xs[0]), a + int(xs[-1]) + 1])
    # fusionne les petits trous (doigts écartés, mèches) jusqu'à n'avoir que `count` vues
    while len(runs) > count:
        gaps = [runs[i + 1][0] - runs[i][1] for i in range(len(runs) - 1)]
        i = int(np.argmin(gaps))
        runs[i][1] = runs[i + 1][1]
        del runs[i + 1]
    boxes = []
    for x0, x1 in runs:
        rows = np.where(mask[:, x0:x1].sum(axis=1) > 2)[0]
        boxes.append((x0, int(rows[0]), x1, int(rows[-1]) + 1))
    return boxes, tuple(int(c) for c in bg)


def main(argv: list[str]) -> int:
    if len(argv) < 3:
        print(__doc__)
        return 2
    cuts = [int(v) for a in argv if a.startswith("--coupes=") for v in a.split("=", 1)[1].split(",")]
    argv = [a for a in argv if not a.startswith("--coupes=")]
    names = argv[3].split(",") if len(argv) > 3 else ["face", "profil", "dos"]
    boxes, bg = views(argv[1], len(names), cuts or None)
    if len(boxes) != len(names):
        print(f"{len(boxes)} vues trouvées, {len(names)} attendues", file=sys.stderr)
        return 1
    side = int(max(max(x1 - x0, y1 - y0) for x0, y0, x1, y1 in boxes) * 1.12)
    os.makedirs(argv[2], exist_ok=True)
    src = Image.open(argv[1]).convert("RGB")
    for name, (x0, y0, x1, y1) in zip(names, boxes):
        out = Image.new("RGB", (side, side), bg)
        out.paste(src.crop((x0, y0, x1, y1)), ((side - (x1 - x0)) // 2, (side - (y1 - y0)) // 2))
        out.save(os.path.join(argv[2], f"{name}.png"))
        print(f"{name} : {x1 - x0}×{y1 - y0} px dans {side}×{side}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
