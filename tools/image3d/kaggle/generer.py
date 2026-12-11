"""Carnet Kaggle (ou Colab) : images d'objets → GLB texturés, sur la carte graphique gratuite.

Moteurs (fichier moteur.txt du jeu de données, ou variable IMAGE3D_MOTEUR) :
- trellis : Microsoft TRELLIS image-large, licence MIT, texture comprise. Droits verts.
- hunyuan : Tencent Hunyuan3D-2 (forme 2mini + texture Paint turbo). Licence hors UE,
  Royaume-Uni et Corée : volumes provisoires seulement (docs/droits/registre.md).

Entrée : toutes les images PNG/JPEG du dossier IMAGE3D_ENTREE (par défaut le premier jeu de
données monté sous /kaggle/input). Sortie : /kaggle/working/<nom>.glb, puis allègement sur le Mac
par tools/image3d/kaggle/lancer.sh. Un objet en échec n'arrête pas les autres (rapport.txt).
"""
import glob
import os
import subprocess
import sys
import time
import traceback

TRAVAIL = os.environ.get("IMAGE3D_SORTIE", "/kaggle/working" if os.path.isdir("/kaggle") else "/content/sortie")
os.makedirs(TRAVAIL, exist_ok=True)
SOURCES = "/tmp/image3d"
os.makedirs(SOURCES, exist_ok=True)


def sh(cmd: str, dossier: str | None = None) -> None:
	print(f"$ {cmd}", flush=True)
	subprocess.run(cmd, shell=True, check=True, cwd=dossier, executable="/bin/bash")


def entree() -> str:
	if os.environ.get("IMAGE3D_ENTREE"):
		return os.environ["IMAGE3D_ENTREE"]
	montes = sorted(glob.glob("/kaggle/input/*/"))
	if not montes:
		sys.exit("aucun jeu de données d'images monté sous /kaggle/input")
	return montes[0]


def images(dossier: str) -> list[str]:
	return sorted(p for e in ("png", "jpg", "jpeg", "webp") for p in glob.glob(os.path.join(dossier, "**", f"*.{e}"), recursive=True))


def moteur(dossier: str) -> str:
	m = os.environ.get("IMAGE3D_MOTEUR")
	f = os.path.join(dossier, "moteur.txt")
	if not m and os.path.exists(f):
		m = open(f).read().strip()
	m = (m or "trellis").lower()
	if m not in ("trellis", "hunyuan"):
		sys.exit(f"moteur inconnu : {m}")
	return m


# --- TRELLIS (MIT) ------------------------------------------------------------------------------

def installer_trellis() -> str:
	d = os.path.join(SOURCES, "TRELLIS")
	if not os.path.isdir(d):
		sh(f"git clone -q --recurse-submodules https://github.com/microsoft/TRELLIS.git {d}")
	# Carte T4 : pas de flash-attn, xformers à la place ; installations du script officiel.
	sh(". ./setup.sh --basic --xformers --diffoctreerast --spconv --mipgaussian --kaolin --nvdiffrast", d)
	return d


def generer_trellis(liste: list[str]) -> None:
	d = installer_trellis()
	sys.path.insert(0, d)
	os.environ.setdefault("ATTN_BACKEND", "xformers")
	os.environ.setdefault("SPCONV_ALGO", "native")
	from PIL import Image
	from trellis.pipelines import TrellisImageTo3DPipeline
	from trellis.utils import postprocessing_utils
	pipe = TrellisImageTo3DPipeline.from_pretrained("microsoft/TRELLIS-image-large")
	pipe.cuda()
	for chemin in liste:
		def un(chemin=chemin):
			sortie = pipe.run(Image.open(chemin), seed=1, formats=["gaussian", "mesh"])
			glb = postprocessing_utils.to_glb(sortie["gaussian"][0], sortie["mesh"][0],
				simplify=0.95, texture_size=1024)
			glb.export(os.path.join(TRAVAIL, nom(chemin) + ".glb"))
		faire(chemin, un)


# --- Hunyuan3D-2 (licence hors UE) ------------------------------------------------------------

def installer_hunyuan() -> str:
	d = os.path.join(SOURCES, "Hunyuan3D-2")
	if not os.path.isdir(d):
		sh(f"git clone -q https://github.com/Tencent-Hunyuan/Hunyuan3D-2.git {d}")
	sh("pip install -q -r requirements.txt 'transformers<5' && pip install -q --no-deps -e .", d)
	sh("pip install -q --no-build-isolation .", os.path.join(d, "hy3dgen/texgen/custom_rasterizer"))
	sh("python setup.py -q install", os.path.join(d, "hy3dgen/texgen/differentiable_renderer"))
	return d


def generer_hunyuan(liste: list[str]) -> None:
	installer_hunyuan()
	import gc
	import torch
	from PIL import Image
	from rembg import new_session, remove
	from hy3dgen.shapegen import DegenerateFaceRemover, FloaterRemover, Hunyuan3DDiTFlowMatchingPipeline
	from hy3dgen.texgen import Hunyuan3DPaintPipeline
	session = new_session("birefnet-general")  # MIT ; pas le modèle par défaut (non commercial)
	formes = {}
	forme = Hunyuan3DDiTFlowMatchingPipeline.from_pretrained(
		"tencent/Hunyuan3D-2mini", subfolder="hunyuan3d-dit-v2-mini-turbo", use_safetensors=False)
	forme.enable_flashvdm(topk_mode="merge")
	for chemin in liste:
		def un(chemin=chemin):
			img = remove(Image.open(chemin).convert("RGB"), session=session).convert("RGBA")
			m = forme(image=img, num_inference_steps=5, octree_resolution=380, num_chunks=20000,
				generator=torch.manual_seed(12345), output_type="trimesh")[0]
			formes[chemin] = (img, DegenerateFaceRemover()(FloaterRemover()(m)))
		faire(chemin, un, etape="forme")
	# La carte T4 (16 Go) ne tient pas les deux modèles : la forme sort avant la texture.
	del forme
	gc.collect()
	torch.cuda.empty_cache()
	peintre = Hunyuan3DPaintPipeline.from_pretrained("tencent/Hunyuan3D-2", subfolder="hunyuan3d-paint-v2-0-turbo")
	for chemin, (img, m) in formes.items():
		faire(chemin, lambda: peintre(m, image=img).export(os.path.join(TRAVAIL, nom(chemin) + ".glb")))


# --- commun -------------------------------------------------------------------------------------

RAPPORT: list[str] = []


def nom(chemin: str) -> str:
	return os.path.splitext(os.path.basename(chemin))[0]


def faire(chemin: str, fn, etape: str = "glb") -> None:
	t = time.time()
	try:
		fn()
		RAPPORT.append(f"ok\t{nom(chemin)}\t{etape}\t{time.time() - t:.0f} s")
	except Exception:  # un objet raté ne bloque pas le lot
		traceback.print_exc()
		RAPPORT.append(f"échec\t{nom(chemin)}\t{etape}\t{traceback.format_exc().splitlines()[-1]}")
	print(RAPPORT[-1], flush=True)


def main() -> None:
	dossier = entree()
	liste = images(dossier)
	if not liste:
		sys.exit(f"aucune image dans {dossier}")
	m = moteur(dossier)
	print(f"{len(liste)} image(s), moteur {m}", flush=True)
	(generer_trellis if m == "trellis" else generer_hunyuan)(liste)
	with open(os.path.join(TRAVAIL, "rapport.txt"), "w") as f:
		f.write(f"moteur\t{m}\n" + "\n".join(RAPPORT) + "\n")
	print("\n".join(RAPPORT))


if __name__ == "__main__":
	main()
