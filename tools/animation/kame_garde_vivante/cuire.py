"""Cuisson des gardes vivantes et des transferts de pas sur le rig de travail de Kamé.

blender -b --factory-startup --threads 2 -noaudio -P cuire.py -- <sortie> [clip ...]
Maillage actif du jeu (kame.glb, poids d'origine : PAS de jupe.corriger), contrôleurs du rig
de lance (deux mains en IK sur lance_ctrl, pieds en IK au sol), clés à chaque image, cuisson
os par os. Écrit <sortie>/cuisson.json, <sortie>/mesures.json et <sortie>/kame_gardes_travail.blend.
"""
import json
import sys
from pathlib import Path

import bpy
from mathutils import Vector

ICI = Path(__file__).resolve().parent
sys.path.insert(0, str(ICI.parent / "kame_lance"))
sys.path.insert(0, str(ICI))
import atelier  # noqa: E402
import courbes  # noqa: E402
import mesures as mes  # noqa: E402
import modele  # noqa: E402
import poses  # noqa: E402
import rig  # noqa: E402


def ouvrir():
    """Comme atelier.ouvrir, mais sur le maillage actif sans correction de pagne."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.render.fps = poses.FPS
    arm, corps, objs = modele.importer()
    for o in objs:
        if o.type == "MESH" and o is not corps:
            o.hide_render = o.hide_viewport = True
    if arm.animation_data:
        arm.animation_data.action = None
    for pb in arm.pose.bones:
        pb.matrix_basis.identity()
    rig.construire(arm)
    return arm, corps


def _vider():
    for o in bpy.data.objects:
        if o.animation_data:
            o.animation_data.action = None
    arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    for pb in arm.pose.bones:  # même état de départ du solveur IK pour chaque clip
        pb.matrix_basis.identity()
    bpy.context.view_layer.update()


def reference(arm, source):
    """Image 0 cuite de l'attaque source, exactement comme la cuisson des attaques."""
    _vider()
    geste = atelier.gestes()[source]
    atelier.preparer_geste(arm, source, geste)
    images, _ = bake(arm, 0, None, None)
    _vider()
    return images[0]


def poser_clip(arm, nom, clip, signaux):
    """Clés des contrôleurs à chaque image ; la lance suit le sternum (retard, facteur)."""
    _vider()
    ref = courbes.pose_reference(clip["source"])
    ref["doigts"] = rig.PRISES[clip["prise"]]["doigts"]
    rig.regler_prise(clip["prise"])
    poses.appliquer(arm, ref, 0)
    rig.regler_poles(arm)
    _vider()
    n = round(clip["duree"] * poses.FPS)
    sternum, lances = [], []
    for f in range(n + 1):
        k = courbes.cle(clip, signaux, f / poses.FPS, ref)
        poses.appliquer(arm, k, f)
        sternum.append(mes.sternum(arm))
        lances.append(poses.matrice_lance(k["lance"]).translation.copy())
    suit = clip.get("lance_suit")
    if suit:
        ctrl = bpy.data.objects["lance_ctrl"]
        retard = round(suit["retard"] * poses.FPS)
        for f in range(n + 1):
            g = (f - retard) % n  # périodique : l'image n est l'image 0
            g0 = (-retard) % n  # retardé mais nul à l'image 0 : la référence reste exacte
            d = _sans_trajet(clip, signaux, ref, sternum, g) - _sans_trajet(clip, signaux, ref, sternum, g0)
            ctrl.location = lances[f] + d * suit["facteur"]
            ctrl.keyframe_insert("location", frame=f)
    for o in bpy.data.objects:
        ad = o.animation_data
        if ad and ad.action:
            ad.action.name = f"ctrl_{nom}_{o.name}"
            ad.action.use_fake_user = True
            for fc in poses._fcurves(ad.action):
                for kp in fc.keyframe_points:
                    kp.interpolation = "LINEAR"
    sc = bpy.context.scene
    sc.frame_start, sc.frame_end = 0, n
    return n


def _sans_trajet(clip, signaux, ref, sternum, g):
    """Sternum à l'image g, trajet de démonstration retiré (déjà dans la clé de lance)."""
    if not clip.get("pas"):
        return sternum[g]
    return sternum[g] - Vector((0, courbes.cle(clip, signaux, g / poses.FPS, ref)["_avance_demo"], 0))


def bake(arm, fin, corps, clip):
    """Pose locale de chaque os à chaque image (+ mesures si corps est donné)."""
    sc = bpy.context.scene
    images, mesures = [], []
    # l'IK part de la pose courante : l'image 0 est réévaluée après la dernière (cf. cuisson.py)
    reprises = 4  # l'image 0 est réévaluée jusqu'à stabiliser le solveur IK
    for f in list(range(0, round(fin) + 1)) + [0] * reprises:
        sc.frame_set(f)
        pose = {}
        for pb in arm.pose.bones:
            m = arm.convert_space(pose_bone=pb, matrix=pb.matrix, from_space="POSE",
                                  to_space="LOCAL")
            loc, rot, _ = m.decompose()
            pose[pb.name] = [list(loc), list(rot.normalized())]
        images.append(pose)
        if corps is not None:
            mesures.append(mes.image(arm, corps, clip))
    images[0] = images[-1]
    del images[-reprises:]
    if mesures:
        mesures[0] = mesures[-1]
        del mesures[-reprises:]
    return images, mesures


def principal(sortie, choisis):
    sortie.mkdir(parents=True, exist_ok=True)
    data = courbes.charger()
    clips = {k: v for k, v in data["clips"].items() if not choisis or k in choisis}
    arm, corps = ouvrir()
    mes.preparer(arm, corps)
    refs = {s: reference(arm, s) for s in {c["source"] for c in clips.values()}}
    tout, mesures = {}, {}
    for nom, clip in clips.items():
        fin = poser_clip(arm, nom, clip, data["signaux"])
        images, m = bake(arm, fin, corps, clip)
        avance = [courbes.cle(clip, data["signaux"], f / poses.FPS).get("_avance_demo", 0.0)
                  for f in range(round(fin) + 1)]
        tout[nom] = {"fps": poses.FPS, "duree": clip["duree"], "prise": clip["prise"],
                     "lot": clip["lot"], "source": clip["source"], "images": images,
                     "avance_demo": avance}
        mesures[nom] = {"images": m, "reference": mes.ecart_poses(refs[clip["source"]], images)}
        print("CUIT", nom, len(images))
    (sortie / "cuisson.json").write_text(json.dumps(tout))
    (sortie / "mesures.json").write_text(json.dumps(mesures))
    _vider()
    import cuisson
    for nom, g in tout.items():
        cuisson.action_cuite(arm, nom, g["images"])
    bpy.ops.wm.save_as_mainfile(filepath=str(sortie / "kame_gardes_travail.blend"), compress=True)


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    principal(Path(a[0] if a else "build/kame_garde_vivante"), a[1:])
