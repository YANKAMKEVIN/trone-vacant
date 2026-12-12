#!/usr/bin/env python3
"""Pose un cycle de marche peint de profil (une rangée de N images tournées vers la DROITE, sur
fond gris uni) dans la planche 2D d'un personnage (`data/deux_d/figures.json`).

La planche sortie a N colonnes : la rangée « droite » reçoit le cycle, « gauche » son miroir ;
les rangées de face et de dos gardent leurs images, chacune répétée pour tenir le même rythme
(un cycle pour deux pas). Toutes les images du cycle ont la même échelle (la plus grande tient la
hauteur des images de face) et les pieds sur la ligne de sol de la planche d'origine.

Une tenue asymétrique (cape sur une épaule) se peint des deux côtés : --gauche=BANDE_GAUCHE.png
(tournée vers la GAUCHE) remplit la rangée « gauche » au lieu du miroir ; --gauche-miroir si
cette bande regarde à droite avec la cape du côté du spectateur (son miroir la tourne vers la
gauche, cape toujours devant) ; --ordre-gauche=1,2,1,2 choisit ses images (une cape qui change
d'une image à l'autre clignoterait). --garder-gauche garde la rangée « gauche » d'origine.

Usage : tools/assets/profil_marche.py BANDE.png PLANCHE.webp SORTIE.webp [--images=8] [--coupes=X1,...]
        [--gauche=BANDE_GAUCHE.png [--gauche-miroir] [--ordre-gauche=1,2,3,4] | --garder-gauche]
        [--largeur=400]  (largeur d'une case, pour que le grand pas ne soit pas coupé)
        [--repos]  (la 1re image de la bande est la pose debout : colonne 0 de chaque rangée,
                    le cycle de marche suit ; « marche » de la fiche = colonnes 1 à N-1)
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
# Vide laissé sous les pieds dans une case (px) [D] : le corps touche son ombre.
FOOT_MARGIN = 3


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


def without_ground_line(strip_path: str) -> str:
    """Efface une ligne de sol tracée d'un bord à l'autre (rangées presque entièrement hors du
    fond) : elle souderait toutes les images entre elles. Rend le chemin d'une copie propre."""
    img = np.asarray(Image.open(strip_path).convert("RGB")).astype(int)
    bg = np.median(np.concatenate([img[:8].reshape(-1, 3), img[-8:].reshape(-1, 3)]), axis=0)
    off = np.abs(img - bg).sum(axis=2) > 40
    lines = off.mean(axis=1) > 0.6
    if not lines.any():
        return strip_path
    # Seuls les pixels gris de la ligne sont effacés : les semelles (brunes, saturées) qui la
    # touchent restent entières.
    mx, mn = img.max(axis=2), img.min(axis=2)
    grey = (mx - mn) < 0.15 * np.maximum(mx, 1)
    for y in np.where(lines)[0]:
        band = slice(max(0, y - 3), y + 4)
        sub = img[band]
        sub[grey[band]] = bg
        img[band] = sub
    out = os.path.splitext(strip_path)[0] + "_sans_sol.png"
    Image.fromarray(img.astype(np.uint8)).save(out)
    return out


def cells(strip_path: str, count: int, cuts: list[int] | None, fw: int, fh: int, ground: int,
          tallest: int) -> list[Image.Image]:
    """Les images d'une bande, détourées, à la même échelle, centrées sur le tronc dans leur case."""
    strip_path = without_ground_line(strip_path)
    strip = Image.open(strip_path)
    boxes, bg = views(strip_path, count, cuts)
    if len(boxes) != count:
        raise SystemExit(f"{len(boxes)} images trouvées, {count} attendues dans {strip_path}")
    frames = [cutout(strip, b, bg) for b in boxes]
    scale = tallest / max(f.height for f in frames)
    out = []
    for f in frames:
        img = f.resize((max(1, round(f.width * scale)), max(1, round(f.height * scale))), Image.LANCZOS)
        cell = Image.new("RGBA", (fw, fh), (0, 0, 0, 0))
        cell.paste(img, (fw // 2 - body_center(img), ground - img.height), img)
        out.append(cell)
    return out


def build(strip_path: str, sheet_path: str, count: int, cuts: list[int] | None,
          left_path: str = "", keep_left: bool = False, left_mirror: bool = False,
          left_order: list[int] | None = None, width: int = 0, idle: bool = False) -> Image.Image:
    sheet = Image.open(sheet_path).convert("RGBA")
    old_cols = 4
    ow, fh = sheet.width // old_cols, sheet.height // ROWS
    old_ground, tallest = ground_and_height(sheet, old_cols)
    # Cases assez larges pour le grand pas ; pieds posés à FOOT_MARGIN px du bas de la case.
    fw = max(ow, width)
    ground = fh - FOOT_MARGIN
    drop = ground - old_ground
    right = cells(strip_path, count, cuts, fw, fh, ground, tallest)
    if left_path:
        left = cells(left_path, count, None, fw, fh, ground, tallest)
        if left_mirror:
            left = [c.transpose(Image.FLIP_LEFT_RIGHT) for c in left]
        if left_order:
            left = [left[i - 1] for i in left_order]
    else:
        left = [c.transpose(Image.FLIP_LEFT_RIGHT) for c in right]
    out = Image.new("RGBA", (fw * count, fh * ROWS), (0, 0, 0, 0))
    walk = count - 1 if idle else count
    per = max(1, walk // old_cols)
    for r in range(ROWS):
        if r == ROW_RIGHT or (r == ROW_LEFT and not keep_left):
            continue
        for c in range(count):
            w = c - 1 if idle else c
            src = 0 if w < 0 else min(old_cols - 1, w // per)
            cell = sheet.crop((src * ow, r * fh, (src + 1) * ow, (r + 1) * fh))
            out.paste(cell, (c * fw + (fw - ow) // 2, r * fh + drop))
    for c in range(count):
        out.paste(right[c], (c * fw, ROW_RIGHT * fh))
        if not keep_left:
            out.paste(left[c], (c * fw, ROW_LEFT * fh))
    return out


def main(argv: list[str]) -> int:
    cuts = [int(v) for a in argv if a.startswith("--coupes=") for v in a.split("=", 1)[1].split(",")]
    count = next((int(a.split("=", 1)[1]) for a in argv if a.startswith("--images=")), 8)
    left = next((a.split("=", 1)[1] for a in argv if a.startswith("--gauche=")), "")
    keep = "--garder-gauche" in argv
    mirror = "--gauche-miroir" in argv
    width = next((int(a.split("=", 1)[1]) for a in argv if a.startswith("--largeur=")), 0)
    idle = "--repos" in argv
    order = [int(v) for a in argv if a.startswith("--ordre-gauche=") for v in a.split("=", 1)[1].split(",")]
    argv = [a for a in argv if not a.startswith("--")]
    if len(argv) < 4:
        print(__doc__)
        return 2
    out = build(argv[1], argv[2], count, cuts or None, left, keep, mirror, order or None, width, idle)
    out.save(argv[3], "WEBP", quality=90, method=6)
    print(f"{argv[3]} : {out.width}×{out.height}, {count} images par direction")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
