"""Intrusions dans le corps : mains et manche de la lance contre le buste, le bassin et le pagne.

Le maillage du modèle n'est pas étanche (pagne en plusieurs couches) : on ne se fie pas aux
normales. On relève au repos le profil du tronc (rayon maximal des sommets hors bras, par
tranche de 2 cm et par secteur de 15° autour de l'axe), puis on ramène chaque point posé dans le
repère de repos de l'os du tronc à sa hauteur. Marge positive = hors du corps, négative = dedans.
"""
import math

import bpy
from mathutils import Vector

P = "mixamorig:"
BRAS = ("Shoulder", "Arm", "ForeArm", "Hand", "Head", "Neck")
TRANCHE, SECTEUR = 0.02, 15
OS_TRONC = ((0.72, "Hips"), (0.84, "Spine"), (0.94, "Spine1"), (9.0, "Spine2"))
_profil = {}


def profil(corps):
    if corps.name in _profil:
        return _profil[corps.name]
    me = corps.data
    noms = {g.index: g.name for g in corps.vertex_groups}
    pts = []
    for v in me.vertices:
        if not v.groups:
            continue
        g = max(v.groups, key=lambda g: g.weight)
        if any(b in noms[g.group] for b in BRAS) or "Leg" in noms[g.group] and v.co.z < 0.45:
            continue
        pts.append(corps.matrix_world @ v.co)
    centres, rayons = {}, {}
    for p in pts:
        k = int(p.z // TRANCHE)
        centres.setdefault(k, []).append(p)
    for k, liste in centres.items():
        c = sum((q for q in liste), Vector()) / len(liste)
        centres[k] = Vector((c.x, c.y, 0))
        for q in liste:
            a = int(math.degrees(math.atan2(q.y - c.y, q.x - c.x)) % 360 // SECTEUR)
            rayons[(k, a)] = max(rayons.get((k, a), 0.0), math.hypot(q.x - c.x, q.y - c.y))
    _profil[corps.name] = (centres, rayons)
    return centres, rayons


def marge(arm, corps, p):
    """Distance radiale de p à la surface du tronc (négative = dedans), via l'os du tronc."""
    centres, rayons = profil(corps)
    # point ramené au repos par l'os du tronc le plus proche en hauteur (essai sur chaque os)
    meilleur = 9.0
    for _, nom in OS_TRONC:
        pb = arm.pose.bones[P + nom]
        repos = arm.matrix_world @ pb.bone.matrix_local
        pose = arm.matrix_world @ pb.matrix
        q = repos @ pose.inverted() @ p
        z_max = next(z for z, n in OS_TRONC if n == nom)
        z_min = dict(zip([n for _, n in OS_TRONC], [0.3, 0.72, 0.84, 0.94]))[nom]
        if not z_min <= q.z < z_max:
            continue
        k = int(q.z // TRANCHE)
        if k not in centres:
            continue
        c = centres[k]
        a = int(math.degrees(math.atan2(q.y - c.y, q.x - c.x)) % 360 // SECTEUR)
        r = rayons.get((k, a))
        if r is None:
            continue
        meilleur = min(meilleur, math.hypot(q.x - c.x, q.y - c.y) - r)
    return meilleur


def intrusions(arm, corps):
    res = {}
    for cote, nom in (("D", "Right"), ("G", "Left")):
        m = arm.matrix_world @ arm.pose.bones[f"{P}{nom}Hand"].matrix
        pts = [m @ Vector((x, y, 0)) for x in (-0.02, 0.02) for y in (0.02, 0.06, 0.09)]
        res["main_" + cote] = min(marge(arm, corps, p) for p in pts)
    lm = bpy.data.objects["lance_maille"].matrix_world
    import lance
    pc = lance.points_cles()
    ys = [pc["talon"] + i * (pc["pointe"] - pc["talon"]) / 40 for i in range(41)]
    res["manche"] = min(marge(arm, corps, lm @ Vector((0, y, 0))) for y in ys)
    return res
