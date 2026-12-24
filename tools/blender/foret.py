"""Pièces de la Forêt des Racines, science des racines : on ne bâtit pas, on fait pousser.

Fromager à contreforts, case tressée, cabosse-grenier, arche des Racines-chemins, passerelles, sous-bois."""
import math
import random

import contreforts
from mathutils import Euler, Matrix, Vector, noise

from pieces import F, TAU, Petal, glow, lathe, mesh, modifier, painted, petal_shell, polar, smooth_path, tube


def colors(m):
    """Ajoute au nuancier commun les matières de la forêt (vert mousse et terre rouge, dossier 08)."""
    m.update({
        "mousse": painted("mousse", "2c3f1c", "6f8a36", 1.0, 2.2, .9, 26),
        "tronc": painted("tronc", "4a3a2c", "a08a6a", .95, 1.3, 1.6, 7, stretch=(1, 1, .12)),
        "racine": painted("racine", "4a3223", "8f6a48", .85, 3, .7, 18, stretch=(1, 1, .3)),
        "terre_rouge": painted("terre_rouge", "7c2f1d", "b45533", .92, 1.8, .45, 28),
        "feuille_toit": painted("feuille_toit", "2f4a24", "7d8f3e", .7, 3, .4, 30),
        "feuille_mure": painted("feuille_mure", "6b4a1e", "b98a3a", .75, 3, .4, 30),
        "fougere": painted("fougere", "264c1c", "6d8c33", .8, 2, .2),
        "taro": painted("taro", "1b4226", "4d8040", .5, 2, .2),
        "litiere": painted("litiere", "3a1d12", "7d3f24", 1.0, .8, .9, 9),
        "canopee": painted("canopee", "24481a", "7c9a34", .8, .6, .3),
        "ambre": glow("ambre", "ff9a35", 5.0),
        "seve": glow("seve", "18cdb8", 2.6),
        "vannerie": painted("vannerie", "7a5a30", "b8914f", .95, 5, .6, 50),
        "cendre": painted("cendre", "17110f", "3b302b", 1.0, 3, .8, 20),
        "voile": glow("voile", "8fe6d8", .9),
        "champignon": glow("champignon", "7fe8d0", .9),
    })
    for name in ("canopee", "fougere", "taro"):  # la lumière passe à travers les feuilles
        nt = m[name].node_tree
        bsdf = nt.nodes["Principled BSDF"]
        for key in ("Transmission Weight", "Subsurface Weight"):
            if key in bsdf.inputs and key.startswith("Sub"):
                bsdf.inputs[key].default_value = .35
                bsdf.inputs["Subsurface Radius"].default_value = (.12, .2, .05)
    return m


class Fromager:
    """Tronc géant dont les contreforts sont une seule peau : rayon(angle, hauteur)."""

    def __init__(self, seed, r=1.7, tall=34.0, reach=5.2, fins=7, rise=7.0):
        self.seed, self.r, self.tall, self.reach, self.rise = seed, r, tall, reach, rise
        self.fins = contreforts.lames(seed, fins)

    def turned(self, k, z):
        at, _, twist, _ = self.fins[k]
        return at + twist * min(max(z, 0) / self.rise, 1.25)

    def radius(self, a, z):
        t = max(z, 0) / self.rise
        out = self.r * (1 - .45 * min(z / self.tall, 1)) + .07 * self.r * noise.noise(Vector((math.cos(a) * 2, math.sin(a) * 2, z * .22 + self.seed)))
        for k, (_, size, _, high) in enumerate(self.fins):
            d = math.remainder(a - self.turned(k, z), TAU)
            foot = self.reach * size * max(0, 1 - t / high) ** 2.6
            # Une lame : mince au bout, large contre le tronc.
            out += foot * (.80 * math.exp(-abs(d) / .07) + .20 * math.exp(-(d / .24) ** 2))
        return out

    def mesh(self, name, m, at=(0, 0, 0), columns=300, rows=70):
        """En film, colonnes régulières ; dans le jeu, colonnes serrées sur l'arête de chaque lame."""
        if F["plein"] and F["tour"] == 1:
            angles = lambda z: [TAU * i / columns for i in range(columns)]
        else:
            near = {.42: (-.34, -.18, -.09, -.035, 0, .035, .09, .18, .34), .2: (-.26, -.08, 0, .08, .26), .1: (-.14, 0, .14)}[F["tour"]]
            order = sorted(range(len(self.fins)), key=lambda k: self.fins[k][0])
            rows = {.42: 26, .2: 13, .1: 7}[F["tour"]]

            def angles(z):
                out = []
                for i, k in enumerate(order):
                    here, after = self.turned(k, z), self.turned(order[(i + 1) % len(order)], z)
                    out += [here + d for d in near]
                    gap = (after - here) % TAU
                    out.append(here + gap / 2)
                return out
        verts, faces = [], []
        for j in range(rows + 1):
            z = self.tall * (j / rows) ** 2.1 - (.6 if j == 0 else 0)
            verts += [polar(a, self.radius(a, z), z) for a in angles(z)]
        columns = len(verts) // (rows + 1)
        for j in range(rows):
            for i in range(columns):
                k = (i + 1) % columns
                faces.append((j * columns + i, j * columns + k, (j + 1) * columns + k, (j + 1) * columns + i))
        ob = mesh(name, verts, faces, m["tronc"])
        ob.location = at
        return ob

    def crest(self, k, z):
        """Point sur l'arête du contrefort k, à la hauteur z."""
        a = self.turned(k, z)
        return polar(a, self.radius(a, z) + .02, z)


def sap(name, tree, at, m, fins, top=7.5):
    """La sève : un filet de lumière qui monte dans une rainure de l'arête, en tirets."""
    paths = []
    for k in fins:
        z = .25
        while z < top:
            paths.append([tree.crest(k, z + .1 * i) + Vector(at) for i in range(5)])
            z += .62
    tube(name, paths, .022, m["seve"], res=2)


def liana(rng, a, b, sag):
    mid = (Vector(a) + Vector(b)) / 2 - Vector((0, 0, sag))
    return smooth_path([a, mid + Vector((rng.uniform(-.4, .4), rng.uniform(-.4, .4), 0)), b], 28)


def braid(name, paths, m, thick, strands=3, turns=5, mat="racine"):
    """Racines tressées le long de chemins : le geste de toute la province."""
    out = []
    if not F["plein"]:  # de près au S21 deux brins, au loin un seul
        strands = 2 if F["tour"] > .1 else 1
    for path in paths:
        n = len(path)
        for s in range(strands):
            line = []
            for i, p in enumerate(path):
                ahead = (Vector(path[min(i + 1, n - 1)]) - Vector(path[max(i - 1, 0)])).normalized()
                u = ahead.orthogonal().normalized()
                v = ahead.cross(u)
                w = TAU * (s / strands + turns * i / n)
                line.append(Vector(p) + (u * math.cos(w) + v * math.sin(w)) * thick * (1.05 if strands > 1 else 0))
            out.append(line)
    return tube(name, out, thick * (.72 if strands > 2 else 1.0), m[mat], res=3)


def leaf(m, name, length, width, mat, fold=.25, droop=.5):
    """Grande feuille à nervure, tige à l'origine, vers +X."""
    n, verts, faces = {1.0: 10, .42: 8, .2: 6, .1: 3}[F["tour"]], [], []
    for i in range(n + 1):
        t = i / n
        w = width * math.sin(math.pi * min(1, t * .93 + .07)) ** .8 * (1 - t * .35)
        z = -droop * t * t * length
        verts += [Vector((t * length, -w, z + fold * w)), Vector((t * length, 0, z)), Vector((t * length, w, z + fold * w))]
    for i in range(n):
        b = 3 * i
        faces += [(b, b + 3, b + 4, b + 1), (b + 1, b + 4, b + 5, b + 2)]
    return mesh(name, verts, faces, m[mat])


def hut(name, m, rng, at, turn, k=1.0):
    """Case tressée : mur de terre rouge, côtes de racines vivantes, toit en écailles de grandes feuilles."""
    import vent
    root = vent.empty(name, at, (0, 0, turn))
    root.scale = (k, k, k)
    door, gap, parts = -math.pi / 2, .27, []

    def radius(z):
        return 2.5 + .28 * math.sin(min(z, 2.6) / 2.6 * math.pi) - .12 * z / 2.6

    prof = [(radius(2.6 * i / 20), 2.6 * i / 20) for i in range(21)]
    wall = lathe(name + "_mur", prof, m["terre_rouge"], 128, (door, gap))
    modifier(wall, "SOLIDIFY", thickness=.24, offset=-1.0)
    parts.append(wall)
    parts.append(lathe(name + "_sol", [(0, .06), (2.5, .06), (2.7, .02), (2.75, -.2)], m["pierre"], 64))
    # Frise : l'entrelacs des racines, deux brins clairs et un indigo qui se croisent sans fin.
    for s, (mat, r) in enumerate((("blanc", .034), ("indigo", .034), ("blanc", .034))):
        line = []
        for i in range(241):
            a = door + gap + .1 + (TAU - 2 * gap - .2) * i / 240
            w = TAU * (s / 3) + a * 11
            z = 1.95 + .17 * math.sin(w)
            line.append(polar(a, radius(z) + .035 + .025 * math.cos(w * 1.5 + s), z))
        parts.append(tube(f"{name}_frise_{s}", [line], r, m[mat], res=2))
    # Toit : écailles de feuilles en cinq rangs, vertes en bas (vivantes), mûres en haut.
    def slope(t):
        low, t = min(t, 0), min(max(t, 0), 1)
        return 3.75 * (1 - t) ** .92 + .22 - low * 3, 2.35 + 2.75 * t ** 1.25 + low * 2.5
    shell = lathe(name + "_comble", [(*slope(i / 16),) for i in range(17)], m["feuille_mure"], 64)
    parts.append(shell)
    rows = 7 if F["tour"] > .1 else 0  # au loin, le comble suffit
    for row in range(rows):
        t0 = row / rows * .9
        count = max(8, round(22 * (1 - t0) + 5))
        verts, faces = [], []
        for i in range(count):
            a = TAU * (i + .5 * (row % 2)) / count + rng.uniform(-.03, .03)
            wide, long = TAU / count * .72, .24
            nu, nv, b = *((4, 6) if F["tour"] == 1 else (2, 4) if F["plein"] else (2, 2)), len(verts)
            for v in range(nv + 1):
                q = v / nv
                t = t0 + long * (1 - q) - .035
                r, z = slope(max(t, -.02))
                if t < 0:
                    z -= .25 * -t * 10 * .1
                shape = math.sin(math.pi * min(1, (.16 + .84 * (1 - q)) * .62)) ** .7 if q > .5 else 1
                for u in range(nu + 1):
                    x = u / nu * 2 - 1
                    verts.append(polar(a + x * wide * shape, r + .09 + .05 * q - .05 * x * x, z + .10 - .10 * x * x + .05 * q))
            for v in range(nv):
                for u in range(nu):
                    c = b + v * (nu + 1) + u
                    faces.append((c, c + 1, c + nu + 2, c + nu + 1))
        parts.append(mesh(f"{name}_ecailles_{row}", verts, faces, m["feuille_toit" if row < 3 else "feuille_mure"]))
    # Côtes : des racines sortent de terre, suivent le mur et se nouent au faîte.
    ribs = []
    for i in range(7):
        a = door + TAU * (i + .5) / 7
        pts = [polar(a - .16, 4.5, -.25), polar(a - .10, 3.5, .30), polar(a - .04, 3.0, 1.4), polar(a, 3.75, 2.5)]
        pts += [polar(a + .22 * t, slope(t)[0] + .2, slope(t)[1] + .16) for t in (.25, .5, .75, .97)]
        ribs.append(smooth_path(pts, 60))
    parts.append(braid(name + "_cotes", ribs, m, .075, 3, 4))
    knot = [polar(TAU * i / 40 * 3, .30 + .09 * math.cos(TAU * i / 40 * 7), 5.2 + .13 * math.sin(TAU * i / 40 * 7)) for i in range(40)]
    parts.append(tube(name + "_noeud", [knot], .07, m["racine"], closed=True))
    parts.append(vent.crystal(name + "_coeur", Vector((0, 0, 5.62)), .16, .62, m["seve"]))
    # Porte : un anneau de racines, lumière d'ambre au dedans.
    ring = [Vector((1.0 * math.cos(w), -2.72 - .06 * math.sin(w), 1.02 + 1.18 * math.sin(w))) for w in [math.pi * (-.22 + 1.44 * i / 40) for i in range(41)]]
    parts.append(braid(name + "_porte", [ring], m, .085, 3, 6))
    parts.append(tube(name + "_porte_seve", [[p * 1.0 + Vector((0, -.12, 0)) for p in ring]], .016, m["seve"]))
    glow_ = lathe(name + "_foyer", [(0, .06), (.42, .10), (.30, .22), (.34, .34), (.12, .62), (0, .8)], m["ambre"], 24)
    parts.append(glow_)
    for s in (-1, 1):  # petites fenêtres rondes
        a = door + s * .95
        c = polar(a, radius(1.2) + .03, 1.2)
        side, up = polar(a + math.pi / 2, 1), Vector((0, 0, 1))
        disc = [c + (side * math.cos(TAU * i / 24) + up * math.sin(TAU * i / 24)) * .27 for i in range(24)]
        parts.append(mesh(f"{name}_vitre_{s}", disc, [tuple(range(24))], m["ambre"], False))
        parts.append(tube(f"{name}_oeil_{s}", [disc], .05, m["racine"], closed=True))
    for ob in parts:
        ob.parent = root
    return root


def pod(name, m, rng, at, k=1.0, hang=3.0):
    """Cabosse : grenier tressé qui pend d'une branche, à l'abri des bêtes et de l'eau."""
    import vent
    root = vent.empty(name, at, (rng.uniform(-.05, .05), rng.uniform(-.05, .05), rng.uniform(0, TAU)))
    root.scale = (k, k, k)
    def r(z):
        t = z / 3.0
        return 1.15 * math.sin(math.pi * (.04 + .94 * t) ** .85) ** .75 + .02
    parts = [lathe(name + "_panse", [(r(3 * i / 24), 3 * i / 24) for i in range(25)], m["vannerie"], 64)]
    lines = []
    for s in (-1, 1):  # vannerie en losanges
        for i in range(14):
            lines.append([polar(TAU * i / 14 + s * z * .55, r(z) + .03, z) for z in [3 * q / 30 for q in range(1, 30)]])
    parts.append(tube(name + "_vannerie", lines, .032, m["racine"], res=1))
    for z, mat in ((.95, "terre_rouge"), (1.5, "blanc"), (2.05, "terre_rouge")):
        parts.append(tube(f"{name}_ceinture_{z}", [[polar(TAU * i / 64, r(z) + .05, z) for i in range(64)]], .055, m[mat], closed=True))
    parts.append(braid(name + "_attache", [[Vector((.05 * math.sin(z), 0, z)) for z in [2.9 + hang * q / 20 for q in range(21)]]], m, .07, 3, 4))
    parts.append(vent.crystal(name + "_goutte", Vector((0, 0, -.18)), .12, .5, m["seve"]))
    for ob in parts:
        ob.parent = root
    return root


def lantern(name, m, at, drop=1.2):
    """Calebasse percée : une lueur d'ambre au bout d'une liane."""
    at = Vector(at)
    tube(name + "_fil", [[at, at - Vector((0, 0, drop))]], .012, m["corde"])
    c = at - Vector((0, 0, drop + .22))
    ob = lathe(name + "_corps", [(.0, -.2), (.13, -.16), (.18, -.04), (.13, .08), (.06, .16), (.05, .24)], m["ambre"], 24)
    ob.location = c
    cage = [[c + polar(TAU * i / 7 + z * 2, (.19 if abs(z + .04) < .1 else .145), z) for z in (-.19, -.12, -.04, .05, .12, .2)] for i in range(7)]
    tube(name + "_cage", cage, .014, m["racine"])


def arch(name, m, at, turn, k=1.0):
    """Racine-chemin : une arche de pierre gravée, prise dans les racines ; la sève palpite."""
    import vent
    root = vent.empty(name, at, (0, 0, turn))
    root.scale = (k, k, k)
    parts, rng = [], random.Random(5)
    n = 15
    for i in range(n):
        w = math.pi * (-.08 + 1.16 * (i + .5) / n)
        c = Vector((1.75 * math.cos(w), 0, 1.35 + 1.9 * math.sin(w)))
        verts = [Vector((x * .30, y * .42, z * .225)) for z in (-1, 1) for y in (-1, 1) for x in (-1, 1)]
        turn_ = Matrix.Rotation(-(w), 4, "Y")
        ob = mesh(f"{name}_pierre_{i}", [turn_ @ v + c for v in verts], [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)], m["pierre"], False)
        modifier(ob, "BEVEL", width=.045, segments=2)
        parts.append(ob)
        mark = [c + turn_ @ Vector((.1 * math.cos(q), -.435, .1 * math.sin(q))) for q in [TAU * j / 5 * 2 for j in range(5)]]
        parts.append(tube(f"{name}_glyphe_{i}", [mark], .014, m["seve"], closed=True))
    grip = []
    for s in (-1, 1):
        for j in range(4):
            y = rng.uniform(-.5, .5)
            grip.append(smooth_path([(s * (3.4 + j * .3), y * 2, -.3), (s * 2.5, y, .5 + j * .25), (s * (2.0 - .25 * j), -y, 1.7 + j * .5),
                                     (s * (1.2 - .3 * j), y, 3.1 + .12 * j), (-s * .5, -y, 3.55 + .1 * j)], 46))
    parts.append(braid(name + "_racines", grip, m, .085, 3, 4))
    veil = [Vector((1.45 * math.cos(w), .05, 1.35 + 1.6 * math.sin(w))) for w in [math.pi * (-.1 + 1.2 * i / 40) for i in range(41)]]
    parts.append(mesh(name + "_voile", veil, [tuple(range(41))], m["voile"], False))
    for ob in parts:
        ob.parent = root
    return root


def fern(name, m, rng, k=1.0):
    """Fougère : des crosses qui retombent, folioles par paires."""
    verts, faces = [], []
    for f in range(9):
        a, long, high = TAU * f / 9 + rng.uniform(-.3, .3), rng.uniform(.8, 1.25) * k, rng.uniform(.45, .8) * k
        spine = [polar(a, long * t, high * math.sin(t * 2.3) + .04) for t in [i / 16 for i in range(17)]]
        for i in range(1, 16):
            t = i / 16
            ahead = (spine[i + 1] - spine[i - 1]).normalized()
            side = ahead.cross(Vector((0, 0, 1))).normalized()
            size = .26 * k * math.sin(math.pi * min(1, t * .85 + .15)) ** .8
            for s in (-1, 1):
                b = len(verts)
                tip = spine[i] + side * s * size + ahead * size * .35 - Vector((0, 0, size * .25))
                verts += [spine[i] - ahead * .03 * k, spine[i] + (tip - spine[i]) * .5 - ahead * .035 * k, tip, spine[i] + (tip - spine[i]) * .5 + ahead * .035 * k]
                faces.append((b, b + 1, b + 2, b + 3))
    return mesh(name, verts, faces, m["fougere"], False)


def taro(name, m, rng, k=1.0):
    """Oreille d'éléphant : cinq grandes feuilles sur tiges."""
    parts = []
    for i in range(6):
        a, tall = TAU * i / 6 + rng.uniform(-.3, .3), rng.uniform(.6, 1.3) * k
        ob = leaf(m, f"{name}_{i}", rng.uniform(.7, 1.05) * k, .32 * k, "taro", .3, .5)
        ob.location = polar(a, .38 * k, tall)
        ob.rotation_euler = Euler((rng.uniform(-.2, .2), rng.uniform(.05, .5), a))
        parts.append(ob)
    stems = [smooth_path([(0, 0, 0), ob.location * .5 + Vector((0, 0, .15 * k)), ob.location], 8) for ob in parts]
    if F["tour"] > .1:
        parts.append(tube(name + "_tiges", stems, .018 * k, m["fougere"], res=1))
    return parts


def crown(name, m, rng, count=2600, spread=1.0):
    """Paquet de feuilles de la canopée : un nuage plat de petites feuilles."""
    verts, faces = [], []
    for _ in range(count):
        a, r, z = rng.uniform(0, TAU), math.sqrt(rng.random()), rng.gauss(0, .16)
        c = Vector((math.cos(a) * r * 2.6, math.sin(a) * r * 2.6, z * 2.4 + .6 * (1 - r * r))) * spread
        u = Vector((rng.gauss(0, 1), rng.gauss(0, 1), rng.gauss(0, .35))).normalized()
        v = u.cross(Vector((rng.gauss(0, .5), rng.gauss(0, .5), 1))).normalized()
        s, b = rng.uniform(.10, .2) * spread, len(verts)
        verts += [c - u * s, c + v * s * .42, c + u * s, c - v * s * .42]
        faces.append((b, b + 1, b + 2, b + 3))
    return mesh(name, verts, faces, m["canopee"], False)
