import bpy, sys, math
glb, outpng = sys.argv[sys.argv.index('--')+1:][:2]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=glb)
sc=bpy.context.scene
for a in bpy.data.actions:
    if a.name.startswith('repos'):
        for o in sc.objects:
            if o.type=='ARMATURE': o.animation_data_create(); o.animation_data.action=a
        break
sc.frame_set(1); bpy.context.view_layer.update()
meshes=[o for o in sc.objects if o.type=='MESH' and len(o.material_slots)>0]
# apply armature pose -> static mesh
dg=bpy.context.evaluated_depsgraph_get()
stat=[]
for m in meshes:
    ev=m.evaluated_get(dg); me=bpy.data.meshes.new_from_object(ev)
    o=bpy.data.objects.new(m.name+'_s',me); sc.collection.objects.link(o); o.matrix_world=m.matrix_world
    o.data.materials.clear()
    for s in m.material_slots: o.data.materials.append(s.material)
    stat.append(o)
    m.hide_render=True; m.hide_set(True)
for o in sc.objects:
    if o.type=='ARMATURE': o.hide_set(True)
sc.render.engine='CYCLES'; sc.cycles.device='CPU'; sc.cycles.samples=48
size=1024
for o in stat:
    img=bpy.data.images.new('ao_'+o.name,size,size)
    for mat in o.data.materials:
        mat.use_nodes=True
        n=mat.node_tree.nodes.new('ShaderNodeTexImage'); n.image=img; n.name='AOTARGET'
        mat.node_tree.nodes.active=n
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o
    w=bpy.data.worlds.new('w'); w.use_nodes=True; sc.world=w
    w.light_settings.distance=0.18
    bpy.ops.object.bake(type='AO',margin=4)
    img.filepath_raw=outpng.replace('.png','_%s.png'%o.name); img.file_format='PNG'; img.save()
    print('saved',img.filepath_raw)
