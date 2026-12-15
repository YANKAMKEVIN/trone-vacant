"""Acacia et touffe d'herbe sèche de la savane, modelées dans Blender (voir docs/tech/blender.md).

Usage : blender -b -P tools/blender/savane.py -- <dossier_sortie>
Écrit acacia_blender.glb (tronc tordu + ombrelle de feuillage, deux matières) et
herbe_seche_blender.glb (touffe de lames courbes, jaune paille). Couleurs unies : pas de texture,
le jeu les teinte et les éclaire seul. Modelé Z haut, pieds à z = 0 : l'export glTF le remet Y haut.
"""
import math
import sys

import bpy
import bmesh
import numpy as np
from mathutils import Vector, noise


def material(name, color, rough=0.95):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = color
    bsdf.inputs["Roughness"].default_value = rough
    return mat


def new_object(name, bm, mats):
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    for m in mats:
        mesh.materials.append(m)
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    return obj


def acacia():
    bark = material("Ecorce", (0.22, 0.15, 0.10, 1))
    leaf = material("Feuillage", (0.30, 0.38, 0.14, 1))
    bm = bmesh.new()
    # Tronc : tube courbe, plus fin vers le haut, qui penche sous le vent.
    steps, sides = 9, 7
    rings = []
    for i in range(steps + 1):
        t = i / steps
        centre = Vector((0.9 * t * t + 0.12 * math.sin(t * 5), 0.15 * math.sin(t * 3.4), 3.6 * t))
        radius = 0.26 * (1.0 - 0.72 * t) + 0.03
        ring = []
        for k in range(sides):
            a = 2 * math.pi * k / sides
            ring.append(bm.verts.new(centre + Vector((math.cos(a) * radius, math.sin(a) * radius, 0))))
        rings.append(ring)
    for i in range(steps):
        for k in range(sides):
            f = bm.faces.new((rings[i][k], rings[i][(k + 1) % sides],
                              rings[i + 1][(k + 1) % sides], rings[i + 1][k]))
            f.material_index = 0
    top = Vector((0.9 + 0.12 * math.sin(5), 0.15 * math.sin(3.4), 3.6))
    # Ombrelle : trois lentilles aplaties et bosselées, posées sur la tête du tronc.
    blobs = [(top + Vector((0.2, 0.0, 0.25)), 2.2), (top + Vector((-1.1, 0.5, -0.1)), 1.4),
             (top + Vector((1.4, -0.4, 0.0)), 1.5)]
    for centre, radius in blobs:
        ico = bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1.0)
        for v in ico["verts"]:
            n = v.co.copy()
            bump = 1.0 + 0.25 * noise.noise(n * 2.2 + centre)
            v.co = centre + Vector((n.x * radius * bump, n.y * radius * bump, n.z * radius * 0.32 * bump))
        for f in bm.faces:
            if all(v in ico["verts"] for v in f.verts):
                f.material_index = 1
    bm.normal_update()
    return new_object("Acacia", bm, [bark, leaf])


def herbe_seche():
    straw = material("Paille", (0.62, 0.48, 0.20, 1), 1.0)
    rng = np.random.default_rng(3)
    bm = bmesh.new()
    for _ in range(46):
        a = rng.random() * 2 * math.pi
        r = rng.random() ** 0.6 * 0.22
        base = Vector((math.cos(a) * r, math.sin(a) * r, 0.0))
        h = 0.55 + rng.random() * 0.5
        lean = Vector((math.cos(a), math.sin(a), 0)) * (0.12 + rng.random() * 0.3)
        width = 0.035
        side = Vector((-math.sin(a), math.cos(a), 0)) * width
        prev = None
        for s in range(4):
            t = s / 3
            c = base + lean * t * t * 2.2 + Vector((0, 0, h * t))
            w = side * (1.0 - t * 0.9)
            pair = (bm.verts.new(c - w), bm.verts.new(c + w))
            if prev:
                bm.faces.new((prev[0], prev[1], pair[1], pair[0]))
            prev = pair
    new = new_object("HerbeSeche", bm, [straw])
    for p in new.data.polygons:
        p.use_smooth = False
    return new


def export(obj, path):
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True)
    print("Exporté :", path, len(obj.data.polygons), "faces")


def main():
    out = sys.argv[sys.argv.index("--") + 1]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    export(acacia(), f"{out}/acacia_blender.glb")
    bpy.ops.wm.read_factory_settings(use_empty=True)
    export(herbe_seche(), f"{out}/herbe_seche_blender.glb")


main()
