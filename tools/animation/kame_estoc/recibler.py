"""Recible une animation Mixamo (FBX, autre squelette mixamorig) sur Kamé, dans Blender.

Méthode : rotations globales. Pour chaque os commun, la rotation de la source relative à sa
pose de référence est appliquée à l'os de Kamé mis dans la même pose de référence (« pose T
commune » : chaque os de Kamé tourné pour pointer comme l'os source au repos). Ainsi la pose A
de Kamé et la pose T de la source ne se confondent pas. Le bassin est mis à l'échelle de la
hauteur des hanches.
"""
import bpy
from mathutils import Matrix, Quaternion, Vector

P = "mixamorig:"


def importer_fbx(chemin):
    avant = set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=str(chemin), automatic_bone_orientation=False)
    src = next(o for o in bpy.data.objects if o not in avant and o.type == "ARMATURE")
    act = src.animation_data.action
    return src, act


def _dir(arm, b, pose=True):
    if pose:
        pb = arm.pose.bones[b]
        m = arm.matrix_world @ pb.matrix
        t = arm.matrix_world @ pb.tail
    else:
        bb = arm.data.bones[b]
        m = arm.matrix_world @ bb.matrix_local
        t = arm.matrix_world @ bb.tail_local
    return (t - m.translation).normalized(), m.to_quaternion()


def communs(src, cible):
    noms = [b.name for b in cible.data.bones if b.name in src.data.bones]
    return noms  # ordre hiérarchique de la cible


def references(src, cible, noms):
    """Rotation globale de référence de chaque os cible : pose de repos tournée pour pointer
    comme l'os source au repos (rotation minimale)."""
    ref = {}
    for n in noms:
        ds, _ = _dir(src, n, pose=False)
        dt, qt = _dir(cible, n, pose=False)
        ref[n] = dt.rotation_difference(ds) @ qt
    return ref


def echantillonner(src, act, cible, noms, ref, images):
    """Pour chaque image source : {os: quaternion global cible}, position du bassin."""
    sc = bpy.context.scene
    src.animation_data.action = act
    repos_src = {n: (src.matrix_world @ src.data.bones[n].matrix_local).to_quaternion()
                 for n in noms}
    h_src = (src.matrix_world @ src.data.bones[P + "Hips"].head_local)
    h_cib = (cible.matrix_world @ cible.data.bones[P + "Hips"].head_local)
    echelle = h_cib.z / h_src.z
    res = []
    for f in images:
        sc.frame_set(f)
        pose = {}
        for n in noms:
            q = (src.matrix_world @ src.pose.bones[n].matrix).to_quaternion()
            d = q @ repos_src[n].inverted()
            pose[n] = d @ ref[n]
        hips = src.matrix_world @ src.pose.bones[P + "Hips"].head
        dep = Vector((hips.x - h_src.x, hips.y - h_src.y, hips.z - h_src.z)) * echelle
        res.append((pose, dep))
    return res


def appliquer(cible, noms, pose, dep):
    """Pose la cible : rotations globales dans l'ordre hiérarchique, bassin déplacé."""
    mw = cible.matrix_world
    for n in noms:
        pb = cible.pose.bones[n]
        b = pb.bone
        if b.parent:
            par = cible.pose.bones[b.parent.name]
            tete = (par.matrix @ b.parent.matrix_local.inverted() @ b.matrix_local).translation
        else:
            tete = b.matrix_local.translation + (mw.inverted().to_3x3() @ dep)
        rot = (mw.inverted().to_quaternion() @ pose[n]).to_matrix().to_4x4()
        pb.matrix = Matrix.Translation(tete) @ rot
        bpy.context.view_layer.update()
