"""Reprend sur le rig de Kamé enfant (52 os) les clips du Kamé du jeu (repos, marche, course) :
chaque os garde, au monde, la rotation de l'os source par rapport à son repos ; les hanches
avancent comme la source, à l'échelle de la hauteur des hanches. Puis exporte le GLB du jeu.

blender -b --factory-startup -noaudio <kame_enfant_texture.blend> --python tools/assets/mpfb/reprendre_clips.py -- <source.glb> <sortie.glb> [jpeg]
« jpeg » : textures en JPEG (qualité 92) dans le GLB, pour les grandes textures cuites (budget de poids).
"""
import os, sys
import bpy
from mathutils import Matrix

argv = sys.argv[sys.argv.index("--") + 1:]
SOURCE, SORTIE = argv[0], argv[1]
CLIPS = ("repos", "marche", "course")
tgt = bpy.data.objects["Armature"]
avant = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=SOURCE)
importes = [o for o in bpy.data.objects if o not in avant]
src = next(o for o in importes if o.type == 'ARMATURE')


def rot(m):
    return m.to_3x3().normalized().to_quaternion()


def ordre(arm):
    out = []
    def visite(b):
        out.append(b.name)
        for c in b.children:
            visite(c)
    for b in arm.data.bones:
        if b.parent is None:
            visite(b)
    return out


noms = [n for n in ordre(tgt) if n in src.data.bones]
hanche = "mixamorig:Hips"
h_src = (src.matrix_world @ src.data.bones[hanche].head_local).z
h_tgt = (tgt.matrix_world @ tgt.data.bones[hanche].head_local).z
ratio = h_tgt / h_src
rest_t = {b.name: tgt.matrix_world @ b.matrix_local for b in tgt.data.bones}
rest_s = {b.name: src.matrix_world @ b.matrix_local for b in src.data.bones}
# repos différents (T de Mixamo, A de MPFB) : chaque os cible est d'abord tourné pour pointer
# comme l'os source au repos, puis suit la rotation de la source depuis son repos
def direction(rest, arm, n):
    b = arm.data.bones[n]
    return (arm.matrix_world.to_3x3() @ (b.tail_local - b.head_local)).normalized()
aligne = {n: direction(rest_t, tgt, n).rotation_difference(direction(rest_s, src, n)) for n in noms}
actions = {a.name.split("|")[-1]: a for a in bpy.data.actions}
tgt.animation_data_create()
faites = []
for clip in CLIPS:
    act = next((a for n, a in actions.items() if n == clip or n.startswith(clip)), None)
    if act is None:
        print("CLIP absent", clip); continue
    src.animation_data_create(); src.animation_data.action = act
    if hasattr(src.animation_data, "action_slot") and act.slots:
        src.animation_data.action_slot = act.slots[0]
    f0, f1 = (int(round(x)) for x in act.frame_range)
    neuve = bpy.data.actions.new(clip)
    tgt.animation_data.action = neuve
    for f in range(f0, f1 + 1):
        bpy.context.scene.frame_set(f)
        poses = {}
        for n in noms:
            ws = src.matrix_world @ src.pose.bones[n].matrix
            q = rot(ws) @ rot(rest_s[n]).inverted() @ aligne[n] @ rot(rest_t[n])
            b = tgt.data.bones[n]
            if b.parent is None or b.parent.name not in poses:
                pos = rest_t[n].translation + (ws.translation - rest_s[n].translation) * ratio
                parent_pose, rel = Matrix.Identity(4), rest_t[n]
            else:
                parent_pose = poses[b.parent.name]
                rel = rest_t[b.parent.name].inverted() @ rest_t[n]
                pos = (parent_pose @ rel).translation
            m = Matrix.Translation(pos) @ q.to_matrix().to_4x4()
            poses[n] = m
            base = rel.inverted() @ parent_pose.inverted() @ m
            pb = tgt.pose.bones[n]
            pb.rotation_mode = 'QUATERNION'
            pb.rotation_quaternion = base.to_quaternion()
            pb.keyframe_insert("rotation_quaternion", frame=f - f0)
            if n == hanche:
                pb.location = base.translation
                pb.keyframe_insert("location", frame=f - f0)
    tr = tgt.animation_data.nla_tracks.new(); tr.name = clip
    tr.strips.new(clip, 0, neuve)
    tgt.animation_data.action = None
    faites.append(clip)
for o in importes:
    bpy.data.objects.remove(o, do_unlink=True)
for pb in tgt.pose.bones:
    pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
# version détaillée : images nommées « *_haut » (fichiers extraits par Godot reconnus comme tels
# par tools/check_budget.py, plafond du niveau haut)
if os.path.splitext(SORTIE)[0].endswith("_haut"):
    for im in bpy.data.images:
        if not im.name.endswith("_haut"):
            im.name = im.name + "_haut"
            if im.filepath_raw:
                im.filepath_raw = os.path.join(os.path.dirname(im.filepath_raw), im.name + ".png")
images = {"export_image_format": 'JPEG', "export_jpeg_quality": 92} if "jpeg" in argv[2:] else {}
bpy.ops.export_scene.gltf(filepath=SORTIE, export_format='GLB', export_cameras=False,
                          export_lights=False, export_animations=True,
                          export_animation_mode='NLA_TRACKS', **images)
print("CLIPS", faites)
