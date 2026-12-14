"""Essai MPFB : un Kamé adulte de base (corps + tête) sous 25 000 triangles, rigué Mixamo.

Lancement : blender -b --python tools/assets/mpfb/kame_mpfb.py -- <sortie_dir> [budget]
Sort : kame_mpfb.glb + planche de vues (front/trois quarts/visage). Essai, pas dans assets/.
"""
import sys, os, math
import bpy
from mathutils import Vector

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT = os.path.abspath(argv[0] if argv else "essais/mpfb")
BUDGET = int(argv[1]) if len(argv) > 1 else 24000
os.makedirs(OUT, exist_ok=True)

bpy.ops.preferences.addon_enable(module="bl_ext.blender_org.mpfb") if False else None
from bl_ext.blender_org.mpfb.services.humanservice import HumanService
from bl_ext.blender_org.mpfb.services.targetservice import TargetService

macro = TargetService.get_default_macro_info_dict()
macro.update({"gender": 1.0, "age": 0.5, "muscle": 0.62, "weight": 0.42,
              "proportions": 0.6, "height": 0.62})
macro["race"] = {"african": 1.0, "asian": 0.0, "caucasian": 0.0}
body = HumanService.create_human(mask_helpers=True, detailed_helpers=False,
                                 extra_vertex_groups=False, scale=0.1,
                                 macro_detail_dict=macro)
body.name = "KameMPFB"
HumanService.add_builtin_rig(body, "mixamo", import_weights=True)
rig = body.parent
bpy.context.view_layer.objects.active = body

if body.data.shape_keys:
    bpy.ops.object.shape_key_remove(all=True, apply_mix=True)
# applique le masque (retire les assistants) puis triangule et réduit hors tête/mains
for m in list(body.modifiers):
    if m.type == 'MASK':
        bpy.ops.object.modifier_apply(modifier=m.name)
def tris(o): return sum(len(p.vertices) - 2 for p in o.data.polygons)
n0 = tris(body)
tm = body.modifiers.new("tri", 'TRIANGULATE'); bpy.ops.object.modifier_apply(modifier=tm.name)
n1 = tris(body)
# groupe « corps seulement » = tout sauf tête et mains, pondéré par os
keep = bpy.data.objects[body.name].vertex_groups
vg = body.vertex_groups.new(name="reduire")
head_like = [g.index for g in keep if any(k in g.name.lower() for k in ("head", "neck", "hand", "finger", "thumb", "mixamorig_head"))]
for v in body.data.vertices:
    w = {g.group: g.weight for g in v.groups}
    keep_w = sum(w.get(i, 0.0) for i in head_like)
    vg.add([v.index], 0.0 if keep_w > 0.3 else 1.0, 'REPLACE')
ratio = 1.0
for _ in range(8):
    n = tris(body)
    if n <= BUDGET: break
    ratio = max(0.3, BUDGET / n * 0.99)
    d = body.modifiers.new("dec", 'DECIMATE'); d.ratio = ratio; d.vertex_group = "reduire"
    d.vertex_group_factor = 1.0
    bpy.ops.object.modifier_apply(modifier=d.name)
n2 = tris(body)
print(f"KAME_MPFB tris: base={n0} triangulé={n1} final={n2}")

# matière de peau (placeholder sombre, pas le rendu final)
mat = bpy.data.materials.new("peau_test"); mat.use_nodes = True
mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.09, 0.045, 0.03, 1)
mat.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.5
body.data.materials.clear(); body.data.materials.append(mat)
bpy.ops.object.shade_smooth()

bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "kame_mpfb.glb"), export_format='GLB',
                          use_selection=False, export_apply=False)
open(os.path.join(OUT, "kame_mpfb_stats.txt"), "w").write(f"{n0} {n1} {n2}\n")
