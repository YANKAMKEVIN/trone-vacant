"""Export du GLB de livraison : Kamé d'origine (poids du pagne corrigés) + les trois actions cuites.

blender -b --factory-startup -noaudio -P export_glb.py -- <cuisson.json> <sortie.glb>
"""
import json
import sys
from pathlib import Path

import bpy

sys.path.insert(0, str(Path(__file__).resolve().parent))
import cuisson  # noqa: E402
import jupe  # noqa: E402
import modele  # noqa: E402

args = sys.argv[sys.argv.index("--") + 1:]
donnees = json.loads(Path(args[0]).read_text())
sortie = Path(args[1])
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.scene.render.fps = 60
arm, corps, objs = modele.importer()
print("JUPE", jupe.corriger(arm, corps))  # poids du pagne corrigés (voir jupe.py)
for act in list(bpy.data.actions):  # locomotion d'origine : non livrée ici, non modifiée
    bpy.data.actions.remove(act)
arm.animation_data_create()
for pb in arm.pose.bones:
    pb.rotation_mode = "QUATERNION"
    pb.matrix_basis.identity()
for nom, g in donnees.items():
    act, slot = cuisson.action_cuite(arm, nom, g["images"])
    act.frame_range = (0, len(g["images"]) - 1)
    act.use_frame_range = True
    piste = arm.animation_data.nla_tracks.new()
    piste.name = nom
    bande = piste.strips.new(nom, 0, act)
    bande.action_slot = slot
    piste.mute = True
arm.animation_data.action = None
bpy.context.scene.frame_start = 0
bpy.ops.export_scene.gltf(
    filepath=str(sortie), export_format="GLB", export_animations=True,
    export_animation_mode="ACTIONS", export_force_sampling=False, export_frame_step=1,
    export_optimize_animation_size=False, export_anim_slide_to_zero=False,
    export_reset_pose_bones=True, export_def_bones=False, export_yup=True, export_apply=False,
    export_morph=False, export_skins=True, export_bake_animation=False,
    export_anim_single_armature=True)
print("EXPORT", sortie)
