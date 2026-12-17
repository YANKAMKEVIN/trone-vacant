"""Outils de forme pour habiller un corps : anneaux d'enveloppe, lofts, copies décalées, poids.

Tout se mesure sur le maillage du corps au repos (coordonnées monde, Blender : Z haut, -Y devant).
"""
import math
import bmesh
import bpy
from mathutils import Vector
from mathutils.kdtree import KDTree


def dominant(corps, v):
    """Nom du groupe de sommets le plus lourd du sommet v (ou None)."""
    meilleur, nom = 0.0, None
    for e in v.groups:
        n = corps.vertex_groups[e.group].name
        if n.startswith("mixamorig") and e.weight > meilleur:
            meilleur, nom = e.weight, n
    return nom


def points_os(corps, noms, filtre=None):
    """Points monde des sommets dont l'os dominant est dans noms (et qui passent filtre)."""
    m = corps.matrix_world
    out = []
    for v in corps.data.vertices:
        if dominant(corps, v) in noms:
            p = m @ v.co
            if filtre is None or filtre(p):
                out.append(p)
    return out


def base_plan(axe):
    axe = axe.normalized()
    ref = Vector((0, 0, 1)) if abs(axe.z) < 0.9 else Vector((0, -1, 0))
    e1 = ref.cross(axe).normalized()
    return e1, axe.cross(e1).normalized()


def anneau(points, centre, axe, epaisseur, n=48, marge=0.0, lisse=2, mini=0.0):
    """Anneau de n points : enveloppe des points dans la tranche ±epaisseur autour du plan
    (centre, axe), poussée de marge. Les secteurs vides sont interpolés."""
    e1, e2 = base_plan(axe)
    r = [None] * n
    for p in points:
        d = p - centre
        h = d.dot(axe)
        if abs(h) > epaisseur:
            continue
        x, y = d.dot(e1), d.dot(e2)
        a = (math.atan2(y, x) % math.tau) / math.tau * n
        i = int(a) % n
        rad = math.hypot(x, y)
        if r[i] is None or rad > r[i]:
            r[i] = rad
    connus = [i for i in range(n) if r[i] is not None]
    if not connus:
        r = [mini] * n
    else:
        for i in range(n):
            if r[i] is None:
                g = max((j for j in connus if j < i), default=connus[-1] - n)
                d_ = min((j for j in connus if j > i), default=connus[0] + n)
                t = (i - g) / (d_ - g)
                r[i] = r[g % n] * (1 - t) + r[d_ % n] * t
    for _ in range(lisse):
        r = [max(r[i], (r[i - 1] + r[i] + r[(i + 1) % n]) / 3) for i in range(n)]
    out = []
    for i in range(n):
        a = i / n * math.tau
        rr = max(r[i], mini) + marge
        out.append(centre + e1 * math.cos(a) * rr + e2 * math.sin(a) * rr)
    return out


def loft(nom, anneaux, fermer_bas=False, fermer_haut=False, uv=True):
    """Objet maille reliant des anneaux de même taille (quads), UV u autour, v le long."""
    bm = bmesh.new()
    n = len(anneaux[0])
    rangs = [[bm.verts.new(p) for p in a] for a in anneaux]
    faces = []
    for k in range(len(rangs) - 1):
        for i in range(n):
            j = (i + 1) % n
            faces.append((k, i, bm.faces.new((rangs[k][i], rangs[k][j], rangs[k + 1][j], rangs[k + 1][i]))))
    if fermer_bas:
        bm.faces.new(list(reversed(rangs[0])))
    if fermer_haut:
        bm.faces.new(rangs[-1])
    if uv:
        couche = bm.loops.layers.uv.new("UVMap")
        for k, i, f in faces:
            for l in f.loops:
                kk = 0 if l.vert in rangs[k] else 1
                ii = rangs[k + kk].index(l.vert)
                if ii == 0 and i == n - 1:
                    ii = n
                l[couche].uv = (ii / n, (k + kk) / (len(rangs) - 1))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    me = bpy.data.meshes.new(nom)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(nom, me)
    bpy.context.scene.collection.objects.link(o)
    return o


def copie_decalee(corps, nom, garder, decalage):
    """Copie des faces du corps dont tous les sommets passent garder(v_index, point) ; poussée
    le long des normales. Garde UV et groupes de sommets du corps."""
    o = corps.copy()
    o.data = corps.data.copy()
    o.name = nom
    o.modifiers.clear()
    o.data.materials.clear()
    bpy.context.scene.collection.objects.link(o)
    bm = bmesh.new()
    bm.from_mesh(o.data)
    m = corps.matrix_world
    jeter = [v for v in bm.verts if not garder(v.index, m @ v.co)]
    bmesh.ops.delete(bm, geom=jeter, context='VERTS')
    for v in bm.verts:
        v.co = v.co + v.normal * decalage
    bm.to_mesh(o.data)
    bm.free()
    return o


def epaissir(o, ep):
    mod = o.modifiers.new("ep", 'SOLIDIFY')
    mod.thickness = ep
    mod.offset = 1.0
    mod.use_even_offset = True
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.modifier_apply(modifier=mod.name)


def copier_poids(corps, cible, k=6, rigide=None):
    """Poids de la cible pris sur les k sommets du corps les plus proches (inverse distance).
    rigide : nom d'os qui reçoit tout le poids (bijoux)."""
    for g in list(cible.vertex_groups):
        cible.vertex_groups.remove(g)
    noms = [g.name for g in corps.vertex_groups if g.name.startswith("mixamorig")]
    groupes = {nm: cible.vertex_groups.new(name=nm) for nm in noms}
    if rigide:
        groupes[rigide].add([v.index for v in cible.data.vertices], 1.0, 'REPLACE')
        return
    arbre = KDTree(len(corps.data.vertices))
    for v in corps.data.vertices:
        arbre.insert(corps.matrix_world @ v.co, v.index)
    arbre.balance()
    idx = {g.index: g.name for g in corps.vertex_groups}
    for v in cible.data.vertices:
        acc = {}
        for (_, i, d) in arbre.find_n(cible.matrix_world @ v.co, k):
            w = 1.0 / max(d, 1e-4)
            for e in corps.data.vertices[i].groups:
                nm = idx[e.group]
                if nm in groupes:
                    acc[nm] = acc.get(nm, 0.0) + w * e.weight
        s = sum(acc.values()) or 1.0
        for nm, w in acc.items():
            if w / s > 0.01:
                groupes[nm].add([v.index], w / s, 'REPLACE')


def lier(o, rig, mat=None):
    o.parent = rig
    mod = o.modifiers.new("Armature", 'ARMATURE')
    mod.object = rig
    if mat is not None:
        o.data.materials.clear()
        o.data.materials.append(mat)
    for p in o.data.polygons:
        p.use_smooth = True
