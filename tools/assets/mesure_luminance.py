#!/usr/bin/env python3
"""Mesure la luminosité moyenne (0..1) de chaque peinture de lieu 2D et de chaque fond de combat,
pour la relève des lieux sombres (Exposure2D). Écrit data/deux_d/luminance.json.
À relancer quand une peinture change : python3 tools/assets/mesure_luminance.py"""
import json, pathlib
from PIL import Image
import numpy as np

RACINE = pathlib.Path(__file__).resolve().parents[2]


def moyenne(res: str) -> float:
    chemin = RACINE / res.replace("res://", "")
    a = np.asarray(Image.open(chemin).convert("RGB").resize((256, 144))).astype(float) / 255.0
    lin = a ** 2.2
    lum = (0.2126 * lin[..., 0] + 0.7152 * lin[..., 1] + 0.0722 * lin[..., 2]) ** (1 / 2.2)
    return round(float(lum.mean()), 3)


def main() -> None:
    lieux, combats = {}, {}
    for f in sorted((RACINE / "data/deux_d/lieux").glob("*.json")):
        d = json.loads(f.read_text())
        couches = d.get("couches", [])
        if couches:
            lieux[d.get("id", f.stem)] = moyenne(couches[0]["image"])
        fond = d.get("fond_combat", {})
        if isinstance(fond, dict) and fond.get("image"):
            combats[d.get("id", f.stem)] = moyenne(fond["image"])
    out = {"_doc": "Luminosité moyenne (0..1, perçue) des peintures de lieu (« lieux ») et des fonds de combat (« combats »), mesurée par tools/assets/mesure_luminance.py ; sert à la relève des lieux sombres (Exposure2D).", "lieux": lieux, "combats": combats}
    (RACINE / "data/deux_d/luminance.json").write_text(json.dumps(out, ensure_ascii=False, indent=1) + "\n")
    print(len(lieux), "lieux,", len(combats), "fonds de combat")


if __name__ == "__main__":
    main()
