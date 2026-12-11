#!/usr/bin/env python3
"""Prépare les textures peintes des lieux du chapitre 2 (images Higgsfield) pour le jeu.

Mêmes traitements que le prologue (`textures_prologue.py`) :
- surfaces (sol de forge, roche et herbe des Crêtes, falaise, terre et éboulis de la Passe) : raccordables, 1024 px, JPEG ;
- détourées (fanions ocre et indigo des Crêtes) : fond retiré, WebP avec transparence ;
- tache au sol (cour noircie de la Forge, `cour_forge.webp`) : le sol de forge découpé en
  disque au bord irrégulier, posé à plat par une zone `decal`.

Usage : tools/assets/textures_chapitre2.py <dossier des sources> [sortie]
Sources : branche claude/chapitre2-lieux-sources, dossier art/chapitre1/sources/ (les PNG
dont le nom commence par « T_ »). Sortie par défaut : assets/decor/chapitre2/textures/.
"""
from __future__ import annotations

import pathlib
import sys

from PIL import Image

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from textures_prologue import COTE, QUALITE, detoure, raccordable  # noqa: E402

DETOURES = {"fanion_ocre", "fanion_indigo"}
PANNEAUX: dict[str, int] = {}
# Taches au sol tirées d'une surface : nom de la source → nom de la tache.
TACHES = {"forge_sol": "cour_forge"}


def tache(image: Image.Image, seed: int = 3) -> Image.Image:
	"""Disque au bord irrégulier (rayon qui ondule) pour une tache posée au sol."""
	import math
	import random

	rng = random.Random(seed)
	side = image.size[0]
	waves = [(rng.uniform(0.03, 0.07), rng.randint(3, 9), rng.uniform(0, 6.3)) for _ in range(4)]
	mask = Image.new("L", image.size, 0)
	pixels = mask.load()
	centre = side / 2.0
	for y in range(side):
		for x in range(side):
			dx, dy = (x - centre) / centre, (y - centre) / centre
			angle = math.atan2(dy, dx)
			edge = 0.82 + sum(a * math.sin(n * angle + p) for a, n, p in waves)
			if math.hypot(dx, dy) < edge and rng.random() > 0.02:
				pixels[x, y] = 255
	# Suie : plus sombre et un peu plus chaude que le sol de forge [D] (lisible sous le soleil).
	from PIL import ImageEnhance
	dark = ImageEnhance.Brightness(image.convert("RGB")).enhance(0.6)
	red, green, blue = dark.split()
	red = red.point(lambda v: min(255, int(v * 1.12)))
	result = Image.merge("RGBA", (red, green, blue, mask))
	return result


def main() -> None:
	source = pathlib.Path(sys.argv[1])
	root = pathlib.Path(__file__).resolve().parents[2]
	out = pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else root / "assets/decor/chapitre2/textures"
	out.mkdir(parents=True, exist_ok=True)
	for path in sorted(source.glob("T_*.png")):
		name = path.stem[2:]
		image = Image.open(path).convert("RGB")
		side = PANNEAUX.get(name, COTE)
		image.thumbnail((side, side), Image.LANCZOS)
		if name in TACHES:
			# Une tache ne sert qu'à plat (zone « decal ») : pas de texture répétée à côté.
			spot = tache(raccordable(image).resize((512, 512), Image.LANCZOS))
			target = out / (TACHES[name] + ".webp")
			spot.save(target, quality=QUALITE)
			print(f"{target.name} : 512×512, {target.stat().st_size // 1024} Ko")
			continue
		if name in DETOURES:
			image = detoure(image)
			target = out / (name + ".webp")
			image.save(target, quality=QUALITE)
		else:
			if name not in PANNEAUX:
				image = raccordable(image)
			target = out / (name + ".jpg")
			image.save(target, quality=QUALITE, optimize=True)
		print(f"{target.name} : {image.size[0]}×{image.size[1]}, {target.stat().st_size // 1024} Ko")


if __name__ == "__main__":
	main()
