#!/usr/bin/env python3
"""Relief des matières : carte de relief (normal map) et rugosité tirées d'une texture peinte.

Aucune génération payante : la hauteur est lue dans la peinture elle-même (les joints et les
creux sont sombres, les reliefs clairs), sur plusieurs échelles, puis dérivée en normales.
Les textures se répètent : les bords se raccordent (calcul en boucle).

Écrit, à côté de <nom>.jpg : <nom>_normal.jpg (convention OpenGL, celle de Godot) et
<nom>_rugosite.jpg (gris : blanc = mat). [SurfaceMaterial] les trouve tout seul.
Usage : tools/assets/relief.py <texture>... [--force F] [--rugosite R] [--ecart E]
  --force : profondeur du relief (2.0 [D]) ; --rugosite : rugosité moyenne (0.8 [D]) ;
  --ecart : variation de rugosité entre creux et reliefs (0.25 [D]).
Détail : docs/tech/lumiere.md (« Matières en relief »).
"""
import argparse
import sys
from pathlib import Path

import numpy as np
from PIL import Image

# Échelles (en pixels sur 1 024) et poids de la hauteur : détail fin, briques, grandes formes.
SCALES = ((1.5, 0.35), (4.0, 0.45), (12.0, 0.20))


def _blur(a: np.ndarray, radius: float) -> np.ndarray:
    """Flou gaussien circulaire (par transformée de Fourier) : la texture se répète."""
    fy = np.fft.fftfreq(a.shape[0])[:, None]
    fx = np.fft.fftfreq(a.shape[1])[None, :]
    kernel = np.exp(-2.0 * (np.pi * radius) ** 2 * (fx * fx + fy * fy))
    return np.real(np.fft.ifft2(np.fft.fft2(a) * kernel)).astype(np.float32)


def height_of(rgb: np.ndarray) -> np.ndarray:
    """Hauteur 0..1 : luminance, passe-haut à plusieurs échelles (l'éclairage peint s'efface)."""
    lum = rgb[..., 0] * 0.299 + rgb[..., 1] * 0.587 + rgb[..., 2] * 0.114
    scale = rgb.shape[1] / 1024.0
    height = np.zeros_like(lum)
    for radius, weight in SCALES:
        fine = _blur(lum, radius * 0.35 * scale) if radius > 1.5 else lum
        height += weight * (fine - _blur(lum, radius * 4.0 * scale))
    height -= height.min()
    return height / max(float(height.max()), 1e-6)


def normals_of(height: np.ndarray, strength: float) -> np.ndarray:
    """Normales OpenGL (y vers le haut de l'image) par différences centrées, en boucle."""
    dx = (np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)) * 0.5
    dy = (np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)) * 0.5
    k = strength * height.shape[1] / 256.0
    n = np.stack([-dx * k, dy * k, np.ones_like(height)], axis=-1)
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    return ((n * 0.5 + 0.5) * 255.0).round().clip(0, 255).astype(np.uint8)


def roughness_of(height: np.ndarray, base: float, spread: float) -> np.ndarray:
    """Rugosité : les creux (joints, fissures) sont plus mats, les reliefs plus lisses."""
    r = base + spread * (0.5 - height)
    return (r.clip(0.05, 1.0) * 255.0).round().astype(np.uint8)


def write_import(path: Path, normal_map: bool) -> None:
    """Réglages d'import Godot : compressée pour le GPU, mipmaps ; carte de relief marquée
    comme telle (compression adaptée aux normales). Godot complète le reste au réimport ; un
    fichier déjà importé garde le sien (et son identifiant)."""
    target = path.with_name(path.name + ".import")
    if target.exists():
        return
    target.write_text(
        "[remap]\n\nimporter=\"texture\"\ntype=\"CompressedTexture2D\"\n\n[params]\n\n"
        "compress/mode=2\n"
        f"compress/normal_map={1 if normal_map else 2}\n"
        "mipmaps/generate=true\n"
        "detect_3d/compress_to=0\n", encoding="utf-8")


def make(path: Path, strength: float, base: float, spread: float) -> tuple[Path, Path]:
    rgb = np.asarray(Image.open(path).convert("RGB"), dtype=np.float32) / 255.0
    height = height_of(rgb)
    normal_path = path.with_name(path.stem + "_normal.jpg")
    rough_path = path.with_name(path.stem + "_rugosite.jpg")
    Image.fromarray(normals_of(height, strength), "RGB").save(normal_path, quality=94, subsampling=0)
    Image.fromarray(roughness_of(height, base, spread), "L").save(rough_path, quality=90)
    write_import(normal_path, True)
    write_import(rough_path, False)
    return normal_path, rough_path


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("textures", nargs="+", type=Path)
    parser.add_argument("--force", type=float, default=2.0)
    parser.add_argument("--rugosite", type=float, default=0.8)
    parser.add_argument("--ecart", type=float, default=0.25)
    args = parser.parse_args(argv)
    for texture in args.textures:
        normal, rough = make(texture, args.force, args.rugosite, args.ecart)
        print(f"{texture} → {normal.name}, {rough.name}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
