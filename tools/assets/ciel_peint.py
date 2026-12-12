#!/usr/bin/env python3
"""Ciels peints : des PNG Higgsfield (21:9) aux textures du jeu.

Pour chaque image `<region>_<moment>.png` du dossier donné :
- raccord horizontal : les deux bords sont fondus l'un dans l'autre sur `RACCORD` px, pour que
  la bande fasse le tour du ciel sans couture (le shader la répète `tours` fois) ;
- réduite à `LARGEUR` px de large, WebP qualité 86 dans `assets/decor/ciel/` ;
- couleurs moyennes du haut et du bas de la peinture (10 % des lignes), écrites dans
  `data/climat/ciel.json` (`peintures.<region>.<moment>`) : le shader s'en sert pour accorder la
  peinture au ciel du moment.
Une planche `<region>_grille.png` (`--etiquettes <planche>=<part>` ôte la gauche de chaque
panneau si le modèle y a écrit le nom du moment) (2 × 2 panneaux séparés par un trait : matin en haut à gauche,
jour en haut à droite, soir en bas à gauche, nuit en bas à droite) est d'abord découpée en quatre
ciels, bords des panneaux rognés de `MARGE` pour ôter les traits.
`lune.png` devient `lune.webp` (carré de 512 px, fond noir, disque fondu au bord).

Une peinture dont l'horizon n'est pas tout en bas se coupe : `--coupe <nom>=<part du bas>`.
Un mot écrit en haut à gauche par le modèle (« DAWN »…) s'efface : `--efface <nom>=<l>x<h>`
(parts de la largeur et de la hauteur) recouvre ce coin par le ciel voisin, à sa droite.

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
MARGE = 0.025
GRILLE = (("matin", 0, 0), ("jour", 0, 1), ("soir", 1, 0), ("nuit", 1, 1))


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


def rogne(pixels: np.ndarray, part: float = 0.06) -> np.ndarray:
    """Ôte un cadre uni (blanc, noir) autour de la peinture : lignes et colonnes de bord presque
    uniformes et très claires ou très sombres, sur `part` de la taille au plus."""
    def plain(line: np.ndarray) -> bool:
        lum = line.mean(axis=-1)
        return float(lum.std()) < 8.0 and (float(lum.mean()) > 225.0 or float(lum.mean()) < 18.0)

    top, bottom, left, right = 0, pixels.shape[0], 0, pixels.shape[1]
    limit_y, limit_x = int(pixels.shape[0] * part), int(pixels.shape[1] * part)
    while top < limit_y and plain(pixels[top, left:right]):
        top += 1
    while pixels.shape[0] - bottom < limit_y and plain(pixels[bottom - 1, left:right]):
        bottom -= 1
    while left < limit_x and plain(pixels[top:bottom, left]):
        left += 1
    while pixels.shape[1] - right < limit_x and plain(pixels[top:bottom, right - 1]):
        right -= 1
    # Deux lignes de plus : le bord du cadre est souvent adouci.
    pad = 2
    return pixels[top + (pad if top else 0): bottom - (pad if bottom < pixels.shape[0] else 0),
                  left + (pad if left else 0): right - (pad if right < pixels.shape[1] else 0)]


def efface(pixels: np.ndarray, part_w: float, part_h: float) -> np.ndarray:
    """Recouvre le coin haut gauche ([part_w] × [part_h]) par le ciel juste à sa droite, fondu
    sur le dernier quart pour ne pas laisser de bord."""
    out = pixels.copy()
    w, h = int(round(pixels.shape[1] * part_w)), int(round(pixels.shape[0] * part_h))
    if w <= 0 or h <= 0 or 2 * w > pixels.shape[1]:
        return out
    patch = pixels[:h, w:2 * w]
    fade = np.ones(w, dtype=np.float32)
    ramp = max(1, w // 4)
    fade[w - ramp:] = np.linspace(1.0, 0.0, ramp)
    vfade = np.ones(h, dtype=np.float32)
    vramp = max(1, h // 4)
    vfade[h - vramp:] = np.linspace(1.0, 0.0, vramp)
    mask = (vfade[:, None] * fade[None, :])[..., None]
    out[:h, :w] = patch * mask + pixels[:h, :w] * (1.0 - mask)
    return out


def ciel(source: Path, dest: Path, cut: float = 0.0, erase: tuple[float, float] | None = None) -> tuple[str, str]:
    pixels = rogne(np.asarray(Image.open(source).convert("RGB"), dtype=np.float32))
    if erase:
        pixels = efface(pixels, *erase)
    if cut > 0.0:
        pixels = pixels[: int(round(pixels.shape[0] * (1.0 - cut)))]
    seamless = raccord(pixels)
    image = Image.fromarray(np.clip(seamless, 0, 255).astype(np.uint8))
    if image.width != LARGEUR:
        image = image.resize((LARGEUR, round(image.height * LARGEUR / image.width)), Image.LANCZOS)
    image.save(dest, "WEBP", quality=QUALITE, method=6)
    return mesure(np.asarray(image, dtype=np.float32))


def grille(source: Path, dest: Path, left: float = 0.0) -> list[Path]:
    """Découpe une planche 2 × 2 en quatre PNG `<region>_<moment>.png` dans [dest] ; [left] :
    part de chaque panneau ôtée à gauche (là où le modèle a parfois écrit le nom du moment)."""
    region = source.stem.removesuffix("_grille")
    image = Image.open(source).convert("RGB")
    half_w, half_h = image.width // 2, image.height // 2
    mx, my = int(half_w * MARGE), int(half_h * MARGE)
    out = []
    for moment, row, col in GRILLE:
        box = (col * half_w + mx + int(half_w * left), row * half_h + my, (col + 1) * half_w - mx, (row + 1) * half_h - my)
        path = dest / f"{region}_{moment}.png"
        image.crop(box).save(path)
        out.append(path)
    return out


def lune(source: Path, dest: Path) -> None:
    image = Image.open(source).convert("RGB")
    side = min(image.size)
    left, top = (image.width - side) // 2, (image.height - side) // 2
    square = image.crop((left, top, left + side, top + side)).resize((LUNE_PX, LUNE_PX), Image.LANCZOS)
    Image.fromarray(np.clip(disque(np.asarray(square, dtype=np.float32)), 0, 255).astype(np.uint8)) \
        .save(dest, "WEBP", quality=QUALITE, method=6)


def disque(pixels: np.ndarray, inner: float = 0.47, outer: float = 0.5) -> np.ndarray:
    """Garde le disque central (fondu vers le noir entre [inner] et [outer] du côté) : une lune
    coupée par le bord de l'image redevient un disque propre."""
    h, w = pixels.shape[:2]
    yy, xx = np.mgrid[0:h, 0:w]
    r = np.hypot((xx + 0.5) / w - 0.5, (yy + 0.5) / h - 0.5)
    mask = np.clip((outer - r) / (outer - inner), 0.0, 1.0)[..., None]
    return pixels * mask


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("dossier", type=Path)
    parser.add_argument("--racine", type=Path, default=Path(__file__).resolve().parents[2])
    parser.add_argument("--coupe", action="append", default=[])
    parser.add_argument("--etiquettes", action="append", default=[],
                        help="<planche>=<part> : part ôtée à gauche de chaque panneau")
    parser.add_argument("--efface", action="append", default=[],
                        help="<nom>=<l>x<h> : coin haut gauche recouvert (parts de l'image)")
    args = parser.parse_args()
    erases = {k: tuple(float(x) for x in v.split("x")) for k, _, v in (c.partition("=") for c in args.efface)}
    labels = {k: float(v) for k, _, v in (c.partition("=") for c in args.etiquettes)}
    cuts = {k: float(v) for k, _, v in (c.partition("=") for c in args.coupe)}
    out = args.racine / "assets/decor/ciel"
    out.mkdir(parents=True, exist_ok=True)
    data_path = args.racine / "data/climat/ciel.json"
    data = json.loads(data_path.read_text(encoding="utf-8"))
    for sheet in sorted(args.dossier.glob("*_grille.png")):
        for path in grille(sheet, args.dossier, labels.get(sheet.stem, 0.0)):
            print(f"découpé : {path.name}")
    for png in sorted(args.dossier.glob("*.png")):
        if png.stem.endswith("_grille"):
            continue
        if png.stem == "lune":
            lune(png, out / "lune.webp")
            print("lune")
            continue
        region, _, moment = png.stem.rpartition("_")
        if moment not in ("matin", "jour", "soir", "nuit") or not region:
            print(f"ignoré : {png.name}")
            continue
        top, bottom = ciel(png, out / f"{png.stem}.webp", cuts.get(png.stem, 0.0), erases.get(png.stem))
        data.setdefault("peintures", {}).setdefault(region, {})[moment] = {
            "image": f"res://assets/decor/ciel/{png.stem}.webp", "haut": top, "bas": bottom}
        print(f"{png.stem} : haut {top}, bas {bottom}")
    data_path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
