"""Vues de face (orthographiques, quadrillées) de la tête MPFB et de la sculpture TRELLIS, pour pointer
à l'œil les repères du visage (yeux, nez, bouche, menton, oreilles) que sculpte.py met en
correspondance. Écrit aussi la caméra, pour convertir un pixel pointé en point 3D (reperes_points.py).

blender -b --factory-startup -noaudio <kame_enfant.blend> --python tools/assets/mpfb/reperes_vues.py -- <sculpture.glb> <sortie_dir>
"""
import json, math, os, sys
import bpy
from mathutils import Matrix, Vector

argv = sys.argv[sys.argv.index("--") + 1:]
GLB, OUT = argv[0], argv[1]
PX, LARGEUR = 1024, 0.26
corps = bpy.data.objects["KameEnfant"]
rig = bpy.data.objects["Armature"]
bas = rig.matrix_world @ rig.data.bones["mixamorig:Head"].head_local
centre = Vector((0.0, bas.y, bas.z + 0.07))
avant = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=GLB)
sculpt = [o for o in bpy.data.objects if o not in avant and o.type == 'MESH'][0]
sculpt.name = "Sculpture"
for o in bpy.data.objects:
    if o not in avant and o is not sculpt and o.type == 'MESH':
        o.hide_render = True
sc = bpy.context.scene
sc.render.engine = 'BLENDER_EEVEE'
sc.render.resolution_x = sc.render.resolution_y = PX
sc.view_settings.view_transform = 'Standard'
monde = bpy.data.worlds.new("w"); sc.world = monde; monde.use_nodes = True
monde.node_tree.nodes["Background"].inputs[1].default_value = 1.0
for o in list(bpy.data.objects):
    if o.type == 'LIGHT':
        bpy.data.objects.remove(o)
l = bpy.data.objects.new("cle", bpy.data.lights.new("cle", 'SUN')); sc.collection.objects.link(l)
l.rotation_euler = (math.radians(50), 0, math.radians(-30)); l.data.energy = 3
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = 'ORTHO'; cam.data.ortho_scale = LARGEUR
cams = {}
for nom, objs in (("mpfb", None), ("sculpture", sculpt)):
    for o in bpy.data.objects:
        if o.type == 'MESH' and o not in avant and o is not sculpt:
            continue
        if o.type == 'MESH':
            o.hide_render = (o is sculpt) != (nom == "sculpture")
    if nom == "sculpture":
        # sculpture : mise à la taille et à la place de la tête MPFB par sa boîte (vue seulement)
        sculpt.matrix_world = Matrix.Rotation(math.pi, 4, "Z") @ sculpt.matrix_world   # face vers -Y
        bpy.context.view_layer.update()
        bb = [sculpt.matrix_world @ Vector(c) for c in sculpt.bound_box]
        h = max(p.z for p in bb) - min(p.z for p in bb)
        s = 0.30 / h
        sculpt.scale = (sculpt.scale[0] * s,) * 3
        bpy.context.view_layer.update()
        bb = [sculpt.matrix_world @ Vector(c) for c in sculpt.bound_box]
        cz = max(p.z for p in bb)
        cx = (max(p.x for p in bb) + min(p.x for p in bb)) / 2
        sculpt.location += Vector((-cx, centre.y - (max(p.y for p in bb) + min(p.y for p in bb)) / 2,
                                   centre.z + 0.15 - cz))
        bpy.context.view_layer.update()
    for vue, direction in (("face", Vector((0, -1, 0))), ("profil", Vector((1, 0, 0)))):
        cam.location = centre + direction * 2
        cam.rotation_euler = (-direction).to_track_quat('-Z', 'Y').to_euler()
        sc.render.filepath = os.path.join(OUT, f"{nom}_{vue}.png")
        bpy.ops.render.render(write_still=True)
        m = cam.matrix_world
        cams[f"{nom}_{vue}"] = {"origine": list(m.translation), "droite": list(m.col[0].xyz),
                                "haut": list(m.col[1].xyz), "arriere": list(m.col[2].xyz),
                                "ortho": LARGEUR, "px": PX}
json.dump({"cameras": cams, "sculpture_matrice": [list(r) for r in sculpt.matrix_world]},
          open(os.path.join(OUT, "reperes_cameras.json"), "w"), indent=1)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "reperes.blend"))
print("REPERES", OUT)
