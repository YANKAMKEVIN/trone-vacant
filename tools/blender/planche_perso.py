"""Rendu de contrôle d'un personnage GLB, de face, sans Godot ni carte graphique.

Usage : python3 tools/blender/planche_perso.py -- <perso.glb> <sortie.png>
Prérequis : `pip install bpy` (Blender comme module Python, 5.x ; Cycles CPU, ~3 s par figure).
Sert à comparer avant/après une retouche de texture ou de maillage (pose neutre, lumière fixe).
"""
import bpy, sys, math, os
from mathutils import Vector
glb, out = sys.argv[sys.argv.index('--')+1:][:2]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=glb)
objs=[o for o in bpy.context.scene.objects if o.type=='MESH']
mn=Vector((1e9,)*3); mx=Vector((-1e9,)*3)
dg=bpy.context.evaluated_depsgraph_get()
for o in objs:
    for c in o.bound_box:
        w=o.matrix_world@Vector(c)
        mn=Vector(map(min,mn,w)); mx=Vector(map(max,mx,w))
ctr=(mn+mx)/2; h=mx.z-mn.z
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); bpy.context.scene.collection.objects.link(cam)
cam.data.type='ORTHO'; cam.data.ortho_scale=h*1.15
bpy.context.scene.camera=cam
s=bpy.context.scene
s.render.engine='CYCLES'; s.cycles.device='CPU'; s.cycles.samples=12; s.cycles.use_denoising=False
sun=bpy.data.objects.new('s',bpy.data.lights.new('s','SUN')); sun.data.energy=3; sun.rotation_euler=(math.radians(60),0,math.radians(-25)); s.collection.objects.link(sun)
s.render.resolution_x=400; s.render.resolution_y=640
s.render.film_transparent=False
w=bpy.data.worlds.new('w'); w.use_nodes=True; w.node_tree.nodes['Background'].inputs[1].default_value=0.8; s.world=w
# glTF facing: Blender -Y front. camera at -Y looking +Y
cam.location=ctr+Vector((0,-6,0)); cam.rotation_euler=(math.pi/2,0,0)
s.render.filepath=out; bpy.ops.render.render(write_still=True)
