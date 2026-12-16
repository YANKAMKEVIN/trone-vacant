"""Cuisson : pose le rig de travail image par image et relève la pose locale de chaque os.

blender -b --factory-startup -noaudio -P cuisson.py -- <dossier_sortie>
Écrit <sortie>/cuisson.json (poses locales, 60 images/s), <sortie>/kame_lance_travail.blend
(rig de travail, lance de référence, actions de contrôle et actions cuites) et
<sortie>/controles.json (mesures de chaque image).
"""
import json
import sys
from pathlib import Path

import bpy

sys.path.insert(0, str(Path(__file__).resolve().parent))
import atelier  # noqa: E402
import controle  # noqa: E402
import poses  # noqa: E402


def cuire(arm, fin):
    sc = bpy.context.scene
    images, mesures = [], []
    # L'IK part de la pose courante : l'image 0 est évaluée une seconde fois après l'image finale
    # (même garde), pour que la première et la dernière image partent du même état.
    for f in list(range(0, round(fin) + 1)) + [0]:
        sc.frame_set(f)
        pose = {}
        for pb in arm.pose.bones:
            m = arm.convert_space(pose_bone=pb, matrix=pb.matrix, from_space="POSE",
                                  to_space="LOCAL")
            loc, rot, _ = m.decompose()
            pose[pb.name] = [list(loc), list(rot)]
        images.append(pose)
        mesures.append(controle.mesures(arm))
    images[0], mesures[0] = images.pop(), mesures.pop()
    return images, mesures


def action_cuite(arm, nom, images):
    """Action de pose cuite (quaternions, translation du bassin seule, aucune échelle)."""
    act = bpy.data.actions.new(nom)
    act.use_fake_user = True
    slot = act.slots.new(id_type="OBJECT", name=arm.name)
    bande = act.layers.new("cuisson").strips.new(type="KEYFRAME")
    sac = bande.channelbag(slot, ensure=True)
    courbes = {}
    precedent = {}
    for f, pose in enumerate(images):
        for os_nom, (loc, q) in pose.items():
            p = precedent.get(os_nom)
            if p and sum(a * b for a, b in zip(p, q)) < 0:
                q = [-v for v in q]
            precedent[os_nom] = q
            chemin = f'pose.bones["{os_nom}"]'
            canaux = [("rotation_quaternion", q)]
            if os_nom.endswith("Hips"):
                canaux.append(("location", loc))
            for prop, valeurs in canaux:
                for i, v in enumerate(valeurs):
                    cle = (f"{chemin}.{prop}", i)
                    fc = courbes.get(cle)
                    if fc is None:
                        fc = courbes[cle] = sac.fcurves.new(cle[0], index=i)
                        fc.group = sac.groups.get(os_nom) or sac.groups.new(os_nom)
                    k = fc.keyframe_points.insert(f, v, options={"FAST"})
                    k.interpolation = "LINEAR"
    return act, slot


def principal(sortie):
    sortie.mkdir(parents=True, exist_ok=True)
    arm, corps = atelier.ouvrir()
    tout, controles = {}, {}
    cuites = []
    for nom, geste in atelier.gestes().items():
        fin = atelier.preparer_geste(arm, nom, geste)
        images, mesures = cuire(arm, fin)
        tout[nom] = {"fps": poses.FPS, "duree": geste["duree"], "contact": geste["contact"],
                     "technique": geste["technique"], "images": images}
        controles[nom] = mesures
        cuites.append((nom, images))
    (sortie / "cuisson.json").write_text(json.dumps(tout))
    (sortie / "controles.json").write_text(json.dumps(controles))
    # .blend : actions cuites gardées à côté des actions de contrôle
    if arm.animation_data:
        arm.animation_data.action = None
    for nom, images in cuites:
        action_cuite(arm, nom, images)
    bpy.ops.wm.save_as_mainfile(filepath=str(sortie / "kame_lance_travail.blend"),
                                compress=True)


if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    principal(Path(args[0] if args else "build/kame_lance"))
