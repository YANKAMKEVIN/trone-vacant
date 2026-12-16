"""Rig de travail de Kamé : lance-contrôleur, mains par IK sur le manche, pieds par IK au sol.

Tout est contraint ici puis cuit sur les os (cuisson.py). Les contrôleurs sont des empties :
  lance_ctrl        origine = point du manche serré par la main droite, +Y vers la pointe
    lance_maille    la maille du jeu (échelle 1,35 / 1,70)
    cible_main_D    pose monde que doit prendre l'os RightHand
    glissiere_G     position (Y) et rotation autour du manche de la main gauche
      cible_main_G
  sol_D / sol_G     pied posé (boule du pied au sol), lacet ; enfant pied_* : lever du talon
  pole_coude_* / pole_genou_*   orientation des coudes et genoux
"""
import json
import math
from pathlib import Path

import bpy
from mathutils import Matrix, Vector

import lance

P = "mixamorig:"


def os_(nom):
    return P + nom


def prise(cote, mode="creux"):
    """Pose du manche dans l'espace de l'os de la main (sans échelle), d'après prises.json.

    cote = "D" ou "G" (miroir en X). +Y du manche = vers la pointe ; X du manche = direction des
    doigts (Y de la main) rendue perpendiculaire au manche.
    """
    p = PRISES[mode]
    s = 1 if cote == "D" else -1
    centre = Vector((s * p["centre"][0], p["centre"][1], p["centre"][2]))
    ys = Vector((s * p["pointe"][0], p["pointe"][1], p["pointe"][2])).normalized()
    doigts = Vector((0, 1, 0))
    xs = (doigts - ys * doigts.dot(ys)).normalized()
    zs = xs.cross(ys)
    rot = Matrix((xs, ys, zs)).transposed().to_4x4()
    return Matrix.Translation(centre) @ rot


PRISES = {k: v for k, v in json.loads((Path(__file__).parent / "prises.json").read_text()).items()
          if not k.startswith("_")}


def maille_dans_main(mode):
    """Pose de la maille de lance (échelle comprise) dans le repère de l'os RightHand : c'est
    l'attache à donner au jeu (BoneAttachment3D)."""
    return (prise("D", mode) @ Matrix.Translation((0, PRISES[mode].get("recul", 0.0), 0))
            @ Matrix.Scale(lance.echelle(), 4))


def regler_prise(mode):
    """Change la prise des deux mains (cibles enfants du manche) pour le geste suivant."""
    bpy.data.objects["lance_maille"].matrix_basis = (
        Matrix.Translation((0, PRISES[mode].get("recul", 0.0), 0)) @ Matrix.Scale(lance.echelle(), 4))
    bpy.data.objects["cible_main_D"].matrix_basis = prise("D", mode).inverted()
    bpy.data.objects["cible_main_G"].matrix_basis = prise("G", mode).inverted()


def _empty(nom, parent=None, forme="PLAIN_AXES", taille=0.05):
    ob = bpy.data.objects.get(nom) or bpy.data.objects.new(nom, None)
    if ob.name not in bpy.context.scene.collection.objects:
        bpy.context.scene.collection.objects.link(ob)
    ob.empty_display_type = forme
    ob.empty_display_size = taille
    ob.parent = parent
    ob.matrix_parent_inverse = Matrix.Identity(4)
    ob.rotation_mode = "XYZ"
    return ob


def construire(arm):
    sc = bpy.context.scene
    ctrl = _empty("lance_ctrl", forme="ARROWS", taille=0.15)
    maille = lance.construire("lance_maille")
    sc.collection.objects.link(maille)
    maille.parent = ctrl
    maille.matrix_basis = Matrix.Scale(lance.echelle(), 4)
    main_d = _empty("cible_main_D", ctrl)
    main_d.matrix_basis = prise("D").inverted()
    glis = _empty("glissiere_G", ctrl, "CIRCLE", 0.04)
    main_g = _empty("cible_main_G", glis)
    main_g.matrix_basis = prise("G").inverted()

    pb = arm.pose.bones
    for cote, nom in (("D", "Right"), ("G", "Left")):
        cible = main_d if cote == "D" else main_g
        pole = _empty(f"pole_coude_{cote}", forme="SPHERE", taille=0.03)
        ik = pb[os_(nom + "ForeArm")].constraints.new("IK")
        ik.name = "IK_bras"
        ik.target = cible
        ik.pole_target = pole
        ik.chain_count = 2
        ik.use_tail = True
        cr = pb[os_(nom + "Hand")].constraints.new("COPY_ROTATION")
        cr.name = "rot_main"
        cr.target = cible
        # pieds : sol (lacet, position) → pied (talon) → cheville
        rest_pied = arm.matrix_world @ arm.data.bones[os_(nom + "Foot")].matrix_local
        rest_orteil = arm.matrix_world @ arm.data.bones[os_(nom + "ToeBase")].matrix_local
        boule = rest_orteil.translation.copy()
        boule.z = 0.0
        sol = _empty(f"sol_{cote}", forme="SINGLE_ARROW", taille=0.12)
        sol.location = boule
        pied = _empty(f"pied_{cote}", sol, "CUBE", 0.02)
        cheville = _empty(f"cible_cheville_{cote}", pied)
        cheville.matrix_basis = Matrix.Translation(-boule) @ rest_pied
        orteil = _empty(f"cible_orteil_{cote}", sol)
        orteil.matrix_basis = Matrix.Translation(-boule) @ rest_orteil
        pg = _empty(f"pole_genou_{cote}", sol, "SPHERE", 0.03)
        pg.location = (0.10 if cote == "D" else -0.10, -0.6, 0.30)
        ik = pb[os_(nom + "Leg")].constraints.new("IK")
        ik.name = "IK_jambe"
        ik.target = cheville
        ik.pole_target = pg
        ik.chain_count = 2
        ik.use_tail = True
        cr = pb[os_(nom + "Foot")].constraints.new("COPY_ROTATION")
        cr.target = cheville
        cr = pb[os_(nom + "ToeBase")].constraints.new("COPY_ROTATION")
        cr.target = orteil
    for b in pb:
        b.rotation_mode = "XYZ"
    return ctrl


def regler_poles(arm):
    """Choisit l'angle de pôle qui met chaque coude et genou du côté de son pôle."""
    pb = arm.pose.bones
    for cote, nom in (("D", "Right"), ("G", "Left")):
        for chaine, milieu in (("IK_bras", "ForeArm"), ("IK_jambe", "Leg")):
            c = pb[os_(nom + milieu)].constraints[chaine]
            meilleur = None
            for deg in range(-180, 180, 15):
                c.pole_angle = math.radians(deg)
                bpy.context.view_layer.update()
                coude = arm.matrix_world @ pb[os_(nom + milieu)].head
                d = (coude - c.pole_target.matrix_world.translation).length
                if meilleur is None or d < meilleur[0]:
                    meilleur = (d, deg)
            c.pole_angle = math.radians(meilleur[1])
