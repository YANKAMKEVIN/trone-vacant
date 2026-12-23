"""Maisons et mobilier de Kélenga : casser la répétition des cases-fleurs.

Case jumelle, maison à terrasse, longue maison, atelier ouvert, séchoir, charrette, jarres, banc du conseil
et arbre à palabres. Même langage que la case : terre lissée, laiton, cristal. Repère : façade vers -Y."""
import math

from mathutils import Vector

import vent
from brousse import _lump
from lieux_vent import band_of_lozenges, box, loft, rounded, square_ring, tiles
from nature_savanes import _limb
from pieces import F, TAU, lathe, mesh, polar, smooth_path, tube
from savanes import _frieze, _ring, _roof, _studs


def _door(prefix, m, at, half=.55, spring=1.35, rise=.5, turn=0.0):
    """Porte posée sur la façade : arc de laiton, fond éclairé, lattes de bois entrouvertes."""
    c, s = math.cos(turn), math.sin(turn)
    spot = lambda x, y, z: Vector(at) + Vector((x * c - y * s, x * s + y * c, z))
    curve = [(-half * math.cos(math.pi * k / 16), spring + rise * math.sin(math.pi * k / 16)) for k in range(17)]
    path = [spot(-half, 0, 0)] + [spot(x, 0, z) for x, z in curve] + [spot(half, 0, 0)]
    tube(prefix + "_arc", [path], .07, m["laiton"], res=5)
    ring = [spot(x * .98, .05, z) for x, z in [(-half, 0), (half, 0)] + list(reversed(curve))]
    mesh(prefix + "_foyer", ring, [tuple(range(len(ring)))], m["foyer"], smooth=False)
    for k in range(3):
        x = -half + .16 + k * .27
        tall = spring + rise * math.sqrt(max(0, 1 - (x / half) ** 2)) - .05
        v = [spot(x - .12, -.02, .02), spot(x + .12, -.02, .02), spot(x + .12, -.02, tall), spot(x - .12, -.02, tall)]
        mesh(f"{prefix}_latte_{k}", v, [(0, 1, 2, 3)], m["bois"], smooth=False)
    step = lathe(prefix + "_seuil", [(0, .1), (.8, .1), (.86, 0)], m["pierre"], 28)
    step.location = spot(0, -.2, 0)


def twin(m, rng):
    """Case jumelle : deux corps ronds de tailles inégales, réunis par un couloir."""
    for k, (x, y, r, tall, top) in enumerate(((-1.15, 0, 2.0, 2.5, 5.0), (2.15, .55, 1.45, 2.0, 3.9))):
        shape = lambda z, r=r: r - .05 * z + .05 * math.sin(z * 1.7)
        body = [lathe(f"jumelle_mur_{k}", [(shape(tall * i / 14), tall * i / 14) for i in range(15)], m["terre"], 96),
                lathe(f"jumelle_argile_{k}", [(shape(z) + .015, z) for z in (0, .3, .55, .62)], m["argile"], 96)]
        never = lambda a, w: False
        names = set(o.name for o in _all())
        _frieze(f"jumelle_frise_{k}", shape, m, tall - .72, tall - .22, 18 if k == 0 else 13, never)
        _ring(f"jumelle_filet_{k}", shape(tall) + .02, tall - .12, .026, m["laiton"])
        low = [(r + .72, tall - .12), (r * .86, tall + (top - tall) * .34), (r * .46, tall + (top - tall) * .72), (.12, top)]
        _roof(f"jumelle_toit_{k}", m, rng, 7 if k == 0 else 6, low, 560 if k == 0 else 340, spine=.018, taper=.12)
        for ob in body + [o for o in _all() if o.name not in names and o.parent is None]:
            if ob not in body or True:
                ob.location += Vector((x, y, 0))
        vent.sphere(f"jumelle_coeur_{k}", (x, y, top + .28), .3 if k == 0 else .2, m)
    loft("jumelle_couloir", [(Vector((.75, .35, z)), .75, .62) for z in (0, .9, 1.75)], m["terre"], power=4)
    _door("jumelle_porte", m, (-1.15, -2.04, 0))
    lathe("jumelle_jarre", [(.16, 0), (.33, .3), (.3, .52), (.14, .74), (.18, .84)], m["argile"], 28).location = (1.3, -1.5, 0)


def _all():
    import bpy
    return list(bpy.context.scene.objects)


def terrace(m, rng):
    """Maison à terrasse : deux cubes de terre lissée, perches de bois, escalier dehors, toile au vent."""
    loft("terrasse_bas", [(Vector((0, 0, z)), 2.45 - .06 * z, 2.15 - .06 * z) for z in (0, .8, 1.7, 2.7)], m["terre"], power=6, n=64)
    loft("terrasse_argile", [(Vector((0, 0, z)), 2.5 - .06 * z, 2.2 - .06 * z) for z in (0, .5, .56)], m["argile"], power=6, n=64, cap=False)
    loft("terrasse_haut", [(Vector((-.95, .45, z)), 1.32 - .05 * (z - 2.6), 1.45 - .05 * (z - 2.6)) for z in (2.6, 3.6, 4.7)], m["terre"], power=6, n=56)
    # Merlons : des pointes de terre, un cristal sur les quatre angles.
    for k in range(18):
        x, y = rounded(TAU * k / 18, 6)
        big = k % 9 in (2, 7)
        ob = lathe(f"terrasse_merlon_{k}", [(.2, 0), (.17, .22), (.07, .5 if not big else .72), (0, .56 if not big else .8)], m["terre"], 18)
        ob.location = (x * 2.16, y * 1.86, 2.66)
    for sx in (-1, 1):
        for sy in (-1, 1):
            at = Vector((-.95 + sx * 1.0, .45 + sy * 1.12, 4.66))
            lathe(f"terrasse_pointe_{sx}{sy}", [(.2, 0), (.16, .3), (.05, .74), (0, .78)], m["terre"], 18).location = at
            vent.crystal(f"terrasse_eclat_{sx}{sy}", at + Vector((0, 0, .92)), .05, .2, m["cristal"])
    # Perches : elles servent d'échelle quand on refait l'enduit.
    sticks = []
    for z, hx, hy, cx, cy in ((2.15, 2.33, 2.03, 0, 0), (4.1, 1.24, 1.38, -.95, .45)):
        for k in range(5):
            u = -.72 + .36 * k
            for s in (-1, 1):
                sticks.append([Vector((cx + u * hx, cy + s * (hy - .15), z)), Vector((cx + u * hx, cy + s * (hy + .34), z + .02))])
                if k % 2 == 0:
                    sticks.append([Vector((cx + s * (hx - .15), cy + u * hy, z)), Vector((cx + s * (hx + .34), cy + u * hy, z + .02))])
    tube("terrasse_perches", sticks, .055, m["bois"], res=2)
    band_of_lozenges("terrasse_frise", lambda x, z, lift: Vector((x, -2.03 - lift, z)), m, 1.72, 1.7, .46, 8)
    square_ring("terrasse_filet", (0, 0, 2.42), 2.33, 2.03, .028, m["laiton"], 6)
    square_ring("terrasse_filet_haut", (-.95, .45, 4.46), 1.25, 1.38, .024, m["laiton"], 6)
    _door("terrasse_porte", m, (-.5, -2.16, 0), .55, 1.0, .42)
    for k, (x, z) in enumerate(((-1.5, 3.55), (-.55, 3.55))):
        tiles(f"terrasse_fenetre_{k}", lambda a, b, lift, x=x, z=z: Vector((x + a, -.92 - lift, z + b)), [[(-.16, -.3), (.16, -.3), (.16, .18), (0, .38), (-.16, .18)]], .02, m["foyer"])
    for k in range(9):
        box(f"terrasse_marche_{k}", (2.75, -1.75 + .36 * k, .15 * (k + 1)), (.74, .38, .3 * (k + 1)), m["terre"])
    # Toile tendue sur la terrasse.
    n = 10 if F["plein"] else 5
    sail = lambda u, v: Vector((.35 + 1.75 * u, -1.75 + 3.3 * v, 4.42 - .5 * u - .3 * math.sin(math.pi * u) * math.sin(math.pi * v)))
    verts = [sail(i / n, j / n) for j in range(n + 1) for i in range(n + 1)]
    faces = [(j * (n + 1) + i, j * (n + 1) + i + 1, (j + 1) * (n + 1) + i + 1, (j + 1) * (n + 1) + i) for j in range(n) for i in range(n)]
    mesh("terrasse_toile", verts, faces, m["safran"])
    tube("terrasse_mats", [[Vector((2.05, y, 2.6)), Vector((2.12, y, 3.98))] for y in (-1.72, 1.52)], .045, m["bois"])


def longhouse(m, rng):
    """Longue maison des tisserandes : murs ovales, faîtage courbe qui se relève en deux cornes de laiton."""
    loft("longue_mur", [(Vector((0, 0, z)), 3.5 - .06 * z, 1.75 - .05 * z) for z in (0, .7, 1.5, 2.15)], m["terre"], power=3, n=80)
    loft("longue_argile", [(Vector((0, 0, z)), 3.54 - .06 * z, 1.79 - .05 * z) for z in (0, .5, .56)], m["argile"], power=3, n=80, cap=False)
    nu, nv = (26, 14) if F["plein"] else (12, 6)

    def thatch(u, v, lift=0.0):
        a, b = 2 * u - 1, 2 * v - 1
        ridge = 4.0 + .95 * abs(a) ** 2.6
        wide = 2.35 * math.sqrt(max(0, 1 - (abs(a) * .93) ** 3.2)) + .12
        fall = abs(b) ** 1.25
        return Vector((a * 4.15 * (1 - .06 * fall), b * wide, ridge + lift - fall * (ridge - 1.95) + .12 * math.sin(math.pi * abs(b))))

    verts = [thatch(i / nu, j / nv) for j in range(nv + 1) for i in range(nu + 1)]
    faces = [(j * (nu + 1) + i, j * (nu + 1) + i + 1, (j + 1) * (nu + 1) + i + 1, (j + 1) * (nu + 1) + i) for j in range(nv) for i in range(nu)]
    uvs = [(abs(2 * j / nv - 1) * 1.4, i / nu * 4) for j in range(nv + 1) for i in range(nu + 1)]
    mesh("longue_toit", verts, faces, m["chaume"], uvs=[(v, u) for u, v in uvs])
    # Pignons : terre et poutres sous les deux cornes, en retrait du chaume.
    for s in (-1, 1):
        u = .5 + .455 * s
        rim = [thatch(u, k / 14, -.06) for k in range(15)]
        mesh(f"longue_pignon_{s}", rim, [tuple(range(15)) if s < 0 else tuple(reversed(range(15)))], m["terre"], False)
        tube(f"longue_poutre_{s}", [[rim[7] + Vector((s * .03, 0, 0)), Vector((rim[7].x + s * .03, 0, 2.0))], [rim[2] + Vector((s * .03, 0, .1)), rim[12] + Vector((s * .03, 0, .1))]], .07, m["bois"], res=2)
    tube("longue_faite", [[thatch(k / 40, .5, .08) for k in range(41)]], .075, m["laiton"], res=4)
    for u in (.2, .35, .5, .65, .8):
        tube(f"longue_cote_{u}", [[thatch(u, k / 20, .05) for k in range(21)]], .026, m["laiton"])
        _studs(f"longue_seve_{u}", [(thatch(u, v, .08), -math.pi / 2) for v in (.1, .18, .26, .34, .42)], .04, m["veine"])
    for s in (-1, 1):
        vent.crystal(f"longue_corne_{s}", thatch(.5 + .5 * s, .5) + Vector((0, 0, .34)), .09, .34, m["cristal"])
    band_of_lozenges("longue_frise", lambda x, z, lift: Vector((x, -1.67 * (1 - (abs(x) / 3.42) ** 3) ** (1 / 3) - lift, z)), m, 1.62, 2.7, .46, 12)
    _door("longue_porte", m, (0, -1.76, 0), .62, .92, .4)
    for k, x in enumerate((-2.0, 2.0)):
        box(f"longue_banc_{k}", (x, -2.1, .22), (1.5, .42, .44), m["terre"])
    # Étoffes qui sèchent sous l'auvent.
    for k, key in enumerate(("indigo", "etoffe", "safran", "blanc")):
        x = (-2.75, -2.1, 1.75, 2.4)[k]
        v = [Vector((x, -2.02, 1.95)), Vector((x + .5, -2.02, 1.95)), Vector((x + .48, -2.06, .85)), Vector((x + .02, -2.06, .8))]
        mesh(f"longue_etoffe_{k}", v, [(0, 1, 2, 3)], m[key], False)


def workshop(m, rng):
    """Atelier ouvert : six poteaux, un chaume bas, le métier à tisser et ses fils tendus."""
    for i in range(6):
        a = TAU * i / 6 + .5
        tube(f"atelier_poteau_{i}", [smooth_path([polar(a, 2.1, 0), polar(a, 2.03, 1.1), polar(a, 1.95, 2.2)], 6)], .085, m["bois"], res=2)
        lathe(f"atelier_bague_{i}", [(.12, 0), (.12, .1)], m["laiton"], 14).location = polar(a, 2.0, 1.7)
    _roof("atelier_toit", m, rng, 8, [(2.95, 1.98), (2.05, 2.55), (1.1, 3.1), (.35, 3.45)], 620, spine=.018, taper=.2)
    vent.sphere("atelier_coeur", (0, 0, 3.75), .26, m)
    lathe("atelier_sol", [(0, .1), (2.3, .1), (2.42, 0)], m["argile"], 48)
    for s in (-1, 1):
        tube(f"atelier_cadre_{s}", [[Vector((s * .75, .55, .1)), Vector((s * .75, .55, 1.6))], [Vector((s * .75, -.75, .1)), Vector((s * .75, -.75, .75))],
                                    [Vector((s * .75, .55, 1.5)), Vector((s * .75, -.75, .72))]], .05, m["bois"], res=2)
    tube("atelier_ensouples", [[Vector((-.85, .55, 1.55)), Vector((.85, .55, 1.55))], [Vector((-.85, -.75, .74)), Vector((.85, -.75, .74))]], .06, m["bois"], res=2)
    for k in range(5):
        x0, x1 = -.62 + .25 * k, -.62 + .25 * (k + 1)
        mesh(f"atelier_drap_{k}", [Vector((x0, -.75, .8)), Vector((x1, -.75, .8)), Vector((x1, .1, 1.24)), Vector((x0, .1, 1.24))], [(0, 1, 2, 3)],
             m[("indigo", "blanc", "etoffe", "blanc", "indigo")[k]], False)
    tube("atelier_fils", [[Vector((-.6 + .1 * k, .1, 1.24)), Vector((-.6 + .1 * k, .55, 1.55))] for k in range(13)], .008, m["toile"])
    for k, (x, y, key) in enumerate(((-1.3, .7, "indigo"), (-1.25, .3, "safran"), (1.35, .5, "etoffe"))):
        lathe(f"atelier_pelote_{k}", [(0, 0), (.17, .06), (.2, .18), (.13, .3), (0, .34)], m[key], 18).location = (x, y, .1)


def rack(m, rng):
    """Séchoir : perches croisées, étoffes teintes et gerbes de mil pendues."""
    for s in (-1, 1):
        tube(f"sechoir_pied_{s}", [[Vector((s * 1.8, -.5, 0)), Vector((s * 1.8, .08, 2.15))], [Vector((s * 1.8, .5, 0)), Vector((s * 1.8, -.08, 2.15))]], .055, m["bois"], res=2)
    tube("sechoir_barre", [[Vector((-2.1, 0, 2.05)), Vector((2.1, 0, 2.05))]], .05, m["bois"], res=2)
    n = 6 if F["plein"] else 3
    for k, (x, w, long, key) in enumerate(((-1.5, .8, 1.35, "indigo"), (-.6, .62, 1.1, "safran"), (.12, .75, 1.45, "etoffe"))):
        verts = [Vector((x + w * i / n, .05 + .07 * math.sin(i * 1.9 + k) * (1 - j), 2.08 - long * (1 - j))) for j in (1, .5, 0) for i in range(n + 1)]
        faces = [(j * (n + 1) + i, j * (n + 1) + i + 1, (j + 1) * (n + 1) + i + 1, (j + 1) * (n + 1) + i) for j in range(2) for i in range(n)]
        mesh(f"sechoir_etoffe_{k}", verts, faces, m[key])
    for k in range(3):
        ob = lathe(f"sechoir_gerbe_{k}", [(.03, 0), (.06, -.16), (.17, -.55), (.13, -.78), (0, -.82)], m["mil"], 16)
        ob.location = (1.12 + .3 * k, 0, 2.0)


def cart(m, rng):
    """Charrette à sacs : deux grandes roues cerclées de laiton, brancards posés."""
    for s in (-1, 1):
        rim = [Vector((s * .78, math.cos(TAU * k / 28) * .62, .62 + math.sin(TAU * k / 28) * .62)) for k in range(28)]
        tube(f"charrette_roue_{s}", [rim], .055, m["bois"], closed=True, res=2)
        tube(f"charrette_cercle_{s}", [[Vector((p.x + s * .02, p.y * 1.07, .62 + (p.z - .62) * 1.07)) for p in rim]], .02, m["laiton"], closed=True)
        tube(f"charrette_rayons_{s}", [[Vector((s * .78, 0, .62)), rim[4 * k]] for k in range(7)], .03, m["bois"], res=1)
        tube(f"charrette_brancard_{s}", [[Vector((s * .42, .9, .78)), Vector((s * .4, -.9, .74)), Vector((s * .34, -2.1, .12))]], .045, m["bois"], res=2)
    tube("charrette_essieu", [[Vector((-.84, 0, .62)), Vector((.84, 0, .62))]], .05, m["bois"], res=2)
    box("charrette_plateau", (0, .05, .82), (1.15, 1.75, .07), m["bois"])
    for k, (x, y, z, key) in enumerate(((-.28, .5, .86, "toile"), (.3, .45, .86, "toile"), (0, -.15, .86, "corde"), (0, .42, 1.2, "toile"))):
        _lump(f"charrette_sac_{k}", Vector((x, y, z + .2)), (.32, .42, .24), m[key], k * 3.7, .18, False, (14, 9))


def jars(m, rng):
    """Coin des jarres : trois terres cuites, un tas de bois, une natte roulée."""
    for k, (x, y, r, tall) in enumerate(((0, 0, .42, 1.0), (.72, .22, .3, .74), (.35, -.6, .24, .56))):
        lathe(f"jarres_corps_{k}", [(r * .55, 0), (r, tall * .34), (r * .96, tall * .56), (r * .42, tall * .84), (r * .52, tall), (r * .4, tall * .97)], m["argile"], 36).location = (x, y, 0)
        tube(f"jarres_filet_{k}", [[Vector((x, y, 0)) + polar(TAU * i / 26, r * .99, tall * .52) for i in range(26)]], .016, m["laiton" if k == 0 else "ocre"], closed=True)
    logs = [[Vector((-1.5, -.4 + .2 * i + .1 * (j % 2), .1 + .17 * j)), Vector((-.62, -.38 + .2 * i + .1 * (j % 2), .1 + .17 * j))] for j in range(3) for i in range(4 - j)]
    tube("jarres_bois", logs, .085, m["bois"], res=1)


def bench(m, rng):
    """Banc du conseil : un anneau de terre et de bois, ouvert sur deux allées, autour du grand arbre."""
    for k in range(2):
        a0, a1 = math.pi * k + .32, math.pi * (k + 1) - .32
        n = 20 if F["plein"] else 10
        prof = [(3.3, 0), (3.34, .4), (3.95, .4), (4.02, 0)]
        for name, pts, key in (("assise", prof, "terre"), ("bois", [(3.26, .4), (3.28, .5), (4.0, .5), (4.03, .4)], "bois")):
            verts = [polar(a0 + (a1 - a0) * i / n, r, z) for i in range(n + 1) for r, z in pts]
            faces = [(4 * i + j, 4 * i + j + 1, 4 * i + j + 5, 4 * i + j + 4) for i in range(n) for j in range(3)] + [(0, 1, 2, 3), (4 * n + 3, 4 * n + 2, 4 * n + 1, 4 * n)]
            mesh(f"banc_{name}_{k}", verts, faces, m[key], smooth=False)
        tube(f"banc_filet_{k}", [[polar(a0 + (a1 - a0) * i / 30, 4.04, .3) for i in range(31)]], .025, m["laiton"])
        for a in (a0, a1):
            lathe(f"banc_borne_{k}_{a:.1f}", [(.24, 0), (.2, .62), (.1, .78), (0, .8)], m["terre"], 20).location = polar(a, 3.66)
            vent.crystal(f"banc_eclat_{k}_{a:.1f}", polar(a, 3.66, .98), .06, .24, m["cristal"])


def council_tree(m, rng):
    """Arbre à palabres, 12 m : tronc torsadé sur de hautes racines, branches maîtresses, large voûte en nuages."""
    n = max(14, round(60 * F["tour"]))
    levels = [(-.3, 2.5), (.15, 2.05), (.7, 1.6), (1.6, 1.28), (2.8, 1.12), (4.0, 1.16), (4.9, 1.0), (5.4, .5)]
    verts = []
    for k, (z, r) in enumerate(levels):
        for i in range(n):
            a = TAU * i / n + z * .16
            root = max(0, math.sin(4 * a + .6)) ** 1.5 * max(0, 1 - z / 2.4) * .75
            fold = 1 + .07 * math.sin(7 * a - z * .8) + .04 * math.sin(12 * a + z) + root
            verts.append(polar(a, r * fold, z))
    faces = [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for k in range(len(levels) - 1) for i in range(n)]
    faces.append(tuple((len(levels) - 1) * n + i for i in range(n)))
    mesh("palabre_tronc", verts, faces, m["ecorce"])
    tips = []
    for i in range(7):
        a = TAU * i / 7 + rng.uniform(-.2, .2)
        reach, top = rng.uniform(3.6, 5.0), rng.uniform(7.4, 9.0)
        root = polar(a, .62, rng.uniform(3.9, 5.0))
        knee = root.lerp(polar(a, reach, top), .5) + Vector((0, 0, .7))
        tip = polar(a + rng.uniform(-.15, .15), reach, top)
        _limb(f"palabre_branche_{i}", [root, knee, tip], .46, .13, m["ecorce"], 24)
        tips.append(tip)
        for s in (-1, 1):
            end = knee.lerp(tip, .6) + polar(a + s * 1.1, rng.uniform(1.3, 2.0), rng.uniform(.6, 1.2))
            _limb(f"palabre_rameau_{i}_{s}", [knee.lerp(tip, .25), knee.lerp(end, .6) + Vector((0, 0, .25)), end], .17, .05, m["ecorce"], 14)
            tips.append(end)
    tips += [Vector((0, 0, 10.2)), Vector((1.6, .8, 9.9)), Vector((-1.5, -.9, 9.8))]
    for i, tip in enumerate(tips):
        big = rng.uniform(1.35, 1.9)
        _lump(f"palabre_nuage_{i}", tip + Vector((0, 0, .35)), (big, big * rng.uniform(.85, 1), .85), m["feuille"], i * 6.1, .75, True, (16, 9))
        for k in range(3 if F["plein"] else 0 if F.get("mince") else 1):
            at = tip + polar(rng.uniform(0, TAU), big * .5, .85 + .18 * k)
            _lump(f"palabre_cime_{i}_{k}", at, (big * .6, big * .55, .5), m["feuille_claire"], i * 2.3 + k, .8, True, (12, 7))
    # Lanternes du conseil : des cristaux pendus aux branches basses.
    for k in range(5):
        a = TAU * k / 5 + .3
        top = polar(a, 2.9, 8.3)
        low = polar(a, 2.9, 3.9 + .5 * (k % 2))
        tube(f"palabre_fil_{k}", [[top, low]], .012, m["corde"])
        vent.crystal(f"palabre_lanterne_{k}", low - Vector((0, 0, .2)), .09, .36, m["cristal"])
