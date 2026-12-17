"""Cheveux de Kamé enfant : boucles serrées (DA_KAME) en petites touffes sur une calotte.

blender -b --factory-startup -noaudio <kame_enfant_habille.blend> --python tools/assets/mpfb/cheveux.py -- <sortie_dir>
Calotte = zone « scalp » du corps poussée le long des normales ; touffes = boules allongées posées
par tirage de Poisson sur la calotte (graine fixe, résultat reproductible). Tout suit l'os de la tête.
Matière « cheveux » : dégradé de la racine à la pointe le long de chaque boucle (texture).
"""
import importlib.util, json, math, os, random, sys
import bmesh
import bpy
from mathutils import Vector, Matrix
from mathutils.kdtree import KDTree

ICI = os.path.dirname(os.path.abspath(__file__))
_s = importlib.util.spec_from_file_location("formes", os.path.join(ICI, "formes.py"))
F = importlib.util.module_from_spec(_s); _s.loader.exec_module(F)
OUT = sys.argv[sys.argv.index("--") + 1]
REG = json.load(open(os.path.join(ICI, "kame_enfant.json")))["cheveux"]
corps = bpy.data.objects["KameEnfant"]
rig = bpy.data.objects["Armature"]
TETE = "mixamorig:Head"
rnd = random.Random(REG["graine"])

tete = rig.matrix_world @ rig.data.bones[TETE].head_local
yeux_z = sum(o.matrix_world.translation.z for o in bpy.data.objects if o.name.startswith("Oeil_")) / 2
oreilles = corps.vertex_groups["ears"].index
devant = min((corps.matrix_world @ v.co).y for v in corps.data.vertices
             if F.dominant(corps, v) == TETE)
L = REG["ligne"]
def seuil(p):
    """Ligne des cheveux : haute au front, descend sur les tempes et jusqu'à la nuque."""
    t = max(0.0, min(1.0, (p.y - devant) / L["profondeur"]))        # 0 au front, 1 à la nuque
    lat = min(1.0, abs(p.x) / L["demi_largeur"])
    front = yeux_z + L["front"] - L["tempe"] * lat ** 2
    return front * (1 - t) + (yeux_z + L["nuque"]) * t
def dans_scalp(i, p):
    v = corps.data.vertices[i]
    if any(e.group == oreilles and e.weight > 0.3 for e in v.groups):
        return False
    return F.dominant(corps, v) in (TETE, "mixamorig:Neck") and p.z > seuil(p)
calotte = F.copie_decalee(corps, "Calotte", dans_scalp, REG["epaisseur_calotte"])

# tirage de Poisson sur les faces de la calotte
me = calotte.data
faces = [(p.center.copy(), p.normal.copy(), p.area) for p in me.polygons]
total = sum(a for _, _, a in faces)
choisis = []
cumul, acc = [], 0.0
for c, n, a in faces:
    acc += a; cumul.append(acc)
import bisect
e = REG["ecart"]
grille = {}
def libre(p):
    k = tuple(int(math.floor(x / e)) for x in p)
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1):
            for dz in (-1, 0, 1):
                for q in grille.get((k[0] + dx, k[1] + dy, k[2] + dz), ()):
                    if (p - q).length < e:
                        return False
    return True
for _ in range(int(total / e ** 2 * 12)):
    i = bisect.bisect_left(cumul, rnd.random() * total)
    poly = me.polygons[min(i, len(me.polygons) - 1)]
    vs = [me.vertices[j].co for j in poly.vertices]
    w = [rnd.random() for _ in vs]; sw = sum(w)
    p = calotte.matrix_world @ sum((v * (x / sw) for v, x in zip(vs, w)), Vector())
    if libre(p):
        choisis.append((p, poly.normal.copy()))
        grille.setdefault(tuple(int(math.floor(x / e)) for x in p), []).append(p)

bm = bmesh.new()
uvl = bm.loops.layers.uv.new("UVMap")
ao = bm.verts.layers.float_color.new("ao") if hasattr(bm.verts.layers, "float_color") else None
for p, n in choisis:
    r = rnd.uniform(*REG["rayon"])
    q = n.to_track_quat('Z', 'Y').to_matrix().to_4x4()
    m = Matrix.Translation(p + n * r * 0.35) @ q @ Matrix.Diagonal((r, r, r * REG["allonge"], 1.0)) \
        @ Matrix.Rotation(rnd.uniform(0, math.tau), 4, 'Z')
    res = bmesh.ops.create_uvsphere(bm, u_segments=6, v_segments=4, radius=1.0, matrix=m, calc_uvs=True)
    if ao:
        for v in res["verts"]:
            h = (v.co - p).dot(n) / (r * REG["allonge"])
            k = max(0.25, min(1.0, 0.55 + 0.45 * h))
            v[ao] = tuple(c * k for c in REG["couleur"]) + (1.0,)
touffes_me = bpy.data.meshes.new("Boucles")
bm.to_mesh(touffes_me); bm.free()
touffes = bpy.data.objects.new("Boucles", touffes_me)
bpy.context.scene.collection.objects.link(touffes)

# matière : dégradé de la racine (sombre) à la pointe de chaque boucle, le long de son axe (v de la
# sphère) ; une texture plutôt que des couleurs de sommet, pour que la charte des peaux du jeu
# (matieres_cheveux de data/personnages/peau.json) lui donne la matière des cheveux
import numpy as np
H_ = 64
v = np.linspace(0, 1, H_)[:, None]
k = np.clip(0.4 + 0.75 * v, 0, 1.1)
grad = np.concatenate([np.array(REG["couleur"])[None, :] * k, np.ones((H_, 1))], 1)
grad = np.repeat(grad[:, None, :], 4, 1).astype(np.float32)
img = bpy.data.images.new("cheveux_tex", 4, H_)
img.pixels.foreach_set(grad.ravel()); img.pack()
def matiere_tex(nom, image, rugo):
    m = bpy.data.materials.new(nom); m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]; b.inputs["Roughness"].default_value = rugo
    t = m.node_tree.nodes.new("ShaderNodeTexImage"); t.image = image
    m.node_tree.links.new(t.outputs["Color"], b.inputs["Base Color"])
    return m
mat = matiere_tex("cheveux", img, 0.55)
sombre = bpy.data.images.new("calotte_tex", 4, 4)
sombre.pixels.foreach_set(np.tile([*[c * 0.45 for c in REG["couleur"]], 1.0], 16).astype(np.float32)); sombre.pack()
mat_cal = matiere_tex("calotte", sombre, 0.9)
if not calotte.data.uv_layers:
    calotte.data.uv_layers.new(name="UVMap")

for o, m in ((calotte, mat_cal), (touffes, mat)):
    F.copier_poids(corps, o, rigide=TETE)
    F.lier(o, rig, m)
tris = sum(len(p.vertices) - 2 for p in touffes.data.polygons) + sum(len(p.vertices) - 2 for p in calotte.data.polygons)
print("CHEVEUX", len(choisis), "touffes", tris, "triangles")
json.dump({"touffes": len(choisis), "triangles": tris}, open(os.path.join(OUT, "cheveux.json"), "w"))
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "kame_enfant_habille.blend"))
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "kame_enfant_habille.glb"), export_format='GLB',
                          export_cameras=False, export_lights=False, export_animations=False)
