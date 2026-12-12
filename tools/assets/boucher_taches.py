#!/usr/bin/env python3
"""Bouche les taches sombres d'un modèle généré (TRELLIS) dans sa texture.

Le modèle d'image en 3D laisse parfois des taches presque noires au milieu d'un vêtement clair
(texels jamais vus par les vues de génération). Le script les cherche triangle par triangle,
dans la texture : sur un triangle clair (luminance médiane au-dessus de CLAIR), les texels plus
sombres que SOMBRE sont une tache ; ils sont repeints à la couleur médiane des texels clairs du
même triangle, avec un léger débord qui couvre le filtrage.

Les cheveux, les ceintures et les peaux foncées ne sont pas touchés : leurs triangles ont une
médiane sombre.

Avec --zone YMIN YMAX XMAX (mètres, pose de liaison) : tout triangle sombre de la boîte est
repeint à la couleur du triangle clair le plus proche. Sert quand la tache couvre des triangles
entiers (doublure sombre d'une jupe qui perce le tissu clair, chez Ahou) ; à réserver aux zones
sans élément sombre voulu.

Usage : tools/assets/boucher_taches.py MODELE.glb TEXTURE.jpg [--zone YMIN YMAX XMAX] [--apercu x.png]
TEXTURE : la texture extraite par Godot (assets/personnages/<id>/<id>_0.jpg), réécrite sur place.
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, str(Path(__file__).resolve().parent))
from masque_peau import accessor, lire_glb  # noqa: E402

SOMBRE = 0.12  # luminance (0–1) sous laquelle un texel est une tache [D]
CLAIR = 0.40  # luminance médiane au-dessus de laquelle un triangle est clair [D]
DEBORD = 3  # côté (px) du filtre qui élargit chaque tache avant de la repeindre [D]
TRES_CLAIR = 0.6  # --zone : seuls les triangles nettement clairs donnent leur couleur [D]


def luminance(rgb: np.ndarray) -> np.ndarray:
    return (0.2126 * rgb[..., 0] + 0.7152 * rgb[..., 1] + 0.0722 * rgb[..., 2]) / 255.0


def boucher(glb: Path, image: Image.Image) -> tuple[Image.Image, int]:
    gltf, blob = lire_glb(glb)
    prim = gltf["meshes"][0]["primitives"][0]
    uv = accessor(gltf, blob, prim["attributes"]["TEXCOORD_0"])
    tris = accessor(gltf, blob, prim["indices"]).astype(int).reshape(-1, 3)
    pixels = np.asarray(image.convert("RGB")).copy()
    lum = luminance(pixels.astype(np.float64))
    w, h = image.size
    spots = np.zeros((h, w), bool)
    fill = np.zeros_like(pixels)
    for tri in tris:
        corners = [(float(u % 1.0) * w, float(v % 1.0) * h) for u, v in uv[tri]]
        xs, ys = [c[0] for c in corners], [c[1] for c in corners]
        x0, y0 = max(int(min(xs)) - 1, 0), max(int(min(ys)) - 1, 0)
        x1, y1 = min(int(max(xs)) + 2, w), min(int(max(ys)) + 2, h)
        if x1 - x0 < 2 or y1 - y0 < 2:
            continue
        mask = Image.new("L", (x1 - x0, y1 - y0))
        ImageDraw.Draw(mask).polygon([(x - x0, y - y0) for x, y in corners], fill=1)
        inside = np.asarray(mask).astype(bool)
        local = lum[y0:y1, x0:x1][inside]
        if inside.sum() < 4 or np.median(local) <= CLAIR:
            continue
        dark = inside & (lum[y0:y1, x0:x1] < SOMBRE)
        if not dark.any():
            continue
        color = np.median(pixels[y0:y1, x0:x1][inside & ~dark], axis=0)
        spots[y0:y1, x0:x1] |= dark
        fill[y0:y1, x0:x1][inside] = color
    grown = np.asarray(Image.fromarray(spots.astype(np.uint8) * 255).filter(ImageFilter.MaxFilter(DEBORD))) > 0
    grown &= fill.any(axis=2)
    pixels[grown] = fill[grown]
    return Image.fromarray(pixels), int(spots.sum())


def zone(glb: Path, image: Image.Image, box: list[float]) -> tuple[Image.Image, int]:
    gltf, blob = lire_glb(glb)
    prim = gltf["meshes"][0]["primitives"][0]
    pos = accessor(gltf, blob, prim["attributes"]["POSITION"])
    uv = accessor(gltf, blob, prim["attributes"]["TEXCOORD_0"])
    tris = accessor(gltf, blob, prim["indices"]).astype(int).reshape(-1, 3)
    pixels = np.asarray(image.convert("RGB"))
    w, h = image.size
    centre = uv[tris].mean(axis=1)
    colors = pixels[np.clip((centre[:, 1] % 1.0) * h, 0, h - 1).astype(int),
                    np.clip((centre[:, 0] % 1.0) * w, 0, w - 1).astype(int)].astype(np.float64)
    lum = luminance(colors)
    middle = pos[tris].mean(axis=1)
    inside = (middle[:, 1] > box[0]) & (middle[:, 1] < box[1]) & (np.abs(middle[:, 0]) < box[2])
    dark = np.flatnonzero(inside & (lum < SOMBRE))
    light = np.flatnonzero(inside & (lum > TRES_CLAIR))
    if dark.size == 0 or light.size == 0:
        return image, 0
    out = image.convert("RGB").copy()
    draw = ImageDraw.Draw(out)
    for t in dark:
        near = light[np.argmin(np.linalg.norm(middle[light] - middle[t], axis=1))]
        fill = tuple(int(v) for v in colors[near])
        draw.polygon([(float(u % 1.0) * w, float(v % 1.0) * h) for u, v in uv[tris[t]]], fill=fill,
                     outline=fill, width=DEBORD)
    return out, int(dark.size)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("glb", type=Path)
    parser.add_argument("texture", type=Path)
    parser.add_argument("--zone", type=float, nargs=3, metavar=("YMIN", "YMAX", "XMAX"))
    parser.add_argument("--apercu", type=Path)
    args = parser.parse_args()
    image, count = boucher(args.glb, Image.open(args.texture))
    if args.zone:
        image, extra = zone(args.glb, image, args.zone)
        print(f"zone : {extra} triangles sombres repeints")
    image.save(args.texture, quality=92)
    if args.apercu:
        image.resize((512, 512)).save(args.apercu)
    print(f"{args.texture} : {count} texels de taches repeints")
    return 0


if __name__ == "__main__":
    sys.exit(main())
