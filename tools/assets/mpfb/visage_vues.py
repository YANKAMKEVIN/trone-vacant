"""Trois vues de la tête de Kamé enfant (−40°, face, +40°) côte à côte, en lumière uniforme (presque
l'albédo), pour la repeinture HD ; écrit aussi les caméras pour la reprojection (visage_recolle.py).

blender -b --factory-startup -noaudio <kame_enfant_texture.blend> --python tools/assets/mpfb/visage_vues.py -- <sortie_dir>
Sortie : visage_vues.png (2 304 × 1 296, 16:9), visage_cameras.json.
"""
import json, math, os, sys
import bpy
from mathutils import Vector

OUT = sys.argv[sys.argv.index("--") + 1]
ANGLES = (-40.0, 0.0, 40.0)
W, H = 768, 1296
ECHELLE = 0.27          # largeur vue en mètres (ortho) : tête et haut du cou
rig = bpy.data.objects["Armature"]
tete = rig.matrix_world @ rig.data.bones["mixamorig:Head"].head_local
haut = rig.matrix_world @ rig.data.bones["mixamorig:Head"].tail_local
centre = Vector((0.0, tete.y, (tete.z + haut.z) / 2 - 0.035))
sc = bpy.context.scene
sc.render.engine = 'BLENDER_EEVEE'
sc.render.resolution_x, sc.render.resolution_y = W, H
sc.view_settings.view_transform = 'Standard'
sc.render.film_transparent = True
for o in list(bpy.data.objects):
    if o.type == 'LIGHT':
        bpy.data.objects.remove(o)
monde = bpy.data.worlds.new("uni"); sc.world = monde; monde.use_nodes = True
fond = monde.node_tree.nodes["Background"]
fond.inputs[0].default_value = (0.5, 0.5, 0.5, 1); fond.inputs[1].default_value = 2.2
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = 'ORTHO'; cam.data.ortho_scale = ECHELLE * H / W
cams = []
for i, a in enumerate(ANGLES):
    r = math.radians(a)
    cam.location = centre + Vector((math.sin(r), -math.cos(r), 0.0)) * 2.0
    cam.rotation_euler = (centre - cam.location).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = os.path.join(OUT, f"_vue{i}.png")
    bpy.ops.render.render(write_still=True)
    m = cam.matrix_world
    cams.append({"angle": a, "origine": list(m.translation), "droite": list(m.col[0].xyz),
                 "haut": list(m.col[1].xyz), "arriere": list(m.col[2].xyz),
                 "ortho": cam.data.ortho_scale, "px": [W, H], "decalage_x": i * W})
img = bpy.data.images.new("trio", W * 3, H)
import numpy as np
tout = np.zeros((H, W * 3, 4), np.float32)
for i in range(3):
    im = bpy.data.images.load(os.path.join(OUT, f"_vue{i}.png"))
    px = np.array(im.pixels[:], np.float32).reshape(H, W, 4)
    a = px[..., 3:4]
    px[..., :3] = px[..., :3] * a + 0.42 * (1 - a)      # fond gris neutre
    px[..., 3] = 1.0
    tout[:, i * W:(i + 1) * W] = px
img.pixels = tout.ravel(); img.filepath_raw = os.path.join(OUT, "visage_vues.png")
img.file_format = 'PNG'; img.save()
json.dump({"centre": list(centre), "vues": cams}, open(os.path.join(OUT, "visage_cameras.json"), "w"), indent=1)
print("VUES", os.path.join(OUT, "visage_vues.png"))
