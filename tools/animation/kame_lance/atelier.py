"""Atelier commun : scène neuve, Kamé importé, rig de travail, gestes chargés."""
import copy
import json
import sys
from pathlib import Path

import bpy

ICI = Path(__file__).resolve().parent
sys.path.insert(0, str(ICI))

import jupe  # noqa: E402
import modele  # noqa: E402
import poses  # noqa: E402
import rig  # noqa: E402

DEPOT = ICI.parents[2]


def gestes():
    data = json.loads((ICI / "gestes.json").read_text())
    garde = data["garde"]
    res = {}
    for nom, g in data["gestes"].items():
        g = copy.deepcopy(g)
        g.setdefault("prise", "creux")
        cles = []
        for c in g["cles"]:
            complete = copy.deepcopy(garde)
            complete.update({k: v for k, v in c.items()})
            complete["doigts"] = rig.PRISES[g["prise"]]["doigts"]
            cles.append(complete)
        g["cles"] = cles
        res[nom] = g
    return res


def ouvrir():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.render.fps = poses.FPS
    arm, corps, objs = modele.importer()
    for o in objs:
        if o.type == "MESH" and o is not corps:
            o.hide_render = True
            o.hide_viewport = True
    if arm.animation_data:
        arm.animation_data.action = None
    for pb in arm.pose.bones:
        pb.matrix_basis.identity()
    jupe.corriger(arm, corps)
    rig.construire(arm)
    return arm, corps


def preparer_geste(arm, nom, geste):
    """Efface les clés précédentes, pose celles du geste et règle la plage de la scène."""
    for o in bpy.data.objects:
        if o.animation_data:
            o.animation_data.action = None
    rig.regler_prise(geste["prise"])
    poses.appliquer(arm, geste["cles"][0], 0)
    rig.regler_poles(arm)
    for o in bpy.data.objects:
        if o.animation_data:
            o.animation_data.action = None
    fin = poses.poser_geste(arm, geste)
    for o in bpy.data.objects:
        ad = o.animation_data
        if ad and ad.action:
            ad.action.name = f"ctrl_{nom}_{o.name}"
            ad.action.use_fake_user = True
    sc = bpy.context.scene
    sc.frame_start = 0
    sc.frame_end = round(fin)
    return fin
