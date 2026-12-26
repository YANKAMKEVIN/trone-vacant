#!/usr/bin/env python3
"""Referme la couture arrière d'une coiffe sur la carte d'un visage HD.

La carte d'un visage est déroulée autour de la tête : la nuque tombe sur ses deux bords verticaux.
Sur le corps de Sœur Ahou, des texels du fond, restés noirs le long de ces bords, dessinaient une
fente sombre à l'arrière de la coiffe blanche (film continu du chapitre 3, Maison des Soins). Ces
texels sombres, dans la bande de bord et au-dessus du cou, reprennent la couleur du tissu voisin
de la même ligne [D]. Rien d'autre ne change.

Usage : couture_coiffe.py assets/personnages/<id>/<id>_visage.jpg  → réécrit la carte
"""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
from PIL import Image

# Bande de bord et bande de référence (parts de la largeur), hauteur traitée, seuil de clarté [D].
BORD, REFERENCE, HAUT, SOMBRE = 0.035, (0.04, 0.075), 0.80, 95.0


def referme(texture: Image.Image) -> tuple[Image.Image, int]:
    a = np.asarray(texture.convert("RGB"), dtype=np.float64).copy()
    h, w, _ = a.shape
    bord, lignes = int(BORD * w), int(HAUT * h)
    r0, r1 = int(REFERENCE[0] * w), int(REFERENCE[1] * w)
    changes = 0
    for cote in (0, 1):
        bande = a[:lignes, :bord] if cote == 0 else a[:lignes, w - bord:]
        voisin = a[:lignes, r0:r1] if cote == 0 else a[:lignes, w - r1:w - r0]
        clair = voisin.mean(axis=2) >= SOMBRE
        global_ref = voisin[clair].mean(axis=0)
        for y in range(lignes):
            ref = voisin[y][clair[y]].mean(axis=0) if clair[y].any() else global_ref
            sombre = bande[y].mean(axis=1) < SOMBRE
            bande[y][sombre] = ref
            changes += int(sombre.sum())
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGB"), changes


def main() -> int:
    if len(sys.argv) != 2:
        print(__doc__)
        return 2
    path = Path(sys.argv[1])
    image, changes = referme(Image.open(path))
    image.save(path, quality=92)
    print(f"{path} : {changes} texels refermés")
    return 0


if __name__ == "__main__":
    sys.exit(main())
