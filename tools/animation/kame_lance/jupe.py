"""Correction des poids du pagne de Kamé (cause des plis anguleux quand les jambes se plient).

Diagnostic : les panneaux du pagne (îlots de maillage séparés, entre la ceinture et l'ourlet)
sont peints presque entièrement sur une seule cuisse (356 sommets du pagne à plus de 0,95 sur
LeftUpLeg ou RightUpLeg). Quand une cuisse se lève, son panneau la suit comme une plaque rigide,
s'écarte de l'autre et montre ses faces internes : c'est l'angle vu en fente.

Correction : dans ces îlots seulement, le haut est cousu au bassin (Hips) et la part des cuisses
monte en douceur vers l'ourlet, partagée entre les deux cuisses selon le côté du sommet. Le
maillage, les UV, la topologie et le squelette ne changent pas ; seuls les poids changent.
"""
import bmesh
from mathutils import Vector
from mathutils.geometry import intersect_point_line

P = "mixamorig:"
HAUT = 0.66      # bas de la ceinture : au-dessus, rien ne change (m, Blender, au repos)
BAS = 0.34       # ourlet le plus bas du pagne
JAMBE_OURLET = 0.62  # part des cuisses à l'ourlet (le reste au bassin)
LARGEUR_COTE = 0.07  # demi-largeur du fondu gauche/droite autour de l'axe des hanches
CORPS = ("Hips", "LeftUpLeg", "RightUpLeg")
PEAU = 0.07  # distance médiane à l'axe d'une jambe sous laquelle un îlot est la cuisse nue


def _iles(me):
    bm = bmesh.new()
    bm.from_mesh(me)
    bm.verts.ensure_lookup_table()
    vu, iles = set(), []
    for v in bm.verts:
        if v.index in vu:
            continue
        pile, ile = [v], []
        vu.add(v.index)
        while pile:
            a = pile.pop()
            ile.append(a.index)
            for e in a.link_edges:
                b = e.other_vert(a)
                if b.index not in vu:
                    vu.add(b.index)
                    pile.append(b)
        iles.append(ile)
    bm.free()
    return iles


def _dominant(corps, v):
    ws = [(g.weight, corps.vertex_groups[g.group].name) for g in v.groups]
    return max(ws)[1].removeprefix(P) if ws else None


def _axes_jambes(arm):
    res = []
    for cote in ("Left", "Right"):
        for os_ in ("UpLeg", "Leg"):
            b = arm.data.bones[P + cote + os_]
            res.append((arm.matrix_world @ b.head_local, arm.matrix_world @ b.tail_local))
    return res


def _distance_jambe(p, axes):
    meilleur = 9.0
    for a, b in axes:
        _, t = intersect_point_line(p, a, b)
        t = min(1.0, max(0.0, t))
        meilleur = min(meilleur, (p - a.lerp(b, t)).length)
    return meilleur


def iles_pagne(arm, corps):
    """Îlots du pagne : entre ourlet et ceinture, dominés par le bassin ou les cuisses. Les îlots
    de peau (cuisses nues, collés à l'axe d'une jambe) gardent leurs poids : ils doivent suivre
    la jambe, et les repeindre ouvrirait une couture avec le genou."""
    me = corps.data
    axes = _axes_jambes(arm)
    res = []
    for ile in _iles(me):
        zs = [me.vertices[k].co.z for k in ile]
        if max(zs) < 0.45 or min(zs) < BAS - 0.04 or max(zs) > HAUT + 0.06:
            continue
        doms = [_dominant(corps, me.vertices[k]) for k in ile]
        if sum(d in CORPS for d in doms) / len(doms) < 0.8:
            continue
        if not any(d in ("LeftUpLeg", "RightUpLeg") for d in doms):
            continue
        ds = sorted(_distance_jambe(corps.matrix_world @ me.vertices[k].co, axes) for k in ile)
        if ds[len(ds) // 2] < PEAU:
            continue
        res.append(ile)
    return res


def _lisse(t):
    t = min(1.0, max(0.0, t))
    return t * t * (3 - 2 * t)


def poids_cibles(z, x, x_axe):
    """{os: poids} pour un sommet du pagne à la hauteur z, côté x (gauche du personnage = +x)."""
    jambe = JAMBE_OURLET * _lisse((HAUT - z) / (HAUT - BAS))
    gauche = _lisse((x - x_axe + LARGEUR_COTE) / (2 * LARGEUR_COTE))
    return {"Hips": 1.0 - jambe, "LeftUpLeg": jambe * gauche, "RightUpLeg": jambe * (1 - gauche)}


def corriger(arm, corps):
    """Repeint les îlots du pagne. Renvoie (nombre de sommets, îlots, mesures avant/après)."""
    x_axe = (arm.matrix_world @ arm.data.bones[P + "Hips"].head_local).x
    groupes = {n: corps.vertex_groups.get(P + n) or corps.vertex_groups.new(name=P + n)
               for n in CORPS}
    me = corps.data
    iles = iles_pagne(arm, corps)
    durs_avant = durs_apres = total = 0
    for ile in iles:
        for k in ile:
            v = me.vertices[k]
            total += 1
            if v.groups and max(g.weight for g in v.groups) > 0.95 and \
                    _dominant(corps, v) in ("LeftUpLeg", "RightUpLeg"):
                durs_avant += 1
            for g in list(v.groups):
                corps.vertex_groups[g.group].remove([k])
            co = corps.matrix_world @ v.co
            for n, w in poids_cibles(co.z, co.x, x_axe).items():
                if w > 1e-4:
                    groupes[n].add([k], w, "REPLACE")
            if max(g.weight for g in v.groups) > 0.95 and _dominant(corps, v) != "Hips":
                durs_apres += 1
    return {"sommets": total, "iles": len(iles), "cuisse_seule_avant": durs_avant,
            "cuisse_seule_apres": durs_apres}


def centre(arm):
    return arm.matrix_world @ arm.data.bones[P + "Hips"].head_local + Vector((0, 0, -0.12))
