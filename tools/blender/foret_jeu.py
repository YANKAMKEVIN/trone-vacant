"""Pièces de la Forêt des Racines pour le jeu : arbres et leur feuillage, village, camp, ravin, sous-bois (exportées par `jeu_foret.py`)."""
import math

from mathutils import Euler, Matrix, Vector

import contreforts
import foret
import vent
from brousse import _lump
from lieux_vent import box
from nature_savanes import _limb
from pieces import F, TAU, lathe, mesh, polar, smooth_path, tube


def level(film, high, light, far):
    return {1.0: film, .42: high, .2: light, .1: far}[F["tour"]]


def foliage(name, m, rng, heads, size, count, mat="canopee"):
    """Feuillage : `count` grandes feuilles par bouquet, couchées autour de `heads` = [(point, rayon)]."""
    share, wide = level((1.0, 1.0), (.52, 1.35), (.20, 2.0), (.045, 4.4))
    if mat == "canopee":  # le cœur sombre du bouquet : la cime fait masse, les feuilles n'en sont que le bord
        for i, (at, r) in enumerate(heads):
            if r > 1.6:
                k = level(1, 1, .9, .72)  # de loin, les feuilles gardent le bord de la nappe
                _lump(f"{name}_coeur_{i}", at + Vector((0, 0, .05 * r)), (r * .74 * k, r * .70 * k, r * .27 * k), m["ombrage"], i * 2.7, .7, rings=level((16, 7), (14, 6), (10, 5), (12, 5)))
    verts, faces = [], []
    for at, r in heads:
        for _ in range(max(5, round(count * share))):
            a, q, z = rng.uniform(0, TAU), 1.08 * rng.random() ** (.28 if mat == "canopee" else .5), rng.gauss(0, .13)
            c = at + Vector((math.cos(a) * q * r, math.sin(a) * q * r, (z + .28 * (1 - q * q)) * r))
            u = Vector((rng.gauss(0, 1), rng.gauss(0, 1), rng.gauss(0, .3))).normalized()
            v = u.cross(Vector((rng.gauss(0, .45), rng.gauss(0, .45), 1))).normalized()
            s, b = size * wide * rng.uniform(.7, 1.3), len(verts)
            verts += [c - u * s, c + v * s * .55, c + u * s, c - v * s * .55]
            faces.append((b, b + 1, b + 2, b + 3))
    return mesh(name, verts, faces, m[mat], False)


def tree(kind, m, rng, boughs=7, spread=8.5, sap=()):
    """Fromager entier : contreforts, branches en étages, nappes de feuilles, lianes qui pendent."""
    spec = contreforts.ARBRES[kind]
    t = foret.Fromager(*spec)
    t.mesh(kind + "_tronc", m)
    tall, r, heads = spec[2], spec[1], []
    for i in range(boughs):
        a = TAU * i / boughs + rng.uniform(-.3, .3)
        z = tall * (.62 + .34 * (i * 3 % boughs) / boughs)
        out = spread * rng.uniform(.6, 1.0) * (1.15 - .4 * z / tall)
        root, tip = polar(a, r * .4, z), polar(a + rng.uniform(-.2, .2), out, z + rng.uniform(1.0, 3.2))
        _limb(f"{kind}_branche_{i}", [root, root.lerp(tip, .5) + Vector((0, 0, .7)), tip], r * .26, r * .07, m["tronc"], 14)
        heads += [(tip, spread * rng.uniform(.40, .54)), (root.lerp(tip, .62) + polar(a + 1.3, 1.6, 1.2), spread * .40)]
    heads.append((Vector((0, 0, tall + .8)), spread * .5))
    foliage(kind + "_feuilles", m, rng, heads, .26, 420)
    drops = []
    for tip, _ in heads[::2][:level(7, 7, 4, 0)]:
        for _ in range(level(3, 3, 1, 0)):
            p = tip + Vector((rng.uniform(-1.6, 1.6), rng.uniform(-1.6, 1.6), -.3))
            long = rng.uniform(4, 10)
            drops.append(smooth_path([p, p + Vector((rng.uniform(-.3, .3), rng.uniform(-.3, .3), -long * .5)), p - Vector((0, 0, long))], 6))
    if drops:
        tube(kind + "_lianes", drops, .035, m["liane"], res=1)
    if sap and level(1, 1, 1, 0):
        foret.sap(kind + "_seve", t, (0, 0, 0), m, *sap)
    return t


def council(m, rng):
    """Arbre du conseil d'Ekok : plateforme annulaire à 6 m, rampe tressée, calebasses et sève sur chaque lame."""
    t = tree("arbre_conseil", m, rng, 8, 10.0, (range(8), 6.5))
    ring = [(2.3, 6.1), (4.3, 6.1), (4.3, 6.28), (2.3, 6.28)]
    lathe("conseil_plancher", ring, m["bois"], 48)
    foret.braid("conseil_bord", [[polar(TAU * i / 40, 4.35, 6.2) for i in range(41)]], m, .09, 3, 22)
    tube("conseil_rampe", [[polar(TAU * i / 40, 4.3, 7.15) for i in range(40)]], .045, m["corde"], closed=True)
    tube("conseil_poteaux", [[polar(TAU * i / 16, 4.3, 6.2), polar(TAU * i / 16, 4.3, 7.2)] for i in range(16)], .05, m["racine"])
    props = [smooth_path([polar(a, 1.9, 3.4), polar(a, 3.4, 4.7), polar(a, 4.2, 6.1)], 8) for a in [TAU * i / 8 + .2 for i in range(8)]]
    foret.braid("conseil_jambes", props, m, .10, 3, 3)
    for i in range(level(6, 6, 6, 3)):
        foret.lantern(f"conseil_lampe_{i}", m, polar(TAU * i / level(6, 6, 6, 3) + .3, 4.35, 6.1), .9 + .5 * (i % 2))
    return t


def pod_tree(m, rng):
    """Grenier : une racine vivante se courbe en crosse et porte la cabosse hors d'atteinte."""
    line = smooth_path([(-1.5, 0, -.3), (-1.75, 0, 1.6), (-1.6, 0, 3.7), (-.8, 0, 5.4), (.1, 0, 5.75), (.45, 0, 5.35)], 30)
    foret.braid("crosse", [line], m, .17, 3, 5)
    roots = [smooth_path([(-1.55, 0, .7), polar(a, .7, .25) + Vector((-1.5, 0, 0)), polar(a, 1.5, -.15) + Vector((-1.5, 0, 0))], 8) for a in (.9, 2.3, 3.6, 5.0)]
    foret.braid("crosse_pied", roots, m, .10, 2, 2)
    foret.pod("cabosse", m, rng, (.1, 0, 1.75), .72, .95)
    foliage("crosse_feuilles", m, rng, [(Vector((-.9, 0, 5.7)), .8), (Vector((-1.75, 0, 3.2)), .4)], .17, 130, "taro")


def lamp(m, rng):
    """Lampe de chemin : une jeune racine recourbée, une calebasse percée au bout."""
    foret.braid("tige", [smooth_path([(0, 0, -.2), (.05, 0, 1.2), (-.05, 0, 2.2), (.3, 0, 2.75), (.62, 0, 2.6)], 18)], m, .045, 3, 4)
    foret.lantern("calebasse", m, (.62, 0, 2.6), .28)


def walkway(m, rng, long=33.0):
    """Passerelle entre deux arbres : 33 m, tablier de planches au creux de 1,3 m, mains courantes, calebasses. Bouts à z = 0."""
    deck = [Vector((-long / 2 + long * t, 0, -1.3 * 4 * t * (1 - t))) for t in [i / 36 for i in range(37)]]
    foret.braid("pont_brins", [[p + Vector((0, s * .62, 0)) for p in deck] for s in (-1, 1)], m, .085, 3, 11)
    count, verts, faces = level(80, 70, 40, 12), [], []
    for i in range(count):
        t = (i + .5) / count
        x, z, d = -long / 2 + long * t, -1.3 * 4 * t * (1 - t) + .05, long / count * .42
        b = len(verts)
        for dz in (0, -.07):
            verts += [Vector((x - d, -.66, z + dz)), Vector((x + d, -.66, z + dz)), Vector((x + d, .66, z + dz)), Vector((x - d, .66, z + dz))]
        faces += [(b, b + 1, b + 2, b + 3), (b + 7, b + 6, b + 5, b + 4), (b, b + 4, b + 5, b + 1), (b + 2, b + 6, b + 7, b + 3)]
    mesh("pont_planches", verts, faces, m["bois"], False)
    rails = [[p + Vector((0, s * .7, .95)) for p in deck] for s in (-1, 1)]
    tube("pont_mains", rails, .04, m["corde"])
    tube("pont_fils", [[r[i], deck[i] + Vector((0, s * .62, 0))] for r, s in zip(rails, (-1, 1)) for i in range(0, 37, 2)], .016, m["corde"])
    for i in (4, 11, 18, 25, 32):
        foret.lantern(f"pont_lampe_{i}", m, deck[i] + Vector((0, .62 if i % 2 else -.62, 0)), .5 + .3 * (i % 2))


def root_bridge(m, rng, long=24.0, wide=3.0):
    """Pont de racines : quatre racines vivantes jetées d'une rive à l'autre, tablier de rondins. Dessus à z = 0."""
    count = level(70, 60, 34, 12)
    logs = [[Vector((-long / 2 + long * (i + .5) / count, -wide / 2 - rng.uniform(0, .15), -.09)), Vector((-long / 2 + long * (i + .5) / count, wide / 2 + rng.uniform(0, .15), -.09))] for i in range(count)]
    tube("rondins", logs, long / count * .5, m["bois"], res=1)
    for s in (-1, 1):
        beams = [[Vector((-long / 2 - 1.5 + (long + 3) * t, s * (y + .5 * math.sin(math.pi * t)), z + h * math.sin(math.pi * t))) for t in [i / 30 for i in range(31)]]
                 for y, z, h in ((1.35, -1.6, 1.3), (1.75, -.8, 1.6), (1.6, -1.2, 2.6))]
        foret.braid(f"racines_{s}", beams, m, .15, 3, 6)
        ties = [[Vector((x, s * 1.65, -.3)), Vector((x, s * (1.7 + .4 * math.cos(x / long * math.pi)), .1 + 1.2 * math.cos(x / long * math.pi)))] for x in range(-10, 11, 2)]
        tube(f"montants_{s}", ties, .05, m["racine"])
        tube(f"seve_{s}", [[p + Vector((0, s * .16, .1)) for p in beams[2]]], .022, m["seve"])


def shelter(m, rng):
    """Abri du camp : une branche en faîte et de grandes feuilles couchées de chaque côté."""
    tube("abri_faite", [[(-1.9, 0, 2.15), (1.9, 0, 2.2)]], .06, m["racine"])
    tube("abri_perches", [[(s * 1.7, y * 1.35, 0), (s * 1.6, -y * .12, 2.4)] for s in (-1, 1) for y in (-1, 1)], .05, m["racine"])
    for side in (-1, 1):
        for row in range(level(3, 3, 2, 2)):
            for i in range(level(8, 7, 5, 3)):
                n = level(8, 7, 5, 3)
                ob = foret.leaf(m, f"abri_feuille_{side}_{row}_{i}", 1.35, 3.9 / n * .62, "feuille_toit" if (i + row) % 3 else "feuille_mure", .12, .06)
                top = 2.22 - .62 * row
                ob.location = (-1.75 + 3.5 * (i + .5) / n + rng.uniform(-.05, .05), side * (.02 + .42 * row), top + .02 * rng.random())
                ob.rotation_euler = Euler((0, .98 + rng.uniform(-.05, .05), side * math.pi / 2))
    box("abri_natte", (0, 0, .04), (2.9, 1.5, .06), m["vannerie"])


def dam(m, rng):
    """Barrage de Zoa : pieux noirs, troncs empilés, rochers et boue, 16 m d'une rive à l'autre ; l'eau suinte à peine."""
    for row in range(5):
        z = .45 + .85 * row
        logs = [[Vector((-8.2 + rng.uniform(-.4, .4), .12 * row - .3, z)), Vector((8.2 + rng.uniform(-.4, .4), .12 * row - .3, z + rng.uniform(-.2, .2)))]]
        tube(f"tronc_{row}", logs, .44, m["tronc"], res=3)
    stakes = [[Vector((x, -.75 + rng.uniform(-.1, .1), -1)), Vector((x + rng.uniform(-.25, .25), -.55, rng.uniform(4.9, 6.2)))] for x in [-7.6 + 1.15 * i for i in range(14)]]
    tube("pieux", stakes, .15, m["cendre"], res=2)
    for i in range(level(22, 20, 12, 7)):
        x = -8 + 16 * i / level(22, 20, 12, 7)
        r = rng.uniform(.6, 1.15)
        _lump(f"roche_{i}", (x, -1.4 + rng.uniform(-.3, .3), .2 + rng.uniform(0, .5)), (r, r * .8, r * .7), m["roche_rouge" if i % 3 else "pierre"], i * 3.7, .3, rings=(12, 7))
    _lump("boue", (0, .9, 1.6), (8.4, 1.5, 2.6), m["terre_rouge"], 4.0, .12, rings=(26, 10))
    tube("cordes", [[Vector((x, -.95, .4)), Vector((x + .5, -.98, 2.4)), Vector((x, -.9, 4.4))] for x in (-6, -2.5, 1.2, 5)], .045, m["corde"])


def hornbill_tower(m, rng):
    """Perchoir du Grand Calao : un arbre mort, une échelle de racines, une coupe tressée au sommet."""
    _limb("perchoir", [(0, 0, -.5), (.25, 0, 4), (-.1, 0, 8.6)], .75, .34, m["tronc"], 26)
    for i in range(5):
        a = i * 2.4
        _limb(f"chicot_{i}", [polar(a, .3, 3.2 + i), polar(a, 1.4, 3.9 + i), polar(a, 2.0, 4.8 + i)], .16, .04, m["tronc"], 12)
    lathe("coupe", [(.4, 8.4), (1.5, 8.8), (2.0, 9.5), (1.9, 9.55), (1.3, 9.0), (0, 8.9)], m["vannerie"], 40)
    foret.braid("coupe_bord", [[polar(TAU * i / 40, 1.98, 9.55) for i in range(41)]], m, .09, 3, 14)
    steps = [[polar(z * 1.25, .5, z), polar(z * 1.25, 1.15, z + .08)] for z in [.5 + .42 * i for i in range(20)]]
    tube("echelons", steps, .06, m["racine"])


def sacred_post(m, rng):
    """Gardien du bois sacré : un poteau de bois à trois visages géométriques, pris dans une racine."""
    lathe("poteau", [(.42, -.2), (.40, .4), (.30, .8), (.36, 1.3), (.27, 1.75), (.36, 2.2), (.26, 2.65), (.34, 3.05), (.18, 3.45), (0, 3.5)], m["bois"], 40)
    for i, z in enumerate((1.3, 2.2, 3.05)):
        r = .385 - .01 * i
        for s in (-1, 1):
            tube(f"oeil_{i}_{s}", [[polar(-math.pi / 2 + s * .38 + .16 * math.cos(q), r, z + .055 * math.sin(q)) for q in [TAU * k / 8 for k in range(8)]]], .02, m["seve"], closed=True)
        tube(f"filet_{i}", [[polar(TAU * k / 32, r - .04, z - .3) for k in range(32)]], .035, m["blanc" if i % 2 else "terre_rouge"], closed=True)
    foret.braid("etreinte", [[polar(z * 2.1, .43, z) for z in [.0 + .1 * i for i in range(31)]]], m, .06, 2, 3)


def burnt(m, rng):
    """Souche brûlée de la lisière : fût noir fendu, dernières braises au cœur."""
    n = level(28, 20, 12, 8)
    verts = []
    for z, r in ((-.3, 1.15), (.3, .85), (1.4, .7), (2.6, .62)):
        verts += [polar(TAU * i / n, r * (1 + .18 * math.sin(3 * TAU * i / n + z)), z + (rng.uniform(-.2, 1.3) if z > 2 else 0)) for i in range(n)]
    mesh("souche", verts, [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for k in range(3) for i in range(n)], m["cendre"])
    lathe("braises", [(.6, .5), (.3, .62), (0, .66)], m["braise"], 16)
    tube("debris", [[(1.1, -.4, .1), (2.9, .5, .16)], [(-1.4, .8, .1), (-2.2, -1.1, .2)]], .16, m["cendre"], res=1)


def surface_root(m, rng):
    """Racine à fleur de terre : deux arches basses qui sortent du sol et y replongent."""
    foret.braid("racine", [smooth_path([(-2.6, 0, -.3), (-1.4, .3, .55), (-.2, .1, .30), (.9, -.3, .8), (2.5, .1, -.3)], 22)], m, .15, 3, 3)
    _lump("mousse", (-.2, .1, .28), (.7, .35, .2), m["mousse"], 3.0, .3, True, (10, 6))


def fallen(m, rng):
    """Tronc couché, mangé de mousse et de champignons luisants."""
    _limb("couche", [(-2.9, 0, .38), (0, .15, .45), (3.0, -.1, .3)], .52, .38, m["tronc"], 24)
    for i in range(5):
        _lump(f"mousse_{i}", (-2.2 + 1.05 * i, .05, .82 - .04 * i), (.62, .36, .14), m["mousse"], i * 2.1, .3, True, (10, 5))
    for i in range(level(9, 9, 5, 0)):
        x = -2.4 + .55 * i
        lathe(f"console_{i}", [(.02, -.03), (.13, 0), (.02, .05)], m["champignon"], 14).location = (x, -.47 - .03 * (i % 2), .45 + .12 * (i % 3))


def mossy_rock(m, rng):
    _lump("rocher", (0, 0, .35), (1.25, 1.0, .85), m["pierre"], 2.0, .3, rings=(16, 9))
    _lump("mousse", (.05, 0, .82), (1.0, .8, .42), m["mousse"], 5.0, .3, True, (14, 7))


def mushrooms(m, rng):
    for i in range(level(9, 9, 6, 4)):
        a, r, k = rng.uniform(0, TAU), rng.uniform(.05, .5), rng.uniform(.8, 1.9)
        ob = lathe(f"champignon_{i}", [(.02, 0), (.016, .12), (.09, .13), (.07, .17), (0, .19)], m["champignon"], 22)
        ob.location, ob.scale = polar(a, r), (k, k, k)


def fern(m, rng):
    """Fougère du jeu : crosses pleines à la place des folioles une à une au S21."""
    if F["tour"] >= .42:
        foret.fern("fougere", m, rng, 1.0)
        return
    verts, faces = [], []
    for f in range(9 if F["tour"] > .1 else 6):
        a, long, high, n = TAU * f / (9 if F["tour"] > .1 else 6) + rng.uniform(-.3, .3), rng.uniform(.8, 1.25), rng.uniform(.45, .8), 4 if F["tour"] > .1 else 2
        side, b = polar(a + math.pi / 2, 1), len(verts)
        for i in range(n + 1):
            t = i / n
            p, w = polar(a, long * t, high * math.sin(t * 2.3) + .04), .24 * math.sin(math.pi * min(1, t * .8 + .2)) ** .8
            verts += [p - side * w - Vector((0, 0, .06)), p, p + side * w - Vector((0, 0, .06))]
        for i in range(n):
            c = b + 3 * i
            faces += [(c, c + 3, c + 4, c + 1), (c + 1, c + 4, c + 5, c + 2)]
    mesh("fougere", verts, faces, m["fougere"], False)


def sapling(m, rng):
    """Jeune arbre du sous-bois, 5 m : ferme la vue entre les géants."""
    _limb("jeune", [(0, 0, -.2), (.15, .1, 2.2), (-.1, 0, 4.4)], .11, .04, m["tronc"], 12)
    foliage("jeune_feuilles", m, rng, [(Vector((0, 0, 4.4)), 1.5), (Vector((.6, .3, 3.3)), 1.0), (Vector((-.6, -.4, 2.7)), .9)], .12, 420)
