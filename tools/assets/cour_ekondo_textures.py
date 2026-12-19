#!/usr/bin/env python3
"""Prépare les trois matières ImageGen approuvées : albédo, relief et rugosité.

Aucune génération dans cet outil : réduction technique et cartes calculées par relief.py.
Sources/prompts hors export dans art/environnements/cour_ekondo/matieres/.
"""
from pathlib import Path
from PIL import Image
import relief

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "art/environnements/cour_ekondo/matieres/sources"
OUT = ROOT / "assets/decor/ekondo/textures"
RECIPES = {"enduit": (1.2, .88, .14), "gres": (.8, .85, .10), "bronze": (1.1, .45, .24)}


def build():
    OUT.mkdir(parents=True, exist_ok=True)
    for name, recipe in RECIPES.items():
        image = Image.open(SOURCE / (name + ".png")).convert("RGB")
        image = image.resize((1024, 1024), Image.Resampling.LANCZOS)
        path = OUT / (name + ".jpg")
        image.save(path, quality=94, subsampling=0)
        relief.write_import(path, False)
        relief.make(path, *recipe)


if __name__ == "__main__":
    build()
