"""Science du vent (Hautes Savanes) : anneaux en lévitation, couronne de verre, tour à voiles, lampes."""
import math

import bpy
from mathutils import Euler, Vector

from pieces import F, TAU, Petal, lathe, mesh, modifier, polar, smooth_path, tube


def empty(name, at, turn=(0, 0, 0)):
    ob = bpy.data.objects.new(name, None)
    ob.location, ob.rotation_euler = at, Euler(turn)
    bpy.context.collection.objects.link(ob)
    return ob


def ring(name, r, thick, mat, n=128):
    return tube(name, [[polar(TAU * i / n, r) for i in range(n)]], thick, mat, closed=True, res=4)


def band(name, r, width, thick, mat):
    """Anneau plat, comme un cercle de tonneau, aux bords adoucis."""
    h, t = width / 2, thick / 2
    ob = lathe(name, [(r - t, -h), (r + t, -h), (r + t, h), (r - t, h), (r - t, -h)], mat, 128)
    modifier(ob, "BEVEL", width=thick * .3, segments=2, limit_method="ANGLE")
    return ob


def crystal(name, at, r, h, mat):
    verts = [at + Vector((0, 0, h * .58)), at - Vector((0, 0, h * .42))]
    for z, k in ((h * .16, 1.0), (-h * .08, .92)):
        verts += [at + polar(TAU * i / 6, r * k, z) for i in range(6)]
    faces = [(0, 2 + i, 2 + (i + 1) % 6) for i in range(6)]
    faces += [(2 + i, 8 + i, 8 + (i + 1) % 6, 2 + (i + 1) % 6) for i in range(6)]
    faces += [(1, 8 + (i + 1) % 6, 8 + i) for i in range(6)]
    ob = mesh(name, verts, faces, mat, smooth=False)
    modifier(ob, "BEVEL", width=r * .05, segments=2)
    return ob


def sphere(prefix, at, r, m, tilt=.5):
    """Cristal tenu par le vent, au cœur de trois anneaux de laiton qui tournent."""
    crystal(prefix + "_cristal", Vector(at), r * .42, r * 1.45, m["braise"])
    for i, (k, turn) in enumerate(((1.0, (tilt, .2, 0)), (.86, (-tilt * 1.4, .5, .4)), (1.18, (.12, -.16, 0)))):
        hub = empty(f"{prefix}_anneau_{i}", at, turn)
        parts = [band(f"{prefix}_cercle_{i}", r * k, r * .11, r * .045, m["laiton"])]
        if F["plein"]:
            parts.append(ring(f"{prefix}_filet_{i}", r * k + r * .03, r * .012, m["veine"]))
        for j in range(4 if F["plein"] else 0):
            bpy.ops.mesh.primitive_uv_sphere_add(radius=r * .07, location=polar(TAU * j / 4 + i, r * k), segments=F["bille"][0], ring_count=F["bille"][1])
            ob = bpy.context.object
            ob.name = f"{prefix}_bille_{i}_{j}"
            ob.data.materials.append(m["laiton"])
            ob.data.shade_smooth()
            parts.append(ob)
        for ob in parts:
            ob.parent = hub


def glass_petals(prefix, m, count, profile, turn=0.0, taper=.45, frame=.026):
    """Couronne de pétales en verre de cristal, sertis dans un cadre et des nervures de laiton."""
    for i in range(count):
        p = Petal(TAU * i / count + turn, TAU / count * .44, profile, taper, .03)
        nu, nv = F["verre"]
        verts = [p.at(u / nu * 2 - 1, v / nv * .99, .02) for v in range(nv + 1) for u in range(nu + 1)]
        faces = [(v * (nu + 1) + u, v * (nu + 1) + u + 1, (v + 1) * (nu + 1) + u + 1, (v + 1) * (nu + 1) + u)
                 for v in range(nv) for u in range(nu)]
        ob = mesh(f"{prefix}_verre_{i}", verts, faces, m["verre"])
        modifier(ob, "SOLIDIFY", thickness=.022)
        side = [p.at(-1, .99 * k / 36, .03) for k in range(37)] + [p.at(1, .99 * (36 - k) / 36, .03) for k in range(37)]
        tube(f"{prefix}_cadre_{i}", [side], frame, m["laiton"], res=4)
        ribs = [[p.at(0, .96 * k / 30, .04) for k in range(31)]]
        for v in (.28, .46, .64) if F["plein"] else ():
            for s in (-1, 1):
                ribs.append([p.at(s * .96 * k / 8, v + .1 * k / 8, .04) for k in range(9)])
        tube(f"{prefix}_nervures_{i}", ribs, frame * .5, m["laiton"])


def lamp(name, at, m, tall=1.5):
    """Lampe de chemin : une coupe de laiton, un cristal qui flotte au-dessus."""
    x, y, z = at
    ob = lathe(name + "_pied", [(.13, 0), (.11, .08), (.035, .16), (.028, tall - .25), (.05, tall - .16),
                                (.17, tall), (.18, tall + .03), (.15, tall + .02), (.0, tall - .1)], m["laiton"], 32)
    ob.location = at
    crystal(name + "_cristal", Vector((x, y, z + tall + .27)), .075, .3, m["cristal"])
    hub = empty(name + "_cercle", (x, y, z + tall + .27), (.35, .2, 0))
    ring(name + "_anneau", .17, .012, m["laiton"], 48).parent = hub


def tower(m, at, tall=15.0, turn=0.0):
    """Tour à voiles : un mât de terre et de laiton, trois étages de voiles qui tournent au vent."""
    root = empty("tour", at, (0, 0, turn))
    parts = [lathe("tour_fut", [(1.5, 0), (1.15, .5), (.8, 3), (.5, tall * .55), (.24, tall), (0, tall + .1)], m["terre"], 48)]
    for z, r in ((.55, 1.17), (3, .82), (tall * .55, .53), (tall * .8, .37)):
        b = band("tour_cercle", r + .03, .16, .1, m["laiton"])
        b.location.z = z
        parts.append(b)
    for level, (z, size) in enumerate(((tall * .5, 4.4), (tall * .71, 3.5), (tall * .89, 2.6))):
        hub = empty(f"tour_moyeu_{level}", (0, 0, z), (0, 0, level * .7))
        hub.parent = root
        hoop = band(f"tour_roue_{level}", size * .98, .14, .09, m["laiton"])
        hoop.parent = hub
        glow = ring(f"tour_lumiere_{level}", size * 1.01, .03, m["veine"])
        glow.parent = hub
        for i in range(6):
            a = TAU * i / 6
            verts, faces = [], []
            steps = 12 if F["plein"] else 6
            for k in range(steps + 1):
                t = k / steps
                c = polar(a + .5 * t * t, .5 + (size - .55) * t, .15)
                h = size * .36 * math.sin(math.pi * (.12 + .8 * t)) ** .8
                belly = polar(a + math.pi / 2, .34 * math.sin(math.pi * t))
                verts += [c - Vector((0, 0, h * .35)), c + belly + Vector((0, 0, h * .3)), c + Vector((0, 0, h))]
                if k:
                    b = 3 * k
                    faces += [(b - 3, b, b + 1, b - 2), (b - 2, b + 1, b + 2, b - 1)]
            sail = mesh(f"tour_voile_{level}_{i}", verts, faces, m["indigo"] if (i + level) % 2 else m["toile"])
            modifier(sail, "SUBSURF", levels=1, render_levels=1)
            modifier(sail, "SOLIDIFY", thickness=.03)
            sail.parent = hub
            spar = tube(f"tour_vergue_{level}_{i}", [verts[0::3], verts[2::3]], .045, m["laiton"])
            spar.parent = hub
    for ob in parts:
        ob.parent = root
    sphere("tour_tete", (0, 0, 0), .85, m)
    top = empty("tour_sommet", (0, 0, tall + 1.1))
    top.parent = root
    for ob in list(bpy.data.objects):
        if ob.name.startswith("tour_tete") and ob.parent is None:
            ob.parent = top


def wind(name, m, at, r0, r1, z0, z1, turns=1.1, arms=4):
    """Souffle visible : filets de lumière très fins qui montent en spirale."""
    paths = []
    for i in range(arms):
        paths.append([Vector(at) + polar(TAU * (i / arms + turns * k / 60), r0 + (r1 - r0) * k / 60, z0 + (z1 - z0) * k / 60)
                      for k in range(61)])
    cu = tube(name, paths, .006, m["souffle"])
    for sp in cu.data.splines:
        for k, p in enumerate(sp.points):
            p.radius = math.sin(math.pi * k / 60) + .02
    return cu


def plume(name, spot, m, r=.4, frame=True):
    """La plume du vent, motif d'Ekondo : un éventail de vanneuse qui lance ses grains, dans une goutte.

    `spot(x, y, lift)` pose un point du dessin (mètres) sur un mur ou un vantail."""
    if frame:
        drop = []
        for i in range(48):
            a = TAU * i / 48
            wide = r * .92 * math.sin(a) * (1 - .32 * math.cos(a))
            drop.append(spot(wide, r * 1.12 * -math.cos(a), .02))
        tube(name + "_goutte", [drop], .03, m["laiton"], closed=True, res=4)
    veins, light, tips = [], [], []
    for i in range(7):
        a = (i - 3) * .36
        long = r * (1.34 - .035 * (i - 3) ** 2)
        ray = lambda q, da=0.0: spot(math.sin(a + da) * q, -r * .72 + math.cos(a + da) * q, .015)
        veins.append([ray(long * (.16 + .62 * k / 8)) for k in range(9)])
        tips.append([ray(long * .8), ray(long * .92, .075), ray(long * 1.06), ray(long * .92, -.075)])
    arc = [spot(math.sin(b) * r * .62, -r * .72 + math.cos(b) * r * .62, .015) for b in [-1.2 + 2.4 * k / 20 for k in range(21)]]
    veins.append(arc)
    light.append([spot(math.sin(b) * r * .5, -r * .72 + math.cos(b) * r * .5, .012) for b in [-1.15 + 2.3 * k / 20 for k in range(21)]])
    verts = [p for tip in tips for p in tip]
    mesh(name + "_grains", verts, [(4 * k, 4 * k + 1, 4 * k + 2, 4 * k + 3) for k in range(7)], m["veine"], smooth=False)
    tube(name + "_plumes", veins, .016, m["laiton"])
    tube(name + "_seves", light, .013, m["veine"])
    ob = crystal(name + "_grain", Vector((0, 0, 0)), r * .11, r * .34, m["cristal"])
    ob.location = spot(0, -r * .72, .03)


def sliding_door(name, m, half, spring, rise, y, ajar=.17):
    """Deux vantaux de laiton cintrés, entrouverts sur la lueur du foyer."""
    n = 10
    for s in (-1, 1):
        verts, faces = [], []
        for k in range(n + 1):
            x = half * k / n
            h = spring + rise * math.sqrt(max(0, 1 - (x / half) ** 2))
            verts += [Vector((s * x, 0, .1)), Vector((s * x, 0, h))]
            if k:
                b = 2 * k
                faces.append((b - 2, b, b + 1, b - 1))
        leaf = [mesh(f"{name}_vantail_{s}", verts, faces, m["bronze"], smooth=False)]
        modifier(leaf[0], "SOLIDIFY", thickness=.06, offset=0.0)
        edge = [verts[2 * k + 1] + Vector((0, -.04, 0)) for k in range(n + 1)]
        leaf.append(tube(f"{name}_chant_{s}", [[Vector((s * .02, -.04, .1))] + edge], .024, m["laiton"]))
        leaf.append(tube(f"{name}_fente_{s}", [[Vector((s * .05, -.045, .3)), Vector((s * .05, -.045, spring + rise * .82))]], .012, m["veine"]))
        rays = [[Vector((s * .05, -.04, spring * .55)), Vector((s * half * .93 * math.cos(a), -.04, spring * .55 + half * 1.25 * math.sin(a)))]
                for a in (-.95, -.5, 0, .5, .95)]
        leaf.append(tube(f"{name}_rayons_{s}", rays, .018, m["laiton"]))
        for ob in leaf:
            ob.location = (s * half * ajar, y, 0)
