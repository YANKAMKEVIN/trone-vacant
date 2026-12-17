"""Kamé enfant de référence : corps MPFB2 (assets CC0) réglé d'après DA_KAME, rig Mixamo complet (doigts).

Lancement : blender -b --factory-startup -noaudio --python tools/assets/mpfb/kame_enfant.py -- <sortie_dir>
Réglages : tools/assets/mpfb/kame_enfant.json. Sort kame_enfant.blend, kame_enfant.glb, mesures.json.
Les formes du visage restent des clés de forme (« visage_* ») pour les retouches ; le corps est figé.
"""
import json, os, sys
import bpy
import addon_utils

ICI = os.path.dirname(os.path.abspath(__file__))
argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT = os.path.abspath(argv[0] if argv else "essais/kame_enfant")
os.makedirs(OUT, exist_ok=True)
REG = json.load(open(os.path.join(ICI, "kame_enfant.json")))

addon_utils.enable("bl_ext.blender_org.mpfb", default_set=True)
from bl_ext.blender_org.mpfb.services.humanservice import HumanService
from bl_ext.blender_org.mpfb.services.targetservice import TargetService

for o in list(bpy.data.objects):
    bpy.data.objects.remove(o)

macro = TargetService.get_default_macro_info_dict()
macro.update({k: v for k, v in REG["macro"].items()})
corps = HumanService.create_human(mask_helpers=True, detailed_helpers=True,
                                  extra_vertex_groups=True, scale=0.1, macro_detail_dict=macro)
corps.name = "KameEnfant"
for nom, poids in REG["cibles"].items():
    base = nom.split("/")[-1]
    for vrai in ([base.replace("*", c, 1) for c in "lr"] if base.startswith("*") else [base]):
        chemin = TargetService.target_full_path(vrai)
        if not chemin:
            raise SystemExit(f"cible introuvable : {vrai}")
        TargetService.load_target(corps, chemin, weight=poids)

# taille exacte : on mesure le corps évalué (assistants masqués) puis on met à l'échelle
bpy.context.view_layer.update()
dg = bpy.context.evaluated_depsgraph_get()
ev = corps.evaluated_get(dg)
zs = [(corps.matrix_world @ v.co).z for v in ev.to_mesh().vertices]
ev.to_mesh_clear()
haut = max(zs) - min(zs)
k = REG["taille_m"] / haut
corps.scale = (corps.scale[0] * k,) * 3
bpy.context.view_layer.objects.active = corps
corps.select_set(True)
bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
HumanService.add_builtin_rig(corps, REG["rig"], import_weights=True)
rig = corps.parent
rig.name = "Armature"

# corps figé, visage gardé en clés séparées pour les retouches
cles = corps.data.shape_keys.key_blocks if corps.data.shape_keys else []
bpy.context.view_layer.objects.active = corps
if cles:
    bpy.ops.object.shape_key_remove(all=True, apply_mix=True)
import importlib.util
_st = importlib.util.spec_from_file_location("stylisation", os.path.join(ICI, "stylisation.py"))
stylisation = importlib.util.module_from_spec(_st); _st.loader.exec_module(stylisation)
style = stylisation.appliquer(corps, rig, REG.get("stylisation", {}))
_spec = importlib.util.spec_from_file_location("yeux", os.path.join(ICI, "yeux.py"))
yeux = importlib.util.module_from_spec(_spec); _spec.loader.exec_module(yeux)
_sc = importlib.util.spec_from_file_location("sculpte", os.path.join(ICI, "sculpte.py"))
sculpte = importlib.util.module_from_spec(_sc); _sc.loader.exec_module(sculpte)
sculpture = sculpte.appliquer(corps, rig, REG.get("tete_sculptee"),
                              stylisation._poids(corps, ["mixamorig:Head"]), list(yeux.centres(corps).values()))
globes = yeux.poser(corps, rig, tuple(REG.get("iris", (0.18, 0.09, 0.035))),
                    iris=REG.get("iris_taille", 0.16), pupille=REG.get("pupille", 0.065),
                    echelle=REG.get("oeil_echelle", 1.0))
bpy.context.view_layer.objects.active = corps
for m in list(corps.modifiers):
    if m.type == 'MASK':
        bpy.ops.object.modifier_apply(modifier=m.name)

mat = bpy.data.materials.new("peau_kame_provisoire")
mat.use_nodes = True
bsdf = mat.node_tree.nodes["Principled BSDF"]
bsdf.inputs["Base Color"].default_value = (0.16, 0.075, 0.04, 1)
bsdf.inputs["Roughness"].default_value = 0.55
corps.data.materials.clear(); corps.data.materials.append(mat)
bpy.ops.object.shade_smooth()

tris = sum(len(p.vertices) - 2 for p in corps.data.polygons)
os_noms = [b.name for b in rig.data.bones]
zs = [(corps.matrix_world @ v.co).z for v in corps.data.vertices]
mes = {"triangles": tris, "sommets": len(corps.data.vertices), "os": len(os_noms),
       "hauteur_m": round(max(zs) - min(zs), 4), "echelle_appliquee": round(k, 5), "stylisation": style, "sculpture": sculpture,
       "os_noms": os_noms}
json.dump(mes, open(os.path.join(OUT, "mesures.json"), "w"), indent=1)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "kame_enfant.blend"))
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "kame_enfant.glb"), export_format='GLB',
                          export_cameras=False, export_lights=False, export_animations=False)
print("KAME_ENFANT", json.dumps({k: v for k, v in mes.items() if k != "os_noms"}))
