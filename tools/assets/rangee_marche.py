#!/usr/bin/env python3
"""Remplace une rangée (« bas » = de face, « haut » = de dos) d'une planche 2D par une bande
peinte de N images (fond gris uni), à la même échelle que la planche (la plus grande image de la
bande prend la hauteur de la plus grande image de face d'origine), pieds en bas de case, tronc au
centre. N doit valoir le nombre de colonnes de la planche (`colonnes` de `figures.json`).

Usage : tools/assets/rangee_marche.py BANDE.png PLANCHE.webp SORTIE.webp --rangee=bas|haut --colonnes=N
        [--coupes=X1,...] [--trous] [--miroir]
--miroir retourne la bande (cape peinte sur la mauvaise épaule, vue de dos).
De face et de dos, le fond enfermé dans la silhouette reste plein (le générateur laisse des taches
couleur du fond dans la tunique, repeintes) ; --trous l'efface comme de profil (bras écarté).
"""
from __future__ import annotations

import os
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))
import profil_marche  # noqa: E402
from profil_marche import FOOT_MARGIN, ROWS, cells, ground_and_height  # noqa: E402

ROW_OF = {"bas": 0, "haut": 3}


def replace_row(strip: str, sheet_path: str, row: str, cols: int, cuts: list[int] | None,
                mirror: bool = False) -> Image.Image:
    sheet = Image.open(sheet_path).convert("RGBA")
    fw, fh = sheet.width // cols, sheet.height // ROWS
    _, tallest = ground_and_height(sheet, cols)
    new = cells(strip, cols, cuts, fw, fh, fh - FOOT_MARGIN, tallest)
    if mirror:
        new = [c.transpose(Image.FLIP_LEFT_RIGHT) for c in new]
    r = ROW_OF[row]
    out = sheet.copy()
    out.paste(Image.new("RGBA", (sheet.width, fh), (0, 0, 0, 0)), (0, r * fh))
    for c, cell in enumerate(new):
        out.paste(cell, (c * fw, r * fh))
    return out


def main(argv: list[str]) -> int:
    row = next((a.split("=", 1)[1] for a in argv if a.startswith("--rangee=")), "")
    cols = next((int(a.split("=", 1)[1]) for a in argv if a.startswith("--colonnes=")), 0)
    cuts = [int(v) for a in argv if a.startswith("--coupes=") for v in a.split("=", 1)[1].split(",")]
    if "--trous" not in argv:
        profil_marche.HOLE_MIN = 10 ** 9
    paths = [a for a in argv[1:] if not a.startswith("--")]
    if len(paths) != 3 or row not in ROW_OF or cols <= 0:
        print(__doc__)
        return 2
    out = replace_row(paths[0], paths[1], row, cols, cuts or None, "--miroir" in argv)
    out.save(paths[2], "WEBP", quality=90, method=6)
    print(f"{paths[2]} : rangée {row} remplacée")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
