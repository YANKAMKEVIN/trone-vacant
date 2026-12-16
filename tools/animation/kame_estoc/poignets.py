"""Cherche, pour chaque pose de phase de l'estoc, le roulis des mains autour du manche et la
direction des coudes qui gardent les poignets dans une plage naturelle, puis les écrit dans
estoc.json (lance.roulis, main_g.roulis, coude_D, coude_G).

blender -b --factory-startup -noaudio -P poignets.py
Coût : main dans le corps, dépassement de la flexion (±45°) et de l'inclinaison (±28°) du poignet, coude qui rentre
dans le buste, petite préférence pour un roulis faible et un coude proche de la phase voisine.
"""
import copy
import itertools
import json
import sys
from pathlib import Path

import bpy
from mathutils import Vector

ICI = Path(__file__).resolve().parent
sys.path.insert(0, str(ICI.parent / "kame_lance"))
import atelier  # noqa: E402
import controle  # noqa: E402
import corps as intrus  # noqa: E402
import poses  # noqa: E402
import rig  # noqa: E402

SPEC = ICI / "estoc.json"
ROULIS = range(-165, 181, 30)
POLES = {"D": [(x, y, z) for x in (-0.5, -0.3, -0.1) for y in (0.45, 0.15, -0.15)
               for z in (0.45, 0.75, 1.0)],
         "G": [(x, y, z) for x in (0.5, 0.3, 0.1) for y in (0.3, 0.0, -0.3)
               for z in (0.45, 0.75, 1.0)]}


def depasse(v, lim):
    return max(0.0, abs(v) - lim) ** 2


def cout(arm, cote, corps):
    m = controle.mesures(arm)
    dedans = intrus.intrusions(arm, corps)
    m["dans_corps"] = dedans["main_" + cote]
    c = depasse(m["poignet_flexion_" + cote], 45) + depasse(m["poignet_deviation_" + cote], 28)
    nom = "Right" if cote == "D" else "Left"
    coude = arm.matrix_world @ arm.pose.bones[f"mixamorig:{nom}ForeArm"].head
    cou = arm.matrix_world @ arm.pose.bones["mixamorig:Spine2"].head
    lateral = abs(coude.x - cou.x)
    c += 4000 * max(0.0, 0.11 - lateral) ** 2 * 100
    c += 50 * m["ecart_main_" + cote]
    c += 2e5 * max(0.0, 0.01 - dedans["main_" + cote]) ** 2  # main dans le corps
    return c, m


def essayer(arm, cle):
    for o in bpy.data.objects:
        if o.animation_data:
            o.animation_data.action = None
    poses.appliquer(arm, cle, 0)
    bpy.context.view_layer.update()


def principal():
    spec = json.loads(SPEC.read_text())
    arm, corps = atelier.ouvrir()
    rig.regler_prise(spec["prise"])
    garde = spec["poses"]["garde"]
    essayer(arm, copy.deepcopy({**garde, "doigts": "repos"}))
    rig.regler_poles(arm)
    # un pôle de coude par main pour tout le geste (pas de bascule du coude entre deux phases),
    # roulis et glissement de la main gauche choisis phase par phase
    for cote in ("D", "G"):
        meilleur = None
        for p in POLES[cote]:
            total, choix = 0.0, {}
            for nom, pose in spec["poses"].items():
                cle = copy.deepcopy(garde)
                cle.update(copy.deepcopy(pose))
                cle["doigts"] = "repos"
                cle["coude_" + cote] = list(p)
                d0 = pose.get("main_g", {}).get("d", garde["main_g"]["d"])
                ds = [d0] if cote == "D" else [round(max(0.15, d0 + k), 3) for k in (-0.06, 0, 0.04)]
                best = None
                for r, d in itertools.product(ROULIS, ds):
                    cle["main_g"]["d"] = d
                    (cle["lance"] if cote == "D" else cle["main_g"])["roulis"] = r
                    essayer(arm, cle)
                    c, m = cout(arm, cote, corps)
                    c += 0.02 * r * r / 100 + 300 * (d - d0) ** 2
                    if best is None or c < best[0]:
                        best = (c, r, d, m)
                total += best[0]
                choix[nom] = best
            if meilleur is None or total < meilleur[0]:
                meilleur = (total, p, choix)
        total, p, choix = meilleur
        for nom, (c, r, d, m) in choix.items():
            pose = spec["poses"][nom]
            pose["coude_" + cote] = list(p)
            if cote == "D":
                pose.setdefault("lance", {})["roulis"] = r
            else:
                pose.setdefault("main_g", {}).update({"roulis": r, "d": d})
            print(f"POIGNET {nom} {cote} roulis={r} coude={p} cout={c:.1f} "
                  f"flexion={m['poignet_flexion_' + cote]:.0f} "
                  f"inclinaison={m['poignet_deviation_' + cote]:.0f} d={d} "
                  f"extension={m['extension_bras_' + cote]:.2f} marge_corps={m['dans_corps']:.3f}")
    SPEC.write_text(json.dumps(spec, ensure_ascii=False, indent=1) + "\n")


principal()
