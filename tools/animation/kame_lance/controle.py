"""Contrôles chiffrés d'une pose : mains sur le manche, coudes et genoux non verrouillés,
pieds porteurs immobiles, lame au contact."""
import math

import bpy
from mathutils import Vector

from rig import os_


def mesures(arm):
    ob = bpy.data.objects
    pb = arm.pose.bones
    mw = arm.matrix_world
    res = {}
    for cote, nom in (("D", "Right"), ("G", "Left")):
        cible = ob["cible_main_" + cote].matrix_world
        main = mw @ pb[os_(nom + "Hand")].matrix
        res["ecart_main_" + cote] = (main.translation - cible.translation).length
        res["ecart_rot_main_" + cote] = main.to_quaternion().rotation_difference(
            cible.to_quaternion()).angle
        # poignet : rotation de la main par rapport à l'avant-bras, comparée à celle du modèle au
        # repos (poignet sculpté = neutre), exprimée dans le repère de la main (X = côté paume)
        av_b, main_b = pb[os_(nom + "ForeArm")].bone, pb[os_(nom + "Hand")].bone
        repos = (av_b.matrix_local.inverted() @ main_b.matrix_local).to_quaternion()
        pose = ((mw @ pb[os_(nom + "ForeArm")].matrix).inverted() @ main).to_quaternion()
        h = (repos.inverted() @ pose) @ Vector((0, 1, 0))
        paume = 1 if cote == "D" else -1
        res["poignet_flexion_" + cote] = math.degrees(math.atan2(paume * h.x, h.y))
        res["poignet_deviation_" + cote] = math.degrees(math.atan2(h.z, h.y))
        for chaine, a, b in (("bras", "Arm", "ForeArm"), ("jambe", "UpLeg", "Leg")):
            l1 = pb[os_(nom + a)].bone.length
            l2 = pb[os_(nom + b)].bone.length
            d = ((mw @ pb[os_(nom + a)].head) - (mw @ pb[os_(nom + b)].tail)).length
            res[f"extension_{chaine}_{cote}"] = d / (l1 + l2)
    ctrl = ob["lance_maille"].matrix_world  # repère de la maille, échelle comprise
    import lance
    p = lance.points_cles()
    res["pointe"] = tuple(round(v, 3) for v in ctrl @ Vector((0, p["pointe"], 0)))
    res["fer_milieu"] = tuple(round(v, 3) for v in ctrl @ Vector((0, p["fer"] + p["lame"] / 2, 0)))
    for cote in ("D", "G"):
        bone = pb[os_(("Right" if cote == "D" else "Left") + "ToeBase")]
        res["orteil_" + cote] = tuple(round(v, 3) for v in mw @ bone.head)
    return res


def resume(arm):
    m = mesures(arm)
    return " ".join(f"{k}={v:.3f}" if isinstance(v, float) else f"{k}={v}" for k, v in m.items())
