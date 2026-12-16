"""Rend les cinq phases de l'estoc (et les instants intermédiaires utiles), trois vues.

blender -b --factory-startup -noaudio -P phases.py -- <dossier> [glb_ancien]
Sans glb_ancien : le rig de travail actuel. Avec : l'ancienne livraison (GLB) et sa prise
« creux », mêmes caméras, pour l'avant/après.
"""
import sys
from pathlib import Path

import bpy
from mathutils import Vector

ICI = Path(__file__).resolve().parent
sys.path.insert(0, str(ICI.parent / "kame_lance"))
import atelier  # noqa: E402
import lance  # noqa: E402
import rendu  # noqa: E402
import rig  # noqa: E402

PHASES = (("garde", 0.0), ("preparation", 0.33), ("propulsion", 0.5), ("contact", 0.6),
          ("fixation", 0.68), ("recuperation", 1.0), ("retour", 1.55))
CIBLE = Vector((0, -0.5, 0.68))
ECHELLE = 2.3


def rendre(sc, sortie, avant=None):
    for nom, t in PHASES:
        sc.frame_set(0)
        sc.frame_float = t * 60
        bpy.context.view_layer.update()
        if avant:
            avant()
        for vue in rendu.VUES:
            rendu.image(sc, vue, sortie / f"{nom}_{vue}.png", echelle=ECHELLE, cible=CIBLE)


def principal(sortie, ancien=None):
    sortie.mkdir(parents=True, exist_ok=True)
    if ancien is None:
        arm, corps = atelier.ouvrir()
        sc = bpy.context.scene
        rendu.preparer_scene(sc, 560, 560)
        atelier.preparer_geste(arm, "kame_lance_estoc", atelier.gestes()["kame_lance_estoc"])
        rendre(sc, sortie)
        return
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.render.fps = 60
    bpy.ops.import_scene.gltf(filepath=str(ancien), bone_heuristic="BLENDER")
    arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    for o in bpy.data.objects:
        if o.type == "MESH" and o.name != "kame":
            o.hide_render = True
    maille = lance.construire("lance_maille")
    sc.collection.objects.link(maille)
    rendu.preparer_scene(sc, 560, 560)
    act = bpy.data.actions["kame_lance_estoc"]
    arm.animation_data.action = act
    if act.slots:
        arm.animation_data.action_slot = act.slots[0]

    def poser():
        main = arm.matrix_world @ arm.pose.bones["mixamorig:RightHand"].matrix
        maille.matrix_world = main @ rig.maille_dans_main("creux")

    rendre(sc, sortie, poser)


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    principal(Path(a[0]), Path(a[1]) if len(a) > 1 else None)
