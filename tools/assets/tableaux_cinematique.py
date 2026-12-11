#!/usr/bin/env python3
"""Prépare les tableaux d'une cinématique en motion design (docs/tech/cinematiques.md).

Usage : tools/assets/tableaux_cinematique.py <dossier des PNG sources> <id de la cinématique>

Chaque PNG `NN_nom.png` (Higgsfield, 2752 × 1536) devient
`assets/cinematiques/<id>/NN_nom.webp` : 2048 px de large au plus (budget des textures),
WebP qualité 86 [D]. Le cadrage n'est pas touché : la caméra de la cinématique couvre l'écran.
"""
import os
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MAX_PX = 2048
QUALITY = 86


def main(argv: list[str]) -> int:
    if len(argv) != 3:
        print(__doc__, file=sys.stderr)
        return 2
    sources, reel = argv[1], argv[2]
    out_dir = os.path.join(ROOT, "assets", "cinematiques", reel)
    os.makedirs(out_dir, exist_ok=True)
    count = 0
    for name in sorted(os.listdir(sources)):
        if not name.lower().endswith(".png"):
            continue
        with Image.open(os.path.join(sources, name)) as im:
            im = im.convert("RGB")
            im.thumbnail((MAX_PX, MAX_PX), Image.LANCZOS)
            dest = os.path.join(out_dir, os.path.splitext(name)[0] + ".webp")
            im.save(dest, "WEBP", quality=QUALITY, method=6)
            print(f"{dest} : {im.width} × {im.height}, {os.path.getsize(dest) // 1024} Ko")
            count += 1
    return 0 if count else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
