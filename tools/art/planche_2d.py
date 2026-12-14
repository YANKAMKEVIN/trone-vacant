#!/usr/bin/env python3
"""Planche d'un personnage du Trône vacant 2D (docs/tech/deux_d.md, « Personnages peints »).

Entrée : l'image générée, une grille 4 × 4 sur fond blanc (lignes bas, gauche, droite, haut ;
colonnes passage, pas gauche, passage, pas droit). Sortie : une planche WebP à fond transparent,
cases égales, chaque personnage centré, **pieds sur la même ligne** (bas de la case moins une
marge), à l'échelle commune de la planche.

  python3 tools/art/planche_2d.py source.png sortie.webp [--gauche=miroir-droite] [--colonnes=5]

`--colonnes=5` : debout, pas droit, passage, pas gauche, passage (planches avec une vraie pose d'arrêt).

`--gauche=miroir-droite` : la génération a peint deux fois le profil droit ; la ligne « gauche »
devient le miroir de la ligne « droite » (ligne 3). `--droite=miroir-gauche` fait l'inverse.
Bibliothèques : Pillow seulement.
"""
import os
import sys
from PIL import Image, ImageChops, ImageDraw, ImageFilter

CELL_W, CELL_H = 300, 480
FOOT_MARGIN = 12
WHITE = 236


def cut_background(img: Image.Image) -> Image.Image:
    """Fond blanc relié aux bords → transparent ; bord adouci selon la blancheur."""
    rgb = img.convert("RGB")
    low = ImageChops.darker(ImageChops.darker(rgb.getchannel(0), rgb.getchannel(1)), rgb.getchannel(2))
    mask = low.point(lambda v: 255 if v >= WHITE else 0)
    w, h = mask.size
    for x in range(0, w, 8):
        for y in (0, h - 1):
            if mask.getpixel((x, y)) == 255:
                ImageDraw.floodfill(mask, (x, y), 128)
    for y in range(0, h, 8):
        for x in (0, w - 1):
            if mask.getpixel((x, y)) == 255:
                ImageDraw.floodfill(mask, (x, y), 128)
    background = mask.point(lambda v: 255 if v == 128 else 0)
    background = ImageChops.lighter(background, enclosed_white(low))
    edge = background.filter(ImageFilter.MaxFilter(5))
    soft = low.point(lambda v: max(0, min(255, int((255 - v) * 255 / 70))))
    alpha = Image.new("L", (w, h), 255)
    alpha.paste(soft, mask=edge)
    alpha.paste(0, mask=background)
    out = rgb.convert("RGBA")
    out.putalpha(alpha)
    return out


POCKET_WHITE = int(os.environ.get("POCKET_WHITE", 250))
POCKET_MIN = int(os.environ.get("POCKET_MIN", 2500))  # plus petit pour un personnage tout en couleur (kora, lance)


def enclosed_white(low: Image.Image) -> Image.Image:
    """Poches de fond blanc pur enfermées entre un bras, un bâton et le corps (non reliées au bord) :
    les grandes plages (>= POCKET_MIN px) de blanc >= POCKET_WHITE sont du fond, pas du vêtement."""
    mask = low.point(lambda v: 255 if v >= POCKET_WHITE else 0)
    w, h = mask.size
    pockets = Image.new("L", (w, h), 0)
    for y in range(0, h, 6):
        for x in range(0, w, 6):
            if mask.getpixel((x, y)) != 255:
                continue
            before = mask.histogram()[255]
            ImageDraw.floodfill(mask, (x, y), 64)
            if before - mask.histogram()[255] >= POCKET_MIN:
                region = mask.point(lambda v: 255 if v == 64 else 0)
                pockets = ImageChops.lighter(pockets, region)
            mask.paste(32, mask=mask.point(lambda v: 255 if v == 64 else 0))
    return pockets


def cells(img: Image.Image, columns: int = 4) -> list:
    w, h = img.size
    return [[img.crop((c * w // columns, r * h // 4, (c + 1) * w // columns, (r + 1) * h // 4))
             for c in range(columns)]
            for r in range(4)]


def main(argv: list) -> int:
    if len(argv) < 3:
        print(__doc__)
        return 2
    columns = next((int(a.split("=")[1]) for a in argv if a.startswith("--colonnes=")), 4)
    grid = cells(cut_background(Image.open(argv[1])), columns)
    if "--gauche=miroir-droite" in argv:
        grid[1] = [c.transpose(Image.Transpose.FLIP_LEFT_RIGHT) for c in grid[2]]
    if "--droite=miroir-gauche" in argv:
        grid[2] = [c.transpose(Image.Transpose.FLIP_LEFT_RIGHT) for c in grid[1]]
    boxes = [[c.getchannel("A").point(lambda v: 255 if v > 40 else 0).getbbox() for c in row] for row in grid]
    tallest = max(b[3] - b[1] for row in boxes for b in row if b)
    widest = max(b[2] - b[0] for row in boxes for b in row if b)
    scale = min((CELL_H - FOOT_MARGIN - 8) / tallest, (CELL_W - 8) / widest)
    sheet = Image.new("RGBA", (CELL_W * columns, CELL_H * 4), (0, 0, 0, 0))
    for r, row in enumerate(grid):
        for c, cell in enumerate(row):
            box = boxes[r][c]
            if not box:
                print(f"case vide : ligne {r + 1}, colonne {c + 1}", file=sys.stderr)
                return 1
            figure = cell.crop(box)
            figure = figure.resize((max(1, round(figure.width * scale)), max(1, round(figure.height * scale))),
                                   Image.Resampling.LANCZOS)
            x = c * CELL_W + (CELL_W - figure.width) // 2
            y = r * CELL_H + CELL_H - FOOT_MARGIN - figure.height
            sheet.alpha_composite(figure, (x, y))
    sheet.save(argv[2], quality=90, method=6)
    print(f"{argv[2]} : {sheet.size[0]} × {sheet.size[1]}, échelle {scale:.3f}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
