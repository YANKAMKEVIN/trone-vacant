"""Nature des Savanes : acacias, baobab, buisson, bois mort, éboulis, termitière, bouche des caves."""
import math

from mathutils import Vector, noise

import vent
from brousse import _lump
from lieux_vent import box, loft, sweep
from pieces import F, TAU, lathe, mesh, polar, smooth_path, tube


def _limb(name, path, r0, r1, mat, seg=20):
    """Branche ronde qui s'affine, dans n'importe quelle direction."""
    n = max(5, round(seg * F["tour"]))
    path = smooth_path(path, 9 if F["plein"] else 4)
    verts, faces = [], []
    side = None
    for k, p in enumerate(path):
        t = (path[min(k + 1, len(path) - 1)] - path[max(k - 1, 0)]).normalized()
        side = (side - t * side.dot(t)).normalized() if side else t.orthogonal().normalized()
        up = t.cross(side)
        r = r0 + (r1 - r0) * (k / (len(path) - 1)) ** .8
        for i in range(n):
            a = TAU * i / n
            verts.append(p + (side * math.cos(a) + up * math.sin(a)) * r * (1 + .12 * math.sin(3 * a + k)))
    for k in range(len(path) - 1):
        faces += [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for i in range(n)]
    faces.append(tuple((len(path) - 1) * n + i for i in range(n)))
    return mesh(name, verts, faces, mat)


def acacia(m, rng, forks=2, lean=.5, tall=6.6, spread=3.1, plates=7):
    """Acacia parasol : tronc fourchu dès le bas, rameaux en éventail, feuillage en nappes étagées."""
    heads = []
    for f in range(forks):
        a = TAU * f / forks + rng.uniform(-.4, .4)
        knee = polar(a, .35 + .5 * lean * rng.random(), tall * rng.uniform(.30, .40))
        _limb(f"acacia_tronc_{f}", [Vector((0, 0, -.4)) + polar(a, .08), polar(a, .22, tall * .16), knee], .30, .17, m["ecorce"], 26)
        count = max(2, plates // forks)
        for b in range(count):
            c = a + (b - (count - 1) / 2) * 1.35 + rng.uniform(-.25, .25)
            reach = spread * rng.uniform(.45, 1.0)
            top = Vector((knee.x, knee.y, 0)) * .6 + polar(c, reach, tall * rng.uniform(.80, .96))
            _limb(f"acacia_branche_{f}_{b}", [knee, knee.lerp(top, .45) + Vector((0, 0, .12 * tall)), top], .13, .035, m["ecorce"], 16)
            heads.append(top)
            twig = top + polar(c + .9, .8, .1)
            _limb(f"acacia_rameau_{f}_{b}", [knee.lerp(top, .7) + Vector((0, 0, .05 * tall)), twig], .05, .02, m["ecorce"], 12)
    heads.append(Vector((0, 0, tall)))
    for i, top in enumerate(heads):
        r = rng.uniform(1.15, 1.7)
        _lump(f"acacia_nappe_{i}", top + Vector((0, 0, .1)), (r, r * rng.uniform(.8, 1.0), .34), m["feuille"], i * 7.3 + tall, .75, True, (18, 8))
        for k in range(3 if F["plein"] else 1):
            at = top + polar(rng.uniform(0, TAU), r * .55, .22 + .1 * k)
            _lump(f"acacia_cime_{i}_{k}", at, (r * .55, r * .5, .26), m["feuille_claire"], i * 3.1 + k, .8, True, (12, 6))


def baobab(m, rng):
    """Baobab, 11 m : tronc ventru et plissé, moignons de branches, rares bouquets."""
    n, levels = max(12, round(72 * F["tour"])), [(0, 2.3), (.5, 2.0), (2.2, 1.85), (4.4, 1.9), (6.2, 1.55), (7.1, 1.0), (7.4, .4)]
    verts = []
    for z, r in levels:
        for i in range(n):
            a = TAU * i / n
            fold = 1 + .10 * math.sin(6 * a + z * .3) + .05 * math.sin(11 * a - z * .5) + (.22 * max(0, math.sin(5 * a)) if z < .3 else 0)
            verts.append(polar(a, r * fold, z - .2))
    faces = [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for k in range(len(levels) - 1) for i in range(n)]
    faces.append(tuple((len(levels) - 1) * n + i for i in range(n)))
    mesh("baobab_tronc", verts, faces, m["ecorce_claire"])
    for i in range(7):
        a = TAU * i / 7 + rng.uniform(-.2, .2)
        root = polar(a, 1.0, rng.uniform(5.9, 6.8))
        tip = polar(a, rng.uniform(3.0, 4.4), rng.uniform(8.6, 10.6))
        _limb(f"baobab_bras_{i}", [root, root.lerp(tip, .5) + polar(a, .4, -.1), tip], .5, .12, m["ecorce_claire"], 24)
        for k in range(3):
            end = tip + polar(a + (k - 1) * .9, rng.uniform(.8, 1.4), rng.uniform(.2, .9))
            _limb(f"baobab_doigt_{i}_{k}", [tip, tip.lerp(end, .5) + Vector((0, 0, .15)), end], .10, .025, m["ecorce_claire"], 12)
            _lump(f"baobab_bouquet_{i}_{k}", end, (.75, .7, .38), m["feuille"], i * 5 + k, .7, rings=(10, 6))


def bush(m, rng):
    """Buisson épineux, 1,2 m : une gerbe de tiges et de petites feuilles, claire et ajourée."""
    groups = {"feuille": ([], []), "feuille_seche": ([], [])}
    for i in range(9):
        a = TAU * i / 9 + rng.uniform(-.2, .2)
        end = polar(a, rng.uniform(.35, .85), rng.uniform(.55, 1.15))
        _limb(f"buisson_tige_{i}", [Vector((0, 0, -.1)), end * .5 + Vector((0, 0, .2)), end], .028, .008, m["ecorce"], 8)
        for k in range(26 if F["plein"] else 11):
            t = rng.uniform(.35, 1.08)
            c = end * t + Vector((rng.gauss(0, .12), rng.gauss(0, .12), .12 * math.sin(math.pi * min(t, 1)) + rng.gauss(0, .07)))
            out = (c + Vector((rng.gauss(0, .3), rng.gauss(0, .3), .2))).normalized()
            side = out.cross(Vector((0, 0, 1))).normalized() * rng.uniform(.035, .06) * (1.0 if F["plein"] else 1.7)
            long = out * rng.uniform(.12, .2) * (1.0 if F["plein"] else 1.4)
            verts, faces = groups["feuille" if rng.random() < .6 else "feuille_seche"]
            b = len(verts)
            verts += [c - long * .5, c + side, c + long * .6, c - side]
            faces.append((b, b + 1, b + 2, b + 3))
    for key, (verts, faces) in groups.items():
        mesh("buisson_" + key, verts, faces, m[key], False)


def dead_wood(m, rng):
    """Tronc couché, blanchi, ses branches cassées."""
    _limb("bois_tronc", [(-1.7, 0, .16), (-.4, .12, .24), (.8, -.05, .2), (1.6, .25, .34)], .22, .11, m["ecorce_claire"], 22)
    for i, (x, dx, dy, dz) in enumerate(((-.7, -.2, .7, .5), (.3, .35, -.6, .55), (1.1, .5, .5, .7), (1.5, .6, -.1, .3))):
        _limb(f"bois_bras_{i}", [(x, .05, .24), (x + dx * .5, dy * .6, .24 + dz * .6), (x + dx, dy, .24 + dz)], .08, .02, m["ecorce_claire"], 12)


def scree(m, rng):
    """Éboulis de latérite au pied des falaises : un gros bloc fendu, ses voisins, des miettes."""
    spots = [((0, 0, .35), (1.15, .9, .75)), ((1.3, .3, .2), (.7, .8, .5)), ((-1.1, .5, .15), (.6, .5, .45)), ((.4, -1.0, .1), (.5, .42, .32))]
    for k in range(9 if F["plein"] else 4):
        a, r = rng.uniform(0, TAU), rng.uniform(1.3, 2.4)
        s = rng.uniform(.12, .3)
        spots.append((tuple(polar(a, r, s * .3)), (s, s * .8, s * .7)))
    for i, (at, size) in enumerate(spots):
        ob = _lump(f"eboulis_{i}", at, size, m["roche_rouge"], i * 9.7 + 1, .7, rings=(11, 7))
        for p in ob.data.polygons:
            p.use_smooth = False


def termite(m, rng):
    """Termitière cathédrale, 2,8 m : des clochers de terre soudés entre eux."""
    for i, (x, y, r, h) in enumerate(((0, 0, .62, 2.8), (.55, .2, .45, 2.0), (-.45, .3, .42, 2.2), (.1, -.5, .4, 1.6), (-.6, -.25, .32, 1.1), (.75, -.3, .3, .9))):
        n, rows = max(8, round(40 * F["tour"])), 7
        verts = []
        for k in range(rows + 1):
            t = k / rows
            for j in range(n):
                a = TAU * j / n
                wide = r * (1.25 - t) ** .75 * (1 + .16 * math.sin(4 * a + 3 * t + i) + .3 * noise.noise(Vector((a * 2, t * 5, i))))
                verts.append(Vector((x, y, h * t - .1)) + polar(a, wide if k < rows else .04, 0))
        mesh(f"termitiere_{i}", verts, [(k * n + j, k * n + (j + 1) % n, (k + 1) * n + (j + 1) % n, (k + 1) * n + j)
                                        for k in range(rows) for j in range(n)], m["roche_rouge"])


def cave_mouth(m, rng):
    """Entrée des caves du Grand Grenier : arche de pierre, porte de bronze entrouverte, marches."""
    for s in (-1, 1):
        loft(f"caves_pied_{s}", [(Vector((s * 1.75, .3, z)), hx, hy) for z, hx, hy in ((-.4, .75, 1.3), (1.4, .62, 1.15), (2.6, .55, 1.05))], m["pierre"], power=5)
        vent.crystal(f"caves_cristal_{s}", Vector((s * 1.75, -1.0, 2.15)), .09, .4, m["cristal"])
        box(f"caves_console_{s}", (s * 1.75, -.88, 1.8), (.3, .3, .12), m["laiton"])
    for k in range(9):
        a0, a1 = math.pi * k / 9, math.pi * (k + 1) / 9
        verts = [Vector((-math.cos(a) * r, y, 1.9 + math.sin(a) * r * .8)) for a in (a0 + .02, a1 - .02) for r in (1.32, 2.15) for y in (-.72, 1.2)]
        mesh(f"caves_voussoir_{k}", verts, [(0, 1, 3, 2), (4, 6, 7, 5), (0, 2, 6, 4), (1, 5, 7, 3), (0, 4, 5, 1), (2, 3, 7, 6)], m["pierre"], False)
    hole = [Vector((-1.34 * math.cos(math.pi * k / 12), .5, 1.9 + 1.06 * math.sin(math.pi * k / 12))) for k in range(13)]
    mesh("caves_noir", [Vector((-1.34, .5, -.4))] + hole + [Vector((1.34, .5, -.4))], [tuple(range(15))], m["noir"], False)
    leaf = [Vector((-1.3, .2, 0)), Vector((-.15, -.25, 0)), Vector((-.15, -.25, 2.85)), Vector((-.75, 0, 2.7)), Vector((-1.3, .2, 2.1))]
    mesh("caves_vantail", leaf, [(0, 1, 2, 3, 4)], m["bronze"], False)
    tube("caves_ferrures", [[p + Vector((-.03, -.05, 0)) for p in leaf[:3]], [Vector((-1.25, .13, 1.0)), Vector((-.2, -.28, 1.0))], [Vector((-1.25, .13, 1.9)), Vector((-.2, -.28, 1.9))]], .05, m["laiton"])
    for i in range(3):
        box(f"caves_marche_{i}", (0, -1.0 - .45 * i, .22 - .13 * i), (2.9 + .3 * i, .5, .22), m["pierre"])
    for i, (x, y, s) in enumerate(((2.7, -.2, .6), (-2.8, .1, .8), (3.0, .8, .9), (-2.6, 1.1, 1.1), (0, 1.0, 1.0))):
        _lump(f"caves_roc_{i}", (x, y, .3 if i < 4 else 3.2), (s, s * .8, s * .8 if i < 4 else .5), m["roche_rouge"], i * 6.1, .6, rings=(11, 7))
