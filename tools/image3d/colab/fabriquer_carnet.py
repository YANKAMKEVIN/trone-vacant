#!/usr/bin/env python3
"""Fabrique colab/image3d.ipynb à partir de kaggle/generer.py (une seule source pour le code de
génération). À relancer après toute modification de generer.py :
  python3 tools/image3d/colab/fabriquer_carnet.py
"""
import json
import os

ICI = os.path.dirname(os.path.abspath(__file__))
code = open(os.path.join(ICI, "..", "kaggle", "generer.py"), encoding="utf-8").read()


def md(t):
	return {"cell_type": "markdown", "metadata": {}, "source": t.strip().splitlines(True)}


def py(t):
	return {"cell_type": "code", "metadata": {}, "execution_count": None, "outputs": [], "source": t.strip().splitlines(True)}


cellules = [
	md("""
# Le Trône vacant : images d'objets → modèles 3D texturés

1. **Exécution > Modifier le type d'exécution > GPU T4**, puis enregistrer.
2. Lancer les cellules dans l'ordre (Maj + Entrée). Images prises dans le Drive
   (`trone-vacant-image3d/images`), sinon demandées.
3. À la fin, les GLB vont dans `trone-vacant-image3d/sortie` du Drive (sinon un zip se télécharge). Sur le Mac, les alléger avec
   `blender -b -P tools/image3d/blender_alleger.py -- objet.glb sortie.glb 12000 1024`.

Moteur **trellis** (licence MIT, utilisable dans la version vendue) ou **hunyuan** (licence hors UE,
Royaume-Uni et Corée : objets provisoires seulement).
"""),
	py("""
MOTEUR = "trellis"  # ou "hunyuan"
# Images : dossier Drive « trone-vacant-image3d/images » s'il existe, sinon envoi depuis l'ordinateur.
DRIVE = "/content/drive/MyDrive/trone-vacant-image3d"
import os, shutil
from google.colab import drive, files
drive.mount("/content/drive")
if os.path.isdir(f"{DRIVE}/images"):
    shutil.copytree(f"{DRIVE}/images", "/content/images", dirs_exist_ok=True)
else:
    os.makedirs("/content/images", exist_ok=True)
    for nom, octets in files.upload().items():
        open(f"/content/images/{nom}", "wb").write(octets)
os.environ.update(IMAGE3D_ENTREE="/content/images", IMAGE3D_SORTIE="/content/sortie", IMAGE3D_MOTEUR=MOTEUR)
print(sorted(os.listdir("/content/images")))
"""),
	py("%%writefile /content/generer.py\n" + code),
	py("""
# Journal visible dans la cellule (les barres de progression sont filtrées).
!python /content/generer.py 2>&1 | grep -v 'it/s\\]'
"""),
	py("""
# Résultats : dans le Drive (trone-vacant-image3d/sortie) si monté, sinon en zip téléchargé.
if os.path.isdir(DRIVE):
    shutil.copytree("/content/sortie", f"{DRIVE}/sortie", dirs_exist_ok=True)
    print(sorted(os.listdir(f"{DRIVE}/sortie")))
else:
    shutil.make_archive("/content/objets_3d", "zip", "/content/sortie")
    files.download("/content/objets_3d.zip")
"""),
]
carnet = {"cells": cellules, "metadata": {"accelerator": "GPU", "colab": {"gpuType": "T4", "provenance": []},
	"kernelspec": {"name": "python3", "display_name": "Python 3"}}, "nbformat": 4, "nbformat_minor": 0}
with open(os.path.join(ICI, "image3d.ipynb"), "w", encoding="utf-8") as f:
	json.dump(carnet, f, ensure_ascii=False, indent=1)
	f.write("\n")
print("colab/image3d.ipynb écrit")
