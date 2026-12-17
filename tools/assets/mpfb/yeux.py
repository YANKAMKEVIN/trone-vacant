"""Yeux d'un corps MPFB : globes placés sur les assistants « helper-?-eye », texture d'iris générée.

La sphère a son pôle tourné vers l'avant : la coordonnée v de ses UV va de la pupille (v = 1) à
l'arrière du globe, donc l'iris est une simple bande de la texture (exportable en glTF, sans nœud
procédural). Les globes suivent l'os de la tête.
"""
import math
import bpy
import numpy as np
from mathutils import Vector


def centres(corps, groupes=("helper-l-eye", "helper-r-eye")):
    """{groupe: (centre, rayon)} mesurés sur le maillage avant le retrait des assistants."""
    idx = {corps.vertex_groups[g].index: g for g in groupes if g in corps.vertex_groups}
    pts = {g: [] for g in idx.values()}
    for v in corps.data.vertices:
        for el in v.groups:
            if el.group in idx and el.weight > 0.5:
                pts[idx[el.group]].append(corps.matrix_world @ v.co)
    sortie = {}
    for g, p in pts.items():
        c = sum(p, Vector()) / len(p)
        sortie[g] = (c, max((q - c).length for q in p))
    return sortie


def texture_iris(nom, couleur_iris, taille=512, iris=0.16, pupille=0.065):
    """Image où la ligne v (de bas en haut) suit l'angle depuis l'axe du regard."""
    v = np.linspace(0.0, 1.0, taille)[:, None]          # v = 1 : pôle avant
    u = np.linspace(0.0, 1.0, taille)[None, :]
    ang = 1.0 - v                                         # 0 à l'avant, 1 à l'arrière
    blanc = np.array([0.86, 0.84, 0.8])
    ci = np.array(couleur_iris)
    fibres = 0.82 + 0.18 * np.sin(u * math.tau * 37) * np.sin(u * math.tau * 11 + ang * 40)
    t = np.clip(ang / iris, 0, 1)
    iris_c = ci[None, None, :] * (0.55 + 0.6 * t[..., None] ** 1.5) * fibres[..., None]
    img = np.where((ang < iris)[..., None], iris_c, blanc[None, None, :] * np.ones_like(u)[..., None])
    limbe = np.exp(-((ang - iris) / 0.012) ** 2)[..., None]
    img = img * (1 - 0.75 * limbe)
    img = np.where((ang < pupille)[..., None], np.array([0.01, 0.01, 0.012]), img)
    veines = np.clip((ang - 0.35) / 0.65, 0, 1)[..., None] * np.array([0.0, 0.06, 0.07])
    img = np.clip(img - veines, 0, 1)
    rgba = np.concatenate([img, np.ones((taille, taille, 1))], axis=2).astype(np.float32)
    im = bpy.data.images.new(nom, taille, taille)
    im.pixels.foreach_set(rgba.ravel())
    im.pack()
    return im


def poser(corps, rig, couleur_iris=(0.18, 0.09, 0.035), avant=Vector((0, -1, 0)), os_tete="mixamorig:Head",
          iris=0.16, pupille=0.065, echelle=1.0):
    """Crée les deux globes, parentés à l'os de la tête ; rend la liste des objets créés."""
    mesures = centres(corps)
    mat = bpy.data.materials.new("oeil")
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = nt.nodes["Principled BSDF"]
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = texture_iris("oeil_iris", couleur_iris, iris=iris, pupille=pupille)
    nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.08
    bsdf.inputs["Specular IOR Level"].default_value = 0.7
    objets = []
    for g, (c, r) in mesures.items():
        bpy.ops.mesh.primitive_uv_sphere_add(segments=32, ring_count=20, radius=r * 0.98 * echelle, location=c)
        o = bpy.context.active_object
        o.name = "Oeil_" + ("G" if "-l-" in g else "D")
        # pôle +Z de la sphère tourné vers l'avant du visage
        o.rotation_euler = Vector((0, 0, 1)).rotation_difference(avant).to_euler()
        bpy.ops.object.transform_apply(location=False, rotation=True, scale=False)
        bpy.ops.object.shade_smooth()
        o.data.materials.append(mat)
        mw = o.matrix_world.copy()
        o.parent = rig
        o.parent_type = 'BONE'
        o.parent_bone = os_tete
        o.matrix_world = mw
        objets.append(o)
    return objets
