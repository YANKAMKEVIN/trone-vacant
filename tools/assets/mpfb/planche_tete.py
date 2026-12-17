"""Planche de la tête seule de Kamé enfant : face, trois quarts, profil, sous un éclairage de studio
proche de la DA (clé chaude haute à gauche, débouchage froid, contre-jour), pour juger la forme et la
teinte pièce par pièce (docs/tech/kame_enfant.md).

blender -b --factory-startup -noaudio <kame_enfant_texture.blend> --python tools/assets/mpfb/planche_tete.py -- <sortie_dir> [cheveux=0|1] [argile=0|1]
Sortie : tete_0.png, tete_1.png, tete_2.png (512 × 560).
"""
import math, os, sys
import bpy
from mathutils import Vector

argv = sys.argv[sys.argv.index("--") + 1:]
OUT = argv[0]
CHEVEUX = len(argv) > 1 and argv[1] == "1"
ARGILE = len(argv) > 2 and argv[2] == "1"   # teinte unie de la DA : juger la forme seule
ANGLES = (0.0, 32.0, 90.0)          # comme les trois vues de la DA
CORPS = max((o for o in bpy.data.objects if o.type == 'MESH'), key=lambda o: len(o.data.polygons)).name
GARDER = {CORPS, "Oeil_D", "Oeil_G", "Sphere", "Sphere.001"} | ({"Boucles", "Calotte"} if CHEVEUX else set())
for o in bpy.data.objects:
    if o.type == 'MESH':
        o.hide_render = o.name not in GARDER

if ARGILE:
    argile = bpy.data.materials.new("argile"); argile.use_nodes = True
    b = argile.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (0.20, 0.085, 0.040, 1); b.inputs["Roughness"].default_value = 0.5
    corps = max((o for o in bpy.data.objects if o.type == 'MESH'), key=lambda o: len(o.data.polygons))
    for i in range(len(corps.material_slots)):
        corps.material_slots[i].material = argile
rig = bpy.data.objects["Armature"]
bas = rig.matrix_world @ rig.data.bones["mixamorig:Head"].head_local
haut = rig.matrix_world @ rig.data.bones["mixamorig:Head"].tail_local
centre = Vector((0.0, bas.y, bas.z + 0.08))      # entre les yeux et la bouche
sc = bpy.context.scene
sc.render.engine = 'BLENDER_EEVEE'
sc.render.resolution_x, sc.render.resolution_y = 512, 560
sc.view_settings.view_transform = 'AgX'
sc.render.film_transparent = False
for o in list(bpy.data.objects):
    if o.type == 'LIGHT':
        bpy.data.objects.remove(o)
monde = bpy.data.worlds.new("studio"); sc.world = monde; monde.use_nodes = True
fond = monde.node_tree.nodes["Background"]
fond.inputs[0].default_value = (0.30, 0.31, 0.33, 1); fond.inputs[1].default_value = 0.6


def lampe(nom, energie, couleur, direction, taille):
    l = bpy.data.lights.new(nom, 'AREA'); l.energy = energie; l.color = couleur; l.size = taille
    o = bpy.data.objects.new(nom, l); sc.collection.objects.link(o)
    o.location = centre + Vector(direction).normalized() * 1.2
    o.rotation_euler = (centre - o.location).to_track_quat('-Z', 'Y').to_euler()


lampe("cle", 30, (1.0, 0.86, 0.72), (-0.8, -1.0, 0.9), 0.6)
lampe("debouchage", 8, (0.75, 0.82, 1.0), (1.0, -0.7, 0.1), 1.0)
lampe("contre", 25, (1.0, 0.9, 0.8), (0.4, 1.0, 0.7), 0.4)
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
sc.collection.objects.link(cam); sc.camera = cam
cam.data.lens = 85; cam.data.sensor_width = 36
for i, a in enumerate(ANGLES):
    r = math.radians(a)
    cam.location = centre + Vector((-math.sin(r), -math.cos(r), 0.0)) * 0.82
    cam.rotation_euler = (centre - cam.location).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = os.path.join(OUT, f"tete_{i}.png")
    bpy.ops.render.render(write_still=True)
print("TETE", OUT)
