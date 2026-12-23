"""Le toit de la tour à vent : dallage en rose des vents, parapet, grande roue, et la cage des cristaux volés.

Repère : mètres, Z vers le haut, l'escalier côté -Y, la roue et la cage au fond (+Y)."""
import math

from mathutils import Vector

import vent
from lieux_vent import sweep
from pieces import F, TAU, lathe, mesh, polar, smooth_path, tube


def _wheel(m, at, size, sails):
    """Grande roue dressée : un cercle de laiton, des voiles rouges de la Lance."""
    hub = vent.empty("toit_roue", at, (math.pi / 2, 0, 0))
    parts = [vent.band("toit_roue_cercle", size, .2, .12, m["laiton"]), vent.ring("toit_roue_lumiere", size * 1.03, .035, m["veine"]),
             vent.band("toit_roue_moyeu", .5, .3, .1, m["laiton"])]
    for i in range(sails):
        a, verts, faces = TAU * i / sails, [], []
        steps = 10 if F["plein"] else 5
        for k in range(steps + 1):
            t = k / steps
            c = polar(a + .42 * t * t, .5 + (size - .55) * t)
            side = polar(a + math.pi / 2, size * .26 * math.sin(math.pi * (.1 + .82 * t)) ** .8)
            verts += [c, c + side * .5 + Vector((0, 0, .3 * math.sin(math.pi * t))), c + side]
            if k:
                b = 3 * k
                faces += [(b - 3, b, b + 1, b - 2), (b - 2, b + 1, b + 2, b - 1)]
        parts += [mesh(f"toit_voile_{i}", verts, faces, m["garance"] if i % 2 else m["toile"]), tube(f"toit_vergue_{i}", [verts[0::3]], .06, m["laiton"])]
    for ob in parts:
        ob.parent = hub


def _cage(m, rng, at):
    """Cage de laiton où s'entassent les cristaux pris aux villages."""
    lathe("cage_socle", [(0, .5), (1.75, .5), (1.85, .4), (1.9, .12), (2.3, .12), (2.35, 0)], m["pierre"], 56).location = at
    ribs = [smooth_path([at + polar(TAU * i / 12, 1.6, .5), at + polar(TAU * i / 12, 1.72, 1.7), at + polar(TAU * i / 12, .95, 2.9), at + Vector((0, 0, 3.3))], 14) for i in range(12)]
    tube("cage_cotes", ribs, .05, m["laiton"])
    for z, r in ((.62, 1.66), (1.7, 1.76), (2.55, 1.28)):
        tube(f"cage_cercle_{z}", [[at + polar(TAU * i / 40, r, z) for i in range(40)]], .04, m["laiton"], closed=True)
    for k in range(17):
        a, r = rng.uniform(0, TAU), 1.15 * math.sqrt(rng.random())
        tall = rng.uniform(.5, 1.1) * (1.5 - .6 * r)
        ob = vent.crystal(f"cage_cristal_{k}", Vector((0, 0, 0)), rng.uniform(.12, .22), tall, m["cristal"])
        ob.location, ob.rotation_euler = at + polar(a, r, .55 + tall * .45), (rng.uniform(-.5, .5), rng.uniform(-.5, .5), 0)
    vent.sphere("cage_coeur", (at.x, at.y, at.z + 3.75), .42, m)


def rooftop(m, rng):
    # Dallage : terre polie, cercles de laiton, rose des vents d'indigo et de craie, rigoles de lumière.
    lathe("toit_sol", [(0, .03), (11.7, .03), (11.9, 0)], m["terre"], 96)
    for r in (2.4, 6.2, 10.4):
        tube(f"toit_filet_{r}", [[polar(TAU * i / 90, r, .035) for i in range(90)]], .035, m["laiton"], closed=True)
    for i in range(16):
        a, big = TAU * i / 16, i % 2 == 0
        tip, wide = (6.0 if big else 4.6), (.16 if big else .10)
        for s, key in ((-1, "indigo"), (1, "blanc")):
            mesh(f"toit_rose_{i}_{s}", [polar(a, .4, .045), polar(a + s * wide, 2.6, .045), polar(a, tip, .045)], [(0, 1, 2) if s > 0 else (0, 2, 1)], m[key], False)
    tube("toit_rigoles", [[polar(TAU * i / 8 + TAU / 16, r, .05) for r in (6.4, 8.4, 10.2)] for i in range(8)], .03, m["veine"])
    tube("toit_canal", [[Vector((s * .5, y, .05)) for y in (2.4, 4.6, 6.0)] for s in (-1, 1)], .035, m["veine"])
    # Parapet, ouvert sur l'escalier.
    gap = .27
    prof = [(11.35, 0), (11.4, .8), (11.55, .92), (11.8, .92), (11.95, .8), (12.05, -1.6)]
    lathe("toit_parapet", prof, m["terre"], 96, (-math.pi / 2, gap))
    tube("toit_parapet_filet", [[polar(-math.pi / 2 + gap + (TAU - 2 * gap) * i / 90, 11.37, .72) for i in range(91)]], .035, m["laiton"])
    for i in range(24):
        a = -math.pi / 2 + gap + .06 + (TAU - 2 * gap - .12) * i / 23
        lathe(f"toit_merlon_{i}", [(.3, .85), (.25, 1.2), (.09, 1.75 if i % 3 else 2.05), (0, 1.8 if i % 3 else 2.1)], m["terre"], 20).location = polar(a, 11.68)
        if i % 3 == 0:
            vent.crystal(f"toit_eclat_{i}", polar(a, 11.68, 2.28), .08, .32, m["cristal"])
    _wheel(m, (0, 10.6, 5.6), 4.7, 8)
    _cage(m, rng, Vector((0, 7.9, 0)))
    # Cornes de laiton et étendards de la Lance.
    for s in (-1, 1):
        path = smooth_path([Vector((s * 5.9, 0, 0)), Vector((s * 6.3, 0, 2.6)), Vector((s * 5.6, 0, 5.2)), Vector((s * 4.2, 0, 6.6))], 18)
        horn = sweep(f"toit_corne_{s}", path, [.55 - .5 * k / 18 for k in range(19)], m["terre"])
        horn.location.y = 9.0
        for k, z in enumerate((1.0, 2.6, 4.2)):
            tube(f"toit_corne_cercle_{s}_{k}", [[Vector((s * (6.0 + .1 * k), 9.0, z)) + polar(TAU * i / 24, .5 - .08 * k) for i in range(24)]], .05, m["laiton"], closed=True)
        n = 8 if F["plein"] else 4
        verts = [Vector((s * 8.3 + (u - .5) * 1.3, 8.4 + .12 * math.sin(j * 1.3 + u * 3), 4.6 - 3.3 * j / n - (.35 * abs(u - .5) * 2 if j == n else 0))) for j in range(n + 1) for u in (0, .5, 1)]
        faces = [(3 * j + i, 3 * j + i + 1, 3 * j + i + 4, 3 * j + i + 3) for j in range(n) for i in range(2)]
        mesh(f"toit_etendard_{s}", verts, faces, m["garance"])
        tube(f"toit_hampe_{s}", [[Vector((s * 8.3, 8.4, 0)), Vector((s * 8.3, 8.4, 5.1))], [Vector((s * 8.3 - .8, 8.4, 4.65)), Vector((s * 8.3 + .8, 8.4, 4.65))]], .06, m["bois"])
