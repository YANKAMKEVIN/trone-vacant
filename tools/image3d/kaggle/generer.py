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


def sh(cmd: str, dossier=None) -> None:
	print(f"$ {cmd}", flush=True)
	subprocess.run(cmd, shell=True, check=True, cwd=dossier, executable="/bin/bash")


def entree():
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

TRELLIS_PY = "/tmp/trellis-venv/bin/python"
# Kaggle et Colab passent à Python 3.13 et torch 2.11 / CUDA 13 : trop récents pour les extensions
# de TRELLIS. On monte donc un Python 3.10 à part, avec les versions de l'espace officiel
# (torch 2.4 / CUDA 12.1).
TRELLIS_PAQUETS = [
	"torch==2.4.0", "torchvision==0.19.0", "xformers==0.0.27.post2", "pillow==10.4.0",
	"imageio==2.36.1", "imageio-ffmpeg==0.5.1", "tqdm", "easydict", "opencv-python-headless==4.10.0.84",
	"scipy==1.14.1", "rembg==2.0.60", "onnxruntime==1.20.1", "trimesh==4.5.3", "xatlas==0.0.9",
	"pyvista==0.44.2", "pymeshfix==0.17.0", "igraph==0.11.8", "transformers==4.46.3", "spconv-cu120==2.3.6",
	"numpy<2", "open3d==0.18.0", "plyfile", "ninja", "git+https://github.com/EasternJournalist/utils3d.git@9a4eb15e4021b67b12c460c7057d642626897ec8",
	"setuptools", "wheel",
]
# Compilateur CUDA 12.1 (celui de torch 2.4) : le système en a un trop récent (13) et les paquets
# pip de NVIDIA n'ont pas nvcc. Pris sur le canal conda de NVIDIA avec micromamba.
CUDA = "/tmp/cuda121"
# Les extensions précompilées de l'espace officiel n'ont pas le code de la carte T4 (sm 7.5) :
# erreur CUDA 209 au premier rendu. On les compile donc sur place, pour la carte présente.
EXTENSIONS = [
	("https://github.com/NVlabs/nvdiffrast.git", "nvdiffrast", "."),
	("https://github.com/autonomousvision/mip-splatting.git", "mip-splatting",
		"submodules/diff-gaussian-rasterization"),
]


def qualite(dossier: str) -> tuple[float, int]:
	"""qualite.txt du jeu de données : « réduction texture » (défaut 0.95 1024, environ 6 000
	triangles ; 0.5 2048 garde environ 60 000 triangles pour les héros du niveau haut)."""
	f = os.path.join(dossier, "qualite.txt")
	if dossier and os.path.exists(f):
		r, t = open(f).read().split()[:2]
		return float(r), int(t)
	return 0.95, 1024


def compiler_extensions() -> None:
	if not os.path.exists(f"{CUDA}/bin/nvcc"):
		sh("for i in 1 2 3 4 5; do curl -Ls --retry 5 -o /tmp/mm.tar.bz2 https://micro.mamba.pm/api/micromamba/linux-64/latest && tar -xjf /tmp/mm.tar.bz2 -C /tmp bin/micromamba && break; sleep 20; done; test -x /tmp/bin/micromamba")
		# gcc 12 : nvcc 12.1 refuse les gcc plus récents du système.
		sh(f"/tmp/bin/micromamba create -q -y -p {CUDA} -c nvidia/label/cuda-12.1.1 -c conda-forge "
			"cuda-nvcc cuda-cudart-dev cuda-cccl libcusparse-dev libcublas-dev libcusolver-dev libcurand-dev "
			"gcc_linux-64=12 gxx_linux-64=12")
	cap = subprocess.run(["nvidia-smi", "--query-gpu=compute_cap", "--format=csv,noheader"],
		capture_output=True, text=True).stdout.split()[0]
	cible = f"{CUDA}/targets/x86_64-linux"
	gxx = f"{CUDA}/bin/x86_64-conda-linux-gnu-g++"
	env = dict(os.environ, CUDA_HOME=CUDA, TORCH_CUDA_ARCH_LIST=cap, PATH=f"{CUDA}/bin:" + os.environ["PATH"],
		CC=f"{CUDA}/bin/x86_64-conda-linux-gnu-gcc", CXX=gxx, NVCC_PREPEND_FLAGS=f"-ccbin {gxx}",
		CPATH=f"{CUDA}/include:{cible}/include", LIBRARY_PATH=f"{CUDA}/lib:{cible}/lib")
	print(f"compilation pour sm {cap} avec {CUDA}", flush=True)
	for depot, dossier, sous in EXTENSIONS:
		d = f"/tmp/ext/{dossier}"
		if not os.path.isdir(d):
			sh(f"git clone -q --recurse-submodules {depot} {d}")
		print(f"$ compilation {dossier}/{sous}", flush=True)
		subprocess.run(f"uv pip install -q --python {TRELLIS_PY} --no-build-isolation {d}/{sous}",
			shell=True, check=True, env=env, executable="/bin/bash")


def installer_trellis() -> str:
	d = os.path.join(SOURCES, "TRELLIS")
	if not os.path.isdir(d):
		sh(f"git clone -q --recurse-submodules https://github.com/microsoft/TRELLIS.git {d}")
	if not os.path.exists(TRELLIS_PY):
		sh("pip install -q uv && uv venv -q --python 3.10 /tmp/trellis-venv")
		paquets = " ".join(f"'{p}'" for p in TRELLIS_PAQUETS)
		sh(f"uv pip install -q --python {TRELLIS_PY} --extra-index-url https://download.pytorch.org/whl/cu121 "
			f"--index-strategy unsafe-best-match {paquets}")
		sh(f"uv pip install -q --python {TRELLIS_PY} kaolin==0.17.0 "
			"-f https://nvidia-kaolin.s3.us-east-2.amazonaws.com/torch-2.4.0_cu121.html")
		compiler_extensions()
	return d


def generer_trellis(liste: list[str]) -> None:
	"""Relance ce fichier dans le Python 3.10 de TRELLIS (voir executer_trellis)."""
	d = installer_trellis()
	env = dict(os.environ, ATTN_BACKEND="xformers", SPCONV_ALGO="native", PYTHONPATH=d,
		IMAGE3D_LISTE="\n".join(liste))
	r = subprocess.run([TRELLIS_PY, os.path.abspath(__file__), "--interne-trellis"], env=env)
	if r.returncode != 0:
		RAPPORT.append(f"échec\ttous\ttrellis\tcode {r.returncode}")
	else:
		RAPPORT.extend(open(os.path.join(TRAVAIL, "rapport_trellis.txt")).read().splitlines())


def executer_trellis() -> None:
	"""Dans le Python 3.10 : génère chaque objet de IMAGE3D_LISTE."""
	from PIL import Image
	from trellis.pipelines import TrellisImageTo3DPipeline
	from trellis.utils import postprocessing_utils
	pipe = TrellisImageTo3DPipeline.from_pretrained("microsoft/TRELLIS-image-large")
	pipe.cuda()
	liste = os.environ["IMAGE3D_LISTE"].splitlines()
	simplify, texture = qualite(os.path.dirname(liste[0]) if liste else "")
	for chemin in liste:
		def un(chemin=chemin):
			sortie = pipe.run(Image.open(chemin), seed=1, formats=["gaussian", "mesh"])
			glb = postprocessing_utils.to_glb(sortie["gaussian"][0], sortie["mesh"][0],
				simplify=simplify, texture_size=texture)
			glb.export(os.path.join(TRAVAIL, nom(chemin) + ".glb"))
		faire(chemin, un)
	# multi.txt (facultatif) : noms d'images d'un même objet vu sous plusieurs angles, réunies en un
	# seul objet « multi » (run_multi_image de TRELLIS, par ex. face, trois quarts et profil d'une DA)
	multi = os.path.join(os.path.dirname(liste[0]), "multi.txt") if liste else ""
	if multi and os.path.exists(multi):
		vues = [os.path.join(os.path.dirname(multi), n.strip()) for n in open(multi) if n.strip()]
		def plusieurs():
			sortie = pipe.run_multi_image([Image.open(v) for v in vues], seed=1, formats=["gaussian", "mesh"])
			glb = postprocessing_utils.to_glb(sortie["gaussian"][0], sortie["mesh"][0],
				simplify=simplify, texture_size=texture)
			glb.export(os.path.join(TRAVAIL, "multi.glb"))
		faire(multi, plusieurs)
	with open(os.path.join(TRAVAIL, "rapport_trellis.txt"), "w") as f:
		f.write("\n".join(RAPPORT) + "\n")


# --- Hunyuan3D-2 (licence hors UE) ------------------------------------------------------------

def installer_hunyuan() -> str:
	d = os.path.join(SOURCES, "Hunyuan3D-2")
	if not os.path.isdir(d):
		sh(f"git clone -q https://github.com/Tencent-Hunyuan/Hunyuan3D-2.git {d}")
	sh("pip install -q -r requirements.txt 'transformers<5' 'diffusers==0.35.2' && pip install -q --no-deps -e .", d)
	sh("pip install -q --no-build-isolation .", os.path.join(d, "hy3dgen/texgen/custom_rasterizer"))
	sh("python setup.py -q install", os.path.join(d, "hy3dgen/texgen/differentiable_renderer"))
	return d


def generer_hunyuan(liste: list[str]) -> None:
	# L'installation « -e » n'est vue que des nouveaux processus : on ajoute le dossier à la main.
	sys.path.insert(0, installer_hunyuan())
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
	if "--interne-trellis" in sys.argv:
		executer_trellis()
	else:
		main()
