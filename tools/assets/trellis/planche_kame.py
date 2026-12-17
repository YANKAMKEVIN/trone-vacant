"""Planche d'un Kamé (objet « Kame » ou tout le .blend) sous l'éclairage de studio de planche_tete.py :
corps en pied (face, trois quarts, profil) et gros plans de la tête, pour la comparer à DA_KAME.

blender -b --factory-startup -noaudio <x.blend> --python tools/assets/trellis/planche_kame.py -- <sortie_dir>
Sortie : pied_0..2.png (512 × 1024), tete_0..2.png (512 × 560).
"""
import math, os, sys
import bpy
from mathutils import Vector

OUT = sys.argv[sys.argv.index("--") + 1]
sc = bpy.context.scene
objs = [o for o in sc.objects if o.type == 'MESH' and not o.hide_render]
pts = [o.matrix_world @ v.co for o in objs for v in o.data.vertices]
haut = max(p.z for p in pts)
sc.render.engine = 'BLENDER_EEVEE'
sc.view_settings.view_transform = 'AgX'
for o in list(bpy.data.objects):
    if o.type in ('LIGHT', 'CAMERA'):
        bpy.data.objects.remove(o)
monde = bpy.data.worlds.new("studio"); sc.world = monde; monde.use_nodes = True
fond = monde.node_tree.nodes["Background"]
fond.inputs[0].default_value = (0.30, 0.31, 0.33, 1); fond.inputs[1].default_value = 0.6


def lampe(nom, energie, couleur, direction, taille, centre, dist):
    l = bpy.data.lights.new(nom, 'AREA'); l.energy = energie; l.color = couleur; l.size = taille
    o = bpy.data.objects.new(nom, l); sc.collection.objects.link(o)
    o.location = centre + Vector(direction).normalized() * dist
    o.rotation_euler = (centre - o.location).to_track_quat('-Z', 'Y').to_euler()
    return o


cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam)
sc.camera = cam; cam.data.lens = 85; cam.data.sensor_width = 36
for serie, centre, dist, res, ech in (("pied", Vector((0, 0, haut / 2)), 4.1, (512, 1024), 1.0),
                                      ("tete", Vector((0, 0, haut - 0.13)), 0.95, (512, 560), 0.12)):
    sc.render.resolution_x, sc.render.resolution_y = res
    lampes = [lampe("cle", 30 / ech ** 0, (1.0, 0.86, 0.72), (-0.8, -1.0, 0.9), 0.6 / ech ** 0, centre, 1.2 if serie == "tete" else 3.0),
              lampe("debouchage", 8, (0.75, 0.82, 1.0), (1.0, -0.7, 0.1), 1.0, centre, 1.2 if serie == "tete" else 3.0),
              lampe("contre", 25, (1.0, 0.9, 0.8), (0.4, 1.0, 0.7), 0.4, centre, 1.2 if serie == "tete" else 3.0)]
    for l in lampes:
        l.data.energy *= 6.0 if serie == "pied" else 1.0
    for i, a in enumerate((0.0, 32.0, 90.0)):
        r = math.radians(a)
        cam.location = centre + Vector((-math.sin(r), -math.cos(r), 0.0)) * dist
        cam.rotation_euler = (centre - cam.location).to_track_quat('-Z', 'Y').to_euler()
        sc.render.filepath = os.path.join(OUT, f"{serie}_{i}.png")
        bpy.ops.render.render(write_still=True)
    for l in lampes:
        bpy.data.objects.remove(l)
print("PLANCHE", OUT)
