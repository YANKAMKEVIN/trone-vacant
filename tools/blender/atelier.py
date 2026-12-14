"""Atelier commun des pièces de décor modelées dans Blender (sans fenêtre, sans génération).

Formes : blocs aux arêtes adoucies, profils tournés (jarres, calebasses), barres le long d'une
courbe, tissus qui tombent. Matières : couleurs calculées (grain du bois, argile, tissage) par
zone. [finir] joint les parties, déplie les UV, cuit la couleur et l'occlusion dans une seule
image et exporte un GLB (au plus deux surfaces : la peinte et, au besoin, les flammes).

Repère Blender : z vers le haut, la face de la pièce vers -y (dans le jeu : +z).
"""
import math

import bmesh
import bpy
import numpy as np
from mathutils import Vector

_materials: dict = {}


def vider():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    _materials.clear()
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"


def _rgb(hexa):
    """Couleur « #rrggbb » (sRGB) en composantes linéaires."""
    values = [int(hexa[i:i + 2], 16) / 255.0 for i in (0, 2, 4)]
    return tuple(v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in values) + (1.0,)


def matiere(nom, clair, sombre, grain=(8.0, 8.0, 8.0), detail=4.0):
    """Matière à deux tons mêlés par un bruit étiré (`grain` = fréquence par axe)."""
    if nom in _materials:
        return _materials[nom]
    material = bpy.data.materials.new(nom)
    material.use_nodes = True
    nodes, links = material.node_tree.nodes, material.node_tree.links
    coord = nodes.new("ShaderNodeTexCoord")
    mapping = nodes.new("ShaderNodeMapping")
    mapping.inputs["Scale"].default_value = grain
    noise = nodes.new("ShaderNodeTexNoise")
    noise.inputs["Scale"].default_value = 1.0
    noise.inputs["Detail"].default_value = detail
    ramp = nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].position = 0.35
    ramp.color_ramp.elements[0].color = _rgb(sombre)
    ramp.color_ramp.elements[1].position = 0.68
    ramp.color_ramp.elements[1].color = _rgb(clair)
    links.new(coord.outputs["Object"], mapping.inputs["Vector"])
    links.new(mapping.outputs["Vector"], noise.inputs["Vector"])
    links.new(noise.outputs["Fac"], ramp.inputs["Fac"])
    links.new(ramp.outputs["Color"], nodes["Principled BSDF"].inputs["Base Color"])
    nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.85
    _materials[nom] = material
    return material


def lueur(nom, couleur, force=4.0):
    """Matière lumineuse (flamme, fond de fenêtre), gardée à part à l'export."""
    if nom in _materials:
        return _materials[nom]
    material = bpy.data.materials.new(nom)
    material.use_nodes = True
    bsdf = material.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = _rgb(couleur)
    bsdf.inputs["Emission Color"].default_value = _rgb(couleur)
    bsdf.inputs["Emission Strength"].default_value = force
    material["lueur"] = True
    _materials[nom] = material
    return material


def objet(nom, verts, faces, material, lisse=False):
    mesh = bpy.data.meshes.new(nom)
    mesh.from_pydata([tuple(v) for v in verts], [], faces)
    mesh.update()
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    for polygon in mesh.polygons:
        polygon.use_smooth = lisse
    mesh.materials.append(material)
    obj = bpy.data.objects.new(nom, mesh)
    bpy.context.collection.objects.link(obj)
    return obj


def bloc(taille, centre, material, arete=0.02, rot=(0.0, 0.0, 0.0)):
    """Boîte aux arêtes adoucies (`taille` x, y, z)."""
    sx, sy, sz = (s / 2.0 for s in taille)
    verts = [(x, y, z) for z in (-sz, sz) for y in (-sy, sy) for x in (-sx, sx)]
    faces = [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)]
    obj = objet("bloc", verts, faces, material)
    if arete > 0.0:
        bm = bmesh.new()
        bm.from_mesh(obj.data)
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=min(arete, min(taille) * 0.45),
                        segments=1, affect="EDGES", profile=0.5)
        bm.to_mesh(obj.data)
        bm.free()
    obj.location = centre
    obj.rotation_euler = rot
    return obj


def tourne(profil, centre, material, cotes=14):
    """Solide de révolution : `profil` = [(rayon, hauteur)], du pied au col."""
    verts, faces = [], []
    for r, z in profil:
        for i in range(cotes):
            a = 2.0 * math.pi * i / cotes
            verts.append((r * math.cos(a), r * math.sin(a), z))
    for j in range(len(profil) - 1):
        for i in range(cotes):
            a, b = j * cotes + i, j * cotes + (i + 1) % cotes
            faces.append((a, b, b + cotes, a + cotes))
    faces.append(tuple(reversed(range(cotes))))
    top = (len(profil) - 1) * cotes
    faces.append(tuple(top + i for i in range(cotes)))
    obj = objet("tourne", verts, faces, material, lisse=True)
    obj.location = centre
    return obj


def barre(points, rayons, material, cotes=6, lisse=True):
    """Barre le long de `points` ; `rayons` : un nombre ou un par point."""
    points = [Vector(p) for p in points]
    if not isinstance(rayons, (list, tuple)):
        rayons = [rayons] * len(points)
    verts, faces = [], []
    for j, p in enumerate(points):
        tangent = (points[min(j + 1, len(points) - 1)] - points[max(j - 1, 0)]).normalized()
        side = tangent.orthogonal().normalized() if j == 0 else side - tangent * side.dot(tangent)
        side.normalize()
        up = tangent.cross(side)
        for i in range(cotes):
            a = 2.0 * math.pi * i / cotes + math.pi / cotes
            verts.append(p + (side * math.cos(a) + up * math.sin(a)) * rayons[j])
    for j in range(len(points) - 1):
        for i in range(cotes):
            a, b = j * cotes + i, j * cotes + (i + 1) % cotes
            faces.append((a, b, b + cotes, a + cotes))
    faces.append(tuple(reversed(range(cotes))))
    top = (len(points) - 1) * cotes
    faces.append(tuple(top + i for i in range(cotes)))
    return objet("barre", verts, faces, material, lisse)


def drap(largeur, chute, centre, material, plis=4, ampleur=0.035):
    """Tissu qui pend depuis son bord haut (`centre` = milieu de ce bord), face vers -y."""
    nx, nz = 14, 6
    verts, faces = [], []
    for j in range(nz + 1):
        t = j / nz
        for i in range(nx + 1):
            u = i / nx
            wave = math.sin(u * plis * math.pi * 2.0) * ampleur * (0.3 + t)
            hem = math.sin(u * math.pi) * 0.04 * t
            verts.append(((u - 0.5) * largeur, wave, -t * chute - hem))
    for j in range(nz):
        for i in range(nx):
            a = j * (nx + 1) + i
            faces.append((a, a + 1, a + nx + 2, a + nx + 1))
    obj = objet("drap", verts, faces, material, lisse=True)
    obj.location = centre
    return obj


def _join():
    bpy.ops.object.select_all(action="DESELECT")
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    for obj in meshes:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = meshes[0]
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    bpy.ops.object.join()
    return bpy.context.view_layer.objects.active


def _bake(obj, kind, image, samples):
    for material in obj.data.materials:
        nodes = material.node_tree.nodes
        node = nodes.get("cuisson") or nodes.new("ShaderNodeTexImage")
        node.name = "cuisson"
        node.image = image
        nodes.active = node
    bpy.context.scene.cycles.samples = samples
    bake = bpy.context.scene.render.bake
    bake.use_selected_to_active = False
    bake.margin = 4
    if kind == "DIFFUSE":
        bake.use_pass_direct = False
        bake.use_pass_indirect = False
        bake.use_pass_color = True
    bpy.ops.object.bake(type=kind)
    arr = np.empty(len(image.pixels), dtype=np.float32)
    image.pixels.foreach_get(arr)
    return arr.reshape(image.size[1], image.size[0], 4)


def finir(nom, chemin, taille=512, occlusion=0.65):
    """Joint, déplie, cuit la couleur × l'occlusion, exporte. Rend le nombre de triangles."""
    obj = _join()
    obj.name = nom
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.004)
    bpy.ops.object.mode_set(mode="OBJECT")
    color_img = bpy.data.images.new(nom + "_couleur", taille, taille)
    color = _bake(obj, "DIFFUSE", color_img, 1)
    ao_img = bpy.data.images.new(nom + "_ao", taille, taille)
    ao = _bake(obj, "AO", ao_img, 24)
    shade = (1.0 - occlusion) + occlusion * ao[..., :3]
    color[..., :3] = np.clip(color[..., :3] * shade, 0.0, 1.0)
    color[..., 3] = 1.0
    final = bpy.data.images.new(nom, taille, taille)
    final.pixels.foreach_set(color.astype(np.float32).ravel())
    final.pack()
    painted = bpy.data.materials.new(nom + "_peint")
    painted.use_nodes = True
    nodes, links = painted.node_tree.nodes, painted.node_tree.links
    tex = nodes.new("ShaderNodeTexImage")
    tex.image = final
    links.new(tex.outputs["Color"], nodes["Principled BSDF"].inputs["Base Color"])
    nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.88
    mesh = obj.data
    olds = list(mesh.materials)
    glows = [m for m in olds if m.get("lueur")]
    slots = [painted] + glows
    remap = [1 + glows.index(m) if m.get("lueur") else 0 for m in olds]
    indices = [remap[p.material_index] for p in mesh.polygons]
    mesh.materials.clear()
    for material in slots:
        mesh.materials.append(material)
    for polygon, index in zip(mesh.polygons, indices):
        polygon.material_index = index
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.export_scene.gltf(filepath=chemin, export_format="GLB", use_selection=True,
                              export_image_format="JPEG", export_jpeg_quality=88)
    triangles = sum(len(p.vertices) - 2 for p in mesh.polygons)
    print("PIECE", nom, triangles, "triangles", [round(d, 2) for d in obj.dimensions])
    return triangles
