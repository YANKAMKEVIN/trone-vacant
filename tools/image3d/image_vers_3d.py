#!/usr/bin/env python3
"""Image d'un objet → GLB texturé prêt pour Godot, entièrement sur le Mac, sans crédit.

Chaîne : détourage (BiRefNet) → forme (Hunyuan3D-2mini-turbo, puce Apple / MPS) → allègement et
couleur par projection de l'image (Blender) → planche de contrôle (option --planche).
Le module de texture de Hunyuan (Paint) exige une carte NVIDIA : la couleur vient donc de l'image
projetée de face et en miroir au dos. Bon pour les objets vus de face ou à symétrie de rotation
(jarres, poteaux, stèles), faible sur les côtés d'un objet très dissymétrique. Voir README.md.

Lancer avec le Python de l'environnement (installer.sh) :
  ~/dev/outils-3d/venv/bin/python tools/image3d/image_vers_3d.py image.png sortie.glb [options]
"""
from __future__ import annotations

import argparse
import os
import shutil
import subprocess
import sys
import tempfile
import time

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)


def forme(detoure, sortie: str, graine: int, resolution: int) -> None:
	import torch
	from hy3dgen.shapegen import DegenerateFaceRemover, FloaterRemover, Hunyuan3DDiTFlowMatchingPipeline
	os.environ.setdefault("PYTORCH_ENABLE_MPS_FALLBACK", "1")
	dev = "mps" if torch.backends.mps.is_available() else "cpu"
	pipe = Hunyuan3DDiTFlowMatchingPipeline.from_pretrained(
		"tencent/Hunyuan3D-2mini", subfolder="hunyuan3d-dit-v2-mini-turbo",
		use_safetensors=False, device=dev, dtype=torch.float16)
	pipe.enable_flashvdm(topk_mode="merge")
	mesh = pipe(image=detoure, num_inference_steps=5, octree_resolution=resolution, num_chunks=8000,
		generator=torch.manual_seed(graine), output_type="trimesh")[0]
	DegenerateFaceRemover()(FloaterRemover()(mesh)).export(sortie)


def blender(script: str, *args: str) -> None:
	exe = os.environ.get("BLENDER", shutil.which("blender") or "/Applications/Blender.app/Contents/MacOS/Blender")
	r = subprocess.run([exe, "-b", "-P", os.path.join(ICI, script), "--", *args], capture_output=True, text=True)
	if r.returncode != 0 or "Error" in r.stderr:
		sys.exit(f"Blender a échoué ({script}) :\n{r.stdout[-2000:]}\n{r.stderr[-2000:]}")


def main() -> None:
	ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
	ap.add_argument("image", help="image de l'objet seul sur fond clair (PNG ou JPEG)")
	ap.add_argument("sortie", help="GLB à écrire")
	ap.add_argument("--triangles", type=int, default=12000, help="budget de triangles (défaut 12000)")
	ap.add_argument("--texture", type=int, default=1024, help="côté de la texture en px (défaut 1024)")
	ap.add_argument("--resolution", type=int, default=256, help="finesse de la forme (256 ; 380 si la mémoire le permet)")
	ap.add_argument("--graine", type=int, default=12345)
	ap.add_argument("--inverser", action="store_true", help="si la couleur apparaît à l'envers (gauche/droite)")
	ap.add_argument("--planche", help="PNG de contrôle : face, trois quarts, dos")
	ap.add_argument("--garder", help="dossier où garder la forme brute et l'image préparée")
	a = ap.parse_args()
	from preparer import preparer
	tmp = a.garder or tempfile.mkdtemp(prefix="image3d_")
	os.makedirs(tmp, exist_ok=True)
	base = os.path.splitext(os.path.basename(a.image))[0]
	prep, brute = os.path.join(tmp, f"{base}_prep.png"), os.path.join(tmp, f"{base}_forme.glb")
	t = time.time()
	detoure = preparer(a.image, prep)
	print(f"détouré ({time.time() - t:.0f} s)", flush=True)
	forme(detoure, brute, a.graine, a.resolution)
	print(f"forme ({time.time() - t:.0f} s)", flush=True)
	blender("blender_habiller.py", brute, prep, a.sortie, str(a.triangles), str(a.texture),
		*(["inverser"] if a.inverser else []))
	if a.planche:
		blender("blender_rendu.py", a.sortie, a.planche)
	if not a.garder:
		shutil.rmtree(tmp, ignore_errors=True)
	print(f"{a.sortie} prêt en {time.time() - t:.0f} s", flush=True)


if __name__ == "__main__":
	main()
