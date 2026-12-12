#!/usr/bin/env python3
"""Ciels peints : des PNG Higgsfield (21:9) aux textures du jeu.

Pour chaque image `<region>_<moment>.png` du dossier donné :
- raccord horizontal : les deux bords sont fondus l'un dans l'autre sur `RACCORD` px, pour que
  la bande fasse le tour du ciel sans couture (le shader la répète `tours` fois) ;
- réduite à `LARGEUR` px de large, WebP qualité 86 dans `assets/decor/ciel/` ;
- couleurs moyennes du haut et du bas de la peinture (10 % des lignes), écrites dans
  `data/climat/ciel.json` (`peintures.<region>.<moment>`) : le shader s'en sert pour accorder la
  peinture au ciel du moment.
`lune.png` devient `lune.webp` (carré de 512 px, fond noir).

Une peinture dont l'horizon n'est pas tout en bas se coupe : `--coupe <nom>=<part du bas>`.

Usage : python3 tools/assets/ciel_peint.py <dossier des PNG> [--racine <dépôt>] [--coupe …]
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path

import numpy as np
from PIL import Image

LARGEUR = 2048
RACCORD = 0.12
QUALITE = 86
LUNE_PX = 512
BANDE = 0.10


def raccord(pixels: np.ndarray, part: float = RACCORD) -> np.ndarray:
    """Bande sans couture : les `part` derniers pixels sont fondus dans les premiers."""
    width = pixels.shape[1]
    overlap = max(1, int(width * part))
    out = pixels[:, : width - overlap].astype(np.float32).copy()
    ramp = np.linspace(0.0, 1.0, overlap, dtype=np.float32)[None, :, None]
    out[:, :overlap] = pixels[:, :overlap] * ramp + pixels[:, width - overlap:] * (1.0 - ramp)
    return out


def couleur(pixels: np.ndarray) -> str:
    """Couleur moyenne (sRGB) d'un bloc de pixels, en « #rrggbb »."""
    mean = pixels.reshape(-1, pixels.shape[-1])[:, :3].mean(axis=0)
    return "#" + "".join(f"{int(round(min(255.0, max(0.0, c)))):02X}" for c in mean)


def mesure(pixels: np.ndarray) -> tuple[str, str]:
    """Couleurs du haut et du bas de la bande peinte."""
    rows = max(1, int(pixels.shape[0] * BANDE))
    return couleur(pixels[:rows]), couleur(pixels[-rows:])


def ciel(source: Path, dest: Path, cut: float = 0.0) -> tuple[str, str]:
    pixels = np.asarray(Image.open(source).convert("RGB"), dtype=np.float32)
    if cut > 0.0:
        pixels = pixels[: int(round(pixels.shape[0] * (1.0 - cut)))]
    seamless = raccord(pixels)
    image = Image.fromarray(np.clip(seamless, 0, 255).astype(np.uint8))
    height = round(image.height * LARGEUR / image.width)
    image = image.resize((LARGEUR, height), Image.LANCZOS)
    image.save(dest, "WEBP", quality=QUALITE, method=6)
    return mesure(np.asarray(image, dtype=np.float32))


def lune(source: Path, dest: Path) -> None:
    image = Image.open(source).convert("RGB")
    side = min(image.size)
    left, top = (image.width - side) // 2, (image.height - side) // 2
    image.crop((left, top, left + side, top + side)).resize((LUNE_PX, LUNE_PX), Image.LANCZOS) \
        .save(dest, "WEBP", quality=QUALITE, method=6)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("dossier", type=Path)
    parser.add_argument("--racine", type=Path, default=Path(__file__).resolve().parents[2])
    parser.add_argument("--coupe", action="append", default=[])
    args = parser.parse_args()
    cuts = {k: float(v) for k, _, v in (c.partition("=") for c in args.coupe)}
    out = args.racine / "assets/decor/ciel"
    out.mkdir(parents=True, exist_ok=True)
    data_path = args.racine / "data/climat/ciel.json"
    data = json.loads(data_path.read_text(encoding="utf-8"))
    for png in sorted(args.dossier.glob("*.png")):
        if png.stem == "lune":
            lune(png, out / "lune.webp")
            print("lune")
            continue
        region, _, moment = png.stem.rpartition("_")
        if moment not in ("matin", "jour", "soir", "nuit") or not region:
            print(f"ignoré : {png.name}")
            continue
        top, bottom = ciel(png, out / f"{png.stem}.webp", cuts.get(png.stem, 0.0))
        data.setdefault("peintures", {}).setdefault(region, {})[moment] = {
            "image": f"res://assets/decor/ciel/{png.stem}.webp", "haut": top, "bas": bottom}
        print(f"{png.stem} : haut {top}, bas {bottom}")
    data_path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
