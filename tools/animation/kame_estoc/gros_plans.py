"""Gros plans de contrôle d'un geste : chaque main, les pieds, le pagne, à des instants donnés.

blender -b --factory-startup -noaudio -P gros_plans.py -- <geste> <dossier> <t1> [t2 ...]
"""
import sys
from pathlib import Path

import bpy
from mathutils import Vector

ICI = Path(__file__).resolve().parent
sys.path.insert(0, str(ICI.parent / "kame_lance"))
sys.path.insert(0, str(ICI))
import atelier  # noqa: E402
import rendu  # noqa: E402

P = "mixamorig:"
CADRES = {  # sujet : (os ou None, échelle orthographique, décalage)
    "main_D": ("RightHand", 0.20, Vector((0, 0, 0))),
    "main_G": ("LeftHand", 0.20, Vector((0, 0, 0))),
    "pieds": (None, 0.75, Vector((0, 0, 0.08))),
    "pagne": ("Hips", 0.55, Vector((0, 0, -0.14))),
}


def centre(arm, os_nom, decalage):
    if os_nom is None:
        pts = [arm.matrix_world @ arm.pose.bones[P + c + "Foot"].head for c in ("Left", "Right")]
        c = (pts[0] + pts[1]) / 2
        c.z = 0
        return c + decalage
    pb = arm.pose.bones[P + os_nom]
    m = arm.matrix_world @ pb.matrix
    if os_nom.endswith("Hand"):
        return m @ Vector((0, 0.06, 0.01))
    return m.translation + decalage


def principal(nom, sortie, instants):
    arm, corps = atelier.ouvrir()
    sc = bpy.context.scene
    rendu.preparer_scene(sc, 480, 480)
    atelier.preparer_geste(arm, nom, atelier.gestes()[nom])
    for t in instants:
        sc.frame_set(round(t * 60))
        for sujet, (os_nom, echelle, dec) in CADRES.items():
            c = centre(arm, os_nom, dec)
            for vue in rendu.VUES:
                rendu.image(sc, vue, sortie / f"{sujet}_{t:.2f}_{vue}.png", echelle=echelle, cible=c)


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    principal(a[0], Path(a[1]), [float(x) for x in a[2:]])
