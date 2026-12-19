import sys, bpy
sys.path.insert(0, "/Users/kevinyankam/dev/trone-kame-lance/tools/animation/kame_lance")
import modele, lance, rendu
bpy.ops.wm.read_factory_settings(use_empty=True)
arm, corps, objs = modele.importer()
for o in objs:
    if o.name.startswith("Icosphere"): o.hide_render = True
arm.animation_data.action = None
L = lance.construire(); bpy.context.scene.collection.objects.link(L)
L.parent = arm; L.parent_type = 'BONE'; L.parent_bone = "mixamorig:RightHand"
bpy.context.view_layer.update()
# parent_type BONE place l'enfant à la queue de l'os : on calcule le monde explicitement
pb = arm.pose.bones["mixamorig:RightHand"]
L.parent = None
L.matrix_world = arm.matrix_world @ pb.matrix @ lance.prise_dans_main()
print("axe lance", (L.matrix_world.to_3x3() @ __import__('mathutils').Vector((0,1,0))).normalized())
for n in ("mixamorig:RightHand","mixamorig:LeftHand"):
    m = arm.matrix_world @ arm.pose.bones[n].matrix
    print(n, "X", m.col[0].xyz.normalized(), "Y", m.col[1].xyz.normalized(), "Z", m.col[2].xyz.normalized())
sc = bpy.context.scene
rendu.preparer_scene(sc, 700, 700)
for v in ("face","profil"):
    rendu.image(sc, v, f"/private/tmp/claude-501/s/038377878314/scratchpad/repos_{v}.png", echelle=1.0, cible=__import__('mathutils').Vector((-0.2,0,0.65)))
