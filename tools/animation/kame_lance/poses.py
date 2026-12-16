"""Pose les contrôleurs du rig à partir des clés de gestes.json et les enregistre en clés.

Repères (monde Blender, Kamé regarde -Y) : « tourne » + = vers sa gauche (+Z), « penche » + = vers
l'avant, « incline » + = vers sa gauche. Angles en degrés, distances en mètres.
"""
import math

import bpy
from mathutils import Euler, Matrix, Vector

from rig import os_

FPS = 60
BUSTE = (("Spine", 0.3), ("Spine1", 0.35), ("Spine2", 0.35))
DOIGTS = {  # courbure de prise [D] : (os, X, Y, Z) en degrés, repère local de l'os
    "Index1": (38, 0, 0), "Index2": (55, 0, 0), "Index3": (40, 0, 0),
    "Thumb1": (10, 0, 0), "Thumb2": (18, 0, 0), "Thumb3": (15, 0, 0),
}


def rot_monde(d):
    r = lambda k: math.radians(d.get(k, 0.0))
    return (Matrix.Rotation(r("tourne"), 4, "Z") @ Matrix.Rotation(r("penche"), 4, "X")
            @ Matrix.Rotation(r("incline"), 4, "Y"))


def _autour(m_rot, centre):
    return Matrix.Translation(centre) @ m_rot @ Matrix.Translation(-centre)


def _poser_os(arm, nom, delta_monde=None, centre_libre=None, loc=None):
    """Pose un os : hérité du parent posé, puis rotation monde autour de sa tête."""
    pb = arm.pose.bones[nom]
    b = pb.bone
    if b.parent:
        par = arm.pose.bones[b.parent.name]
        herite = par.matrix @ b.parent.matrix_local.inverted() @ b.matrix_local
    else:
        herite = b.matrix_local.copy()
    tete = herite.translation.copy()
    m = herite
    if delta_monde is not None:
        m = _autour(delta_monde, tete) @ m
    if loc is not None:
        m = Matrix.Translation(Vector(loc)) @ m
    pb.matrix = m
    bpy.context.view_layer.update()
    return pb


def _cle_os(pb, f, loc=False):
    if loc:
        pb.keyframe_insert("location", frame=f)
    pb.keyframe_insert("rotation_euler", frame=f)


def matrice_lance(d):
    r = math.radians
    return (Matrix.Translation(Vector(d["pos"])) @ Matrix.Rotation(r(d.get("lacet", 0)), 4, "Z")
            @ Matrix.Rotation(r(-d.get("tangage", 0)), 4, "X") @ Matrix.Rotation(math.pi, 4, "Z")
            @ Matrix.Rotation(r(d.get("roulis", 0)), 4, "Y"))


def appliquer(arm, cle, f):
    ob = bpy.data.objects
    # lance et main gauche
    ctrl = ob["lance_ctrl"]
    m = matrice_lance(cle["lance"])
    precedent = ctrl.rotation_euler.copy() if f > 0 else None
    ctrl.location = m.translation
    # Euler compatible avec la clé précédente : pas de tour parasite entre deux clés
    ctrl.rotation_euler = m.to_euler("XYZ", precedent) if precedent else m.to_euler("XYZ")
    ctrl.keyframe_insert("location", frame=f)
    ctrl.keyframe_insert("rotation_euler", frame=f)
    glis = ob["glissiere_G"]
    mg = cle.get("main_g", {})
    glis.location = (0, mg.get("d", 0.3), 0)
    glis.rotation_euler = (0, math.radians(mg.get("roulis", 0)), 0)
    glis.keyframe_insert("location", frame=f)
    glis.keyframe_insert("rotation_euler", frame=f)
    # pieds
    for cote in ("D", "G"):
        p = cle["pied_" + cote]
        sol = ob["sol_" + cote]
        sol.location = (p["pos"][0], p["pos"][1], p.get("haut", 0.0))
        sol.rotation_euler = (0, 0, math.radians(p.get("lacet", 0)))
        sol.keyframe_insert("location", frame=f)
        sol.keyframe_insert("rotation_euler", frame=f)
        pied = ob["pied_" + cote]
        pied.rotation_euler = (math.radians(p.get("talon", 0)), 0, 0)
        pied.keyframe_insert("rotation_euler", frame=f)
    # bassin, buste, tête
    bas = cle["bassin"]
    hips = _poser_os(arm, os_("Hips"), rot_monde(bas), loc=bas.get("loc", (0, 0, 0)))
    _cle_os(hips, f, loc=True)
    buste = cle.get("buste", {})
    for nom, part in BUSTE:
        d = {k: v * part for k, v in buste.items()}
        _cle_os(_poser_os(arm, os_(nom), rot_monde(d)), f)
    for cote, nom, s in (("D", "Right", 1), ("G", "Left", -1)):
        e = cle.get("epaule_" + cote, {})
        rr = (Matrix.Rotation(math.radians(s * e.get("avance", 0)), 4, "Z")
              @ Matrix.Rotation(math.radians(s * e.get("monte", 0)), 4, "Y"))
        _cle_os(_poser_os(arm, os_(nom + "Shoulder"), rr), f)
    _regard(arm, cle.get("regard", {}), f)
    courbe = cle.get("doigts", "courbes") == "courbes"
    for cote in ("Right", "Left"):
        for nom, (x, y, z) in DOIGTS.items():
            x, y, z = (x, y, z) if courbe else (0, 0, 0)
            pb = arm.pose.bones[os_(cote + "Hand" + nom)]
            pb.rotation_euler = Euler((math.radians(x), math.radians(y), math.radians(z)))
            _cle_os(pb, f)
    # pôles des coudes : repère du bassin posé
    mh = arm.matrix_world @ arm.pose.bones[os_("Hips")].matrix
    rest_h = arm.data.bones[os_("Hips")].matrix_local
    repere = mh @ rest_h.inverted()
    for cote, defaut in (("D", (-0.35, 0.30, 0.50)), ("G", (0.30, 0.05, 0.40))):
        pole = ob["pole_coude_" + cote]
        pole.location = repere @ Vector(cle.get("coude_" + cote, defaut))
        pole.keyframe_insert("location", frame=f)
    bpy.context.view_layer.update()


def _regard(arm, d, f):
    """Cou et tête ramènent le regard vers l'avant (-Y), plus une intention éventuelle."""
    cou = _poser_os(arm, os_("Neck"))
    voulu = rot_monde({"tourne": d.get("tourne", 0), "penche": d.get("penche", 0)})
    rest = arm.data.bones[os_("Head")].matrix_local
    herite = (cou.matrix @ cou.bone.matrix_local.inverted() @ rest).to_quaternion()
    cible = (voulu @ rest).to_quaternion()
    delta = cible @ herite.inverted()
    demi = Matrix.Identity(4).to_quaternion().slerp(delta, 0.5).to_matrix().to_4x4()
    _cle_os(_poser_os(arm, os_("Neck"), demi), f)
    tete = _poser_os(arm, os_("Head"))
    herite = tete.matrix.to_quaternion()
    reste = (cible @ herite.inverted()).to_matrix().to_4x4()
    _cle_os(_poser_os(arm, os_("Head"), reste), f)


def poser_geste(arm, geste):
    """Pose toutes les clés d'un geste ; renvoie la dernière image."""
    for cle in geste["cles"]:
        appliquer(arm, cle, cle["t"] * FPS)
    for o in [arm] + [o for o in bpy.data.objects if o.animation_data]:
        ad = o.animation_data
        if ad and ad.action:
            _interpolation(ad.action, geste.get("interpolation", "BEZIER"))
    return geste["duree"] * FPS


def _interpolation(action, mode):
    for fc in _fcurves(action):
        for k in fc.keyframe_points:
            k.interpolation = mode
            k.handle_left_type = k.handle_right_type = "AUTO_CLAMPED"


def _fcurves(action):
    if hasattr(action, "fcurves") and len(getattr(action, "fcurves", [])):
        return list(action.fcurves)
    res = []
    for layer in getattr(action, "layers", []):
        for strip in layer.strips:
            for bag in strip.channelbags:
                res.extend(bag.fcurves)
    return res
