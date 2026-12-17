"""Kamé enfant généré depuis la DA (TRELLIS, art/personnages/kame_enfant/trellis*) : le corps entier
(trois vues réunies) a la bonne silhouette mais un visage flou à cette échelle ; le buste (vue de
face recadrée sur la tête) a un visage net. On pose le buste sur la tête du corps (similitude par
ICP sur la tête), on coupe les deux au cou et on les réunit en un seul objet « Kame ».

blender -b --factory-startup -noaudio --python tools/assets/trellis/compose_kame.py -- <corps.glb> <buste.glb> <sortie.blend> [taille_m=1.35] [coupe=0.075]
Repère de sortie : Z en haut, face vers -Y, pieds à z = 0 (comme tools/assets/mpfb/).
"""
import math, sys
import bpy, bmesh
import numpy as np
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

argv = sys.argv[sys.argv.index("--") + 1:]
CORPS, BUSTE, SORTIE = argv[0], argv[1], argv[2]
TAILLE = float(argv[3]) if len(argv) > 3 else 1.35
COUPE = float(argv[4]) if len(argv) > 4 else 0.075     # coupe sous le menton : haut - tête - (coupe - 0,075) m
bpy.ops.wm.read_factory_settings(use_empty=True)


def importer(chemin, nom):
    avant = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=chemin)
    o = [x for x in bpy.data.objects if x not in avant and x.type == 'MESH'][0]
    o.name = nom
    # TRELLIS regarde vers +Y : demi-tour pour regarder vers -Y
    o.matrix_world = Matrix.Rotation(math.pi, 4, 'Z') @ o.matrix_world
    bpy.context.view_layer.objects.active = o
    o.select_set(True)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    o.select_set(False)
    return o


def points(o):
    return np.array([tuple(v.co) for v in o.data.vertices])


corps = importer(CORPS, "Corps")
p = points(corps)
k = TAILLE / (p[:, 2].max() - p[:, 2].min())
corps.data.transform(Matrix.Scale(k, 4)); p = points(corps)
corps.data.transform(Matrix.Translation((-(p[:, 0].max() + p[:, 0].min()) / 2,
                                         -(p[:, 1].max() + p[:, 1].min()) / 2, -p[:, 2].min())))
p = points(corps)
haut = p[:, 2].max()
TETE = TAILLE / 5.2                                     # tête et cheveux d'un enfant de 12 ans (DA)
zone_corps = p[p[:, 2] > haut - TETE * 0.85]

buste = importer(BUSTE, "Buste")
b = points(buste)
# dans le recadrage, tête et cheveux ≈ 77 % de la hauteur du buste
s = TETE / ((b[:, 2].max() - b[:, 2].min()) * 0.77)
buste.data.transform(Matrix.Scale(s, 4)); b = points(buste)
buste.data.transform(Matrix.Translation((-(b[:, 0].max() + b[:, 0].min()) / 2,
                                         zone_corps[:, 1].mean() - b[b[:, 2] > b[:, 2].max() - TETE, 1].mean(),
                                         haut - b[:, 2].max())))


def umeyama(src, dst):
    ms, md = src.mean(0), dst.mean(0)
    a, c = src - ms, dst - md
    u, d, vt = np.linalg.svd(c.T @ a / len(src))
    e = np.eye(3)
    if np.linalg.det(u) * np.linalg.det(vt) < 0:
        e[2, 2] = -1
    r = u @ e @ vt
    return np.trace(np.diag(d) @ e) / (a ** 2).sum(1).mean(), r, md - (np.trace(np.diag(d) @ e) / (a ** 2).sum(1).mean()) * r @ ms


arbre = BVHTree.FromObject(corps, bpy.context.evaluated_depsgraph_get())
for _ in range(40):
    b = points(buste)
    tete_b = b[b[:, 2] > b[:, 2].max() - TETE * 0.85]
    proches = np.array([tuple(arbre.find_nearest(Vector(q))[0]) for q in tete_b[::4]])
    s2, r2, t2 = umeyama(tete_b[::4], proches)
    m = Matrix.Translation(Vector(t2)) @ (Matrix(r2.tolist()).to_4x4() * 1.0)
    buste.data.transform(m @ Matrix.Scale(s2, 4))
b = points(buste)
ecart = np.mean([arbre.find_nearest(Vector(q))[3] for q in b[b[:, 2] > b[:, 2].max() - TETE * 0.85][::8]])

# coupe au cou : le corps garde tout sous la coupe, le buste tout au-dessus
coupe = b[:, 2].max() - TETE - COUPE + 0.075


def garder(o, dessous):
    bm = bmesh.new(); bm.from_mesh(o.data)
    jeter = [f for f in bm.faces if all((v.co.z < coupe) != dessous for v in f.verts)]
    bmesh.ops.delete(bm, geom=jeter, context='FACES')
    bm.to_mesh(o.data); bm.free()


garder(corps, True)
garder(buste, False)
for o in (corps, buste):
    o.select_set(True)
bpy.context.view_layer.objects.active = corps
bpy.ops.object.join()
corps.name = "Kame"
bpy.ops.wm.save_as_mainfile(filepath=SORTIE)
print("COMPOSE", {"ecart_tete_cm": round(float(ecart) * 100, 2), "coupe_z": round(float(coupe), 3),
                  "triangles": sum(len(f.vertices) - 2 for f in corps.data.polygons)})
