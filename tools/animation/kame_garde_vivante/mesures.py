"""Mesures par image sur le rig de travail (Blender) : bassin, sternum, épaules, pointe,
paumes contre l'axe du manche, poignets, coudes et genoux, semelles réelles, intrusions."""
import math

import bpy
from mathutils import Vector

import controle
import corps as corps_mod
import lance
import rig

P = "mixamorig:"
_etat = {}


def preparer(arm, corps):
    """Semelles : sommets du maillage actif à moins de 12 mm du sol au repos, par pied."""
    noms = {g.index: g.name for g in corps.vertex_groups}
    semelles = {"G": [], "D": []}
    mains = {"G": [], "D": []}
    for v in corps.data.vertices:
        p = corps.matrix_world @ v.co
        if not v.groups:
            continue
        g = noms[max(v.groups, key=lambda g: g.weight).group]
        if "Hand" in g:
            mains["G" if "Left" in g else "D"].append(v.index)
        if p.z > 0.012:
            continue
        if "Foot" in g or "Toe" in g:
            semelles["G" if "Left" in g else "D"].append(v.index)
    _etat["semelles"] = semelles
    _etat["mains"] = mains


def sternum(arm):
    """Repère du sternum : milieu de Spine2, 7 cm en avant (-Y du torse au repos)."""
    pb = arm.pose.bones[P + "Spine2"]
    m = arm.matrix_world @ pb.matrix
    avant = pb.bone.matrix_local.to_3x3().inverted() @ Vector((0, -0.07, 0))
    return m @ (Vector((0, pb.bone.length * 0.5, 0)) + avant)


def _flexion(arm, haut, bas):
    """Angle intérieur et normale du plan de pliage d'un membre (coude ou genou)."""
    a = arm.matrix_world @ arm.pose.bones[P + haut].head
    b = arm.matrix_world @ arm.pose.bones[P + bas].head
    c = arm.matrix_world @ arm.pose.bones[P + bas].tail
    u, v = (a - b).normalized(), (c - b).normalized()
    return math.degrees(u.angle(v)), u.cross(v).normalized()


def peau(corps):
    """Sommets déformés (maillage évalué) des semelles et des mains."""
    dg = bpy.context.evaluated_depsgraph_get()
    ev = corps.evaluated_get(dg)
    me = ev.to_mesh()
    res = {cle: {c: [corps.matrix_world @ me.vertices[i].co for i in idx]
                 for c, idx in _etat[cle].items()} for cle in ("semelles", "mains")}
    ev.to_mesh_clear()
    return res


def penetration(points, origine, axe, rayon, y0, y1):
    """Enfoncement maximal (m) des sommets d'une main dans le cylindre du manche, et nombre de
    sommets à plus de 1 mm dedans. Positif = la hampe traverse la chair."""
    pire, n = -1.0, 0
    for p in points:
        q = p - origine
        le_long = q.dot(axe)
        if not y0 <= le_long <= y1:
            continue
        e = rayon - (q - axe * le_long).length
        pire = max(pire, e)
        n += e > 0.001
    return pire, n


def image(arm, corps, clip):
    pb = arm.pose.bones
    mw = arm.matrix_world
    maille = bpy.data.objects["lance_maille"].matrix_world
    origine = maille.translation
    axe = (maille.to_3x3() @ Vector((0, 1, 0))).normalized()
    pc = lance.points_cles()
    r = {"bassin": tuple(mw @ pb[P + "Hips"].head), "sternum": tuple(sternum(arm)),
         "tete": tuple(mw @ pb[P + "Head"].tail),
         "pointe": tuple(maille @ Vector((0, pc["pointe"], 0))), "axe": tuple(axe)}
    centre = rig.PRISES[clip["prise"]]["centre"]
    for cote, nom, s in (("D", "Right", 1), ("G", "Left", -1)):
        main = mw @ pb[P + nom + "Hand"].matrix
        paume = main @ Vector((s * centre[0], centre[1], centre[2]))
        q = paume - origine
        r["paume_axe_" + cote] = (q - axe * q.dot(axe)).length
        r["paume_le_long_" + cote] = q.dot(axe)
        ep = arm.convert_space(pose_bone=pb[P + nom + "Shoulder"], matrix=pb[P + nom + "Shoulder"].matrix,
                               from_space="POSE", to_space="LOCAL")
        r["epaule_locale_" + cote] = tuple(ep.to_quaternion())
        r["epaule_monde_" + cote] = tuple((mw @ pb[P + nom + "Shoulder"].matrix).to_quaternion())
        r["coude_" + cote] = _flexion(arm, nom + "Arm", nom + "ForeArm")
        r["genou_" + cote] = _flexion(arm, nom + "UpLeg", nom + "Leg")
    r["coude_D"], r["coude_G"] = [(a, tuple(n)) for a, n in (r["coude_D"], r["coude_G"])]
    r["genou_D"], r["genou_G"] = [(a, tuple(n)) for a, n in (r["genou_D"], r["genou_G"])]
    c = controle.mesures(arm)
    for k in ("poignet_flexion_D", "poignet_flexion_G", "poignet_deviation_D",
              "poignet_deviation_G", "ecart_main_D", "ecart_main_G"):
        r[k] = c[k]
    r["intrusions"] = corps_mod.intrusions(arm, corps)
    sk = peau(corps)
    r["semelles"] = {c: [tuple(p) for p in pts] for c, pts in sk["semelles"].items()}
    ech = maille.to_3x3().col[1].length
    for cote in ("D", "G"):
        e, n = penetration(sk["mains"][cote], origine, axe, pc["rayon"] * ech,
                           pc["talon"] * ech, pc["fer"] * ech)
        r["enfoncement_" + cote] = e
        r["sommets_dedans_" + cote] = n
    return r


def ecart_poses(ref, images):
    """Écarts os par os (position m, angle deg) entre la référence et la première/dernière image."""
    res = {}
    for nom_im, im in (("premiere", images[0]), ("derniere", images[-1])):
        dp = da = 0.0
        pire = None
        for os_nom, (loc, q) in ref.items():
            l2, q2 = im[os_nom]
            dp = max(dp, math.dist(loc, l2))
            dot = min(1.0, abs(sum(a * b for a, b in zip(q, q2))) / math.sqrt(sum(a * a for a in q) * sum(b * b for b in q2)))
            if math.degrees(2 * math.acos(dot)) > da:
                da, pire = math.degrees(2 * math.acos(dot)), os_nom
        res[nom_im] = {"position_m": dp, "angle_deg": da, "os_pire": pire}
    return res
