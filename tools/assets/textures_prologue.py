#!/usr/bin/env python3
"""Prépare les textures peintes des lieux du prologue (images Kling) pour le jeu.

- textures de surface (sol, murs, herbe, eau) : rendues raccordables (la moitié décalée de
  l'image fondue sous l'original vers les bords : plus de couture d'une tuile à l'autre),
  1024 px, JPEG ;
- panneaux (rideaux, tentures, fond de forêt) : gardés entiers, 1024 px de haut ou de large au
  plus, JPEG ;
- bannières : fond détouré (pointe, franges), WebP avec transparence.

Usage : tools/assets/textures_prologue.py <dossier des sources> [sortie]
Sources : branche claude/prologue-lieux-sources, dossier art/lieux_sources/textures/ (PNG).
Sortie par défaut : assets/decor/prologue/textures/.
"""
from __future__ import annotations

import pathlib
import sys

import numpy as np
from PIL import Image

# Bannières : fond détouré (transparence), pour la pointe et les franges.
DETOURES = {"cour_banniere_pourpre", "portes_banniere"}
# Bannière peinte devant un mur texturé (le détourage y mordrait le tissu) : recadrée sur le
# tissu, sans la pointe (fractions gauche, haut, droite, bas).
RECADRAGES = {"cour_banniere_or": (0.15, 0.07, 0.85, 0.78)}
PANNEAUX = {"app_rideau", "couloir_tenture", "foret_fond"}
# Images générées mais non retenues dans les lieux.
IGNOREES = {"foret_feuillage"}
COTE = 1024
QUALITE = 88


def raccordable(image: Image.Image) -> Image.Image:
	"""Texture qui se répète sans couture : bords pris de l'image décalée d'une demi-tuile."""
	pixels = np.asarray(image, dtype=np.float32)
	h, w = pixels.shape[:2]
	shifted = np.roll(pixels, (h // 2, w // 2), axis=(0, 1))
	y = np.abs(np.linspace(-1.0, 1.0, h))[:, None]
	x = np.abs(np.linspace(-1.0, 1.0, w))[None, :]
	edge = np.clip(np.maximum(x, y), 0.0, 1.0)
	weight = np.clip((1.0 - edge) / 0.35, 0.0, 1.0)[..., None]
	blended = pixels * weight + shifted * (1.0 - weight)
	return Image.fromarray(np.clip(blended, 0, 255).astype(np.uint8))


def detoure(image: Image.Image, tolerance: float = 38.0) -> Image.Image:
	"""Fond retiré : les pixels proches de la couleur des coins, reliés aux bords, deviennent
	transparents ; l'image est recadrée sur ce qui reste."""
	pixels = np.asarray(image, dtype=np.float32)
	h, w = pixels.shape[:2]
	corners = np.array([pixels[2, 2], pixels[2, w - 3], pixels[h - 3, 2], pixels[h - 3, w - 3]])
	distance = np.min(np.linalg.norm(pixels[:, :, None, :] - corners[None, None], axis=-1), axis=-1)
	candidate = distance < tolerance
	# Remplissage depuis les bords : seul le fond relié au cadre est retiré.
	background = np.zeros((h, w), dtype=bool)
	stack = [(y, x) for y in (0, h - 1) for x in range(w)] + [(y, x) for x in (0, w - 1) for y in range(h)]
	while stack:
		y, x = stack.pop()
		if background[y, x] or not candidate[y, x]:
			continue
		background[y, x] = True
		for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
			ny, nx = y + dy, x + dx
			if 0 <= ny < h and 0 <= nx < w and not background[ny, nx]:
				stack.append((ny, nx))
	alpha = np.where(background, 0, 255).astype(np.uint8)
	rgba = Image.fromarray(np.dstack([pixels.astype(np.uint8), alpha]), "RGBA")
	return rgba.crop(rgba.getbbox())


def main() -> None:
	source = pathlib.Path(sys.argv[1])
	root = pathlib.Path(__file__).resolve().parents[2]
	out = pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else root / "assets/decor/prologue/textures"
	out.mkdir(parents=True, exist_ok=True)
	for path in sorted(source.glob("*.png")):
		if path.stem in IGNOREES:
			continue
		image = Image.open(path).convert("RGB")
		image.thumbnail((COTE, COTE), Image.LANCZOS)
		if path.stem in DETOURES:
			image = detoure(image)
			target = out / (path.stem + ".webp")
			image.save(target, quality=QUALITE)
		else:
			if path.stem in RECADRAGES:
				left, top, right, bottom = RECADRAGES[path.stem]
				w, h = image.size
				image = image.crop((int(left * w), int(top * h), int(right * w), int(bottom * h)))
			elif path.stem not in PANNEAUX:
				image = raccordable(image)
			target = out / (path.stem + ".jpg")
			image.save(target, quality=QUALITE, optimize=True)
		print(f"{target.name} : {image.size[0]}×{image.size[1]}, {target.stat().st_size // 1024} Ko")


if __name__ == "__main__":
	main()
