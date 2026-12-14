"""Rochers sculptés et cuits haut -> bas dans Blender (voir docs/tech/blender.md).

Usage : blender -b -P tools/blender/rocher.py -- <sortie.glb> <graine> [--rapide]
Un bloc de roche à facettes (sphère subdivisée, déplacée par bruit et plans de cassure), cuit en
normale + occlusion sur un maillage léger (~1 500 triangles), albédo de grès calculé depuis l'occlusion.
"""
import sys

import bpy
import bmesh
import numpy as np
from mathutils import noise, Vector


def args():
    rest = sys.argv[sys.argv.index("--") + 1:]
    return rest[0], int(rest[1]), "--rapide" in rest


def sculpt(seed, level):
    mesh = bpy.data.meshes.new("RocherHaut")
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=level, radius=1.0)
    rng = np.random.default_rng(seed)
    planes = [Vector(rng.normal(size=3)).normalized() for _ in range(7)]
    offs = Vector((rng.random() * 40, rng.random() * 40, rng.random() * 40))
    for v in bm.verts:
        p = v.co.copy()
        n = p.normalized()
        r = 1.0
        for pl in planes:  # facettes : coupe la sphère par des plans
            d = n.dot(pl)
            if d > 0.62:
                r = min(r, 0.8 / d)
        r += noise.noise(p * 1.6 + offs) * 0.22 + noise.noise(p * 7.0 + offs) * 0.05
        r += noise.noise(p * 22.0 + offs) * 0.012
        v.co = Vector((n.x * r * 1.15, n.y * r * 0.95, n.z * r * 0.8))
    bm.to_mesh(mesh)
    bm.free()
    for poly in mesh.polygons:
        poly.use_smooth = True
    obj = bpy.data.objects.new("RocherHaut", mesh)
    bpy.context.collection.objects.link(obj)
    return obj


def light(high, ratio):
    low = bpy.data.objects.new("Rocher", high.data.copy())
    bpy.context.collection.objects.link(low)
    bpy.context.view_layer.objects.active = low
    dec = low.modifiers.new("d", "DECIMATE")
    dec.ratio = ratio
    bpy.ops.object.modifier_apply(modifier=dec.name)
    bpy.ops.object.select_all(action="DESELECT")
    low.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=1.15, island_margin=0.02)
    bpy.ops.object.mode_set(mode="OBJECT")
    return low


def bake(low, high, kind, size, name, samples):
    image = bpy.data.images.new(name, size, size)
    mat = bpy.data.materials.new("M_" + name)
    mat.use_nodes = True
    node = mat.node_tree.nodes.new("ShaderNodeTexImage")
    node.image = image
    mat.node_tree.nodes.active = node
    low.data.materials.clear()
    low.data.materials.append(mat)
    sc = bpy.context.scene
    sc.cycles.samples = samples
    sc.render.bake.use_selected_to_active = True
    sc.render.bake.cage_extrusion = 0.25
    sc.render.bake.max_ray_distance = 0.6
    sc.render.bake.margin = 8
    bpy.ops.object.select_all(action="DESELECT")
    high.select_set(True)
    low.select_set(True)
    bpy.context.view_layer.objects.active = low
    bpy.ops.object.bake(type=kind)
    return image


def pixels(img):
    a = np.empty(len(img.pixels), dtype=np.float32)
    img.pixels.foreach_get(a)
    return a.reshape(img.size[1], img.size[0], 4)


def main():
    out, seed, quick = args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.render.engine = "CYCLES"
    bpy.context.scene.cycles.device = "CPU"
    size = 256 if quick else 512
    high = sculpt(seed, 5 if quick else 7)
    low = light(high, 0.03 if quick else 0.025)
    print("légère :", len(low.data.polygons), "triangles")
    normal = bake(low, high, "NORMAL", size, "rocher_normale", 4)
    ao = pixels(bake(low, high, "AO", size, "rocher_ao", 8 if quick else 24))
    rng = np.random.default_rng(seed + 1)
    tone = rng.random((size // 8, size // 8))
    tone = np.kron(tone, np.ones((8, 8)))
    for _ in range(14):  # flou : pas de blocs visibles
        tone = (tone + np.roll(tone, 3, 0) + np.roll(tone, -3, 0) + np.roll(tone, 3, 1) + np.roll(tone, -3, 1)) / 5.0
    tone = (tone - tone.min()) / max(tone.max() - tone.min(), 1e-6)
    base = np.array([0.50, 0.46, 0.40]) * (0.85 + 0.3 * tone[..., None])
    base = base * (0.3 + 0.7 * ao[..., :3])
    col = np.ones((size, size, 4), dtype=np.float32)
    col[..., :3] = np.clip(base, 0, 1)
    albedo = bpy.data.images.new("rocher_albedo", size, size)
    albedo.pixels.foreach_set(col.ravel())
    npx = pixels(normal)
    npx[..., 3] = 1.0
    ncopy = bpy.data.images.new("rocher_normale_png", size, size)
    ncopy.pixels.foreach_set(npx.ravel())
    mat = bpy.data.materials.new("Rocher")
    mat.use_nodes = True
    nodes, links = mat.node_tree.nodes, mat.node_tree.links
    bsdf = nodes["Principled BSDF"]
    bsdf.inputs["Roughness"].default_value = 0.95
    ta = nodes.new("ShaderNodeTexImage")
    ta.image = albedo
    links.new(ta.outputs["Color"], bsdf.inputs["Base Color"])
    tn = nodes.new("ShaderNodeTexImage")
    tn.image = ncopy
    nm = nodes.new("ShaderNodeNormalMap")
    links.new(tn.outputs["Color"], nm.inputs["Color"])
    links.new(nm.outputs["Normal"], bsdf.inputs["Normal"])
    low.data.materials.clear()
    low.data.materials.append(mat)
    bpy.data.objects.remove(high, do_unlink=True)
    # Pose : le bas du rocher touche y = 0, debout (Z haut -> Y haut).
    low.rotation_euler = (1.5707963, 0, 0)
    bpy.ops.object.select_all(action="DESELECT")
    low.select_set(True)
    bpy.context.view_layer.objects.active = low
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=False)
    zmin = min(v.co.y for v in low.data.vertices)
    for v in low.data.vertices:
        v.co.y -= zmin
    bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", use_selection=True,
                              export_image_format="JPEG", export_jpeg_quality=88)
    print("Exporté :", out)


main()
