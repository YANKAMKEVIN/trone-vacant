"""Rendus de preuve depuis le GLB CANDIDAT réimporté (maillage de kame.glb), lance posée par
la prise du clip sur RightHand (même attache que le jeu), caméras fixes, sans effets.

blender -b --factory-startup --threads 2 -noaudio -P rendre.py -- <glb> <cuisson.json> <dossier> <clip> <mode>
mode : film (face/profil/trois quarts, chaque image), plans (gros plans à 0/0,25/0,5/0,75),
       buste (trois quarts rapproché, chaque image), avant (image 0 seule, mêmes caméras).
Pour les pas, le GLB est sur place : le rendu rajoute le trajet de démonstration à l'objet
armature (affichage seulement, légendé) pour que les appuis se lisent au sol.
"""
import json
import sys
from pathlib import Path

import bpy
from mathutils import Vector

ICI = Path(__file__).resolve().parent
sys.path.insert(0, str(ICI.parent / "kame_lance"))
import lance  # noqa: E402
import rendu  # noqa: E402
import rig  # noqa: E402

P = "mixamorig:"
PLANS = {  # sujet : (os, échelle ortho, point dans l'os)
    "main_D": ("RightHand", 0.22, Vector((0, 0.06, 0.01))),
    "main_G": ("LeftHand", 0.22, Vector((0, 0.06, 0.01))),
    "pieds": (None, 0.8, None),
}


def charger(glb):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.render.fps = 60
    bpy.ops.import_scene.gltf(filepath=str(glb), bone_heuristic="BLENDER")
    arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    for o in bpy.data.objects:
        if o.type == "MESH" and o.name != "kame":
            o.hide_render = True
    maille = lance.construire("lance_maille")
    sc.collection.objects.link(maille)
    return sc, arm, maille


def poser(sc, arm, maille, prise, f, avance):
    arm.location = (0, avance[f] if avance else 0.0, 0)
    sc.frame_set(f)
    main = arm.matrix_world @ arm.pose.bones[P + "RightHand"].matrix
    maille.matrix_world = main @ rig.maille_dans_main(prise)


def centre_pieds(arm):
    pts = [arm.matrix_world @ arm.pose.bones[P + c + "Foot"].head for c in ("Left", "Right")]
    c = (pts[0] + pts[1]) / 2
    return Vector((c.x, c.y, 0.08))


def principal(glb, cuites, sortie, clip, mode):
    info = json.loads(Path(cuites).read_text())[clip]
    avance = info.get("avance_demo") if any(info.get("avance_demo", [])) else None
    sc, arm, maille = charger(glb)
    act = bpy.data.actions[clip]
    arm.animation_data.action = act
    if act.slots:
        arm.animation_data.action_slot = act.slots[0]
    n = len(info["images"]) - 1
    taille = {"film": 540, "buste": 720, "avant": 540, "plans": 420}[mode]
    rendu.preparer_scene(sc, taille, taille)
    cible = Vector((0, -0.4, 0.66))
    if mode in ("film", "avant"):
        for f in (range(n) if mode == "film" else [0]):  # image n = image 0 (boucle)
            poser(sc, arm, maille, info["prise"], f, avance)
            for vue in rendu.VUES:
                c = cible + Vector((0, avance[f] if avance else 0.0, 0)) * 0.0
                rendu.image(sc, vue, sortie / vue / f"{f:04d}.png", echelle=2.5, cible=c)
    elif mode == "buste":
        for f in range(n):
            poser(sc, arm, maille, info["prise"], f, avance)
            rendu.image(sc, "trois_quarts", sortie / f"{f:04d}.png", echelle=1.1,
                        cible=Vector((0, -0.15, 0.85)))
    else:
        for u in (0.0, 0.25, 0.5, 0.75):
            f = round(u * n)
            poser(sc, arm, maille, info["prise"], f, avance)
            for sujet, (os_nom, echelle, pt) in PLANS.items():
                if os_nom:
                    c = (arm.matrix_world @ arm.pose.bones[P + os_nom].matrix) @ pt
                else:
                    c = centre_pieds(arm)
                for vue in rendu.VUES:
                    rendu.image(sc, vue, sortie / f"{sujet}_{u:.2f}_{vue}.png", echelle=echelle, cible=c)


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    principal(Path(a[0]), a[1], Path(a[2]), a[3], a[4])
