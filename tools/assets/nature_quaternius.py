#!/usr/bin/env python3
"""Prépare la végétation et les rochers libres de Quaternius (Stylized Nature MegaKit, édition
gratuite « Standard », licence CC0) pour le jeu : sortie dans assets/decor/nature/.

Chaque modèle reste un glTF (`<nom>.gltf` + `<nom>.bin`) dont les textures sont partagées dans
`assets/decor/nature/textures/` : cinq arbres morts n'embarquent qu'une écorce. Textures
ramenées au mobile (écorce 1024 px en JPEG, normales 512 px ; feuillages en PNG 512 px pour
garder leur découpe, avec une variante de couleur calculée ici si besoin) [D].

Lot 4 : buisson fleuri, deux touffes de fleurs et herbe verte haute pour les lieux de la Source
et de Kossa (terrasses fleuries, berges des canaux, rizières) : leur feuillage reste vert,
semé par la section `semis` (un appel de dessin par modèle).

Lot 3 : champignon de sous-bois, semé par la bordure de la Forêt des Racines. Les rochers du
kit (roche moussue et roche ocre du désert) ont été essayés à la place des rochers du code
(`KitBuildings`) : trop vifs et trop facettés à côté du sol peint, ils se lisaient comme du
plastique. Les rochers du code, qui prennent les matières peintes du lieu, restent.

Lot 2 : herbe sèche haute et courte, buisson, fougère et plante à grandes feuilles, semés
par la `bordure` du tracé des lieux (savanes, Hautes Terres, Collines de fer, Forêt des Racines).

Lot 1 : les trois arbres morts (pentes brûlées des Collines de fer, lisière brûlée de la Forêt
des Racines). L'arbre « tordu » essayé en acacia de savane se lisait comme un feuillu d'Europe :
écarté, l'acacia reste une pièce unique à générer.

Source : https://quaternius.com/packs/stylizednaturemegakit.html (itch.io, « Standard »,
gratuit) ; archive gardée dans les fichiers du projet (`trone-vacant/banques/`), hors du dépôt.

Usage : tools/assets/nature_quaternius.py <dossier glTF de la MegaKit> [sortie]
"""
from __future__ import annotations

import colorsys
import json
import pathlib
import shutil
import sys

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parents[2]

# nom dans le jeu → modèle de la MegaKit (édition Standard), ou (modèle, {image d'origine →
# image du kit qui la remplace}) pour une variante de matière sur la même forme.
MODELES = {
	"arbre_mort_1": "DeadTree_1",
	"arbre_mort_2": "DeadTree_2",
	"arbre_mort_3": "DeadTree_4",
	"herbe_haute": "Grass_Wispy_Tall",
	"buisson": "Bush_Common",
	"fougere": "Fern_1",
	"plante_large": "Plant_1_Big",
	# Lot 3 : champignon de sous-bois.
	"champignon": "Mushroom_Common",
	# Lot 4 : fleurs et herbe verte des lieux de la Source et de Kossa (terrasses fleuries,
	# berges, rizières), semées par la section `semis`.
	"buisson_fleuri": "Bush_Common_Flowers",
	"fleurs_1": "Flower_3_Group",
	"fleurs_2": "Flower_4_Group",
	"herbe_verte": ("Grass_Common_Tall", {"Grass.png": "Grass.png@vert"}),
}

# image de la MegaKit → (nom dans le jeu, côté en px, format, variante de couleur).
TEXTURES = {
	"Bark_DeadTree.png": ("ecorce_morte", 1024, "jpg", None),
	"Bark_DeadTree_Normal.png": ("ecorce_morte_normal", 512, "jpg", None),
	"Grass.png": ("herbe_seche", 512, "png", "paille"),
	"Leaves_TwistedTree_C.png": ("feuillage_sec", 512, "png", "olive"),
	"Leaves.png": ("feuillage_sous_bois", 1024, "png", None),
	"Mushrooms.png": ("champignons", 512, "jpg", None),
	# Lot 4 ; « @vert » : la même image du kit gardée verte (l'herbe sèche est recolorée).
	"Flowers.png": ("fleurs", 512, "png", None),
	"Leaves_NormalTree_C.png": ("feuillage_buisson", 512, "png", None),
	"Grass.png@vert": ("herbe_verte", 256, "png", None),
}

# Variantes de couleur [D] : teinte (0-1), part de saturation et de clarté gardées.
# « paille » : herbe verte → paille dorée ; « olive » : feuillage tendre → vert-olive poussiéreux.
VARIANTES = {
	"paille": (0.12, 0.55, 1.05),
	"olive": (0.20, 0.70, 0.92),
}


def recolore(image: Image.Image, variante: str) -> Image.Image:
	"""Ramène chaque pixel à la teinte de la variante, en gardant ses nuances de clarté."""
	hue, sat_part, light_part = VARIANTES[variante]
	rgba = image.convert("RGBA")
	pixels = rgba.load()
	for y in range(rgba.size[1]):
		for x in range(rgba.size[0]):
			r, g, b, a = pixels[x, y]
			if a == 0:
				continue
			_, light, sat = colorsys.rgb_to_hls(r / 255.0, g / 255.0, b / 255.0)
			nr, ng, nb = colorsys.hls_to_rgb(hue, min(1.0, light * light_part), sat * sat_part)
			pixels[x, y] = (round(nr * 255), round(ng * 255), round(nb * 255), a)
	return rgba


def prepare_texture(src: pathlib.Path, out: pathlib.Path, name: str, side: int, fmt: str,
		variante: str | None) -> str:
	image = Image.open(src.with_name(src.name.split("@")[0]))
	image = image.resize((side, side), Image.LANCZOS)
	if variante:
		image = recolore(image, variante)
	target = out / "textures" / f"{name}.{fmt}"
	if fmt == "jpg":
		image.convert("RGB").save(target, quality=88, optimize=True)
	else:
		image.save(target, optimize=True)
	return target.name


def prepare_modele(src: pathlib.Path, out: pathlib.Path, name: str, source: str | tuple,
		textures: dict[str, str]) -> None:
	remplace: dict[str, str] = {}
	if isinstance(source, tuple):
		source, remplace = source
	data = json.loads((src / f"{source}.gltf").read_text(encoding="utf-8"))
	for image in data.get("images", []):
		uri = remplace.get(image["uri"], image["uri"])
		if uri not in textures:
			raise SystemExit(f"{source} : image {uri} sans préparation (TEXTURES)")
		image["uri"] = f"textures/{textures[uri]}"
		image["mimeType"] = "image/jpeg" if image["uri"].endswith(".jpg") else "image/png"
		image["name"] = pathlib.Path(textures[uri]).stem
	(buffer,) = data["buffers"]
	shutil.copyfile(src / buffer["uri"], out / f"{name}.bin")
	buffer["uri"] = f"{name}.bin"
	data.setdefault("asset", {})["copyright"] = "Quaternius, Stylized Nature MegaKit (CC0 1.0)"
	(out / f"{name}.gltf").write_text(json.dumps(data, ensure_ascii=False, indent=1), encoding="utf-8")


def main(argv: list[str]) -> int:
	if len(argv) < 2:
		print(__doc__, file=sys.stderr)
		return 2
	src = pathlib.Path(argv[1])
	out = pathlib.Path(argv[2]) if len(argv) > 2 else ROOT / "assets" / "decor" / "nature"
	(out / "textures").mkdir(parents=True, exist_ok=True)
	textures: dict[str, str] = {}
	for image, (name, side, fmt, variante) in TEXTURES.items():
		textures[image] = prepare_texture(src / image, out, name, side, fmt, variante)
	for name, source in MODELES.items():
		prepare_modele(src, out, name, source, textures)
		print(f"{name} ← {source if isinstance(source, str) else source[0]}")
	return 0


if __name__ == "__main__":
	sys.exit(main(sys.argv))
