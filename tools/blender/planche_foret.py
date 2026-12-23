"""Image d'ambiance de la Forêt des Racines : python planche_foret.py sortie.png [largeur] [échantillons] [vue]"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Euler, Vector, noise

import foret
import pieces
from pieces import TAU, mesh, polar, smooth_path, tube

RACINE = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../.."))
PATH = smooth_path([(.4, -14, 0), (1.0, -8, 0), (2.2, -3, 0), (1.2, 3, 0), (-1.2, 9, 0), (.5, 18, 0), (3, 30, 0)], 120)


def to_path(x, y):
    return min(math.hypot(x - p.x, y - p.y) for p in PATH[::3])


def height(x, y):
    d = to_path(x, y)
    bank = min(max(d - 1.6, 0) / 7, 1.4)
    return bank * bank * .9 + .10 * noise.noise(Vector((x, y, 0)) * .8) + .5 * bank * noise.noise(Vector((x, y, 4)) * .17)


def ground(m):
    n, size = 240, 70.0
    verts = [Vector((x, y, height(x, y))) for y in [(j / n) * size - 14 for j in range(n + 1)] for x in [(i / n - .5) * size for i in range(n + 1)]]
    faces, mats = [], []
    for j in range(n):
        for i in range(n):
            a = j * (n + 1) + i
            faces.append((a, a + 1, a + n + 2, a + n + 1))
            c = verts[a]
            d = to_path(c.x, c.y) + 1.1 * noise.noise(c * .9)
            mats.append(0 if d < 1.9 else (2 if noise.noise(c * .45) > .12 else 1))
    ob = mesh("sol", verts, faces, m["terre_rouge"])
    ob.data.materials.append(m["litiere"])
    ob.data.materials.append(m["mousse"])
    for p, k in zip(ob.data.polygons, mats):
        p.material_index = k


def copies(source, spots):
    for i, (at, turn, k) in enumerate(spots):
        for ob in source if isinstance(source, list) else [source]:
            dup = ob.copy()
            bpy.context.collection.objects.link(dup)
            mat = Euler((0, 0, turn)).to_matrix().to_4x4()
            mat.translation = at
            dup.matrix_world = mat @ (ob.matrix_basis.copy()) if k == 1 else mat @ ob.matrix_basis
            dup.scale = [s * k for s in ob.scale]
            if isinstance(source, list):
                dup.location = Vector(at) + Euler((0, 0, turn)).to_matrix() @ (ob.location * k)
    for ob in source if isinstance(source, list) else [source]:
        ob.hide_render = True


def hero(model, at, turn, tall, gesture="idle"):
    before = set(bpy.data.objects)
    olds = set(bpy.data.actions)
    bpy.ops.import_scene.gltf(filepath=os.path.join(RACINE, f"assets/personnages/{model}/{model}.glb"))
    new = set(bpy.data.objects) - before
    arm = next((o for o in new if o.type == "ARMATURE"), None)
    acts = [a for a in bpy.data.actions if a not in olds]
    act = next((a for a in acts if gesture in a.name.lower() or "repos" in a.name.lower()), acts[0] if acts else None)
    if arm and act:
        arm.animation_data_create()
        for t in arm.animation_data.nla_tracks:
            t.mute = True
        arm.animation_data.action = act
        if act.slots:
            arm.animation_data.action_slot = act.slots[0]
    bpy.context.scene.frame_set(8)
    bpy.context.view_layer.update()
    zs = [(o.matrix_world @ Vector(c)).z for o in new if o.type == "MESH" and len(o.data.vertices) > 300 for c in o.bound_box]
    pivot = bpy.data.objects.new("heros", None)
    bpy.context.collection.objects.link(pivot)
    for o in new:
        if o.parent is None:
            o.parent = pivot
        if o.type == "MESH" and len(o.data.vertices) < 60:
            o.hide_render = True
    k = tall / (max(zs) - min(zs))
    pivot.scale = (k, k, k)
    pivot.location = Vector(at) - Vector((0, 0, min(zs) * k))
    pivot.rotation_euler = Euler((0, 0, turn))


def beams(rng, count):
    """Rais dorés : lames transparentes, plus claires en haut."""
    mat = bpy.data.materials.new("rai")
    mat.use_nodes = True
    n, link = mat.node_tree.nodes, mat.node_tree.links.new
    n.clear()
    out, mix, clear, emit = n.new("ShaderNodeOutputMaterial"), n.new("ShaderNodeAddShader"), n.new("ShaderNodeBsdfTransparent"), n.new("ShaderNodeEmission")
    uv, sep = n.new("ShaderNodeUVMap"), n.new("ShaderNodeSeparateXYZ")
    x, y, power = n.new("ShaderNodeMath"), n.new("ShaderNodeMath"), n.new("ShaderNodeMath")
    x.operation, y.operation, power.operation = "PINGPONG", "MULTIPLY", "MULTIPLY"
    soft = n.new("ShaderNodeMath")
    soft.operation = "POWER"
    soft.inputs[1].default_value = 2.0
    x.inputs[1].default_value = .5
    emit.inputs["Color"].default_value = (1, .74, .36, 1)
    power.inputs[1].default_value = 1.05
    link(uv.outputs[0], sep.inputs[0]); link(sep.outputs[0], x.inputs[0]); link(x.outputs[0], soft.inputs[0]); link(soft.outputs[0], y.inputs[0]); link(sep.outputs[1], y.inputs[1])
    link(y.outputs[0], power.inputs[0]); link(power.outputs[0], emit.inputs["Strength"])
    link(clear.outputs[0], mix.inputs[0]); link(emit.outputs[0], mix.inputs[1]); link(mix.outputs[0], out.inputs[0])
    lean = Vector((9.5, 5, 17))
    for _ in range(count):
        a, w = Vector((rng.uniform(-9, 7), rng.uniform(4, 22), 0)), rng.uniform(.3, 1.9)
        side = Vector((w / 2, 0, 0))
        ob = mesh("rai", [a - side, a + side, a + side * 1.5 + lean, a - side * 1.5 + lean], [(0, 1, 2, 3)], mat, False, [(0, 0), (1, 0), (1, 1), (0, 1)])
        ob.visible_shadow = ob.visible_diffuse = ob.visible_glossy = False


def haze(near, far, most, color):
    """Brume dorée et verte : chaque matière se fond dans l'air avec la distance à l'œil."""
    for mat in bpy.data.materials:
        if not mat.use_nodes or mat.name.startswith("rai"):
            continue
        n, link = mat.node_tree.nodes, mat.node_tree.links.new
        out = next((q for q in n if q.type == "OUTPUT_MATERIAL"), None)
        if out is None or not out.inputs["Surface"].links:
            continue
        shader = out.inputs["Surface"].links[0].from_socket
        path, ramp, air, mix, view = (n.new("ShaderNode" + k) for k in ("CameraData", "MapRange", "Emission", "MixShader", "LightPath"))
        ramp.interpolation_type = "SMOOTHSTEP"
        for key, value in (("From Min", near), ("From Max", far), ("To Min", 0), ("To Max", most)):
            ramp.inputs[key].default_value = value
        seen = n.new("ShaderNodeMath")
        seen.operation = "MULTIPLY"
        air.inputs["Color"].default_value, air.inputs["Strength"].default_value = (*color, 1), 1
        link(path.outputs["View Distance"], ramp.inputs["Value"])
        link(ramp.outputs[0], seen.inputs[0])
        link(view.outputs["Is Camera Ray"], seen.inputs[1])
        link(seen.outputs[0], mix.inputs[0])
        link(shader, mix.inputs[1])
        link(air.outputs[0], mix.inputs[2])
        link(mix.outputs[0], out.inputs["Surface"])


def light(kind, at, to, energy, color, size=1.0):
    li = bpy.data.lights.new("lumiere", kind)
    li.energy, li.color = energy, color
    if kind == "SUN":
        li.angle = math.radians(size)
    elif kind == "AREA":
        li.size = size
    else:
        li.shadow_soft_size = size
    ob = bpy.data.objects.new("lumiere", li)
    ob.location = at
    ob.rotation_euler = (Vector(to) - Vector(at)).to_track_quat("-Z", "Y").to_euler()
    bpy.context.collection.objects.link(ob)


def main():
    out, width, samples = sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 960, int(sys.argv[3]) if len(sys.argv) > 3 else 32
    bpy.ops.wm.read_factory_settings(use_empty=True)
    import addon_utils
    addon_utils.enable("cycles")
    addon_utils.enable("io_scene_gltf2")
    scene, rng = bpy.context.scene, random.Random(11)
    m = foret.colors(pieces.palette())
    ground(m)
    # Les géants : un à gauche au premier plan, le vieux fromager au fond, les autres dans la brume.
    giants = [((-7.6, 3.5), 1, 1.55, 4.6, 6.0), ((8.6, 12.5), 2, 1.9, 5.2, 7.5), ((-4.8, 25), 3, 2.6, 7.0, 10.0),
              ((-16, 17), 4, 1.7, 5, 7), ((17, 24), 5, 1.8, 5, 7), ((6, 40), 6, 2.0, 6, 8), ((-14, 40), 7, 2.0, 6, 8), ((25, 38), 8, 2, 6, 8), ((-27, 30), 9, 2, 6, 8)]
    trees = []
    for i, ((x, y), seed, r, reach, rise) in enumerate(giants):
        t = foret.Fromager(seed, r, 34, reach, 7, rise)
        at = (x, y, height(x, y) - .25)
        t.mesh(f"fromager_{i}", m, at, 420 if i < 3 else 200)
        trees.append((t, at))
    foret.sap("seve_0", trees[2][0], trees[2][1], m, range(7), 9.0)
    foret.sap("seve_1", trees[1][0], trees[1][1], m, (3, 4, 5), 5.0)
    # Village : cases nichées entre les contreforts, cabosses pendues, passerelle entre deux arbres.
    foret.hut("case_a", m, rng, (5.9, 4.6, height(5.9, 4.6) - .1), -.62, 1.0)
    foret.hut("case_b", m, rng, (-3.9, 13.8, height(-3.9, 13.8) - .1), .55, .92)
    foret.hut("case_c", m, rng, (5.2, 21.5, height(5.2, 21.5) - .1), -.3, .92)
    foret.arch("arche", m, (-1.6, 19.4, height(-1.6, 19.4) - .1), -.05, 1.35)
    a, b = Vector((-6.4, 5.2, 6.6)), Vector((7.6, 11.8, 7.3))
    deck = foret.liana(rng, a, b, 1.0)
    side = (b - a).cross(Vector((0, 0, 1))).normalized() * .62
    foret.braid("pont_brins", [[p + side for p in deck], [p - side for p in deck]], m, .085, 3, 9)
    verts, faces = [], []
    for p, q in zip(deck, deck[1:]):
        for t in (.1, .6):
            c, d = p.lerp(q, t), (q - p).normalized() * .16
            k = len(verts)
            verts += [c - side - d, c + side - d, c + side + d, c - side + d]
            faces.append((k, k + 1, k + 2, k + 3))
    planks = mesh("pont_planches", verts, faces, m["bois"], False)
    pieces.modifier(planks, "SOLIDIFY", thickness=.06)
    rail = [[p + s + Vector((0, 0, .95 - .25 * math.sin(math.pi * i / 28))) for i, p in enumerate(deck)] for s in (side, -side)]
    tube("pont_mains", rail, .035, m["corde"])
    tube("pont_fils", [[r[i], (deck[i] + s)] for r, s in zip(rail, (side, -side)) for i in range(0, 29, 2)], .014, m["corde"])
    for i in (3, 9, 15, 21, 26):
        foret.lantern(f"calebasse_{i}", m, deck[i] - side, .7 + .3 * (i % 2))
    for i, (x, y, z, k) in enumerate(((3.4, 9.6, 3.4, .85), (-2.4, 8.6, 4.0, .75), (9.8, 5.6, 4.6, .8), (-6.4, 11.2, 4.4, .9), (2.4, 24, 5, .9))):
        foret.pod(f"cabosse_{i}", m, rng, (x, y, z), k, 9 if i != 1 else 4)
    # Lianes et racines qui traversent le chemin en arche.
    lines = [foret.liana(rng, (rng.uniform(-14, 14), rng.uniform(2, 26), 14), (rng.uniform(-14, 14), rng.uniform(2, 26), 14), rng.uniform(2, 7)) for _ in range(26)]
    tube("lianes", lines, .035, m["racine"], res=1)
    foret.braid("racine_basse", [smooth_path([(-6.2, -1.2, -.3), (-3.8, -2.0, .75), (-2.2, -2.7, .35), (-1.3, -3.3, -.2)], 40),
                                 smooth_path([(6.9, -.6, -.2), (5.2, -1.8, 1.1), (4.3, -3.0, .3), (3.9, -3.6, -.2)], 40)], m, .14, 3, 3)
    # Sous-bois.
    kinds = [(foret.fern("fougere", m, rng), 330, .5, 1.05), (foret.fern("fougere_b", m, rng, 1.2), 200, .5, 1.0), (foret.taro("taro", m, rng), 120, .5, 1.05)]
    solid = [(x, y, r * 1.5) for (x, y), _, r, _, _ in giants] + [(5.9, 4.6, 3.2), (-3.9, 13.8, 3.1), (5.2, 21.5, 3.1), (-1.6, 19.4, 2.6)]
    for source, count, lo, hi in kinds:
        spots = []
        for _ in range(count * 6):
            if len(spots) >= count:
                break
            x, y = rng.uniform(-18, 18), rng.uniform(-7, 30)
            if to_path(x, y) < rng.uniform(1.9, 3.4) or any(math.hypot(x - a, y - b) < c for a, b, c in solid) or (abs(x - .9) < 2.4 and y < -3):
                continue
            spots.append((Vector((x, y, height(x, y) - .03)), rng.uniform(0, TAU), rng.uniform(lo, hi)))
        copies(source, spots)
    caps = []
    for _ in range(90):
        x, y = rng.uniform(-9, 9), rng.uniform(-4, 14)
        if 1.8 < to_path(x, y) < 5:
            caps.append((x, y))
    for i, (x, y) in enumerate(caps[:46]):
        k = rng.uniform(.5, 1.2)
        ob = pieces.lathe(f"champignon_{i}", [(.02, 0), (.016, .12), (.09, .13), (.07, .17), (0, .19)], m["champignon"], 16)
        ob.location, ob.scale = (x, y, height(x, y)), (k, k, k)
    # Canopée : un plafond de feuilles percé.
    source, spots = foret.crown("feuilles", m, rng), []
    for _ in range(330):
        x, y, z = rng.uniform(-30, 30), rng.uniform(1, 52), rng.uniform(12.5, 22)
        if math.hypot(x - 4 - .2 * y, y - 12) < 6.2 + (z - 12) * .2:
            continue
        spots.append((Vector((x, y, z)), rng.uniform(0, TAU), rng.uniform(.8, 1.7)))
    copies(source, spots)
    back = []
    for _ in range(90):  # le lointain : une lisière de feuillage qui ferme l'horizon
        a, r = rng.uniform(.15, math.pi - .15), rng.uniform(38, 56)
        back.append((Vector((math.cos(a) * r, math.sin(a) * r, rng.uniform(1, 11))), rng.uniform(0, TAU), rng.uniform(1.5, 2.6)))
    copies(foret.crown("feuilles_c", m, rng, 1500), back)
    front = [(Vector((x, -5.5 + .4 * abs(x), 7.4 + .1 * abs(x))), rng.uniform(0, TAU), .8) for x in (-9, -6.6, 8.5, 11)]
    copies(foret.crown("feuilles_b", m, rng, 1200), front)
    beams(rng, 26)
    if "sans_heros" not in sys.argv:
        hero("alma_adulte", (1.05, -5.6, height(1.05, -5.6)), math.radians(172), 1.70)
    haze(13, 74, .92, (.42, .43, .16))
    # Lumière : soleil doré qui perce, ciel vert doux, ambre des cases, sève au pied de l'arche.
    world = bpy.data.worlds.new("ciel")
    scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes["Background"]
    bg.inputs["Color"].default_value, bg.inputs["Strength"].default_value = (.46, .47, .19, 1), 1.0
    light("SUN", (9.5, 5, 17), (0, 0, 0), 21.0, (1, .72, .34), .8)
    light("AREA", (5, -12, 7), (1, 3, 2), 700, (.80, .90, .92), 9)
    for x, y in ((5.0, 2.6), (-3.1, 11.8), (4.8, 19.6)):
        light("POINT", (x, y - .5, height(x, y) + 1.0), (0, 0, 0), 130, (1, .55, .2), .3)
    light("POINT", (-1.6, 18.2, 1.6), (0, 0, 0), 420, (.25, 1, .85), .5)
    light("POINT", (-1.6, 21.5, 2.2), (0, 0, 0), 500, (.25, 1, .85), .8)
    cam = bpy.data.cameras.new("camera")
    cam.lens = 25
    ob = bpy.data.objects.new("camera", cam)
    ob.location = (.55, -10.4, 1.85)
    ob.rotation_euler = (Vector((.55, 4, 4.0)) - ob.location).to_track_quat("-Z", "Y").to_euler()
    bpy.context.collection.objects.link(ob)
    scene.camera = ob
    scene.render.engine = "CYCLES"
    scene.cycles.samples, scene.cycles.use_adaptive_sampling, scene.cycles.adaptive_threshold = samples, True, .04
    scene.cycles.use_denoising, scene.cycles.max_bounces, scene.cycles.transparent_max_bounces = True, 5, 24
    scene.render.resolution_x, scene.render.resolution_y = width, width * 9 // 16
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - High Contrast"
    scene.view_settings.exposure = .15
    # Brume de profondeur, dans le composite de Blender : passe de brume lue ensuite par numpy.
    world.mist_settings.start, world.mist_settings.depth, world.mist_settings.falloff = 11, 48, "LINEAR"
    scene.view_layers[0].use_pass_mist = True
    scene.render.image_settings.file_format = "OPEN_EXR_MULTILAYER" if out.endswith(".exr") else "PNG"
    scene.render.filepath = os.path.abspath(out)
    bpy.ops.render.render(write_still=True)


main()
