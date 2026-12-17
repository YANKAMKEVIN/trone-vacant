#!/usr/bin/env python3
"""Assemble les six peintures approuvées, sans génération ni déformation.

Usage : python3 tools/assets/garde_lance_2d.py (Pillow requis).
Repères sources en pixels, orientation gauche ; rangées droites obtenues par miroir.
Le grossissement de chaque source est relevé sur les proportions du personnage et de
la lance, jamais sur sa boîte alpha : une arme dressée ne doit pas rapetisser le corps.
"""
from __future__ import annotations

import json
import re
from pathlib import Path
from PIL import Image, ImageOps, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / "art/deux_d/garde_lance"
SHEET = "res://assets/deux_d/figures/garde_lance.webp"


def prepare(image: Image.Image, scale: float, cell: tuple[int, int], ground: int,
            threshold: int) -> tuple[Image.Image, tuple[int, int, float, float]]:
    image = image.convert("RGBA")
    # Les sources possèdent quelques pixels alpha 1–30 de brume hors silhouette.
    # Le corps est opaque à 254 : normaliser l'alpha, conserver son anticrénelage.
    image.putalpha(image.getchannel("A").point(
        lambda value: max(0, min(255, round((value - threshold) * 255 / (254 - threshold))))))
    box = image.getchannel("A").getbbox()
    if box is None:
        raise ValueError("Source vide")
    cropped = image.crop(box)
    size = tuple(round(v * scale) for v in cropped.size)
    sx, sy = size[0] / cropped.width, size[1] / cropped.height
    at = ((cell[0] - size[0]) // 2, ground - size[1])
    if min(at) < 8 or at[0] + size[0] > cell[0] - 8:
        raise ValueError("Une silhouette sort de sa case")
    frame = Image.new("RGBA", cell)
    frame.paste(cropped.resize(size, Image.Resampling.LANCZOS), at)
    return frame, (at[0] - box[0] * sx, at[1] - box[1] * sy, sx, sy)


def point(raw: list[float], transform: tuple, width: int) -> list[float]:
    x, y, sx, sy = transform
    return [round(width - (x + raw[0] * sx), 3), round(y + raw[1] * sy, 3)]


def main() -> None:
    spec = json.loads((ART / "calibrage.json").read_text())
    cell = tuple(spec["cellule"])
    atlas = Image.new("RGBA", (cell[0] * 3, cell[1] * 4))
    transforms, supports = {}, {}
    for i, pose in enumerate(spec["poses"]):
        image = Image.open(ART / "sources" / pose["source"])
        frame, transform = prepare(image, pose["scale"], cell, spec["sol"], spec["seuil_bruit_alpha"])
        name = pose["pose"]
        transforms[name] = transform
        supports[name] = point(pose["appui_gauche"], transform, cell[0])
        x, y = (i % 3) * cell[0], (i // 3) * cell[1]
        atlas.paste(ImageOps.mirror(frame), (x, y))
        atlas.paste(frame, (x, y + 2 * cell[1]))
    atlas.save(ROOT / SHEET.removeprefix("res://"), lossless=True, exact=True)
    board = Image.new("RGB", (1020, 580), "#29313a")
    draw = ImageDraw.Draw(board)
    for i, pose in enumerate(spec["poses"]):
        x, y = (i % 3) * cell[0], (i // 3 + 2) * cell[1]
        frame = atlas.crop((x, y, x + cell[0], y + cell[1]))
        frame.thumbnail((340, 256))
        at = ((i % 3) * 340, (i // 3) * 290)
        board.paste(frame, at, frame)
        draw.text((at[0] + 12, at[1] + 266), pose["pose"], fill="white")
    board.save(ART / "planche.jpg", quality=92)
    figures_path = ROOT / "data/deux_d/figures.json"
    figures = json.loads(figures_path.read_text())
    entry = figures["figures"]["garde_essomba"]["combat"]["*"]
    entry.update(colonnes=3, lignes=2)
    # Taille adulte : sommet du bonnet et semelle dans la pose debout, sans la pointe.
    entry["part_corps"] = round((1450 - 86) * transforms["victoire"][3] / cell[1], 6)
    text = figures_path.read_text()
    pattern = r'("planche": "res://assets/deux_d/figures/garde_lance.webp",)(.*?)(\n        })'
    def replace(match: re.Match) -> str:
        return match[1] + '\n          "colonnes": 3,\n          "lignes": 2,' + \
            '\n          "gestes": ' + json.dumps(entry["gestes"], ensure_ascii=False) + ',' + \
            '\n          "part_corps": ' + str(entry["part_corps"]) + match[3]
    text, count = re.subn(pattern, replace, text, count=1, flags=re.S)
    if count != 1:
        raise ValueError("Profil garde introuvable")
    figures_path.write_text(text)
    ref_path = ROOT / "data/deux_d/lance_reference.json"
    ref = json.loads(ref_path.read_text())
    ref["_doc"] = "Combat 2D : repères en pixels de case, orientation droite ; gauche réfléchie. Garde repeint et calibré le 17/12/2026."
    guard = ref["porteurs"]["garde_essomba"]
    guard["appuis"] = supports
    for key, (pose, raw) in {
        "pointe": ("frappe", [16, 300]), "main": ("frappe", [465, 305]),
        "cible": ("garde", [790, 350]), "bloc": ("parade", [620, 450]),
    }.items():
        guard[key] = point(raw, transforms[pose], cell[0])
    ref_path.write_text(json.dumps(ref, ensure_ascii=False, indent=2) + "\n")
    print("Garde :", atlas.size, "part_corps", entry["part_corps"], "repères", guard)


if __name__ == "__main__":
    main()
