"""Falaise des Portes veilleuses, sculptée et cuite dans Blender (sans fenêtre).

Chaîne (docs/tech/blender.md) : maillage haute définition calculé (strates, éboulis, fissures,
niche du portail) -> version légère par décimation -> cuisson Cycles du relief (normale) et de
l'occlusion de la haute vers la légère -> albedo grès teinté par l'occlusion et la mousse ->
export GLB (texture d'albedo et carte de normales embarquées).

Usage : blender -b -P tools/blender/falaise_portes.py -- <sortie.glb> [--rapide]
  --rapide : maillage et textures réduits (essai).
Les dimensions sont en mètres, le pied de la falaise à y = 0, la face tournée vers +z.
"""
import sys

import bpy
import numpy as np

W, H = 14.0, 12.0          # largeur, hauteur (m)
NICHE_X, NICHE_Y = 3.6, 7.4  # demi-largeur et hauteur de la niche du portail (m)
SEED = 7


def args():
    rest = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    return rest[0], "--rapide" in rest


def noise2(shape, cells, rng):
    """Bruit de valeur lissé sur une grille de `shape`, `cells` = (cx, cy) cellules."""
    cy, cx = cells[1], cells[0]
    lattice = rng.random((cy + 2, cx + 2))
    ys = np.linspace(0, cy, shape[0], endpoint=False)
    xs = np.linspace(0, cx, shape[1], endpoint=False)
    iy, ix = ys.astype(int), xs.astype(int)
    fy, fx = ys - iy, xs - ix
    fy, fx = fy * fy * (3 - 2 * fy), fx * fx * (3 - 2 * fx)
    a = lattice[np.ix_(iy, ix)]
    b = lattice[np.ix_(iy, ix + 1)]
    c = lattice[np.ix_(iy + 1, ix)]
    d = lattice[np.ix_(iy + 1, ix + 1)]
    top = a + (b - a) * fx[None, :]
    bottom = c + (d - c) * fx[None, :]
    return top + (bottom - top) * fy[:, None]


def fbm(shape, base_cells, octaves, rng, gain=0.5):
    total = np.zeros(shape)
    amp, norm = 1.0, 0.0
    for o in range(octaves):
        total += amp * noise2(shape, (base_cells[0] * 2 ** o, base_cells[1] * 2 ** o), rng)
        norm += amp
        amp *= gain
    return total / norm


def smoothstep(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3 - 2 * t)


def relief(nx, ny):
    """Profondeur (m, vers +z) de la falaise sur une grille ny x nx."""
    rng = np.random.default_rng(SEED)
    shape = (ny, nx)
    ys = (np.arange(ny) / (ny - 1))[:, None] * H
    xs = (np.arange(nx) / (nx - 1))[None, :] * W - W / 2
    masses = fbm(shape, (4, 3), 4, rng) - 0.5                     # grands contreforts
    grain = fbm(shape, (24, 20), 4, rng) - 0.5                    # rugosité fine
    wobble = fbm(shape, (6, 4), 2, rng) - 0.5
    # Strates : marches horizontales d'environ 0,6 m, irrégulières, adoucies.
    level = ys / 0.62 + wobble * 1.6
    strata = (np.floor(level) + smoothstep(0.0, 0.25, level - np.floor(level))) * 0.11
    # Fissures : lignes sombres le long des arêtes d'un bruit (valeur proche de 0,5).
    crack_field = np.abs(fbm(shape, (9, 6), 3, rng) - 0.5)
    cracks = (1.0 - smoothstep(0.0, 0.025, crack_field)) * 0.16
    depth = masses * 1.5 + strata + grain * 0.22 - cracks - ys * 0.035
    # Corniche débordante en haut, éboulis évasé en bas.
    depth += 0.35 * smoothstep(H - 1.6, H - 0.4, ys)
    depth += 0.45 * (1.0 - smoothstep(0.0, 2.2, ys)) * (0.6 + grain)
    # Niche du portail : le roc recule autour de la porte, sans arête vive.
    niche = (1.0 - smoothstep(NICHE_X - 0.5, NICHE_X + 1.1, np.abs(xs))) * \
            (1.0 - smoothstep(NICHE_Y - 0.6, NICHE_Y + 1.6, ys))
    depth = depth * 0.6
    depth = depth * (1.0 - niche) + (-0.5) * niche
    return depth - depth.min() * 0.0, ys, xs


def build_high(nx, ny):
    depth, ys, xs = relief(nx, ny)
    verts = np.zeros((ny, nx, 3))
    verts[..., 0] = xs
    verts[..., 1] = ys
    verts[..., 2] = depth
    faces = []
    for j in range(ny - 1):
        for i in range(nx - 1):
            a = j * nx + i
            faces.append((a, a + 1, a + nx + 1, a + nx))
    mesh = bpy.data.meshes.new("FalaiseHaute")
    mesh.from_pydata(verts.reshape(-1, 3).tolist(), [], faces)
    mesh.update()
    obj = bpy.data.objects.new("FalaiseHaute", mesh)
    bpy.context.collection.objects.link(obj)
    return obj, depth


def build_low(high, ratio):
    low_mesh = high.data.copy()
    low = bpy.data.objects.new("Falaise", low_mesh)
    bpy.context.collection.objects.link(low)
    bpy.context.view_layer.objects.active = low
    for o in bpy.context.selected_objects:
        o.select_set(False)
    low.select_set(True)
    tri = low.modifiers.new("Triangles", "TRIANGULATE")
    dec = low.modifiers.new("Decimation", "DECIMATE")
    dec.ratio = ratio
    bpy.ops.object.modifier_apply(modifier=tri.name)
    bpy.ops.object.modifier_apply(modifier=dec.name)
    # UV planaires : la falaise est une façade vue de face.
    mesh = low.data
    uv = mesh.uv_layers.new(name="UVMap")
    for loop in mesh.loops:
        v = mesh.vertices[loop.vertex_index].co
        uv.data[loop.index].uv = ((v.x + W / 2) / W, v.y / H)
    return low


def bake(low, high, kind, size, name, samples):
    image = bpy.data.images.new(name, size[0], size[1], float_buffer=False)
    material = bpy.data.materials.new("M_" + name)
    material.use_nodes = True
    node = material.node_tree.nodes.new("ShaderNodeTexImage")
    node.image = image
    material.node_tree.nodes.active = node
    low.data.materials.clear()
    low.data.materials.append(material)
    scene = bpy.context.scene
    scene.cycles.samples = samples
    scene.render.bake.use_selected_to_active = True
    scene.render.bake.cage_extrusion = 0.6
    scene.render.bake.max_ray_distance = 2.0
    scene.render.bake.margin = 6
    bpy.ops.object.select_all(action="DESELECT")
    high.select_set(True)
    low.select_set(True)
    bpy.context.view_layer.objects.active = low
    bpy.ops.object.bake(type=kind)
    return image


def pixels(image):
    arr = np.empty(len(image.pixels), dtype=np.float32)
    image.pixels.foreach_get(arr)
    return arr.reshape(image.size[1], image.size[0], 4)


def albedo(ao, depth_map):
    """Grès chaud, plus sombre dans les creux (occlusion), mousse sur le bas et dans les fissures."""
    h, w = ao.shape[:2]
    rng = np.random.default_rng(SEED + 1)
    tone = fbm((h, w), (10, 8), 4, rng)
    strata = fbm((h, w), (2, 14), 2, rng)
    sand_light = np.array([0.78, 0.64, 0.46])
    sand_dark = np.array([0.52, 0.40, 0.29])
    base = sand_dark + (sand_light - sand_dark) * (0.35 * tone + 0.65 * strata)[..., None]
    ys = np.linspace(1.0, 0.0, h)[:, None]
    moss_mask = np.clip((1.0 - ao[..., 0]) * 2.4, 0, 1) * (0.35 + 0.65 * (1.0 - ys)) * smoothstep(0.35, 0.65, tone)
    moss = np.array([0.30, 0.38, 0.18])
    base = base * (1.0 - moss_mask[..., None] * 0.7) + moss * moss_mask[..., None] * 0.7
    base *= (0.35 + 0.65 * ao[..., :3])
    out = np.ones((h, w, 4), dtype=np.float32)
    out[..., :3] = np.clip(base, 0, 1)
    return out


def main():
    out_path, quick = args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    nx, ny = (260, 220) if quick else (560, 480)
    tex = (512, 448) if quick else (1024, 896)
    high, depth = build_high(nx, ny)
    print("haute :", len(high.data.polygons) * 2, "triangles")
    low = build_low(high, 0.045 if quick else 0.018)
    print("légère :", len(low.data.polygons), "triangles")
    normal = bake(low, high, "NORMAL", tex, "falaise_normale", 4)
    ao_img = bake(low, high, "AO", tex, "falaise_ao", 24 if not quick else 8)
    print("normale moyenne :", pixels(normal)[..., :3].mean(axis=(0, 1)))
    ao = pixels(ao_img)
    color = albedo(ao, depth)
    albedo_img = bpy.data.images.new("falaise_albedo", tex[0], tex[1])
    albedo_img.pixels.foreach_set(color.ravel())
    # Matériau final : albedo + normale, matière rocheuse mate.
    material = bpy.data.materials.new("Falaise")
    material.use_nodes = True
    nodes, links = material.node_tree.nodes, material.node_tree.links
    bsdf = nodes["Principled BSDF"]
    bsdf.inputs["Roughness"].default_value = 0.92
    tex_a = nodes.new("ShaderNodeTexImage")
    tex_a.image = albedo_img
    links.new(tex_a.outputs["Color"], bsdf.inputs["Base Color"])
    tex_n = nodes.new("ShaderNodeTexImage")
    # Copie dans une image neuve : l'image cuite est exportée noire par glTF.
    normal_px = pixels(normal)
    normal_px[..., 3] = 1.0
    normal_copy = bpy.data.images.new("falaise_normale_png", tex[0], tex[1])
    normal_copy.pixels.foreach_set(normal_px.ravel())
    print("copie moyenne :", np.array(normal_copy.pixels[:]).reshape(-1, 4)[:, :3].mean(axis=0))
    tex_n.image = normal_copy
    normal_copy.pack()
    nmap = nodes.new("ShaderNodeNormalMap")
    links.new(tex_n.outputs["Color"], nmap.inputs["Color"])
    links.new(nmap.outputs["Normal"], bsdf.inputs["Normal"])
    low.data.materials.clear()
    low.data.materials.append(material)
    bpy.data.objects.remove(high, do_unlink=True)
    bpy.ops.object.select_all(action="DESELECT")
    low.select_set(True)
    bpy.context.view_layer.objects.active = low
    # Façade debout : x = largeur, y = hauteur, z = profondeur (vers le joueur) dans le jeu.
    low.rotation_euler = (1.5707963, 0.0, 0.0)
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=False)
    bpy.ops.export_scene.gltf(filepath=out_path, export_format="GLB", use_selection=True,
                              export_image_format="JPEG", export_jpeg_quality=88)
    print("Exporté :", out_path)


main()
