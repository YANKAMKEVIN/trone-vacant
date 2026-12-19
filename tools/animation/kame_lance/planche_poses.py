"""Rend les poses clés de chaque geste (face, profil, trois quarts) puis une planche PNG.

blender -b --factory-startup -noaudio -P planche_poses.py -- <dossier_sortie> [geste]
"""
import subprocess
import sys
from pathlib import Path

import bpy

sys.path.insert(0, str(Path(__file__).resolve().parent))
import atelier  # noqa: E402
import rendu  # noqa: E402

args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
sortie = Path(args[0] if args else "build/kame_lance/poses")
sortie.mkdir(parents=True, exist_ok=True)
seul = args[1] if len(args) > 1 else None
CLES = {"kame_lance_estoc": ("preparation", "contact", "retrait"),
        "kame_lance_percee": ("preparation", "contact", "extraction"),
        "kame_lance_balayage": ("preparation", "contact", "freinage")}

arm, corps = atelier.ouvrir()
sc = bpy.context.scene
rendu.preparer_scene(sc, 640, 640)
for nom, geste in atelier.gestes().items():
    if seul and nom != seul:
        continue
    atelier.preparer_geste(arm, nom, geste)
    for cle in geste["cles"]:
        if cle.get("nom") in CLES[nom] or (seul and cle.get("nom") != "garde"):
            sc.frame_set(0)
            sc.frame_float = cle["t"] * 60
            bpy.context.view_layer.update()
            for vue in rendu.VUES:
                rendu.image(sc, vue, sortie / f"{nom}__{cle['nom']}__{vue}.png",
                            echelle=2.2, cible=__import__("mathutils").Vector((0, -0.35, 0.68)))
