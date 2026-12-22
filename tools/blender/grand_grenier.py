"""Le Grand Grenier : repère de toute la région, le grenier du village à l'échelle d'une citadelle.

Un tambour de terre, une jarre géante que le vent tient au-dessus, une couronne de pales ; deux
greniers posés l'encadrent ; une enceinte à contreforts. Origine : centre de l'enceinte, façade -Y."""
import math

from mathutils import Vector

import vent
from lieux_vent import band_of_lozenges, box, loft, pennants, tiles
from pieces import F, TAU, lathe, mesh, modifier, polar, smooth_path, tube
from savanes import DOOR, _frieze, _ring, _roof, _studs

HEART = Vector((0, 5, 0))


def _radius(points):
    def at(z):
        for (r0, z0), (r1, z1) in zip(points, points[1:]):
            if z0 <= z <= z1:
                return r0 + (r1 - r0) * (z - z0) / max(1e-6, z1 - z0)
        return points[-1][0]
    return at


def _place(before, at):
    import bpy
    for ob in set(bpy.data.objects) - before:
        if ob.parent is None:
            ob.location += at


def _pegs(name, radius, rows, count, reach, thick, mat, door=0.0):
    paths = []
    for k, z in enumerate(rows):
        for i in range(count):
            a = TAU * (i + .5 * (k % 2)) / count
            if door and abs(math.remainder(a - DOOR, TAU)) < door:
                continue
            paths.append([polar(a, radius(z) - .1, z), polar(a, radius(z) + reach, z + .06)])
    tube(name, paths, thick, mat)


def heart(m, rng):
    """Le grenier central, 30 m avec son cristal."""
    never = lambda a, w: False
    drum = [(7.2, 0), (6.7, .8), (6.3, 3.2), (6.2, 5.0), (5.7, 5.7), (4.6, 5.9), (4.4, 5.6)]
    rad = _radius(drum[:4])
    lathe("coeur_tambour", drum, m["terre"], 160)
    lathe("coeur_argile", [(7.24, 0), (6.76, .8), (6.68, 1.15)], m["argile"], 160)
    away = lambda a, w: abs(math.remainder(a - DOOR, TAU)) < .3 + w
    _frieze("coeur_frise", rad, m, 3.35, 4.65, 26, away)
    for z in (3.25, 4.75):
        _ring("coeur_filet", rad(z) + .04, z, .07, m["laiton"], .32)
    _pegs("coeur_bois", rad, (2.1,), 22, .7, .1, m["bois"], .34)
    # Contreforts en côtes, qui montent du sol au bord du tambour.
    for i in range(12):
        a = TAU * (i + .5) / 12
        if abs(math.remainder(a - DOOR, TAU)) < .3:
            continue
        lathe(f"coeur_contrefort_{i}", [(.95, 0), (.75, 1.6), (.5, 4.6), (.34, 6.3), (0, 6.6)], m["terre"], 28).location = polar(a, 6.75)
    # Porte : grand arc de laiton sur la lueur du dedans.
    half, spring = 1.5, 2.3
    curve = [Vector((-half * math.cos(math.pi * k / 20), 0, spring + 1.35 * math.sin(math.pi * k / 20))) for k in range(21)]
    outline = [Vector((-half, 0, 0))] + curve + [Vector((half, 0, 0))]
    front = Vector((0, -7.28, 0))
    loft("coeur_porche", [(Vector((0, -6.3, z)), hx, 1.0) for z, hx in ((0, 2.5), (2.4, 2.35), (4.2, 2.1), (5.0, 1.5), (5.25, .9))], m["terre"], power=4.5)
    mesh("coeur_lueur", [p + front + Vector((0, -.04, 0)) for p in outline], [tuple(range(len(outline)))], m["foyer"], False)
    tube("coeur_arc", [[p + front + Vector((0, -.08, 0)) for p in outline]], .16, m["laiton"], res=4)
    tube("coeur_arc_double", [[Vector((p.x * 1.2, p.y, p.z + .26)) + front for p in outline]], .07, m["laiton"])
    leaf = [Vector((x, 0, z)) + front + Vector((0, -.07, 0)) for x, z in ((-half, 0), (-.42, 0), (-.42, 3.5), (-half, spring))]
    mesh("coeur_vantail", leaf + [Vector((-p.x, p.y, p.z)) for p in leaf], [(0, 1, 2, 3), (7, 6, 5, 4)], m["bronze"], False)
    _studs("coeur_arc_grains", [(Vector((p.x * 1.1, p.y - .2, p.z + .13)) + front, DOOR) for p in curve[::2]], .08, m["veine"])
    # Berceau : laiton, lumière et souffle entre le tambour et la jarre.
    for z, r, w in ((6.0, 4.9, .3), (6.45, 4.2, .22)):
        vent.band("coeur_berceau", r, w, .16, m["laiton"]).location = (0, 0, z)
    vent.ring("coeur_berceau_seve", 4.95, .06, m["veine"]).location = (0, 0, 6.2)
    lathe("coeur_foyer", [(4.3, 5.75), (0, 5.75)], m["foyer"], 64)
    vent.crystal("coeur_porteur", Vector((0, 0, 6.35)), .9, 1.9, m["cristal"])
    lift = 7.1
    shape = smooth_path([(.6, 0, 0), (3.0, 0, .5), (5.4, 0, 2.6), (6.1, 0, 5.4), (5.3, 0, 8.4), (3.9, 0, 10.2)], 44)
    jar = _radius([(p.x, p.z + lift) for p in shape])
    lathe("coeur_jarre", [(p.x, p.z + lift) for p in shape], m["terre"], 176)
    lathe("coeur_coupe", [(p.x + .06, p.z + lift - .04) for p in shape[:13]] + [(shape[12].x, shape[12].z + lift)], m["laiton"], 120)
    _frieze("coeur_grande_frise", jar, m, lift + 4.4, lift + 6.6, 20, never)
    _frieze("coeur_haute_frise", jar, m, lift + 8.3, lift + 9.3, 24, never)
    for z in (4.2, 6.8, 8.15, 9.45):
        _ring("coeur_jarre_filet", jar(lift + z) + .05, lift + z, .09, m["laiton"])
    ribs = [[polar(TAU * i / 12, jar(lift + z) + .04, lift + z) for z in [1.6 + 2.5 * k / 12 for k in range(13)]] for i in range(12)]
    tube("coeur_cotes", ribs, .09, m["laiton"])
    tube("coeur_veines", [[p + polar(TAU * i / 12, .09) for p in r[2:]] for i, r in enumerate(ribs)], .03, m["veine"])
    # Plumes du vent, une par quart.
    for i in range(4):
        a = DOOR + TAU * i / 4 + TAU / 8
        vent.plume(f"coeur_plume_{i}", lambda x, y, l, a=a: polar(a + x / 5.6, jar(lift + 7.45 + y) + l * 3, lift + 7.45 + y), m, r=.62)
    # Couronne de pales, qui prend le vent autour de la jarre.
    hub = vent.empty("coeur_couronne", (0, 0, lift + 3.1), (math.radians(4), math.radians(-3), 0))
    ring = [vent.band("coeur_roue", 7.3, .42, .16, m["laiton"]), vent.ring("coeur_roue_seve", 7.42, .05, m["veine"]),
            vent.band("coeur_roue_int", 6.7, .22, .1, m["laiton"])]
    count = 18
    for i in range(count):
        a, verts, faces = TAU * i / count, [], []
        steps = 8 if F["plein"] else 4
        for k in range(steps + 1):
            t = k / steps
            w, tw = .85 * math.sin(math.pi * (.16 + .8 * t)), .6 - .3 * t
            c = polar(a + .2 * t * t, 7.35 + 3.1 * t)
            side = Vector((-math.sin(a), math.cos(a), 0)) * math.cos(tw) + Vector((0, 0, math.sin(tw)))
            verts += [c - side * w, c + side * w]
            if k:
                faces.append((2 * k - 2, 2 * k - 1, 2 * k + 1, 2 * k))
        ring.append(mesh(f"coeur_pale_{i}", verts, faces, m[("indigo", "toile", "laiton")[i % 3]]))
        ring.append(tube(f"coeur_vergue_{i}", [verts[0::2]], .06, m["laiton"]))
    for ob in ring:
        ob.parent = hub
    # Toit-fleur, couronne de verre, et le cristal que tout le pays voit.
    low = [(6.4, lift + 9.0), (4.9, lift + 10.6), (3.6, lift + 12.2), (2.9, lift + 13.8), (2.95, lift + 15.2), (4.3, lift + 16.8)]
    _roof("coeur_toit", m, rng, 12, low, 2600, turn=DOOR + TAU / 24, spine=.075, taper=.5)
    high = [(3.2, lift + 12.6), (2.4, lift + 14.2), (2.0, lift + 15.8), (2.2, lift + 17.4), (3.3, lift + 19.0)]
    vent.glass_petals("coeur_verre", m, 10, high, DOOR, frame=.07)
    vent.sphere("coeur_astre", (0, 0, 27.4), 2.0, m)


def side(prefix, m, rng, at, r, tall):
    """Grenier posé : jarre de terre, bois d'échafaudage, toit de chaume et cristal."""
    import bpy
    before = set(bpy.data.objects)
    body = tall * .72
    prof = [(r * 1.0, 0), (r * .92, .6), (r * 1.04, body * .35), (r * 1.0, body * .65), (r * .74, body)]
    rad = _radius(prof)
    lathe(prefix + "_corps", [(p.x, p.z) for p in smooth_path([(a, 0, b) for a, b in prof], 28)], m["terre"], 112)
    lathe(prefix + "_argile", [(r * 1.015, 0), (r * .945, .6), (r * .975, 1.4)], m["argile"], 112)
    _frieze(prefix + "_frise", lambda z: rad(z) + .06, m, body * .62, body * .78, 16, lambda a, w: False)
    for z in (body * .6, body * .8):
        _ring(prefix + "_filet", rad(z) + .1, z, .06, m["laiton"])
    _pegs(prefix + "_bois", rad, (body * .28, body * .46), 12, .6, .08, m["bois"])
    roof = [(r * 1.25, body - .5), (r * .85, body + tall * .09), (r * .5, body + tall * .19), (r * .36, body + tall * .26), (r * .6, body + tall * .34)]
    _roof(prefix + "_toit", m, rng, 8, roof, 900, spine=.045, taper=.5)
    vent.sphere(prefix + "_astre", (0, 0, tall + .7), .8, m)
    _place(before, Vector(at))


def rampart(m, rng):
    """Enceinte 42 × 38 m : murs fuyants, contreforts coiffés, porte à deux tours."""
    lines = [((-20.5, 19), (20.5, 19)), ((-20.5, -19), (-20.5, 19)), ((20.5, -19), (20.5, 19)), ((-20.5, -19), (-5.2, -19)), ((5.2, -19), (20.5, -19))]
    done = set()
    for k, (a, b) in enumerate(lines):
        a, b = Vector((*a, 0)), Vector((*b, 0))
        along = (b - a).normalized()
        out = Vector((along.y, -along.x, 0))
        verts, faces = [], []
        n = max(2, round((b - a).length / 1.6))
        for i in range(n + 1):
            p, h = a.lerp(b, i / n), 6.2 + (.5 if i % 2 else 0)
            for r, z in ((-.95, 0), (-.62, h * .8), (-.4, h), (.4, h), (.62, h * .8), (.95, 0)):
                verts.append(p + out * r + Vector((0, 0, z)))
            if i:
                q = 6 * i
                faces += [(q - 6 + j, q + j, q + j + 1, q - 5 + j) for j in range(5)]
        mesh(f"mur_{k}", verts, faces, m["terre"])
        for f in (-1, 1):
            foot = [a + out * f * .99, b + out * f * .99, b + out * f * .87 + Vector((0, 0, 1.2)), a + out * f * .87 + Vector((0, 0, 1.2))]
            mesh(f"mur_argile_{k}_{f}", foot, [(0, 1, 2, 3)], m["argile"], False)
            tube(f"mur_filet_{k}_{f}", [[a + out * f * .74 + Vector((0, 0, 4.6)), b + out * f * .74 + Vector((0, 0, 4.6))]], .06, m["laiton"])
        pegs = []
        for i in range(n):
            p = a.lerp(b, (i + .5) / n)
            pegs += [[p + out * f * .6 + Vector((0, 0, 3.4)), p + out * f * 1.35 + Vector((0, 0, 3.46))] for f in (-1, 1)]
        tube(f"mur_bois_{k}", pegs, .075, m["bois"])
        many = max(1, round((b - a).length / 5.1))
        for i in range(many + 1):
            p = a.lerp(b, i / many)
            key = (round(p.x), round(p.y))
            if key in done:
                continue
            done.add(key)
            corner = i in (0, many)
            tall, wide = (9.0, 1.7) if corner else (7.6, 1.15)
            lathe(f"mur_contrefort_{k}_{i}", [(wide, 0), (wide * .84, 1.2), (wide * .62, tall * .75), (wide * .42, tall * .92), (0, tall)], m["terre"], 36).location = p
            if corner:
                hoop = vent.band(f"mur_cercle_{k}_{i}", wide * .72, .16, .1, m["laiton"])
                hoop.location = p + Vector((0, 0, tall * .7))
                vent.crystal(f"mur_cristal_{k}_{i}", p + Vector((0, 0, tall + .7)), .2, .9, m["cristal"])
    # Porte : arc de laiton entre les deux tours, frise au-dessus du passage.
    beam = [(Vector((0, -19, z)), 5.0, d) for z, d in ((5.7, .7), (6.6, .74), (7.5, .6), (7.8, .4))]
    loft("entree_linteau", beam, m["terre"], power=8)
    for f in (-1, 1):
        spot = lambda x, z, lift, f=f: Vector((-f * x, -19 + f * (.72 + lift), z))
        band_of_lozenges(f"entree_{f}", spot, m, 6.65, 4.0, 1.1, 9)
    arch = [Vector((-4.1 * math.cos(math.pi * k / 24), -19, 3.4 + 2.2 * math.sin(math.pi * k / 24))) for k in range(25)]
    arch = [Vector((-4.1, -19, 0))] + arch + [Vector((4.1, -19, 0))]
    for y in (-.6, .6):
        tube(f"entree_arc_{y}", [[p + Vector((0, y, 0)) for p in arch]], .13, m["laiton"], res=4)
    pennants("entree_fanions", Vector((-5, -19.9, 6.0)), Vector((5, -19.9, 6.0)), .8, 15, m, .55, .03)


def citadel(m, rng):
    import bpy
    before = set(bpy.data.objects)
    heart(m, rng)
    _place(before, HEART)
    side("ouest", m, rng, (-11.8, 9.5, 0), 3.2, 13.5)
    side("est", m, rng, (11.8, 9.5, 0), 3.2, 15.5)
    rampart(m, rng)
