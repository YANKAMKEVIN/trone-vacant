"""Rend la planche « case et grenier » : blender -b -P (ou module bpy) planche_savanes.py -- sortie.png [largeur] [échantillons]"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Euler, Vector

import pieces
import savanes
import vent

RACINE = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../.."))


def ground(m, rng):
    n, size = 150, 46.0
    from mathutils import noise
    def h(x, y):
        far = max(0, math.hypot(x, y + 1) - 8) / 10
        return .05 * noise.noise(Vector((x, y, 0)) * .9) + .5 * min(far, 2) * noise.noise(Vector((x, y, 3)) * .12)
    verts = [Vector((x, y, h(x, y))) for y in [(j / n - .35) * size for j in range(n + 1)]
             for x in [(i / n - .5) * size for i in range(n + 1)]]
    faces = [(j * (n + 1) + i, j * (n + 1) + i + 1, (j + 1) * (n + 1) + i + 1, (j + 1) * (n + 1) + i)
             for j in range(n) for i in range(n)]
    pieces.mesh("sol", verts, faces, m["sol"])
    blades, quads = [], []
    for _ in range(420):
        x, y = rng.uniform(-14, 15), rng.uniform(-6, 22)
        if math.hypot(x, y) < 3.4 or math.hypot(x - 5.9, y - .4) < 3.2 or (abs(x - 1) < 3.2 and y < 0):
            continue
        for _ in range(34):
            a, r = rng.uniform(0, math.tau), rng.random() * .22
            p = Vector((x + math.cos(a) * r, y + math.sin(a) * r, h(x, y) - .02))
            tall, w = rng.uniform(.25, .75), .007
            lean = Vector((math.cos(a), math.sin(a), 0)) * rng.uniform(.05, .28) + Vector((.1, 0, 0))
            side = Vector((-math.sin(a), math.cos(a), 0)) * w
            b = len(blades)
            blades += [p - side, p + side, p + lean * .4 + Vector((0, 0, tall * .6)) + side * .8,
                       p + lean * .4 + Vector((0, 0, tall * .6)) - side * .8, p + lean + Vector((0, 0, tall))]
            quads += [(b, b + 1, b + 2, b + 3), (b + 3, b + 2, b + 4)]
    pieces.mesh("herbes", blades, quads, m["herbe"], False)


def far_granary(at, seed):
    """Copie liée du grenier (sans socle ni amarres), portée plus haut par le vent."""
    root = vent.empty(f"loin_{seed}", Vector(at) - Vector((5.9, .4, 0)), (0, 0, 0))
    copies = {}
    skip = ("grenier_socle", "grenier_glyphe", "grenier_amarres", "grenier_piquets", "grenier_fanions", "grenier_spirale", "grenier_souffle", "grenier_lueur")
    for ob in [o for o in bpy.data.objects if o.name.startswith("grenier_") and not o.name.startswith(skip) and "." not in o.name]:
        dup = ob.copy()
        dup.name = f"loin{seed}_" + ob.name
        bpy.context.collection.objects.link(dup)
        copies[ob] = dup
    for ob, dup in copies.items():
        dup.parent = copies.get(ob.parent, root)


def hero(at, turn):
    """Kamé adulte (modèle du jeu) pour donner l'échelle."""
    path = os.path.join(RACINE, "assets/personnages/kame_adulte/kame_adulte.glb")
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=path)
    new = set(bpy.data.objects) - before
    acts = {a.name: a for a in bpy.data.actions}
    print("gestes", sorted(acts)[:30])
    arm = next((o for o in new if o.type == "ARMATURE"), None)
    idle = next((a for n, a in acts.items() if "idle" in n.lower() or "repos" in n.lower()), None)
    if arm and idle:
        arm.animation_data_create()
        for t in arm.animation_data.nla_tracks:
            t.mute = True
        arm.animation_data.action = idle
        if idle.slots:
            arm.animation_data.action_slot = idle.slots[0]
    bpy.context.scene.frame_set(8)
    bpy.context.view_layer.update()
    zs = [(o.matrix_world @ Vector(c)).z for o in new if o.type == "MESH" and o.visible_get() and len(o.data.vertices) > 500 for c in o.bound_box]
    print("taille", min(zs), max(zs))
    pivot = bpy.data.objects.new("heros", None)
    bpy.context.collection.objects.link(pivot)
    for o in new:
        if o.parent is None:
            o.parent = pivot
    k = 1.78 / (max(zs) - min(zs))
    pivot.scale = (k, k, k)
    pivot.location = Vector(at) - Vector((0, 0, min(zs) * k))
    pivot.rotation_euler = Euler((0, 0, turn))


def sky():
    world = bpy.data.worlds.new("ciel")
    bpy.context.scene.world = world
    world.use_nodes = True
    nt = world.node_tree
    n, link = nt.nodes, nt.links.new
    bg = n["Background"]
    img = bpy.data.images.load(os.path.join(RACINE, "assets/decor/ciel/hautes_savanes_soir.webp"))
    co, mp, tex = n.new("ShaderNodeTexCoord"), n.new("ShaderNodeMapping"), n.new("ShaderNodeTexEnvironment")
    tex.image = img
    mp.inputs["Rotation"].default_value = (0, 0, math.radians(float(os.environ.get("CIEL", "0"))))
    link(co.outputs["Generated"], mp.inputs["Vector"])
    link(mp.outputs["Vector"], tex.inputs["Vector"])
    link(tex.outputs["Color"], bg.inputs["Color"])
    bg.inputs["Strength"].default_value = .75
    print("ciel", tuple(img.size))


def main():
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:]
    out, width, samples = args[0], int(args[1]) if len(args) > 1 else 1600, int(args[2]) if len(args) > 2 else 96
    bpy.ops.wm.read_factory_settings(use_empty=True)
    import addon_utils
    addon_utils.enable("cycles")
    addon_utils.enable("io_scene_gltf2")
    scene = bpy.context.scene
    rng = random.Random(7)
    m = pieces.palette()
    ground(m, rng)
    savanes.case(m, rng)
    savanes.grenier(m, rng, (5.9, .4, 0))
    vent.tower(m, (3.5, 30, 0), 17, .4)
    vent.tower(m, (25.5, 38, 0), 16, 1.1)
    for i, at in enumerate(((14.2, 19, 2.6), (-12.5, 22, 3.4), (-22, 40, 7.0), (17.5, 36, 6.0))):
        far_granary(at, i)
    for i, at in enumerate(((1.35, -3.2, 0), (-1.75, -3.4, 0), (3.75, -.6, 0), (9.0, -1.6, 0))):
        vent.lamp(f"lampe_{i}", at, m)
    if "sans_heros" not in args:
        hero((2.9, -4.4, 0), math.radians(155))
    sky()
    sun = bpy.data.lights.new("soleil", "SUN")
    sun.energy, sun.angle, sun.color = 4.2, math.radians(1.5), (1, .62, .33)
    ob = bpy.data.objects.new("soleil", sun)
    ob.rotation_euler = Euler((math.radians(66), 0, math.radians(-38)))
    bpy.context.collection.objects.link(ob)
    # Contre-jour doux du ciel, pour lire les façades à l'ombre.
    fill = bpy.data.lights.new("ciel_doux", "AREA")
    fill.energy, fill.size, fill.color = 900, 12, (.80, .68, 1)
    ob = bpy.data.objects.new("ciel_doux", fill)
    ob.location = (10, -14, 9)
    ob.rotation_euler = (Vector((2.5, 0, 1.5)) - ob.location).to_track_quat("-Z", "Y").to_euler()
    bpy.context.collection.objects.link(ob)
    cam = bpy.data.cameras.new("camera")
    cam.lens = 30
    ob = bpy.data.objects.new("camera", cam)
    ob.location = (3.4, -13.2, 1.9)
    ob.rotation_euler = (Vector((2.95, 0, 2.95)) - ob.location).to_track_quat("-Z", "Y").to_euler()
    bpy.context.collection.objects.link(ob)
    scene.camera = ob
    scene.render.engine = "CYCLES"
    scene.cycles.samples = samples
    scene.cycles.use_adaptive_sampling = True
    scene.cycles.adaptive_threshold = .03
    scene.cycles.use_denoising = True
    scene.cycles.max_bounces = 6
    scene.render.resolution_x, scene.render.resolution_y = width, width * 9 // 16
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Medium High Contrast"
    print("triangles", {k: sum(len(o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh().loop_triangles)
          for o in scene.objects if o.name.startswith(k) and o.type in ("MESH", "CURVE")) for k in ("case", "grenier")})
    scene.render.filepath = os.path.abspath(out)
    bpy.ops.render.render(write_still=True)


main()
