"""Vues de contrôle d'un personnage (face, trois quarts, profil, visage) en Eevee, fond gris neutre.

blender -b --factory-startup -noaudio <fichier.blend> --python tools/assets/mpfb/vues_enfant.py -- <sortie_dir> [prefixe]
"""
import math, os, sys
import bpy
from mathutils import Vector

argv = sys.argv[sys.argv.index("--") + 1:]
OUT, PRE = argv[0], (argv[1] if len(argv) > 1 else "vue")
sc = bpy.context.scene
sc.render.engine = 'BLENDER_EEVEE'
sc.render.resolution_x, sc.render.resolution_y = 640, 1000
sc.render.film_transparent = False
sc.world = sc.world or bpy.data.worlds.new("monde")
sc.world.use_nodes = True
sc.world.node_tree.nodes["Background"].inputs[0].default_value = (0.09, 0.09, 0.1, 1)
sc.world.node_tree.nodes["Background"].inputs[1].default_value = 0.25
sc.view_settings.view_transform = 'Standard'

from mathutils import Quaternion
for rig in [o for o in bpy.data.objects if o.type == 'ARMATURE']:
    # bras le long du corps (planche) : rotation monde autour de l'axe avant, convertie en pose
    for nom, signe in (("mixamorig:LeftArm", 1), ("mixamorig:RightArm", -1)):
        if nom in rig.pose.bones:
            pb = rig.pose.bones[nom]
            B = pb.bone.matrix_local.to_quaternion()
            R = Quaternion((0, 1, 0), signe * math.radians(38))
            pb.rotation_mode = 'QUATERNION'
            pb.rotation_quaternion = B.inverted() @ R @ B
    bpy.context.view_layer.update()
mailles = [o for o in bpy.data.objects if o.type == 'MESH']
pts = [o.matrix_world @ Vector(c) for o in mailles for c in o.bound_box]
zmin = min(p.z for p in pts); zmax = max(p.z for p in pts); H = zmax - zmin

def lampe(nom, energie, rot, taille=2.0, coul=(1, 1, 1)):
    d = bpy.data.lights.new(nom, 'AREA'); d.energy = energie; d.size = taille; d.color = coul
    o = bpy.data.objects.new(nom, d); sc.collection.objects.link(o)
    o.location = Vector(rot).normalized() * 4 + Vector((0, 0, H * 0.6))
    o.rotation_euler = (o.location - Vector((0, 0, H * 0.6))).to_track_quat('Z', 'Y').to_euler()
lampe("cle", 110, (-1.5, -2.2, 1.6), coul=(1, 0.93, 0.85))
lampe("debouche", 35, (2.0, -1.5, 0.4), coul=(0.8, 0.88, 1))
lampe("contour", 180, (0.5, 2.5, 1.5))

cam_d = bpy.data.cameras.new("cam"); cam = bpy.data.objects.new("cam", cam_d)
sc.collection.objects.link(cam); sc.camera = cam
cam_d.type = 'ORTHO'

def vue(nom, angle_deg, centre_z, hauteur, dist=4.0):
    a = math.radians(angle_deg)
    cam_d.ortho_scale = hauteur
    cible = Vector((0, 0, centre_z))
    cam.location = cible + Vector((math.sin(a) * dist, -math.cos(a) * dist, 0))
    cam.rotation_euler = (cible - cam.location).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = os.path.join(OUT, f"{PRE}_{nom}.png")
    bpy.ops.render.render(write_still=True)

vue("face", 0, zmin + H / 2, H * 1.08)
vue("trois_quarts", 35, zmin + H / 2, H * 1.08)
vue("profil", -90, zmin + H / 2, H * 1.08)
sc.render.resolution_x, sc.render.resolution_y = 800, 800
vue("visage", 15, zmax - H * 0.075, H * 0.2)
