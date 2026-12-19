"""Export du GLB candidat : Kamé d'origine (kame.glb, poids inchangés) + les clips cuits.

blender -b --factory-startup --threads 2 -noaudio -P exporter.py -- <cuisson.json> <sortie.glb>
Sur place : pour les transferts de pas, le trajet de démonstration (avance_demo) est retiré de
la translation du bassin ; il reste les petites excursions. Racine non animée, quaternions
seuls (plus la position du bassin), aucune échelle, aucun contrôleur, caméra ni lumière.
"""
import json
import sys
from pathlib import Path

import bpy
from mathutils import Vector

ICI = Path(__file__).resolve().parent
sys.path.insert(0, str(ICI.parent / "kame_lance"))
import cuisson  # noqa: E402
import modele  # noqa: E402

HIPS = "mixamorig:Hips"


def sur_place(arm, images, avance):
    """Retire le trajet monde (0, avance, 0) de la position locale du bassin."""
    b = arm.data.bones[HIPS]
    vers_local = (arm.matrix_world @ b.matrix_local).to_3x3().inverted()
    for im, a in zip(images, avance):
        d = vers_local @ Vector((0, a, 0))
        im[HIPS][0] = [v - dv for v, dv in zip(im[HIPS][0], d)]
    return images


def principal(cuites, sortie):
    donnees = json.loads(Path(cuites).read_text())
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.render.fps = 60
    arm, corps, objs = modele.importer()
    for act in list(bpy.data.actions):  # locomotion d'origine : ni livrée ni modifiée ici
        bpy.data.actions.remove(act)
    arm.animation_data_create()
    for pb in arm.pose.bones:
        pb.rotation_mode = "QUATERNION"
        pb.matrix_basis.identity()
    for nom, g in donnees.items():
        images = g["images"]
        if any(g.get("avance_demo", [])):
            images = sur_place(arm, images, g["avance_demo"])
        act, slot = cuisson.action_cuite(arm, nom, images)
        act.frame_range = (0, len(images) - 1)
        act.use_frame_range = True
        piste = arm.animation_data.nla_tracks.new()
        piste.name = nom
        piste.strips.new(nom, 0, act).action_slot = slot
        piste.mute = True
    arm.animation_data.action = None
    bpy.context.scene.frame_start = 0
    bpy.ops.export_scene.gltf(
        filepath=str(sortie), export_format="GLB", export_animations=True,
        export_animation_mode="ACTIONS", export_force_sampling=False, export_frame_step=1,
        export_optimize_animation_size=False, export_anim_slide_to_zero=False,
        export_reset_pose_bones=True, export_def_bones=False, export_yup=True, export_apply=False,
        export_morph=False, export_skins=True, export_bake_animation=False,
        export_anim_single_armature=True, export_cameras=False, export_lights=False)
    print("EXPORT", sortie)


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    principal(a[0], a[1])
