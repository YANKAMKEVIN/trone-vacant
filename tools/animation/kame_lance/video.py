"""Rend chaque image des trois gestes depuis le GLB LIVRÉ (réimporté), lance posée par la prise
proposée sur l'os RightHand, vues face, profil, trois quarts, caméras fixes.

blender -b --factory-startup -noaudio -P video.py -- <glb> <dossier_images>
"""
import sys
from pathlib import Path

import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
import atelier  # noqa: E402
import lance  # noqa: E402
import rendu  # noqa: E402
import rig  # noqa: E402

args = sys.argv[sys.argv.index("--") + 1:]
glb, sortie = Path(args[0]), Path(args[1])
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
rendu.preparer_scene(sc, 640, 640)
modes = {n: g["prise"] for n, g in atelier.gestes().items()}
for nom in ("kame_lance_estoc", "kame_lance_percee", "kame_lance_balayage"):
    act = bpy.data.actions[nom]
    arm.animation_data.action = act
    if act.slots:
        arm.animation_data.action_slot = act.slots[0]
    debut, fin = (int(v) for v in act.frame_range)
    for f in range(debut, fin + 1):
        sc.frame_set(f)
        main = arm.matrix_world @ arm.pose.bones["mixamorig:RightHand"].matrix
        maille.matrix_world = main @ rig.maille_dans_main(modes[nom])
        for vue in rendu.VUES:
            rendu.image(sc, vue, sortie / nom / vue / f"{f:04d}.png", echelle=2.4,
                        cible=Vector((0, -0.4, 0.66)))
