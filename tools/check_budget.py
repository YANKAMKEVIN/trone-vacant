#!/usr/bin/env python3
"""Budget du paquet (`data/perf/budget.json`, section package) : images et modèles du jeu,
taille totale des assets, et taille de l'APK si on la donne. Les versions détaillées
`<nom>_haut.*` (niveau de graphismes haut, S23 à S25) ont leurs propres plafonds.

Usage :
  tools/check_budget.py              vérifie assets/
  tools/check_budget.py --apk X.apk  affiche aussi la taille de l'APK construit (sans plafond)
"""
from __future__ import annotations

import json
import os
import struct
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "assets"))
import textures_externes  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "assets")
IMAGES = (".png", ".webp", ".jpg", ".jpeg")
MODELS = (".glb", ".gltf", ".fbx", ".obj")
# Textures des volumes 3D : compressées pour la carte graphique (ETC2/ASTC sur Android), jamais
# « sans perte » : une texture sans perte pèse 3 à 4 fois plus dans l'APK et en mémoire vidéo.
TEXTURES_3D = (os.path.join("assets", "decor"), os.path.join("assets", "personnages"))


def image_size(path: str) -> tuple[int, int] | None:
    with open(path, "rb") as f:
        head = f.read(64 * 1024)
    if head[:8] == b"\x89PNG\r\n\x1a\n":
        return struct.unpack(">II", head[16:24])
    if head[:4] == b"RIFF" and head[8:12] == b"WEBP":
        chunk = head[12:16]
        if chunk == b"VP8X":
            w = int.from_bytes(head[24:27], "little") + 1
            h = int.from_bytes(head[27:30], "little") + 1
            return w, h
        if chunk == b"VP8 ":
            w, h = struct.unpack("<HH", head[26:30])
            return w & 0x3FFF, h & 0x3FFF
        if chunk == b"VP8L":
            bits = int.from_bytes(head[21:25], "little")
            return (bits & 0x3FFF) + 1, ((bits >> 14) & 0x3FFF) + 1
    if head[:2] == b"\xff\xd8":
        i = 2
        while i < len(head) - 9:
            if head[i] != 0xFF:
                i += 1
                continue
            marker = head[i + 1]
            if marker in (0xC0, 0xC1, 0xC2):
                h, w = struct.unpack(">HH", head[i + 5:i + 9])
                return w, h
            i += 2 + struct.unpack(">H", head[i + 2:i + 4])[0]
    return None


def _vram(path: str) -> bool:
    """Vrai si l'import Godot de l'image la compresse pour la carte graphique."""
    try:
        with open(path + ".import", encoding="utf-8") as f:
            return "compress/mode=2" in f.read()
    except OSError:
        return True  # pas encore importée : Godot écrira son .import par défaut


def main(argv: list[str]) -> int:
    with open(os.path.join(ROOT, "data", "perf", "budget.json"), encoding="utf-8") as f:
        package = json.load(f)["package"]
    errors: list[str] = []
    total = 0
    total_2d = 0
    total_high = 0  # versions détaillées `<nom>_haut.*` (niveau haut, S23 à S25)
    if os.path.isdir(ASSETS):
        for folder, _, files in os.walk(ASSETS):
            for name in files:
                path = os.path.join(folder, name)
                rel = os.path.relpath(path, ROOT)
                size = os.path.getsize(path)
                lower = name.lower()
                high = os.path.splitext(lower)[0].endswith("_haut")
                if rel.startswith(os.path.join("assets", "deux_d")):
                    total_2d += size  # l'appli 2D a son propre paquet (l'APK 3D exclut assets/deux_d)
                elif high:
                    total_high += size
                else:
                    total += size
                max_px = package["texture_max_px_haut"] if high else package["texture_max_px"]
                max_model_kb = package["model_haut_max_kb"] if high else package["model_max_kb"]
                if lower.endswith(IMAGES):
                    if size > package["image_max_kb"] * 1024:
                        errors.append(f"{rel} : {size // 1024} Ko > {package['image_max_kb']} Ko")
                    dims = image_size(path)
                    if dims and max(dims) > max_px:
                        errors.append(f"{rel} : {dims[0]}×{dims[1]} > {max_px} px")
                    # `<region>_sol.png` : carte de données (part de chaque sol), jamais compressée.
                    if rel.startswith(TEXTURES_3D) and not lower.endswith("_sol.png") and not _vram(path):
                        errors.append(f"{rel} : texture 3D non compressée (compress/mode=2 attendu)")
                elif lower.endswith(MODELS) and size > max_model_kb * 1024:
                    errors.append(f"{rel} : {size // 1024} Ko > {max_model_kb} Ko")
    if total > package["assets_max_mb"] * 1024 * 1024:
        errors.append(f"assets/ (hors 2D) : {total // 1048576} Mo > {package['assets_max_mb']} Mo")
    if total_high > package["assets_haut_max_mb"] * 1024 * 1024:
        errors.append(f"versions _haut : {total_high // 1048576} Mo > {package['assets_haut_max_mb']} Mo")
    if total_2d > package["assets_2d_max_mb"] * 1024 * 1024:
        errors.append(f"assets/deux_d : {total_2d // 1048576} Mo > {package['assets_2d_max_mb']} Mo")
    for path in textures_externes.restes():
        errors.append(f"{path.relative_to(ROOT)} : image comptée deux fois, dans le modèle et à côté "
                      "(tools/assets/textures_externes.py --ecrire)")
    presets = os.path.join(ROOT, "export_presets.cfg")
    if os.path.isfile(presets):
        with open(presets, encoding="utf-8") as f:
            first = f.read().split("[preset.1]")[0]
        if "assets/deux_d/*" not in first:
            errors.append("export_presets.cfg : l'APK 3D doit exclure assets/deux_d/* (88 Mo de 2D)")
    if "--apk" in argv:
        apk = argv[argv.index("--apk") + 1]
        size = os.path.getsize(apk)
        # Pas de plafond (décision de Kevin du 10 décembre) : la taille est seulement affichée.
        print(f"APK : {size / 1048576:.1f} Mo")
    for error in errors:
        print(error, file=sys.stderr)
    if errors:
        return 1
    print(f"Assets : {total / 1048576:.1f} Mo (3D) + {total_high / 1048576:.1f} Mo (versions _haut) "
          f"+ {total_2d / 1048576:.1f} Mo (2D), dans le budget")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
