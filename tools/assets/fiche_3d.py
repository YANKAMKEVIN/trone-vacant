"""Fiche de référence d'un personnage : son modèle 3D officiel de face, de profil, de dos, et sa tête.

À rendre AVANT de peindre une planche 2D (docs/tech/deux_d.md, « Identité des personnages »).
blender -b --factory-startup -P tools/assets/fiche_3d.py -- assets/personnages/<id>/<id>.glb <sortie>
"""
import bpy,sys,math
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from fiche_cadre import orthographic_scale
from mathutils import Vector
a=sys.argv[sys.argv.index('--')+1:]; glb,out=a
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=glb)
sc=bpy.context.scene
for o in list(sc.objects):
    if o.animation_data: o.animation_data_clear()
    if o.type=='ARMATURE': o.data.pose_position='POSE'
ms=[o for o in sc.objects if o.type=='MESH']; print([(o.name,o.hide_render) for o in ms])
act=[x for x in bpy.data.actions]; print([x.name for x in act])
for o in sc.objects:
    if o.type=='ARMATURE':
        i=[x for x in act if 'repos' in x.name.lower() or 'idle' in x.name.lower()]
        if i:
            o.animation_data_create(); o.animation_data.action=i[0]
            try: o.animation_data.action_slot=i[0].slots[0]
            except Exception as e: print(e)
sc.frame_set(5); bpy.context.view_layer.update()
dg=bpy.context.evaluated_depsgraph_get(); P=[]
for o in ms:
    if o.name.startswith('Icosphere'): o.hide_render=True; continue
    e=o.evaluated_get(dg); P+= [e.matrix_world@v.co for v in e.data.vertices]
lo=Vector([min(p[k] for p in P) for k in range(3)]); hi=Vector([max(p[k] for p in P) for k in range(3)]); c=(lo+hi)/2; H=hi.z-lo.z; print('H',H,lo,hi)
w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.8,.8,.8,1); w.node_tree.nodes['Background'].inputs[1].default_value=.9
s=bpy.data.objects.new('s',bpy.data.lights.new('s','SUN')); s.data.energy=2.2; sc.collection.objects.link(s)
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); cam.data.type='ORTHO'; sc.collection.objects.link(cam); sc.camera=cam
try: sc.render.engine='BLENDER_EEVEE'
except: sc.render.engine='BLENDER_EEVEE_NEXT'
sc.view_settings.view_transform='Standard'; sc.render.film_transparent=False
for n,ang,face in (('face',0,0),('profil',90,0),('dos',180,0),('tete',0,1),('tete34',35,1),('tetep',90,1)):
    r=math.radians(ang); d=Vector((math.sin(r),-math.cos(r),0)); t=Vector((c.x,c.y,hi.z-.13*H if face else c.z))
    cam.location=t+d*6; cam.rotation_euler=(math.pi/2,0,r); s.rotation_euler=(math.radians(50),0,r+.5)
    L=max(H,hi.x-lo.x,hi.y-lo.y); long=L>1.1*H  # bête plus longue que haute : cadre en largeur
    sc.render.resolution_x=800 if face else (1100 if long else 700); sc.render.resolution_y=800 if face else (700 if long else 1100)
    right=Vector((math.cos(r),math.sin(r),0)); xs=[p.dot(right) for p in P]
    cam.data.ortho_scale=.36*H if face else orthographic_scale(H,max(xs)-min(xs),sc.render.resolution_x/sc.render.resolution_y)
    sc.render.filepath=f'{out}_{n}.png'; bpy.ops.render.render(write_still=True)
