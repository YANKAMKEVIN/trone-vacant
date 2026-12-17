"""Proportions du dessin animé (DA_KAME) sur le corps MPFB réaliste : tête, mains et pieds grossis
autour de leur articulation, os compris, avec un fondu par les poids de peau (cou et poignets sans
cassure). Appelé par kame_enfant.py une fois le rig posé et les clés de forme figées.

Réglages « stylisation » de kame_enfant.json : {partie: [os_pivot, [préfixes d'os], [sx, sy, sz]]}.
"""
import bpy
from mathutils import Vector
from mathutils.kdtree import KDTree


def _poids(corps, prefixes):
    """Part de chaque sommet portée par les os nommés (0 à 1) ; sommets sans os : celle du plus proche."""
    idx = {g.index for g in corps.vertex_groups if any(g.name.startswith(p) for p in prefixes)}
    mix = {g.index for g in corps.vertex_groups if g.name.startswith("mixamorig")}
    w, sans = [], []
    for v in corps.data.vertices:
        tot = sum(e.weight for e in v.groups if e.group in mix)
        part = sum(e.weight for e in v.groups if e.group in idx)
        if tot <= 1e-6:
            sans.append(v.index); w.append(0.0)
        else:
            w.append(part / tot)
    if sans:
        arbre = KDTree(len(corps.data.vertices) - len(sans))
        s = set(sans)
        for v in corps.data.vertices:
            if v.index not in s:
                arbre.insert(v.co, v.index)
        arbre.balance()
        for i in sans:
            w[i] = w[arbre.find(corps.data.vertices[i].co)[1]]
    return w


def appliquer(corps, rig, reglages):
    """Grossit chaque partie de [reglages] ; rend {partie: nombre de sommets touchés}."""
    faits = {}
    for partie, (pivot_os, prefixes, echelle) in reglages.items():
        cotes = ("Left", "Right") if "{c}" in pivot_os else ("",)
        for c in cotes:
            pivot_nom = pivot_os.replace("{c}", c)
            pref = [p.replace("{c}", c) for p in prefixes]
            pivot = rig.data.bones[pivot_nom].head_local.copy()
            s = Vector(echelle)
            w = _poids(corps, pref)
            n = 0
            for v, k in zip(corps.data.vertices, w):
                if k > 0:
                    d = v.co - pivot
                    v.co = pivot + Vector((d.x * (1 + (s.x - 1) * k), d.y * (1 + (s.y - 1) * k),
                                           d.z * (1 + (s.z - 1) * k)))
                    n += 1
            bpy.context.view_layer.objects.active = rig
            bpy.ops.object.mode_set(mode='EDIT')
            for b in rig.data.edit_bones:
                if any(b.name.startswith(p) for p in pref):
                    for attr in ("head", "tail"):
                        d = getattr(b, attr) - pivot
                        setattr(b, attr, pivot + Vector((d.x * s.x, d.y * s.y, d.z * s.z)))
            bpy.ops.object.mode_set(mode='OBJECT')
            faits[partie + c] = n
    corps.data.update()
    return faits
