#!/usr/bin/env python3
"""Assemble la bande de gestes lue par planche_combat.py à partir de cases prises dans
plusieurs peintures (Trône vacant 2D) : une pose ratée se repeint seule, les autres restent.

Usage : bande_gestes.py RECETTE.json BANDE.png
Recette : {"gestes": [{"source": "a.png", "grille": [3, 2], "case": 0, "echelle": 1.0}, …]}
`case` compte de gauche à droite puis de haut en bas. `echelle` accorde la taille des corps
entre deux peintures. Chaque geste est suivi par sa silhouette (il peut dépasser un peu de sa
case), détouré en grande taille, et posé les pieds sur la même ligne que les autres.
"""
import json
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

SMALL = 0.004     # part de la peinture : plus petit, ce n'est pas un geste
GAP = 60          # vide entre deux gestes (pixels)
SOLID = 70        # écart au fond (somme des trois canaux) : corps ou arme
NEAR = 26         # écart au fond sous lequel un pixel peut être du fond
POCKET = 24       # poche de fond enfermée (entre deux mèches, deux doigts) : taille minimale
FADE = 4          # largeur du bord adouci, en pixels de la peinture
SPILL = 45        # excès de magenta toléré dans une couleur du corps (tissu violet, prune)
FOOT = 24         # vide sous les pieds


def distance(img: np.ndarray) -> np.ndarray:
    ground = np.median(img.reshape(-1, 3)[::7], axis=0)
    return np.abs(img.astype(float) - ground).sum(axis=2)


def opacity(dist: np.ndarray) -> np.ndarray:
    """0 sur le fond, poches comprises ; le bord monte en douceur ; le reste du corps est plein,
    même un reflet d'acier proche du gris du fond (trop petit ou pas assez uni pour une poche)."""
    labels, n = ndimage.label(ndimage.uniform_filter(dist, 3) < NEAR)
    sizes = np.bincount(labels.ravel(), minlength=n + 1)
    ground = (labels > 0) & (sizes[labels] >= POCKET)
    edge = ndimage.binary_dilation(ground, iterations=FADE)
    soft = np.clip((dist - NEAR) / (SOLID * 2.0 - NEAR), 0.0, 1.0)
    return np.where(ground, 0.0, np.where(edge, soft, 1.0))


def magenta(img: np.ndarray) -> np.ndarray | None:
    """Fond magenta (conseillé : ni acier, ni linge clair, ni peau ne lui ressemblent) : part de
    magenta de chaque pixel, de 0 à 1 ; null si le fond est d'une autre couleur."""
    r, g, b = (float(v) for v in np.median(img.reshape(-1, 3)[::7], axis=0))
    if min(r, b) - g < 150.0:
        return None
    f = img.astype(float)
    excess = np.minimum(f[:, :, 0], f[:, :, 2]) - f[:, :, 1]
    return np.clip((excess - SPILL) / (min(r, b) - g - SPILL * 2.0), 0.0, 1.0)


def without_magenta(img: np.ndarray, share: np.ndarray) -> np.ndarray:
    """Retire le reflet magenta du bord : près du fond, rouge et bleu redescendent vers le vert."""
    near = ndimage.binary_dilation(share > 0.5, iterations=FADE + 2)[:, :, None]
    f = img.astype(float)
    excess = np.clip(np.minimum(f[:, :, 0], f[:, :, 2]) - f[:, :, 1], 0.0, None)
    clean = f.copy()
    clean[:, :, 0] -= excess
    clean[:, :, 2] -= excess
    return np.where(near, np.clip(clean, 0, 255), f).astype(np.uint8)


def pose(source: str, grid: list[int], index: int) -> Image.Image:
    """Le geste dont le milieu est dans la case [index], détouré et rogné à sa silhouette. Une
    tache qui touche le bord de la peinture (un filet entre deux cases) n'est pas un geste."""
    img = np.asarray(Image.open(source).convert("RGB"))
    share = magenta(img)
    if share is None:
        alpha = opacity(distance(img))
    else:
        alpha = 1.0 - share
        img = without_magenta(img, share)
    labels, _ = ndimage.label(ndimage.binary_dilation(alpha > 0.5, iterations=3))
    cols, rows = grid
    for i, box in enumerate(ndimage.find_objects(labels), start=1):
        inside = all(s.start > 0 and s.stop < size for s, size in zip(box, labels.shape))
        if not inside or (labels[box] == i).sum() < labels.size * SMALL:
            continue
        cy, cx = ((s.start + s.stop) / 2.0 for s in box)
        if int(cy * rows / img.shape[0]) * cols + int(cx * cols / img.shape[1]) == index:
            own = alpha[box] * (labels[box] == i)
            return Image.fromarray(np.dstack([img[box], (own * 255).astype(np.uint8)]))
    raise SystemExit(f"{source} : pas de geste entier dans la case {index}")


def build(recipe: dict) -> Image.Image:
    cuts = []
    for entry in recipe["gestes"]:
        cut = pose(entry["source"], entry["grille"], entry["case"])
        k = float(entry.get("echelle", 1.0))
        cuts.append(cut if k == 1.0 else cut.resize((round(cut.width * k), round(cut.height * k)), Image.LANCZOS))
    height = max(c.height for c in cuts) + FOOT * 2
    strip = Image.new("RGBA", (sum(c.width + GAP for c in cuts) + GAP, height), (0, 0, 0, 0))
    x = GAP
    for cut in cuts:
        strip.paste(cut, (x, height - FOOT - cut.height))
        x += cut.width + GAP
    return strip


def main(argv: list[str]) -> int:
    if len(argv) != 2:
        print(__doc__)
        return 1
    with open(argv[0], encoding="utf-8") as f:
        build(json.load(f)).save(argv[1])
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
