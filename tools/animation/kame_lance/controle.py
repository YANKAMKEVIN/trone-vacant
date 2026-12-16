"""Contrôles chiffrés d'une pose : mains sur le manche, coudes et genoux non verrouillés,
pieds porteurs immobiles, lame au contact."""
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
        for chaine, a, b in (("bras", "Arm", "ForeArm"), ("jambe", "UpLeg", "Leg")):
            l1 = pb[os_(nom + a)].bone.length
            l2 = pb[os_(nom + b)].bone.length
            d = ((mw @ pb[os_(nom + a)].head) - (mw @ pb[os_(nom + b)].tail)).length
            res[f"extension_{chaine}_{cote}"] = d / (l1 + l2)
    ctrl = ob["lance_ctrl"].matrix_world
    import lance
    p = lance.points_cles()
    s = lance.echelle()
    res["pointe"] = tuple(round(v, 3) for v in ctrl @ Vector((0, p["pointe"] * s, 0)))
    res["fer_milieu"] = tuple(round(v, 3) for v in ctrl @ Vector((0, (p["fer"] + p["lame"] / 2) * s, 0)))
    for cote in ("D", "G"):
        bone = pb[os_(("Right" if cote == "D" else "Left") + "ToeBase")]
        res["orteil_" + cote] = tuple(round(v, 3) for v in mw @ bone.head)
    return res


def resume(arm):
    m = mesures(arm)
    return " ".join(f"{k}={v:.3f}" if isinstance(v, float) else f"{k}={v}" for k, v in m.items())
