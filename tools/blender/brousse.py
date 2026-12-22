"""Hors des murs, dans les Savanes : acacia, tour de guet, tente de déserteur, pierre levée, four, rocher."""
import math

import bpy
from mathutils import Vector, noise

import vent
from lieux_vent import box, loft, pennants, sweep, tiles
from pieces import F, TAU, lathe, mesh, polar, smooth_path, tube


def _lump(name, at, size, mat, seed, rough=.22, flat=False, rings=(14, 9)):
    """Masse bosselée : bouquet de feuillage ou rocher."""
    n, k = (rings if F["plein"] else (rings[0] * 2 // 3, rings[1] * 2 // 3))
    verts, faces = [], []
    for j in range(k + 1):
        b = math.pi * (j / k - .5)
        for i in range(n):
            d = polar(TAU * i / n, math.cos(b), math.sin(b))
            r = 1 + rough * noise.noise(d * 2.1 + Vector((seed, 0, 0))) + rough * .5 * noise.noise(d * 5 + Vector((0, seed, 0)))
            p = Vector((d.x * size[0], d.y * size[1], d.z * size[2])) * r
            if flat and p.z < 0:
                p.z *= .35
            verts.append(Vector(at) + p)
    for j in range(k):
        for i in range(n):
            faces.append((j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i))
    return mesh(name, verts, faces, mat, smooth=mat.name != "pierre")


def acacia(m, rng):
    """Acacia parasol, 7 m : tronc fourchu et penché, nappes de feuillage plates."""
    fork = Vector((.35, .1, 2.3))
    paths = [smooth_path([(0, 0, -.3), (.12, .02, 1.1), fork], 10)]
    heads = []
    for i in range(6):
        a, r = TAU * i / 6 + rng.uniform(-.3, .3), rng.uniform(1.6, 3.0)
        top = fork + polar(a, r, rng.uniform(2.9, 3.7))
        heads.append((top, rng.uniform(1.25, 1.75)))
        paths.append(smooth_path([fork, fork + polar(a, r * .35, 1.5), top], 10))
    sweep("acacia_tronc", paths[0], [.34 - .012 * k for k in range(11)], m["bois"], 24)
    for i, p in enumerate(paths[1:]):
        tube(f"acacia_branche_{i}", [p], .1, m["bois"])
    for i, (top, r) in enumerate(heads + [(fork + Vector((.1, 0, 4.0)), 1.9)]):
        _lump(f"acacia_nappe_{i}", top, (r, r * .95, .42), m["feuille"], i * 7.3, .5, True, (16, 8))
        if F["plein"]:
            _lump(f"acacia_cime_{i}", top + polar(i * 2.1, r * .5, .32), (r * .6, r * .55, .3), m["feuille"], i * 3.1, .5, True, (12, 6))


def watchtower(m, rng):
    """Tour de guet de Nafi : fût de terre, plateforme de bois, voile qui l'abrite. 12 m."""
    prof = [(1.9, 0), (1.6, .6), (1.3, 4), (1.05, 8.2), (1.3, 8.8)]
    lathe("guet_fut", prof, m["terre"], 72)
    lathe("guet_pied", [(1.93, 0), (1.63, .6), (1.55, 1.1)], m["argile"], 72)
    for z, r in ((1.15, 1.56), (4.0, 1.32), (7.6, 1.1)):
        vent.band("guet_cercle", r + .03, .16, .08, m["laiton"]).location = (0, 0, z)
    pegs = []
    for k in range(17):  # échelle en colimaçon : les bois d'échafaudage servent de marches
        a, z = -math.pi / 2 + k * .42, .5 + k * .48
        r = 1.62 - .07 * z
        pegs.append([polar(a, r - .15, z), polar(a, r + .55, z + .02)])
    tube("guet_marches", pegs, .06, m["bois"])
    lathe("guet_plancher", [(0, 8.75), (2.4, 8.75), (2.4, 8.95), (0, 8.95)], m["bois"], 40)
    tube("guet_poteaux", [[polar(TAU * i / 8, 2.25, 8.9), polar(TAU * i / 8, 2.32, 9.95)] for i in range(8)], .06, m["bois"])
    for z in (9.45, 9.9):
        vent.ring("guet_corde", 2.3, .035, m["corde"], 48).location = (0, 0, z)
    masts = [smooth_path([polar(TAU * i / 4 + .4, 2.1, 8.9), polar(TAU * i / 4 + .4, 2.35, 10.6), polar(TAU * i / 4 + .4, 1.9, 11.7)], 10) for i in range(4)]
    tube("guet_mats", masts, .055, m["laiton"])
    verts = [Vector((0, 0, 12.6))]
    n = 24
    for k in range(n):
        a = TAU * k / n + .4
        verts.append(polar(a, 1.95 + .55 * abs(math.cos(2 * (a - .4))), 11.55 + .25 * abs(math.cos(2 * (a - .4)))))
    for s, key in ((0, "indigo"), (1, "toile")):
        mesh("guet_voile_" + key, verts, [(0, 1 + k, 1 + (k + 1) % n) for k in range(n) if (k // 3) % 2 == s], m[key], False)
    vent.sphere("guet_feu", (0, 0, 13.3), .45, m)
    pennants("guet_fanions", polar(-.6, 2.3, 9.9), polar(-2.5, 2.3, 9.9), .35, 7, m, .3)


def tent(m, rng):
    """Tente de déserteur : toile rapiécée, sans laiton ni cristal ; eux n'ont plus rien."""
    ridge = lambda t: Vector((0, -1.7 + 3.4 * t, 2.0 - .22 * 4 * t * (1 - t)))
    for s in (-1, 1):
        verts, faces = [], []
        for j in range(9):
            for i in range(6):
                u, t = i / 5, j / 8
                foot = Vector((s * (1.65 + .12 * math.sin(t * 9)), -1.95 + 3.9 * t, 0))
                verts.append(ridge(t).lerp(foot, u) - Vector((s * .22 * math.sin(math.pi * u), 0, .12 * math.sin(math.pi * u))))
                if i and j:
                    b = j * 6 + i
                    faces.append((b - 7, b - 6, b, b - 1))
        mesh(f"tente_toile_{s}", verts, faces, m["bure"])
        patch = [verts[j * 6 + i] + Vector((s * .02, 0, .02)) for j, i in ((2, 1), (4, 1), (4, 3), (2, 3))]
        mesh(f"tente_piece_{s}", patch, [(0, 1, 2, 3)], m["toile" if s > 0 else "argile"], False)
    back = [ridge(1), Vector((-1.6, 1.8, 0)), Vector((1.6, 1.8, 0))]
    mesh("tente_fond", back, [(0, 1, 2)], m["bure"], False)
    poles = [[Vector((s * .9, y, -.1)), Vector((-s * .12, y, 2.35))] for y in (-1.75, 1.75) for s in (-1, 1)]
    tube("tente_perches", poles + [[ridge(0) - Vector((0, .3, 0)), ridge(1) + Vector((0, .3, 0))]], .045, m["bois"])
    tube("tente_cordes", [[ridge(0), Vector((0, -3.0, 0))], [ridge(1), Vector((0, 3.0, 0))]], .015, m["corde"])
    box("tente_natte", (0, -.3, .03), (1.5, 2.4, .05), m["corde"])
    _lump("tente_sac", (.45, -1.2, .2), (.38, .28, .24), m["bure"], 4, .3)


def standing_stone(m, rng):
    """Pierre des rois : dalle levée, gravée d'une science plus ancienne que le laiton."""
    levels = [(0, .95, .42), (.5, .88, .4), (2.2, .78, .34), (3.6, .62, .28), (4.3, .4, .2), (4.55, .14, .1)]
    loft("stele_dalle", [(Vector((.05 * z, .03 * z, z - .3)), hx, hy) for z, hx, hy in levels], m["pierre"], power=4.5, n=40)
    deep = lambda z: .40 - .035 * z
    lines = []
    for f in (-1, 1):
        at = lambda x, z: Vector((x + .05 * z, f * (deep(z) + .015) + .03 * z, z))
        lines.append([at(0, .5), at(0, 3.4)])
        for z, r in ((1.2, .3), (2.0, .42), (2.8, .3)):
            lines.append([at(r * math.cos(TAU * k / 20), z + r * .8 * math.sin(TAU * k / 20)) for k in range(21)])
        lines += [[at(-.45, 2.0), at(-.62, 2.4)], [at(.45, 2.0), at(.62, 2.4)]]
    tube("stele_glyphes", lines, .022, m["veine"])
    for i in range(6):
        a = TAU * i / 6 + .3
        _lump(f"stele_caillou_{i}", polar(a, 1.35, .05), (.3, .24, .2), m["pierre"], i * 5.1, .4, rings=(8, 5))


def kiln(m, rng):
    """Four des potières : dôme de terre, gueule rouge, soufflet du vent."""
    lathe("four_dome", [(1.35, 0), (1.38, .5), (1.2, 1.15), (.78, 1.65), (.42, 1.85), (.4, 2.35), (.3, 2.35), (.3, 1.9)], m["argile"], 60)
    for z, r in ((1.08, 1.225), (1.85, .43)):
        vent.band("four_cercle", r + .03, .12, .07, m["laiton"]).location = (0, 0, z)
    mouth = [Vector((.42 * math.cos(math.pi * k / 10), -1.36 + .1 * math.sin(math.pi * k / 10), .28 + .62 * math.sin(math.pi * k / 10))) for k in range(11)]
    mesh("four_gueule", mouth, [tuple(range(11))], m["foyer"], False)
    tube("four_arc", [mouth], .07, m["terre"])
    box("four_seuil", (0, -1.6, .13), (1.1, .6, .26), m["pierre"])
    hub = vent.empty("four_soufflet", (1.55, .3, .75), (0, 1.2, 0))
    for i in range(6):
        a = TAU * i / 6
        ob = mesh(f"four_pale_{i}", [polar(a, .08), polar(a - .3, .5, .1), polar(a + .25, .52, -.06)], [(0, 1, 2)], m["laiton"], False)
        ob.parent = hub
    vent.ring("four_roue", .54, .03, m["laiton"], 32).parent = hub
    for i, (x, y, r) in enumerate(((-1.7, -.8, .28), (-1.95, -.2, .22), (-1.5, .9, .3), (1.5, -1.1, .2))):
        lathe(f"four_jarre_{i}", [(r * .6, 0), (r, .28), (r * .95, .5), (r * .45, .72), (r * .55, .82)], m["terre"], 28).location = (x, y, 0)


def boulder(m, rng):
    """Chaos de rochers de latérite, 4 m."""
    for i, (x, y, z, a, b, c) in enumerate(((0, 0, .7, 1.7, 1.4, 1.5), (1.6, .6, .3, 1.0, .9, .8), (-1.5, .7, .3, .9, 1.1, .7), (.7, -1.3, .1, .7, .6, .45))):
        _lump(f"roche_{i}", (x, y, z), (a, b, c), m["pierre"], i * 9.7 + 2, .75, rings=(13, 9))
