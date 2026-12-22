"""Pièces de lieu des Hautes Savanes : porte de village, enceinte, étals, puits, pont suspendu.

Repère : mètres, Z vers le haut, la façade regarde -Y. Même langage que la case et le grenier : terre
et bois au sol, laiton et cristal là où le vent travaille."""
import math

import bpy
from mathutils import Euler, Vector

import vent
from pieces import F, TAU, lathe, mesh, modifier, polar, smooth_path, tube
from savanes import _studs


def rounded(t, power):
    """Point du carré arrondi (demi-côté 1) à l'angle t."""
    c, s = math.cos(t), math.sin(t)
    return math.copysign(abs(c) ** (2 / power), c), math.copysign(abs(s) ** (2 / power), s)


def loft(name, levels, mat, power=3.6, n=56, cap=True):
    """Volume de terre lissé à la main : `levels` = [(centre, demi-largeur, demi-profondeur)] de bas en haut."""
    n = max(12, round(n * F["tour"] / 2) * 2)
    verts = []
    for at, hx, hy in levels:
        for i in range(n):
            x, y = rounded(TAU * i / n + math.pi / n, power)
            verts.append(Vector(at) + Vector((x * hx, y * hy, 0)))
    faces = [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i)
             for k in range(len(levels) - 1) for i in range(n)]
    if cap:
        faces.append(tuple((len(levels) - 1) * n + i for i in range(n)))
    return mesh(name, verts, faces, mat)


def sweep(name, path, radii, mat, n=32, flat=1.0):
    """Corne : section ronde qui s'affine le long d'une courbe du plan X-Z."""
    n = max(6, round(n * F["tour"]))
    verts = []
    for k, p in enumerate(path):
        t = (path[min(k + 1, len(path) - 1)] - path[max(k - 1, 0)]).normalized()
        side = Vector((t.z, 0, -t.x))
        for i in range(n):
            a = TAU * i / n
            verts.append(p + side * math.cos(a) * radii[k] + Vector((0, math.sin(a) * radii[k] * flat, 0)))
    faces = [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i)
             for k in range(len(path) - 1) for i in range(n)]
    faces += [tuple(range(n)), tuple((len(path) - 1) * n + i for i in range(n))]
    return mesh(name, verts, faces, mat)


def box(name, at, size, mat, turn=(0, 0, 0), bevel=.02):
    bpy.ops.mesh.primitive_cube_add(size=1, location=at, rotation=Euler(turn))
    ob = bpy.context.object
    ob.name = name
    ob.scale = size
    ob.data.materials.append(mat)
    modifier(ob, "BEVEL", width=bevel, segments=2)
    return ob


def tiles(name, spot, shapes, lift, mat):
    """Motifs plats en relief : polygones (x, z) posés par `spot(x, z, lift)`."""
    verts, faces = [], []
    for shape in shapes:
        b, n = len(verts), len(shape)
        verts += [spot(x, z, -.03) for x, z in shape] + [spot(x, z, lift) for x, z in shape]
        faces.append(tuple(b + n + i for i in range(n)))
        faces += [(b + i, b + (i + 1) % n, b + n + (i + 1) % n, b + n + i) for i in range(n)]
    return mesh(name, verts, faces, mat, smooth=False)


def band_of_lozenges(prefix, spot, m, z, wide, high, count):
    w = 2 * wide / count
    big, small, teeth = [], [], []
    for i in range(count):
        x = -wide + w * (i + .5)
        big.append([(x - w * .42, z), (x, z - high * .4), (x + w * .42, z), (x, z + high * .4)])
        small.append([(x - w * .2, z), (x, z - high * .2), (x + w * .2, z), (x, z + high * .2)])
        if i < count - 1:
            e = x + w / 2
            teeth.append([(e - w * .2, z + high * .46), (e, z + high * .14), (e + w * .2, z + high * .46)])
            teeth.append([(e + w * .2, z - high * .46), (e, z - high * .14), (e - w * .2, z - high * .46)])
    tiles(prefix + "_losange", spot, big, .03, m["blanc"])
    tiles(prefix + "_coeur", spot, small, .055, m["indigo"])
    if teeth:
        tiles(prefix + "_dents", spot, teeth, .026, m["noir"])


def square_ring(name, at, hx, hy, thick, mat, power=3.6):
    n = 48
    pts = [Vector(at) + Vector((rounded(TAU * i / n, power)[0] * hx, rounded(TAU * i / n, power)[1] * hy, 0)) for i in range(n)]
    return tube(name, [pts], thick, mat, closed=True, res=3)


def pennants(prefix, a, b, sag, count, m, size=.34, rope=.016):
    """Corde de fanions tendue entre deux points."""
    at = lambda t: a.lerp(b, t) - Vector((0, 0, sag * 4 * t * (1 - t)))
    tube(prefix + "_corde", [[at(k / 24) for k in range(25)]], rope, m["corde"])
    groups = {"indigo": [], "toile": [], "ocre": []}
    for i in range(count):
        t = (i + .5) / count
        p, s = at(t), (at(t + .01) - at(t - .01)).normalized() * size * .42
        groups[("indigo", "toile", "ocre")[i % 3]] += [p - s, p + s, p + Vector((0, .05, -size * 1.25))]
    for key, verts in groups.items():
        if verts:
            mesh(f"{prefix}_{key}", verts, [(3 * i, 3 * i + 1, 3 * i + 2) for i in range(len(verts) // 3)], m[key], False)


def gate(m, rng):
    """Porte de village : deux piliers de terre dont les cornes tiennent un cristal entre elles."""
    for s in (-1, 1):
        name = f"porte_{'gauche' if s < 0 else 'droite'}"
        prof = [(0, 1.12, 1.0), (.25, 1.06, .94), (.7, .96, .84), (2.2, .86, .74), (4.0, .74, .62), (4.9, .66, .55), (5.25, .5, .42)]
        cx = lambda z: s * (3.75 - .035 * z)
        loft(name + "_pilier", [(Vector((cx(z), 0, z)), hx, hy) for z, hx, hy in prof], m["terre"])
        loft(name + "_socle", [(Vector((cx(0), 0, z)), hx, hy) for z, hx, hy in
                               ((0, 1.3, 1.2), (.32, 1.26, 1.16), (.4, 1.14, 1.04))], m["pierre"], power=5)
        loft(name + "_argile", [(Vector((cx(z), 0, z)), hx, hy) for z, hx, hy in
                                ((.38, 1.06, .94), (.8, .98, .86), (1.0, .955, .835))], m["argile"], cap=False)

        def half(z, k):
            for a, b in zip(prof, prof[1:]):
                if a[0] <= z <= b[0]:
                    return a[k] + (b[k] - a[k]) * (z - a[0]) / (b[0] - a[0])
            return prof[-1][k]

        for z in (1.02, 3.3, 4.1, 4.95):
            square_ring(name + "_filet", (cx(z), 0, z), half(z, 1) + .02, half(z, 2) + .02, .04, m["laiton"])
        for face in (-1, 1):
            spot = lambda x, z, lift, f=face: Vector((cx(z) - f * x, f * (half(z, 2) + lift), z))
            side = "avant" if face < 0 else "arriere"
            band_of_lozenges(f"{name}_{side}", spot, m, 3.7, .56, .62, 3)
            vent.plume(f"{name}_plume_{side}", lambda x, y, lift, sp=spot: sp(x, 2.15 + y, lift + .015), m, r=.5)
        # Bois de l'échafaudage, laissés en place pour refaire l'enduit : signature des bâtisses de terre.
        pegs = []
        for z in (1.6, 2.6, 4.5):
            for y in (-.3, .3):
                pegs.append([Vector((cx(z) + s * half(z, 1) * .8, y, z)), Vector((cx(z) + s * (half(z, 1) + .34), y, z + .03))])
        tube(name + "_bois", pegs, .055, m["bois"])
        # Corne : terre, puis fourreau de laiton, qui se referme vers le cristal.
        line = smooth_path([(cx(5), 0, 4.95), (s * 3.75, 0, 5.8), (s * 3.45, 0, 6.8), (s * 2.65, 0, 7.6), (s * 1.6, 0, 7.95)], 30)
        size = [.5 - .40 * (k / 30) ** .85 for k in range(31)]
        sweep(name + "_corne", line[:17], size[:17], m["terre"])
        sweep(name + "_pointe", line[15:], [r + .025 for r in size[15:]], m["laiton"])
        tube(name + "_seve", [[line[k] + Vector((0, f * (size[k] + .012), 0)) for k in range(2, 16)] for f in (-1, 1)], .018, m["veine"])
        vent.crystal(name + "_grain", line[-1] + Vector((-s * .16, 0, .02)), .1, .34, m["cristal"])
        # Lanterne sur la face intérieure.
        box(name + "_niche", (cx(2.3) - s * (half(2.3, 1) + .02), 0, 2.3), (.1, .34, .6), m["laiton"])
        box(name + "_lueur", (cx(2.3) - s * (half(2.3, 1) + .05), 0, 2.3), (.1, .2, .44), m["foyer"])
    vent.sphere("porte_coeur", (0, 0, 7.75), .82, m)
    pennants("porte_fanions", Vector((-3.0, 0, 5.0)), Vector((3.0, 0, 5.0)), .55, 11, m)
    # Seuil de dalles, rigole de laiton au milieu.
    for i in range(6):
        for j in (-1, 0, 1):
            box(f"porte_dalle_{i}_{j}", (-2.05 + .82 * i + rng.uniform(-.03, .03), .62 * j, .02), (.76, .56, .1), m["pierre"], (0, 0, rng.gauss(0, .03)))
    tube("porte_rigole", [[Vector((-2.5, 0, .085)), Vector((2.5, 0, .085))]], .03, m["laiton"])


def enclosure(m, rng, radius=41.5, gap=.125):
    """Un quart de l'enceinte du village : muret de terre ondulant, contreforts et bornes de lumière."""
    a0, a1 = gap, math.pi / 2 - gap
    n = 72 if F["plein"] else 30
    verts, faces = [], []
    top = lambda t: 1.02 + .16 * math.sin(t * 9 * math.pi) ** 2
    for k in range(n + 1):
        t = k / n
        a, h = a0 + (a1 - a0) * t, top(t)
        for r, z in ((-.42, 0), (-.27, h * .75), (-.16, h), (.16, h), (.27, h * .75), (.42, 0)):
            verts.append(polar(a, radius + r, z))
        if k:
            b = 6 * k
            faces += [(b - 6 + i, b + i, b + i + 1, b - 5 + i) for i in range(5)]
    faces += [tuple(range(6)), tuple(6 * n + i for i in range(6))]
    mesh("muret_corps", verts, faces, m["terre"])
    for f in (-1, 1):
        verts, faces = [], []
        for k in range(n + 1):
            a = a0 + (a1 - a0) * k / n
            verts += [polar(a, radius + f * .445, 0), polar(a, radius + f * .40, .34)]
            if k:
                faces.append((2 * k - 2, 2 * k, 2 * k + 1, 2 * k - 1))
        mesh("muret_pied", verts, faces, m["argile"])
    tube("muret_filet", [[polar(a0 + (a1 - a0) * k / 72, radius, top(k / 72) + .015) for k in range(73)]], .045, m["laiton"])
    for i in range(10):
        t = i / 9
        at = polar(a0 + (a1 - a0) * t, radius)
        tall = 1.95 if i in (0, 9) else 1.55
        lathe(f"muret_contrefort_{i}", [(.62, 0), (.5, .5), (.38, tall * .8), (.24, tall), (0, tall + .1)], m["terre"], 32).location = at
        b = vent.band(f"muret_cercle_{i}", .43, .09, .05, m["laiton"])
        b.location = at + Vector((0, 0, tall * .7))
        if i % 3 == 0:
            vent.crystal(f"muret_cristal_{i}", at + Vector((0, 0, tall + .36)), .1, .42, m["cristal"])


def _basket(name, at, r, h, m, fill, rng):
    ob = lathe(name, [(r * .72, 0), (r * .95, h * .5), (r, h), (r * .92, h), (r * .85, h * .7)], m["corde"], 36)
    ob.location = at
    heap = lathe(name + "_tas", [(r * .92, h * .86), (r * .6, h * 1.12), (r * .25, h * 1.3), (0, h * 1.34)], m[fill], 36)
    heap.location = at
    ob = tube(name + "_bord", [[polar(TAU * i / 32, r, h) for i in range(32)]], .022, m["bois"], closed=True)
    ob.location = at


def stall(m, rng, cloth, other, goods):
    """Étal : une voile bombée sur deux arcs de laiton, un comptoir et ses marchandises."""
    nu, nv = (18, 12) if F["plein"] else (12, 5)

    def sail(u, v):
        x = (u - .5) * 3.9
        lift = .55 * math.sin(math.pi * u) + .34 * math.sin(math.pi * v)
        return Vector((x * (1 - .1 * v), -1.75 + 3.0 * v, 2.12 + lift + .62 * v - .32 * abs(2 * u - 1) ** 3 * (1 - v)))

    strips = {cloth: ([], []), other: ([], [])}
    for i in range(nu):
        verts, faces = strips[cloth if (i * 6 // nu) % 2 == 0 else other]
        b = len(verts)
        for j in range(nv + 1):
            verts += [sail(i / nu, j / nv), sail((i + 1) / nu, j / nv)]
            if j:
                faces.append((b + 2 * j - 2, b + 2 * j - 1, b + 2 * j + 1, b + 2 * j))
    for key, (verts, faces) in strips.items():
        mesh("etal_voile_" + key, verts, faces, m[key])
    for v in (0, 1):
        tube(f"etal_ourlet_{v}", [[sail(k / 24, v) for k in range(25)]], .035, m["laiton"])
        for s in (0, 1):
            head = sail(s, v)
            foot = Vector((head.x * 1.02, head.y * .92, 0))
            tube(f"etal_mat_{v}{s}", [smooth_path([foot, foot.lerp(head, .5) + Vector((math.copysign(.12, head.x), 0, 0)), head], 10)],
                 .05, m["bois"])
            lathe(f"etal_pied_{v}{s}", [(.17, 0), (.15, .12), (.07, .2)], m["laiton"], 24).location = foot
    fringe = []
    for i in range(13):
        p, q = sail(i / 13, 0), sail((i + 1) / 13, 0)
        fringe += [p, q, p.lerp(q, .5) + Vector((0, -.03, -.24))]
    mesh("etal_frange", fringe, [(3 * i, 3 * i + 1, 3 * i + 2) for i in range(13)], m["ocre"], False)
    # Comptoir : plateau de bois sur deux caissons de terre, nappe sur le devant.
    box("etal_plateau", (0, -.35, .92), (3.0, 1.15, .09), m["bois"])
    for s in (-1, 1):
        loft(f"etal_caisson_{s}", [(Vector((s * 1.1, -.35, z)), hx, .46) for z, hx in ((0, .36), (.45, .3), (.88, .33))], m["terre"], power=5)
    drape = [Vector((x, -.945, z)) for x in (-.72, .72) for z in (.96, .3)]
    mesh("etal_nappe", drape, [(0, 2, 3, 1)], m[cloth], False)
    tiles("etal_nappe_motif", lambda x, z, lift: Vector((x, -.945 - lift, z)),
          [[(x - .2, .6), (x, .42), (x + .2, .6), (x, .78)] for x in (-.44, 0, .44)], .012, m["blanc"])
    if goods == "grains":
        for i, (x, y, r, fill) in enumerate(((-1.15, -.4, .27, "mil"), (-.5, -.5, .24, "piment"), (.1, -.35, .28, "sorgho"), (.72, -.5, .23, "mil"), (1.2, -.3, .22, "piment"))):
            _basket(f"etal_panier_{i}", Vector((x, y, .965)), r, .24, m, fill, rng)
        for i, (x, y, r) in enumerate(((-1.75, -.9, .36), (1.8, -.75, .4), (1.55, .35, .33))):
            _basket(f"etal_grand_{i}", Vector((x, y, 0)), r, .52, m, ("sorgho", "mil", "piment")[i], rng)
    else:
        for i in range(9):
            key = ("indigo", "etoffe", "ocre", "blanc", "piment")[i % 5]
            level, k = (0, i) if i < 5 else (1, i - 5)
            at = Vector((-1.12 + .3 * k + .15 * level, -.35, 1.1 + .23 * level))
            ob = lathe(f"etal_rouleau_{i}", [(0, -.48), (.13, -.48), (.13, .48), (0, .48)], m[key], 28)
            ob.location, ob.rotation_euler = at, Euler((math.pi / 2, 0, 0))
        for i in range(4):
            box(f"etal_pile_{i}", (.95, -.35, 1.01 + .085 * i), (.62, .56, .075), m[("etoffe", "blanc", "indigo", "ocre")[i]], (0, 0, rng.gauss(0, .06)))
        for i, (x, y, r) in enumerate(((-1.8, -.7, .3), (1.8, -.6, .26))):
            lathe(f"etal_jarre_{i}", [(r * .6, 0), (r, .28), (r * .95, .5), (r * .45, .74), (r * .55, .84), (r * .4, .82)], m["argile"], 36).location = (x, y, 0)
    vent.crystal("etal_lampe", Vector((0, .1, 2.35)), .07, .28, m["cristal"])
    tube("etal_fil", [[Vector((0, .1, 2.5)), sail(.5, .62)]], .008, m["laiton"])


def well(m, rng):
    """Puits du vent : trois bras de laiton portent une vasque qui flotte ; l'eau monte en filet."""
    for row in range(3):
        n = 15
        for i in range(n):
            a = TAU * (i + .5 * (row % 2)) / n
            box(f"puits_pierre_{row}_{i}", polar(a, 1.02, .14 + .27 * row), (.36, .40 * rng.uniform(.93, 1), .25), m["pierre"],
                (rng.gauss(0, .02), 0, a + rng.gauss(0, .02)), .04)
    lathe("puits_margelle", [(.8, .8), (.8, .93), (1.24, .93), (1.27, .87), (1.22, .8)], m["terre"], 72)
    vent.ring("puits_margelle_filet", 1.03, .03, m["laiton"]).location = (0, 0, .945)
    lathe("puits_fond", [(.86, .05), (.86, .85)], m["noir"], 48)
    lathe("puits_eau", [(.85, .5), (0, .5)], m["eau"], 48)
    for i in range(3):
        a = TAU * i / 3 + .5
        path = [polar(a, r, z) for r, z in ((1.24, .5), (1.52, 1.1), (1.42, 1.9), (1.0, 2.5))]
        tube(f"puits_bras_{i}", [smooth_path(path, 24)], .06, m["laiton"])
        vent.crystal(f"puits_bout_{i}", polar(a, .93, 2.62), .07, .3, m["cristal"])
        lathe(f"puits_ancre_{i}", [(.24, 0), (.2, .3), (.13, .55)], m["pierre"], 20).location = polar(a, 1.4, 0)
    # La vasque et ce qu'elle tient montent et descendent doucement.
    lathe("vasque_coupe", [(0, 1.75), (.22, 1.78), (.5, 1.93), (.68, 2.16), (.72, 2.2), (.66, 2.19)], m["laiton"], 56)
    lathe("vasque_eau", [(.64, 2.13), (.3, 2.16), (0, 2.18)], m["eau"], 40)
    hub = vent.empty("vasque_anneau", (0, 0, 2.02), (.12, .08, 0))
    for ob in (vent.band("vasque_cercle", .92, .1, .04, m["laiton"]), vent.ring("vasque_filet", .95, .012, m["veine"])):
        ob.parent = hub
    vent.wind("puits_filet", m, (0, 0, 0), .3, .1, .52, 1.76, 1.6, 3)
    for i, (x, y, r) in enumerate(((1.75, -.7, .24), (1.45, -1.2, .19), (-1.7, .5, .22))):
        lathe(f"puits_jarre_{i}", [(r * .6, 0), (r, .26), (r * .95, .46), (r * .42, .66), (r * .54, .76), (r * .4, .74)], m["argile"], 32).location = (x, y, 0)


def bridge(m, rng, long=23.0, wide=3.6):
    """Pont du ravin : tablier de bois porté par deux arcs de laiton et trois cristaux. Dessus à z = 0."""
    count = 44 if F["plein"] else 30
    for i in range(count):
        x = -long / 2 + long * (i + .5) / count
        box(f"pont_planche_{i}", (x, rng.uniform(-.05, .05), -.06), (long / count * .93, wide * rng.uniform(.97, 1.02), .12), m["bois"], (0, 0, rng.gauss(0, .006)))
    for y in (-1.35, 0, 1.35):
        box("pont_longeron", (0, y, -.24), (long, .2, .24), m["bois"])
    for s in (-1, 1):
        y = s * (wide / 2 + .12)
        arch = lambda t: Vector((-long / 2 + long * t, y + s * .5 * math.sin(math.pi * t), -.5 + 3.3 * math.sin(math.pi * t)))
        tube(f"pont_arc_{s}", [[arch(k / 48) for k in range(49)]], .1, m["laiton"], res=4)
        tube(f"pont_arc_seve_{s}", [[arch(k / 48) + Vector((0, 0, .11)) for k in range(4, 45)]], .02, m["veine"])
        ties, posts = [], []
        for k in range(1, 14):
            t = k / 14
            p = arch(t)
            ties.append([p, Vector((p.x, s * wide / 2, -.1))])
        tube(f"pont_suspentes_{s}", ties, .022, m["corde"])
        for k in range(9):
            x = -9.4 + 18.8 * k / 8
            posts.append([Vector((x, s * 1.75, -.3)), Vector((x, s * 1.75, 1.0))])
        tube(f"pont_poteaux_{s}", posts, .055, m["bois"])
        rails = []
        for z, sag in ((.95, .1), (.5, .07)):
            line = []
            for k in range(8):
                for j in range(6):
                    t = j / 6
                    line.append(Vector((-9.4 + 2.35 * (k + t), s * 1.75, z - sag * 4 * t * (1 - t))))
            rails.append(line + [Vector((9.4, s * 1.75, z))])
        tube(f"pont_cordes_{s}", rails, .026, m["corde"])
        # Culées de pierre, et mâts à fanion à chaque bout.
        for e in (-1, 1):
            loft(f"pont_culee_{s}_{e}", [(Vector((e * (long / 2 - .3), s * 2.25, z)), h, h) for z, h in
                                         ((-1.6, .75), (.5, .6), (.95, .5), (1.05, .36))], m["pierre"], power=5)
            foot = Vector((e * (long / 2 - .3), s * 2.25, 1.0))
            tube(f"pont_mat_{s}_{e}", [smooth_path([foot, foot + Vector((e * .15, s * .1, 1.7)), foot + Vector((-e * .1, s * .3, 3.3))], 14)], .055, m["laiton"])
            tip = foot + Vector((-e * .1, s * .3, 3.2))
            mesh(f"pont_flamme_{s}_{e}", [tip, tip - Vector((0, 0, .75)), tip + Vector((.55, .1, -.5)), tip + Vector((1.25, .02, -.72)), tip + Vector((.6, .1, -.12))],
                 [(0, 1, 2, 4), (4, 2, 3)], m["indigo" if s * e > 0 else "ocre"], False)
            vent.crystal(f"pont_borne_{s}_{e}", foot + Vector((-e * .1, s * .3, 3.55)), .08, .32, m["cristal"])
    for i, x in enumerate((-6.2, 0, 6.2)):
        vent.crystal(f"pont_porteur_{i}", Vector((x, 0, -1.35)), .34, 1.3, m["braise"])
        hub = vent.empty(f"pont_roue_{i}", (x, 0, -1.25), (.1, .06, 0))
        for ob in (vent.band(f"pont_cercle_{i}", 1.25, .2, .07, m["laiton"]), vent.ring(f"pont_lueur_{i}", 1.3, .02, m["veine"])):
            ob.parent = hub
        tube(f"pont_griffe_{i}", [[Vector((x + dx, dy, -.35)), Vector((x + dx * .55, dy * .55, -.8)), Vector((x, 0, -.7))]
                                  for dx in (-.9, .9) for dy in (-1.2, 1.2)], .05, m["laiton"])
