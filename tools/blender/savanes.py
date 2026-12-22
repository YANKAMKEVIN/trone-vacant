"""Pièces des Hautes Savanes, science du vent : la case à toit-fleur et le grenier flottant."""
import math
import random

import bpy
from mathutils import Euler, Vector

import vent
from pieces import (TAU, Petal, lathe, mesh, modifier, petal_shell, polar, smooth_path, straw, tube)

DOOR = -math.pi / 2  # la porte regarde -Y


def _on_wall(radius, a, z, lift=0.0):
    return polar(a, radius(z) + lift, z)


def _tile(name, radius, shapes, lift, mat):
    """Motifs en relief sur un mur rond : polygones (angle, hauteur)."""
    verts, faces = [], []
    for shape in shapes:
        base, n = len(verts), len(shape)
        verts += [_on_wall(radius, a, z, -0.03) for a, z in shape]
        verts += [_on_wall(radius, a, z, lift) for a, z in shape]
        faces.append(tuple(base + n + i for i in range(n)))
        faces += [(base + i, base + (i + 1) % n, base + n + (i + 1) % n, base + n + i) for i in range(n)]
    ob = mesh(name, verts, faces, mat, smooth=False)
    modifier(ob, "BEVEL", width=0.008, segments=2)
    return ob


def _frieze(prefix, radius, m, z0, z1, count, skip):
    """Frise d'invention : losanges emboîtés et dents, entre deux filets de laiton."""
    mid, h = (z0 + z1) / 2, z1 - z0
    outer, inner, teeth = [], [], []
    for i in range(count):
        a, w = TAU * i / count, TAU / count
        if skip(a, w * 0.6):
            continue
        outer.append([(a - w * .42, mid), (a, z0 + h * .1), (a + w * .42, mid), (a, z1 - h * .1)])
        inner.append([(a - w * .2, mid), (a, mid - h * .2), (a + w * .2, mid), (a, mid + h * .2)])
        b = a + w / 2
        if not skip(b, w * 0.35):
            teeth.append([(b - w * .22, z1 - h * .06), (b, z1 - h * .36), (b + w * .22, z1 - h * .06)])
            teeth.append([(b + w * .22, z0 + h * .06), (b, z0 + h * .36), (b - w * .22, z0 + h * .06)])
    _tile(prefix + "_losange", radius, outer, 0.028, m["blanc"])
    _tile(prefix + "_coeur", radius, inner, 0.055, m["indigo"])
    _tile(prefix + "_dents", radius, teeth, 0.024, m["noir"])


def _ring(name, r, z, thick, mat, skip=None):
    n = 160
    if skip is None:
        return tube(name, [[polar(TAU * i / n, r, z) for i in range(n)]], thick, mat, closed=True)
    pts = [polar(DOOR + skip + (TAU - 2 * skip) * i / n, r, z) for i in range(n + 1)]
    return tube(name, [pts], thick, mat)


def _roof(prefix, m, rng, count, profile, straws, turn=0.0, spine=0.026, taper=0.62):
    petals = [Petal(TAU * i / count + turn, TAU / count * 0.56, profile, taper) for i in range(count)]
    for i, p in enumerate(petals):
        petal_shell(f"{prefix}_petale_{i}", p, m["chaume"])
    straw(prefix + "_brins", petals, straws, [m["brin_a"], m["brin_b"], m["brin_c"]], rng)
    # Nervure de laiton et filet de lumière au milieu de chaque pétale.
    tube(prefix + "_nervures", [[p.at(0, v / 40, 0.12) for v in range(1, 41)] for p in petals],
         spine, m["laiton"])
    _studs(prefix + "_seve", [(p.at(0, v / 40, 0.135 + spine), p.angle) for p in petals
                               for v in range(16, 39, 3)], spine * 1.5, m["veine"])
    edge = []
    for p in petals:
        edge.append([p.at(-1, 0.5 + 0.5 * k / 24 * .99, 0.05) for k in range(25)]
                    + [p.at(1, 0.5 + 0.5 * (24 - k) / 24 * .99, 0.05) for k in range(25)])
    tube(prefix + "_ourlets", edge, spine * 0.75, m["laiton"])
    return petals


def _studs(name, spots, size, mat):
    """Petits cabochons de cristal sertis : la lumière en points, jamais en tube de néon."""
    verts, faces = [], []
    for at, a in spots:
        out, side = polar(a, 1), polar(a + math.pi / 2, 1)
        b = len(verts)
        verts += [at + out * size * .6 + Vector((0, 0, size * .3)), at + side * size, at + Vector((0, 0, size * 1.5)),
                  at - side * size, at - Vector((0, 0, size * 1.5)), at - out * size * .6]
        faces += [(b, b + 1, b + 2), (b, b + 2, b + 3), (b, b + 3, b + 4), (b, b + 4, b + 1),
                  (b + 5, b + 2, b + 1), (b + 5, b + 3, b + 2), (b + 5, b + 4, b + 3), (b + 5, b + 1, b + 4)]
    return mesh(name, verts, faces, mat, smooth=False)


def case(m, rng):
    """Case ronde : murs de terre à veines de lumière, toit de chaume qui s'ouvre en fleur."""
    top, gap = 2.45, 0.235

    def radius(z):
        return 2.62 - 0.05 * z + 0.05 * math.sin(z * 1.6)

    prof = [(radius(top * k / 24), top * k / 24) for k in range(25)]
    wall = lathe("case_mur", prof, m["terre"], 160, (DOOR, gap))
    modifier(wall, "SOLIDIFY", thickness=0.26, offset=-1.0)
    # Soubassement de pierres ajustées.
    for row in range(3):
        n = 34
        for i in range(n):
            a = TAU * (i + 0.5 * (row % 2)) / n
            if abs(math.remainder(a - DOOR, TAU)) < gap + 0.07:
                continue
            bpy.ops.mesh.primitive_cube_add(size=1, location=polar(a, 2.74 - row * 0.035, 0.1 + row * 0.19))
            ob = bpy.context.object
            ob.name = f"case_pierre_{row}_{i}"
            ob.scale = (0.24, 0.45 * rng.uniform(.86, 1.0), 0.18 * rng.uniform(.88, 1.02))
            ob.rotation_euler = Euler((rng.gauss(0, .03), rng.gauss(0, .03), a + rng.gauss(0, .03)))
            ob.data.materials.append(m["pierre"])
            modifier(ob, "BEVEL", width=0.05, segments=3)
            ob.data.shade_smooth()

    def skip(a, w):
        return abs(math.remainder(a - DOOR, TAU)) < gap + 0.1 + w

    _frieze("case_frise", radius, m, 1.52, 2.12, 22, skip)
    for z in (1.46, 2.18):
        _ring("case_filet", radius(z) + 0.02, z, 0.028, m["laiton"], gap + 0.12)
    # Médaillons du vent, reliés entre eux et à la frise par des rigoles de laiton et de lumière.
    spots = [DOOR + .84 + (TAU - 1.68) * i / 5 for i in range(6)]
    for i, a in enumerate(spots):
        def spot(x, y, lift, a=a):
            return _on_wall(radius, a + x / 2.6, 1.04 + y, lift)
        vent.medallion(f"case_medaillon_{i}", spot, m)
    runs = []
    for a, b in zip(spots, spots[1:]):
        for y in (.98, 1.10):
            runs.append([_on_wall(radius, a + .16 + (b - a - .32) * k / 20, y, 0) for k in range(21)])
    tube("case_rigoles", runs, .022, m["laiton"])
    tube("case_veines", [[_on_wall(radius, a + .16 + (b - a - .32) * k / 20, 1.04, .008) for k in range(21)]
                         for a, b in zip(spots, spots[1:])], .012, m["veine"])
    # Porte : arc de laiton, vantail de bois entrouvert, seuil.
    half = math.sin(gap) * 2.62
    arch = [Vector((-half, -2.66, 0))] + [Vector((-half * math.cos(t), -2.66, 1.32 + .58 * math.sin(t)))
            for t in [math.pi * k / 24 for k in range(25)]] + [Vector((half, -2.66, 0))]
    tube("case_arc", [arch], 0.075, m["laiton"], res=6)
    tube("case_arc_double", [[Vector((p.x * 1.17, p.y + .02, p.z + (.09 if p.z > 1 else 0))) for p in arch]], .035, m["laiton"])
    _studs("case_arc_lumiere", [(p + Vector((0, -.08, 0)), DOOR) for p in arch[1:-1:3]], .034, m["veine"])
    # Linteau de terre au-dessus de l'arc.
    lintel = []
    for t in [math.pi * k / 24 for k in range(25)]:
        lintel += [Vector((-half * math.cos(t), -2.6, 1.32 + .58 * math.sin(t))),
                   Vector((-half * math.cos(t) * 1.02, -2.56, top))]
    ob = mesh("case_linteau", lintel, [(2 * k, 2 * k + 2, 2 * k + 3, 2 * k + 1) for k in range(24)], m["terre"])
    modifier(ob, "SOLIDIFY", thickness=0.22, offset=0.0)
    planks = []
    for k in range(5):
        x = -half + 2 * half * (k + .5) / 5
        bpy.ops.mesh.primitive_cube_add(size=1, location=(x + half, 0, .84))
        ob = bpy.context.object
        ob.scale = (2 * half / 5 * .95, .06, 1.62 + .2 * math.cos((k - 2) * .8))
        ob.data.materials.append(m["bois"])
        modifier(ob, "BEVEL", width=.012, segments=2)
        planks.append(ob)
    hinge = bpy.data.objects.new("case_charniere", None)
    bpy.context.collection.objects.link(hinge)
    for ob in planks:
        ob.parent = hinge
    hinge.location, hinge.rotation_euler = (-half, -2.5, 0), (0, 0, math.radians(62))
    bpy.ops.mesh.primitive_cylinder_add(radius=1.0, depth=.12, location=(0, -2.95, .06), vertices=48)
    ob = bpy.context.object
    ob.scale = (.85, .55, 1)
    ob.data.materials.append(m["pierre"])
    modifier(ob, "BEVEL", width=.03, segments=3)
    # Toit : cône de chaume dont les pointes s'ouvrent autour d'un cristal.
    low = [(3.28, 2.4), (2.6, 2.86), (1.95, 3.36), (1.52, 3.86), (1.5, 4.36), (2.12, 4.86)]
    _roof("case_toit", m, rng, 8, low, 1900, turn=DOOR + TAU / 16, taper=.5)
    high = [(1.62, 3.5), (1.22, 4.05), (1.0, 4.6), (1.08, 5.15), (1.62, 5.78)]
    vent.glass_petals("case_couronne", m, 8, high, DOOR)
    _ring("case_sabliere", 2.6, 2.5, .07, m["bois"])
    rafters = [[polar(TAU * i / 18, 2.5, 2.72), polar(TAU * i / 18, 3.12, 2.42)] for i in range(18)]
    tube("case_chevrons", rafters, .045, m["bois"])
    vent.sphere("case_coeur", (0, 0, 5.95), .62, m)
    _light("case_lueur_toit", (0, 0, 4.7), "ffbf66", 700, .3)
    _light("case_lueur_murs", (0, 0, 2.6), "ffb05a", 120, .3)
    _light("case_lueur_porte", (0, -1.2, 1.5), "ffa64d", 130, .5)


def _light(name, at, color, power, size):
    from pieces import _rgb
    data = bpy.data.lights.new(name, "POINT")
    data.energy, data.color, data.shadow_soft_size = power, _rgb(color)[:3], size
    ob = bpy.data.objects.new(name, data)
    ob.location = at
    bpy.context.collection.objects.link(ob)


def grenier(m, rng, at=(0, 0, 0)):
    """Grenier flottant : une jarre de terre tenue par le vent, amarrée à son socle de pierre."""
    before = set(bpy.data.objects)
    lift = 1.75
    shape = smooth_path([(.18, 0, 0), (.72, 0, .16), (1.18, 0, .72), (1.3, 0, 1.4), (1.12, 0, 2.1), (.84, 0, 2.5)], 40)

    def radius(z):
        z -= lift
        for a, b in zip(shape, shape[1:]):
            if a.z <= z <= b.z:
                return a.x + (b.x - a.x) * (z - a.z) / max(1e-6, b.z - a.z)
        return shape[-1].x

    lathe("grenier_jarre", [(p.x, p.z + lift) for p in shape], m["terre"], 128)
    never = lambda a, w: False
    _frieze("grenier_frise", radius, m, lift + 1.2, lift + 1.72, 14, never)
    for z in (1.12, 1.8):
        _ring("grenier_filet", radius(lift + z) + .015, lift + z, .024, m["laiton"])
    ribs = [[_on_wall(radius, TAU * i / 7, lift + .06 + 1.02 * k / 16, .012) for k in range(17)] for i in range(7)]
    tube("grenier_cotes", ribs, .026, m["laiton"])
    tube("grenier_veines", [[p + (Vector((p.x, p.y, 0)).normalized() * .02) for p in r[3:]] for r in ribs],
         .007, m["veine"])
    roof = [(1.6, lift + 2.2), (1.14, lift + 2.62), (.76, lift + 3.1), (.6, lift + 3.55), (.95, lift + 4.02)]
    _roof("grenier_toit", m, rng, 7, roof, 760, spine=.018, taper=.5)
    vent.sphere("grenier_coeur", (0, 0, lift + 4.35), .36, m)
    # Couronne d'ailettes : elle prend le vent et porte la jarre.
    hub = bpy.data.objects.new("grenier_couronne", None)
    bpy.context.collection.objects.link(hub)
    ring = [_ring("grenier_anneau", 1.98, 0, .05, m["laiton"]), _ring("grenier_anneau_int", 1.72, 0, .028, m["laiton"]),
            _studs("grenier_anneau_lum", [(polar(TAU * i / 16 + .1, 2.02), TAU * i / 16 + .1) for i in range(16)], .035, m["veine"])]
    for i in range(16):
        a = TAU * i / 16
        verts, faces = [], []
        for k in range(9):
            r, tw = 1.74 + .78 * k / 8, .55 - .35 * k / 8
            w = .19 * math.sin(math.pi * (.18 + .8 * k / 8))
            c = polar(a + .16 * k / 8, r)
            side = Vector((-math.sin(a), math.cos(a), 0)) * math.cos(tw) + Vector((0, 0, math.sin(tw)))
            verts += [c - side * w, c + side * w]
            if k:
                b = 2 * k
                faces.append((b - 2, b - 1, b + 1, b))
        blade = mesh(f"grenier_ailette_{i}", verts, faces, m["laiton"] if i % 2 else m["indigo"])
        modifier(blade, "SOLIDIFY", thickness=.018)
        ring.append(blade)
    for ob in ring:
        ob.parent = hub
    hub.location, hub.rotation_euler = (0, 0, lift + .82), (math.radians(7), math.radians(-5), 0)
    # Coupe de laiton sous la jarre, second cercle qui tourne à contresens, souffle visible.
    lathe("grenier_coupe", [(p.x + .03, p.z + lift - .02) for p in shape[:11]] + [(shape[10].x, shape[10].z + lift)], m["laiton"], 96)
    counter = vent.empty("grenier_contre", (0, 0, lift + .36), (math.radians(-6), math.radians(4), 0))
    for ob in (vent.band("grenier_contre_cercle", 1.5, .13, .05, m["laiton"]), vent.ring("grenier_contre_filet", 1.53, .012, m["veine"])):
        ob.parent = counter
    vent.wind("grenier_spirale", m, (0, 0, 0), .75, .3, .42, lift + .1)
    # Socle et amarres.
    base = lathe("grenier_socle", [(0, .34), (.95, .34), (1.02, .3), (1.05, .06), (1.45, .06), (1.5, 0)], m["pierre"], 64)
    modifier(base, "BEVEL", width=.02, segments=2)
    _ring("grenier_socle_laiton", .84, .35, .035, m["laiton"])
    _ring("grenier_socle_lumiere", .84, .385, .018, m["veine"])
    tube("grenier_glyphe", [[polar(TAU * i / 8, .2, .345), polar(TAU * i / 8, .52, .345),
         polar(TAU * i / 8 + .3, .7, .345)] for i in range(8)], .016, m["veine"])
    ropes, posts, flags = [], [], []
    for i in range(4):
        a = TAU * i / 4 + .5
        foot = polar(a, 2.7, .62)
        head = polar(a, 1.16, lift + .72)
        ropes.append([foot.lerp(head, k / 14) - Vector((0, 0, .16 * math.sin(math.pi * k / 14))) for k in range(15)])
        posts.append([polar(a, 2.72, -.1), polar(a, 2.69, .72)])
        for j in range(3):
            p = foot.lerp(head, .3 + .17 * j) - Vector((0, 0, .16))
            s = (head - foot).normalized() * .1
            flags.append([p - s, p + s, p + s * .7 - Vector((.05, .02, .3)), p - s * .7 - Vector((.06, .02, .27))])
    tube("grenier_amarres", ropes, .018, m["corde"])
    tube("grenier_piquets", posts, .06, m["bois"])
    v = [p for f in flags for p in f]
    ob = mesh("grenier_fanions", v, [(4 * i, 4 * i + 1, 4 * i + 2, 4 * i + 3) for i in range(len(flags))], m["indigo"], False)
    modifier(ob, "SOLIDIFY", thickness=.008)
    _light("grenier_souffle", (0, 0, 1.0), "39f0d8", 90, .5)
    _light("grenier_lueur", (0, 0, lift + 3.2), "ffbf66", 130, .2)
    move = Vector(at)
    for ob in set(bpy.data.objects) - before:
        if ob.parent is None:
            ob.location += move
