"""Textures de Kamé enfant (étape 4) : peau, tunique (galons dorés, soleil), pagne à chevrons,
ceinture à losanges, cuir, or. Cuisson des cartes géométriques puis composition en numpy.

blender -b --factory-startup -noaudio <kame_enfant_habille.blend> --python tools/assets/mpfb/textures.py -- <sortie_dir>
"""
import importlib.util, json, math, os, sys
import bpy
import numpy as np
from mathutils import Vector

ICI = os.path.dirname(os.path.abspath(__file__))
def charger(nom):
    s = importlib.util.spec_from_file_location(nom, os.path.join(ICI, nom + ".py"))
    m = importlib.util.module_from_spec(s); s.loader.exec_module(m); return m
C = charger("cuisson_uv"); M = charger("motifs"); F = charger("formes")
OUT = sys.argv[sys.argv.index("--") + 1]
REG = json.load(open(os.path.join(ICI, "kame_enfant.json")))
T = REG["textures"]
rig = bpy.data.objects["Armature"]; corps = bpy.data.objects["KameEnfant"]
MR = "mixamorig:"
def os_(n): return rig.matrix_world @ rig.data.bones[MR + n].head_local
def coul(nom): return M.srgb(*bytes.fromhex(T["couleurs"][nom]))
OR, INDIGO = coul("or"), coul("indigo")

# --- peau : attribut « groupes » (R lèvres, V ongles, B paumes et plantes) ---
idx = {g.name: g.index for g in corps.vertex_groups}
attr = corps.data.color_attributes.new("groupes", 'FLOAT_COLOR', 'POINT')
for v in corps.data.vertices:
    w = {e.group: e.weight for e in v.groups}
    lev = w.get(idx["lips"], 0.0)
    ong = max(w.get(idx["fingernails"], 0.0), w.get(idx["toenails"], 0.0))
    d = F.dominant(corps, v) or ""
    n = corps.matrix_world.to_3x3() @ v.normal
    pau = 0.0
    if "Hand" in d:
        pau = max(0.0, min(1.0, (-n.z - 0.2) / 0.5))
    elif "Foot" in d or "Toe" in d:
        pau = max(0.0, min(1.0, (-n.z - 0.5) / 0.3))
    attr.data[v.index].color = (lev, ong, pau, 1.0)
yeux = [((o.matrix_world.translation.x, o.matrix_world.translation.y, o.matrix_world.translation.z),
         1 if o.matrix_world.translation.x > 0 else -1) for o in bpy.data.objects if o.name.startswith("Oeil_")]
R = T["resolution"]
P = C.cuire(corps, R["peau"], "position"); N = C.cuire(corps, R["peau"], "normale")
G = C.cuire(corps, R["peau"], "attribut", "groupes")
img = M.peau(P, N, G, yeux, coul("peau"))
C.poser_texture(corps, C.image("kame_enfant_peau", img), rugosite=0.5, nom="peau")

# --- tunique : haut et bas, galons au col, aux manches et à l'ourlet, soleil sur la poitrine ---
cou = os_("Neck")
haut = bpy.data.objects["Tunique"]; bas = bpy.data.objects["TuniqueBas"]
# la carte du corps se recouvre (miroirs) : cylindres propres pour le torse et les manches
C.uv_tunique(haut, os_("Spine1"), [(os_(c + "Arm"), os_(c + "ForeArm")) for c in ("Left", "Right")])
pts_haut = [haut.matrix_world @ v.co for v in haut.data.vertices]
r_col = min((p - cou).length for p in pts_haut)
z_ourlet = min((bas.matrix_world @ v.co).z for v in bas.data.vertices)
L = T["galon"]
def tunique(o, cote_bas):
    res = R["tunique"] * (1 if cote_bas else 2)
    P = C.cuire(o, res, "position"); N = C.cuire(o, res, "normale")
    img = M.tissu(P, np.broadcast_to(coul("tunique"), P.shape).copy(), 3)
    if not cote_bas:
        # galons : distance aux bords libres (col, fins de manche) mesurée par force brute
        bords = np.array(haut["bords"], np.float32)
        col = bords[bords[:, 2] > cou.z - 0.1]
        for groupe, coef in ((col, 0.07), (bords[(np.abs(bords[:, 0]) > 0.12) & (bords[:, 2] < cou.z - 0.05)], 0.045)):
            d = np.full(P.shape[:2], np.inf, np.float32)
            ok = ~np.isnan(P[..., 0])
            Q = P[ok]
            for i in range(0, len(groupe), 64):
                g = groupe[i:i + 64]
                dd = np.min(np.linalg.norm(Q[:, None, :] - g[None, :, :], axis=-1), axis=1)
                d[ok] = np.minimum(d[ok], dd)
            if groupe is col:
                s_ = np.arctan2(P[..., 1] - cou.y, P[..., 0]) * coef
            else:
                s_ = (P[..., 1] + P[..., 2]) * 0.7
            m, c = M.galon(d, s_, L["largeur"], L["pas"], OR, coul("tunique"))
            img = M.melange(img, c, np.nan_to_num(m) * np.isfinite(d))
        img = M.soleil(P, N, (0, os_("Spine1").y, os_("Spine2").z + T["soleil_z"]), OR, img, T["soleil_taille"])
    else:
        d = P[..., 2] - z_ourlet
        s = np.arctan2(P[..., 1] - os_("Hips").y, P[..., 0]) * 0.15
        m, c = M.galon(d, s, L["largeur"], L["pas"], OR, coul("tunique"))
        img = M.melange(img, c, np.nan_to_num(m))
    C.poser_texture(o, C.image(o.name + "_tex", img), rugosite=0.85, nom="tunique")
tunique(haut, False); tunique(bas, True)

# --- pagne, ceinture et pans ---
cy = os_("Hips").y
o = bpy.data.objects["Pagne"]
P = C.cuire(o, R["pagne"], "position")
C.poser_texture(o, C.image("pagne_tex", M.tissu(P, M.chevrons(P, cy, coul("pagne"), INDIGO), 4)),
                rugosite=0.9, nom="pagne")
for nom in ("Ceinture", "Noeud", "PanA", "PanB"):
    o = bpy.data.objects[nom]; C.assurer_uv(o)
    P = C.cuire(o, R["ceinture"], "position")
    img = M.tissu(P, M.losanges(P, cy, coul("ceinture"), coul("losange")), 5)
    if nom.startswith("Pan"):
        zb = np.nanmin(P[..., 2])
        img = M.melange(img, OR, np.nan_to_num(((P[..., 2] - zb) < 0.016).astype(np.float32)))
    C.poser_texture(o, C.image(nom + "_tex", img), rugosite=0.88, nom="ceinture_" + nom)

# --- cuir et or : matières unies légèrement variées ---
cuir = bpy.data.materials.new("cuir"); cuir.use_nodes = True
b = cuir.node_tree.nodes["Principled BSDF"]
b.inputs["Base Color"].default_value = (*[c ** 2.2 for c in coul("cuir")], 1); b.inputs["Roughness"].default_value = 0.55
or_m = bpy.data.materials.new("or"); or_m.use_nodes = True
b = or_m.node_tree.nodes["Principled BSDF"]
b.inputs["Base Color"].default_value = (*[c ** 2.2 for c in OR], 1); b.inputs["Metallic"].default_value = 1.0
b.inputs["Roughness"].default_value = 0.32
for o in bpy.data.objects:
    if o.type != 'MESH':
        continue
    if any(o.name.startswith(k) for k in ("Semelle", "Bride", "CouDePied", "Cheville", "Cordon")):
        o.data.materials.clear(); o.data.materials.append(cuir)
    elif o.name in ("Bracelet", "Pendentif"):
        o.data.materials.clear(); o.data.materials.append(or_m)

bpy.context.scene.render.engine = 'BLENDER_EEVEE'
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "kame_enfant_texture.blend"))
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "kame_enfant_texture.glb"), export_format='GLB',
                          export_cameras=False, export_lights=False, export_animations=False)
print("TEXTURES ok", "spine2", os_("Spine2").z, "cou", cou.z, "r_col", r_col)
for im in bpy.data.images:
    if im.name.endswith("_tex") or im.name.startswith("kame"):
        im.filepath_raw = os.path.join(OUT, im.name + ".png"); im.save()
