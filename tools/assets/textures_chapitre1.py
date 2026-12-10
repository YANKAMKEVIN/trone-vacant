#!/usr/bin/env python3
"""Prépare les textures peintes des lieux du chapitre 1 (images Kling) pour le jeu.

Mêmes traitements que le prologue (`textures_prologue.py`) :
- surfaces (sols, murs, chaume, bois, herbe, falaise) : raccordables, 1024 px (512 pour celles
  vues de loin ou en petit), JPEG ;
- panneau (mer de nuages au-delà de la falaise) : gardé entier, 1536 px de large, JPEG ;
- détourées (bannière de l'École, cercle de glyphes, natte et coussin) : fond retiré, WebP
  avec transparence.

Usage : tools/assets/textures_chapitre1.py <dossier des sources> [sortie]
Sources : branche claude/chapitre1-lieux-sources, dossier art/chapitre1/sources/ (les PNG
dont le nom commence par « T_ »). Sortie par défaut : assets/decor/chapitre1/textures/.
"""
from __future__ import annotations

import pathlib
import sys

from PIL import Image

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from textures_prologue import COTE, QUALITE, detoure, raccordable  # noqa: E402

DETOURES = {"banniere_ecole", "cercle_glyphes", "natte_coussin"}
PANNEAUX = {"monts_nuages": 1536}
## Surfaces vues de loin ou en petit : 512 px (poids de l'APK) [D].
PETITES = {"monts_falaise", "monts_aiguilles", "bois_sombre", "refuge_mur"}
## Côté des images détourées, au plus (poids de l'APK) [D].
DETOURES_COTE = {"cercle_glyphes": 768, "natte_coussin": 512}


def main() -> None:
	source = pathlib.Path(sys.argv[1])
	root = pathlib.Path(__file__).resolve().parents[2]
	out = pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else root / "assets/decor/chapitre1/textures"
	out.mkdir(parents=True, exist_ok=True)
	for path in sorted(source.glob("T_*.png")):
		name = path.stem[2:]
		image = Image.open(path).convert("RGB")
		side = PANNEAUX.get(name, COTE)
		image.thumbnail((side, side), Image.LANCZOS)
		if name in DETOURES:
			image = detoure(image)
			cap = DETOURES_COTE.get(name, COTE)
			image.thumbnail((cap, cap), Image.LANCZOS)
			target = out / (name + ".webp")
			image.save(target, quality=QUALITE)
		else:
			if name not in PANNEAUX:
				image = raccordable(image)
			if name in PETITES:
				image = image.resize((512, 512), Image.LANCZOS)
			target = out / (name + ".jpg")
			image.save(target, quality=QUALITE, optimize=True)
		print(f"{target.name} : {image.size[0]}×{image.size[1]}, {target.stat().st_size // 1024} Ko")


if __name__ == "__main__":
	main()
