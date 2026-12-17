"""Tenue de Kamé enfant d'après DA_KAME : tunique, pagne plissé, ceinture nouée, sandales, bracelet,
collier. Chaque pièce est un objet séparé, pondéré sur le rig du corps.

blender -b --factory-startup -noaudio <kame_enfant.blend> --python tools/assets/mpfb/tenue.py -- <sortie_dir>
Sort kame_enfant_habille.blend et .glb. Couleurs unies provisoires (les textures viennent à l'étape 4).
"""
import importlib.util, json, math, os, sys
import bpy
from mathutils import Vector
from mathutils.geometry import convex_hull_2d

ICI = os.path.dirname(os.path.abspath(__file__))
_s = importlib.util.spec_from_file_location("formes", os.path.join(ICI, "formes.py"))
F = importlib.util.module_from_spec(_s); _s.loader.exec_module(F)
OUT = sys.argv[sys.argv.index("--") + 1]
REG = json.load(open(os.path.join(ICI, "kame_enfant.json")))["tenue"]

corps = bpy.data.objects["KameEnfant"]
rig = bpy.data.objects["Armature"]
MR = "mixamorig:"


def os_(nom, bout="head"):
    b = rig.data.bones[MR + nom]
    return rig.matrix_world @ (b.head_local if bout == "head" else b.tail_local)


def matiere(nom, coul, rugo=0.8, metal=0.0):
    m = bpy.data.materials.new(nom); m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*coul, 1)
    b.inputs["Roughness"].default_value = rugo
    b.inputs["Metallic"].default_value = metal
    return m


C = REG["couleurs"]
M = {k: matiere(k, tuple(v[:3]), *v[3:]) for k, v in C.items()}
z_taille = os_("Spine").z + REG["taille_au_dessus_spine"]
z_hanche = os_("LeftUpLeg").z
z_genou = os_("LeftLeg").z
z_ourlet = z_hanche - REG["ourlet_sous_hanche"]
TORSE = {MR + n for n in ("Spine", "Spine1", "Spine2", "LeftShoulder", "RightShoulder")}
BRAS = {MR + "LeftArm": ("LeftArm", "LeftForeArm"), MR + "RightArm": ("RightArm", "RightForeArm")}
BASSIN = {MR + n for n in ("Hips", "LeftUpLeg", "RightUpLeg", "Spine")}
pieces = []

# 1. tunique : haut copié du corps (épaules et manches justes), bas en loft évasé
manche = REG["manche"]
def garder_haut(i, p):
    d = F.dominant(corps, corps.data.vertices[i])
    if d in TORSE:
        return True
    if d in BRAS:
        a, b = (os_(n) for n in BRAS[d])
        t = (p - a).dot(b - a) / (b - a).length_squared
        return t < manche
    return d == MR + "Hips" and p.z > z_taille - 0.01
haut = F.copie_decalee(corps, "Tunique", garder_haut, REG["ecart_tunique"])
pts_bassin = F.points_os(corps, BASSIN)
cy = sum(p.y for p in pts_bassin) / len(pts_bassin)
anneaux = []
n_pas = 12
# plis du bas de tunique : serrés par la ceinture, ils s'ouvrent vers l'ourlet ; toujours vers
# l'extérieur (jamais dans le corps), phases irrégulières, ourlet qui descend dans les creux
PL = REG.get("plis_tunique", {"nombre": 13, "amplitude": [0.002, 0.013], "ourlet": 0.008, "graine": 5})
_rnd = __import__("random").Random(PL["graine"])
_ph = [_rnd.uniform(0, math.tau) for _ in range(3)]
def onde(i, n):
    a = i / n * math.tau
    v = 0.6 * math.sin(a * PL["nombre"] + _ph[0]) + 0.3 * math.sin(a * 7 + _ph[1]) + 0.1 * math.sin(a * 23 + _ph[2])
    return 0.5 + 0.5 * v
for k in range(n_pas + 1):
    t = k / n_pas
    z = (z_taille + 0.03) * (1 - t) + z_ourlet * t
    c = Vector((0, cy, z))
    r = F.anneau(pts_bassin, c, Vector((0, 0, 1)), 0.015, n=96,
                 marge=REG["ecart_tunique"] + 0.006 + REG["evase_tunique"] * t ** 1.4)
    amp = PL["amplitude"][0] + (PL["amplitude"][1] - PL["amplitude"][0]) * t ** 0.8
    ring = []
    for i, p in enumerate(r):
        w = onde(i, len(r))
        d = Vector((p.x - c.x, p.y - c.y, 0)).normalized()
        q = p + d * amp * w
        if k == n_pas:
            q.z -= PL["ourlet"] * (1 - w)
        ring.append(q)
    anneaux.append(ring)
bas = F.loft("TuniqueBas", anneaux)
# bords libres du haut (col, fins de manche), gardés pour les galons de l'étape 4
import bmesh as _bm
_b = _bm.new(); _b.from_mesh(haut.data)
haut["bords"] = [list(haut.matrix_world @ v.co) for v in _b.verts if v.is_boundary]
_b.free()
for o in (haut, bas):
    F.epaissir(o, 0.004)
pieces += [(haut, "tunique"), (bas, "tunique")]

# 2. pagne plissé sous la tunique
anneaux = []
plis = REG["plis"]
for k in range(11):
    t = k / 10
    z = (z_taille - 0.02) * (1 - t) + (z_genou + REG["pagne_sur_genou"]) * t
    r = F.anneau(pts_bassin, Vector((0, cy, z)), Vector((0, 0, 1)), 0.015, n=96,
                 marge=REG["ecart_tunique"] + REG["evase_pagne"] * t)
    c = Vector((0, cy, z))
    anneaux.append([c + (p - c) * (1 + 0.012 * t * abs(math.sin(i / 96 * math.pi * plis)) / max((p - c).length, 0.01))
                    for i, p in enumerate(r)])
pagne = F.loft("Pagne", anneaux)
F.epaissir(pagne, 0.003)
pieces.append((pagne, "pagne"))

# 3. ceinture nouée : bande sur la tunique, nœud et pan sur le côté gauche de Kamé (+X)
pts_tunique = [haut.matrix_world @ v.co for v in haut.data.vertices] + \
              [bas.matrix_world @ v.co for v in bas.data.vertices]
anneaux = [F.anneau(pts_tunique, Vector((0, cy, z)), Vector((0, 0, 1)), 0.012, n=64, marge=m)
           for z, m in ((z_taille - 0.03, 0.003), (z_taille - 0.012, 0.011), (z_taille + 0.012, 0.012),
                        (z_taille + 0.03, 0.003))]
ceint = F.loft("Ceinture", anneaux)
F.epaissir(ceint, 0.004)
pieces.append((ceint, "ceinture"))
avant = min(p.y for p in anneaux[1])
nx = REG["noeud_x"]
bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=10, radius=0.028,
                                     location=(nx, avant + 0.006, z_taille))
noeud = bpy.context.active_object; noeud.name = "Noeud"; noeud.scale = (1.2, 0.7, 1.0)
bpy.ops.object.transform_apply(scale=True)
pieces.append((noeud, "ceinture"))
import bmesh


def pan(nom, x0, largeur, longueur, phase):
    """Pan de tissu qui tombe du nœud, avec deux plis ondulés."""
    bm = bmesh.new()
    rangs = []
    for k in range(15):
        t = k / 14
        z = z_taille - 0.01 - longueur * t
        y = avant - 0.004 - 0.018 * t
        rangs.append([bm.verts.new(Vector((x0 + largeur * (u - 0.5) * (1 + 0.35 * t)
                                            + 0.012 * math.sin(t * 2.4 + phase) * t,
                                            y - (0.006 + 0.012 * t) * math.sin(u * math.tau * 1.5 + phase + t * 2), z)))
                      for u in (i / 8 for i in range(9))])
    for a, b in zip(rangs, rangs[1:]):
        for i in range(8):
            bm.faces.new((a[i], a[i + 1], b[i + 1], b[i]))
    me = bpy.data.meshes.new(nom); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(nom, me); bpy.context.scene.collection.objects.link(o)
    F.epaissir(o, 0.004)
    return o


longueur = z_taille - z_ourlet + REG["pan_sous_ourlet"]
pieces.append((pan("PanA", nx - 0.012, 0.085, longueur, 0.0), "ceinture"))
pieces.append((pan("PanB", nx + 0.035, 0.075, longueur * 0.85, 1.7), "ceinture"))

# 4. sandales : semelle sous chaque pied, brides avant, coup-de-pied et cheville
for cote in ("Left", "Right"):
    pied = F.points_os(corps, {MR + cote + "Foot", MR + cote + "ToeBase"})
    bas_pied = [p for p in pied if p.z < 0.025]
    idx = convex_hull_2d([(p.x, p.y) for p in bas_pied])
    contour = [bas_pied[i] for i in idx]
    cx = sum(p.x for p in contour) / len(contour); cyy = sum(p.y for p in contour) / len(contour)
    def pousse(p, z):
        d = Vector((p.x - cx, p.y - cyy, 0)); d = d.normalized() * (d.length + 0.006)
        return Vector((cx + d.x, cyy + d.y, z))
    sem = F.loft("Semelle" + cote, [[pousse(p, -0.003) for p in contour],
                                     [pousse(p, 0.011) for p in contour]],
                 fermer_bas=True, fermer_haut=True, uv=False)
    pieces.append((sem, "cuir"))
    ymin = min(p.y for p in pied); ymax = max(p.y for p in pied)
    for nom, frac in (("Bride", 0.2), ("CouDePied", 0.45)):
        y = ymin + (ymax - ymin) * frac
        c = Vector((cx, y, 0.03))
        r = [F.anneau(pied, c + Vector((0, dy, 0)), Vector((0, 1, 0)), 0.008, n=32, marge=0.003)
             for dy in (-0.009, 0.009)]
        o = F.loft(nom + cote, r); F.epaissir(o, 0.003)
        pieces.append((o, "cuir"))
    cheville = F.points_os(corps, {MR + cote + "Foot", MR + cote + "Leg"})
    za = os_(cote + "Foot").z * 0.75
    ca = Vector((os_(cote + "Foot").x, os_(cote + "Foot").y, za))
    r = [F.anneau(cheville, ca + Vector((0, 0, dz)), Vector((0, 0, 1)), 0.008, n=32, marge=0.003)
         for dz in (-0.008, 0.008)]
    o = F.loft("Cheville" + cote, r); F.epaissir(o, 0.003)
    pieces.append((o, "cuir"))

# 5. bracelet au poignet gauche, collier et pendentif
a, b = os_("LeftForeArm"), os_("LeftHand")
avb = F.points_os(corps, {MR + "LeftForeArm"})
axe = (b - a).normalized()
r = [F.anneau(avb, a + (b - a) * f, axe, 0.01, n=32, marge=0.005) for f in (0.78, 0.9)]
brac = F.loft("Bracelet", r); F.epaissir(brac, 0.004)
cou = F.points_os(corps, {MR + "Neck", MR + "Spine2"})
na, nb = os_("Neck"), os_("Head")
axe = (nb - na).normalized()
r = [F.anneau(cou, na + axe * dz, axe, 0.008, n=40, marge=0.012) for dz in (0.0, 0.004)]
cordon = F.loft("Cordon", r); F.epaissir(cordon, 0.003)
torse_av = min(p.y for p in F.points_os(corps, {MR + "Spine2"}))
bpy.ops.mesh.primitive_cube_add(size=1, location=(0, torse_av - 0.014, os_("Spine2").z + REG["pendentif_z"]))
pend = bpy.context.active_object; pend.name = "Pendentif"; pend.scale = (0.026, 0.007, 0.04)
bpy.ops.object.transform_apply(scale=True)
bev = pend.modifiers.new("b", 'BEVEL'); bev.width = 0.003; bev.segments = 2
bpy.ops.object.modifier_apply(modifier="b")

for o, mat in pieces:
    F.copier_poids(corps, o)
    F.lier(o, rig, M[mat])
for o, os_r in ((brac, MR + "LeftForeArm"), (cordon, MR + "Spine2"), (pend, MR + "Spine2")):
    F.copier_poids(corps, o, rigide=os_r)
    F.lier(o, rig, M["or"])

tris = {o.name: sum(len(p.vertices) - 2 for p in o.data.polygons)
        for o in bpy.data.objects if o.type == 'MESH'}
json.dump({"triangles": tris, "total": sum(tris.values())}, open(os.path.join(OUT, "tenue.json"), "w"), indent=1)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "kame_enfant_habille.blend"))
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "kame_enfant_habille.glb"), export_format='GLB',
                          export_cameras=False, export_lights=False, export_animations=False)
print("TENUE", sum(tris.values()))
