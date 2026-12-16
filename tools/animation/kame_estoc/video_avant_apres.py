"""Rend l'estoc image par image depuis un GLB livré, lance posée par la prise donnée, trois vues
fixes, pour la vidéo avant/après (mêmes caméras, même lumière, même vitesse).

blender -b --factory-startup -noaudio -P video_avant_apres.py -- <glb> <prise> <dossier> <lumiere>
lumiere : studio (Workbench, lecture simple) ou jeu (EEVEE, soleil chaud et ciel, sans effet,
sans flou de mouvement ni tremblement).
"""
import math
import sys
from pathlib import Path

import bpy
from mathutils import Vector

ICI = Path(__file__).resolve().parent
sys.path.insert(0, str(ICI.parent / "kame_lance"))
import lance  # noqa: E402
import rendu  # noqa: E402
import rig  # noqa: E402

CIBLE = Vector((0, -0.5, 0.68))
ECHELLE = 2.3


def lumiere_jeu(sc):
    sc.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in {
        e.identifier for e in sc.render.bl_rna.properties["engine"].enum_items} else "BLENDER_EEVEE"
    sc.render.use_motion_blur = False
    sc.view_settings.view_transform = "AgX"
    monde = sc.world
    monde.use_nodes = True
    fond = monde.node_tree.nodes["Background"]
    fond.inputs["Color"].default_value = (0.42, 0.50, 0.62, 1)
    fond.inputs["Strength"].default_value = 0.7
    soleil = bpy.data.objects.new("soleil", bpy.data.lights.new("soleil", "SUN"))
    soleil.data.energy = 3.2
    soleil.data.color = (1.0, 0.9, 0.76)
    soleil.data.angle = math.radians(3)
    soleil.rotation_euler = (math.radians(50), 0, math.radians(-35))
    sc.collection.objects.link(soleil)


def principal(glb, prise, sortie, lumiere):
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
    if lumiere == "jeu":
        lumiere_jeu(sc)
    act = bpy.data.actions["kame_lance_estoc"]
    arm.animation_data.action = act
    if act.slots:
        arm.animation_data.action_slot = act.slots[0]
    debut, fin = (int(v) for v in act.frame_range)
    for f in range(debut, fin + 1):
        sc.frame_set(f)
        main = arm.matrix_world @ arm.pose.bones["mixamorig:RightHand"].matrix
        maille.matrix_world = main @ rig.maille_dans_main(prise)
        for vue in rendu.VUES:
            rendu.image(sc, vue, sortie / vue / f"{f:04d}.png", echelle=ECHELLE, cible=CIBLE)


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    principal(Path(a[0]), a[1], Path(a[2]), a[3])
