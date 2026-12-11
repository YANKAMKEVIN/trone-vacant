#!/usr/bin/env python3
"""Prépare les textures peintes des lieux des chapitres 3 et 4 (lot B2, images Higgsfield).

Même traitement que le prologue (`textures_prologue.py`) : surfaces raccordables, 1024 px, JPEG.
Le chapitre se lit dans le nom : `source_*`, `gorge_*`, `mur_*` → chapitre 3 (la Source) ;
`kossa_*`, `digue_*` → chapitre 4 (Kossa et sa digue).

Usage : tools/assets/textures_chapitres3_4.py <dossier des sources>
Sources : les PNG dont le nom commence par « T_ » (dossier partagé du projet, b2/textures/).
Sortie : assets/decor/chapitre3/textures/ et assets/decor/chapitre4/textures/.
"""
from __future__ import annotations

import pathlib
import sys

from PIL import Image

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from textures_prologue import COTE, QUALITE, raccordable  # noqa: E402

CHAPITRE4 = ("kossa_", "digue_")


def chapitre(name: str) -> str:
	return "chapitre4" if name.startswith(CHAPITRE4) else "chapitre3"


def main() -> None:
	source = pathlib.Path(sys.argv[1])
	root = pathlib.Path(__file__).resolve().parents[2]
	for path in sorted(source.glob("T_*.png")):
		name = path.stem[2:]
		out = root / "assets/decor" / chapitre(name) / "textures"
		out.mkdir(parents=True, exist_ok=True)
		image = Image.open(path).convert("RGB")
		image.thumbnail((COTE, COTE), Image.LANCZOS)
		image = raccordable(image)
		target = out / (name + ".jpg")
		image.save(target, quality=QUALITE, optimize=True)
		print(f"{chapitre(name)}/{target.name} : {image.size[0]}×{image.size[1]}, {target.stat().st_size // 1024} Ko")


if __name__ == "__main__":
	main()
