"""Suite d'Ekondo ([ekondo.py]) : la roue d'eau, les monolithes, le marché, les jardins, la teinture, les toits et la fête."""
import math

from mathutils import Vector

import vent
from ekondo import lozenges
from lieux_vent import box, loft, square_ring
from nature_savanes import _limb
from pieces import F, TAU, lathe, mesh, polar, tube


def water_wheel(m, rng):
    """Grande roue de laiton, neuf mètres : elle puise le fleuve et le monte au palais. Axe selon y."""
    for s in (-1, 1):
        loft(f"roue_pile_{s}", [(Vector((0, s * 1.9, z)), hx, .55) for z, hx in ((-3, 1.6), (0, 1.5), (5.0, .8), (5.6, .8))], m["terre"], 5, 20)
    hub = vent.empty("tourne_roue", (0, 0, 4.9), (math.pi / 2, 0, 0))
    lathe("roue_moyeu", [(0, -1.5), (.7, -1.45), (.7, 1.45), (0, 1.5)], m["laiton"], 20).parent = hub
    n = 24 if F["tour"] > .15 else 12
    for z in (-.95, .95):
        for r, w in ((4.3, .16), (2.9, .1)):
            tube(f"roue_jante_{z}_{r}", [[polar(TAU * i / 36, r, z) for i in range(37)]], w, m["laiton"], res=1).parent = hub
        tube(f"roue_rayons_{z}", [[polar(TAU * i / 12, .6, z), polar(TAU * i / 12, 4.3, z)] for i in range(12)], .08, m["laiton"], res=1).parent = hub
    verts, faces = [], []
    for i in range(n):
        a, b = TAU * i / n, len(verts)
        verts += [polar(a, 3.6, -.95), polar(a, 3.6, .95), polar(a + .1, 4.6, .95), polar(a + .1, 4.6, -.95)]
        faces.append((b, b + 1, b + 2, b + 3))
    mesh("roue_godets", verts, faces, m["bois"], False).parent = hub
    vent.crystal("roue_coeur", Vector((0, -2.6, 4.9)), .4, 1.0, m["cristal"])


def monolith(m, rng):
    """Monolithe des rois, quinze mètres : fendu, une veine turquoise et or le parcourt."""
    loft("mono_corps", [(Vector((x, 0, z)), hx, hy) for z, x, hx, hy in ((-3, 0, 2.1, 1.5), (0, 0, 2.0, 1.4), (8, .2, 1.75, 1.2), (13.6, .5, 1.35, 1.0), (15, 1.0, .7, .7))], m["pierre"], 6, 22)
    zig = [(-1.2, .4), (-1.2, 3.2), (.1, 4.6), (.1, 7.4), (1.1, 8.6), (1.1, 11.0), (.5, 12.0), (.6, 14.0)]
    tube("mono_veine", [[Vector((x, -1.47 + .034 * z, z)) for x, z in zig]], .1, m["veine"], res=1)
    tube("mono_or", [[Vector((x + .5, -1.46 + .034 * z, z)) for x, z in zig[:-1]]], .07, m["laiton"], res=1)


def stone_arch(m, rng):
    """Arche des rois : deux blocs dressés, une voûte de pierre royale, un canal d'eau par-dessus."""
    for s in (-1, 1):
        loft(f"arche_pile_{s}", [(Vector((s * 3.4, 0, z)), hx, 1.2) for z, hx in ((-3, 1.1), (0, 1.05), (4.4, .9))], m["pierre"], 7, 20)
        tube(f"arche_veine_{s}", [[Vector((s * 3.4, -1.24, .4)), Vector((s * 3.4 - s * .4, -1.24, 1.6)), Vector((s * 3.4 + s * .3, -1.24, 2.8)), Vector((s * 3.4, -1.24, 4.2))]], .08, m["veine"], res=1)
    k = 11
    for i in range(k):
        a0, a1 = math.pi * (i + .03) / k, math.pi * (i + .97) / k
        verts = [Vector((r * math.cos(a), y, 4.3 + r * math.sin(a))) for a in (a0, a1) for r, y in ((2.5, -1.1), (4.3, -1.1), (4.3, 1.1), (2.5, 1.1))]
        mesh(f"arche_voussoir_{i}", verts, [(0, 1, 2, 3)[::-1], (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], m["laiton" if i == k // 2 else "pierre"], False)


def market_stall(m, rng):
    """Étal du marché royal : dais pourpre et or, paniers, étoffes, une lanterne."""
    for x in (-1.7, 1.7):
        for y in (-1.1, 1.1):
            _limb(f"etal_poteau_{x}_{y}", [(x, y, -.3), (x, y, 2.5 if y < 0 else 2.9)], .07, .06, m["bois"], 8)
    n = 8
    for i in range(n):
        x0, x1 = -2.1 + 4.2 * i / n, -2.1 + 4.2 * (i + 1) / n
        verts = [Vector((x, y, z - .1 * math.sin(math.pi * k / 3))) for k, (y, z) in enumerate(((1.4, 3.0), (.4, 2.86), (-.6, 2.62), (-1.6, 2.3))) for x in (x0, x1)]
        faces = [(2 * k, 2 * k + 1, 2 * k + 3, 2 * k + 2) for k in range(3)]
        mesh(f"etal_toile_{i}", verts, faces + [f[::-1] for f in faces], m["pourpre" if i % 2 else "or"], False)
    box("etal_table", (0, -.4, .8), (3.2, 1.2, .12), m["bois"])
    box("etal_nappe", (0, -1.02, .55), (3.2, .04, .5), m["indigo"])
    for i, (x, mat) in enumerate(((-1.1, "or"), (-.3, "fleur"), (.5, "feuille"), (1.2, "terre_claire"))):
        lathe(f"etal_panier_{i}", [(.2, .86), (.32, 1.05), (.3, 1.1), (.22, 1.16), (0, 1.26)], m[mat], 14).location = (x, -.45, 0)
    vent.crystal("etal_lanterne", Vector((1.5, -1.3, 2.05)), .12, .3, m["ambre"])


def planter(m, rng):
    """Jardin suspendu, six mètres : bac de latérite, palmes, fleurs rouges, l'eau qui dépasse."""
    box("bac_corps", (0, 0, .35), (6.0, 1.7, 1.5), m["terre"])
    box("bac_levre", (0, 0, 1.12), (6.3, 2.0, .16), m["ivoire"])
    lozenges("bac_frise", lambda u, v: Vector(((u - .5) * 5.8, -.87, .55)), m, 9, .035, .28)
    n = 7 if F["plein"] else 5 if F["tour"] > .15 else 3
    for i in range(n):
        c = Vector((-2.5 + 5.0 * i / (n - 1), rng.uniform(-.3, .3), 1.1))
        verts, faces = [], []
        for k in range(8 if F["tour"] > .15 else 5):
            a, long, b = k * 2.4 + i, rng.uniform(.8, 1.3), len(verts)
            side = polar(a + 1.57, .13)
            verts += [c, c + polar(a, long * .5, long * .75) - side, c + polar(a, long, long * .6), c + polar(a, long * .5, long * .75) + side]
            faces.append((b, b + 1, b + 2, b + 3))
        mesh(f"bac_palme_{i}", verts, faces, m["feuille"], False)
        if F["tour"] > .15:
            verts, faces = [], []
            for k in range(5):
                p, b = c + polar(k * 1.3 + i, .6, .5 + .12 * k), len(verts)
                verts += [p] + [p + polar(TAU * q / 5, .13, .04) for q in range(5)]
                faces += [(b, b + 1 + q, b + 1 + (q + 1) % 5) for q in range(5)]
            mesh(f"bac_fleurs_{i}", verts, faces, m["fleur"], False)


def lantern(m, rng):
    """Lanterne d'Ekondo, trois mètres : mât de bois, crosse de laiton, un globe de lumière."""
    loft("lanterne_pied", [(Vector((0, 0, z)), r, r) for z, r in ((-.3, .24), (.4, .2))], m["terre"], 5, 12)
    _limb("lanterne_mat", [(0, 0, .3), (0, 0, 2.9)], .07, .05, m["bois"], 8)
    tube("lanterne_crosse", [[Vector((0, 0, 2.8)), Vector((.12, 0, 3.15)), Vector((.5, 0, 3.2)), Vector((.6, 0, 2.95))]], .035, m["laiton"], res=1)
    lathe("lanterne_globe", [(0, 2.38), (.16, 2.45), (.23, 2.65), (.16, 2.85), (0, 2.92)], m["foyer"], 14).location = (.6, 0, 0)
    for z in (2.42, 2.88):
        lathe(f"lanterne_bague_{z}", [(.1, z - .03), (.18, z), (.1, z + .03)], m["laiton"], 12).location = (.6, 0, 0)


def glyph_banner(m, rng):
    """Bannière du palais, sept mètres : étoffe pourpre, losanges d'or, sur son mât."""
    lathe("mat_pied", [(.6, -.3), (.55, .3), (.3, .5)], m["terre"], 16)
    _limb("mat_fut", [(0, 0, .3), (0, 0, 7.2)], .12, .09, m["bois"], 10)
    tube("mat_vergue", [[Vector((-1.0, -.12, 6.8)), Vector((0, -.14, 6.86)), Vector((1.0, -.12, 6.8))]], .06, m["laiton"], res=1)
    lathe("mat_pomme", [(0, 7.1), (.2, 7.3), (0, 7.7)], m["laiton"], 12)
    rows = 8
    verts = [Vector((x, -.18 - .08 * math.sin(j * .9), 6.7 - .55 * j - (.4 if j == rows and x == 0 else 0))) for j in range(rows + 1) for x in (-.8, 0, .8)]
    faces = [(3 * j + i, 3 * j + i + 1, 3 * j + i + 4, 3 * j + i + 3) for j in range(rows) for i in range(2)]
    mesh("banniere_etoffe", verts, faces + [f[::-1] for f in faces], m["pourpre"])
    for j in (1, 3, 5):
        z = 6.4 - .6 * j
        for y, turn in ((-.28, 1), (-.06, -1)):
            mesh(f"banniere_losange_{j}_{turn}", [Vector((x, y, zz)) for x, zz in ((-.42, z), (0, z - .5), (.42, z), (0, z + .5))], [(0, 1, 2, 3)[::turn]], m["or"], False)


def grand_steps(m, rng, long=6.0, wide=12.0, rise=2.4):
    """Volée du grand escalier : six mètres de long, douze de large. Le haut est vers +y ; les marches affleurent la pente."""
    n = 10 if F["tour"] > .15 else 5
    for i in range(n):
        box(f"volee_marche_{i}", (0, -long / 2 + long * (i + .5) / n, rise * (i + .5) / n - .62), (wide, long / n + .04, 1.2), m["dalle" if i % 5 else "ivoire"])
    for s in (-1, 1):
        verts = [Vector((s * (wide / 2 + dx), y, z)) for y, z0 in ((-long / 2, 0), (long / 2, rise)) for dx, z in ((-.1, z0 + .75), (.9, z0 + .75), (.9, z0 - 2), (-.1, z0 - 2))]
        mesh(f"volee_rampe_{s}", verts, [(0, 1, 5, 4)[::s], (1, 2, 6, 5)[::s], (3, 0, 4, 7)[::s], (0, 3, 2, 1)[::s], (4, 5, 6, 7)[::s]], m["terre"], False)


def dye_vats(m, rng):
    """Cuves des teinturiers : quatre bouches de terre, indigo, pourpre, or."""
    for i, (x, y, mat) in enumerate(((-1.5, -1.1, "indigo"), (1.4, -1.3, "pourpre"), (-1.2, 1.5, "or"), (1.6, 1.3, "indigo"))):
        lathe(f"cuve_{i}", [(1.25, -.6), (1.2, .5), (1.28, .66), (1.05, .7), (1.0, .45)], m["terre_claire"], 24).location = (x, y, 0)
        lathe(f"cuve_teinte_{i}", [(0, .5), (1.02, .5)], m[mat], 20).location = (x, y, 0)
        _limb(f"cuve_baton_{i}", [(x + .3, y, .4), (x + .9, y + .4, 1.9)], .05, .04, m["bois"], 6)


def drying_cloth(m, rng):
    """Étendoir des teinturiers, neuf mètres : trois étoffes hautes qui claquent."""
    for x in (-4.5, -1.5, 1.5, 4.5):
        _limb(f"etendoir_mat_{x}", [(x, 0, -.4), (x, 0, 4.4)], .1, .08, m["bois"], 8)
    tube("etendoir_perche", [[Vector((-4.8, 0, 4.2)), Vector((0, 0, 4.26)), Vector((4.8, 0, 4.2))]], .07, m["bois"], res=1)
    for i, mat in enumerate(("indigo", "pourpre", "or")):
        cols, rows = 7 if F["tour"] > .15 else 4, 5
        verts = [Vector((-4.3 + 3 * i + 2.6 * c / (cols - 1), .14 * math.sin(c * 1.4 + r * .8 + i) * r / 2, 4.15 - .78 * r)) for r in range(rows) for c in range(cols)]
        faces = [(r * cols + c, r * cols + c + 1, (r + 1) * cols + c + 1, (r + 1) * cols + c) for r in range(rows - 1) for c in range(cols - 1)]
        mesh(f"etendoir_etoffe_{i}", verts, faces + [f[::-1] for f in faces], m[mat])


def parapet(m, rng, long=8.0):
    """Parapet des toits et des quais, huit mètres : latérite basse, lisse d'ivoire, losanges ajourés."""
    box("parapet_corps", (0, 0, .2), (long, .45, 1.7), m["terre"])
    box("parapet_lisse", (0, 0, 1.12), (long + .04, .7, .16), m["ivoire"])
    for s in (-1, 1):
        lozenges(f"parapet_frise_{s}", lambda u, v, s=s: Vector(((u - .5) * long, s * .235, .6)), m, 9, .035, .28, "noir")


def palm(m, rng):
    """Palmier royal, neuf mètres."""
    _limb("palmier_tronc", [(0, 0, -.6), (.25, 0, 2.6), (.1, .1, 5.4), (.5, 0, 8.2)], .3, .19, m["bois"], 14)
    n = 13 if F["plein"] else 9 if F["tour"] > .15 else 6
    top = Vector((.5, 0, 8.2))
    for i in range(n):
        a, lift = TAU * i / n + (i % 2) * .2, .9 if i % 2 else .35
        spine = [top + polar(a, 3.4 * t, lift * 2.2 * t - (2.1 + lift) * t * t) for t in (0, .25, .5, .75, 1.0)]
        verts = []
        for k, p in enumerate(spine):
            w = (.1, .55, .7, .5, .04)[k]
            side = polar(a + 1.57, w)
            verts += [p - side - Vector((0, 0, w * .5)), p, p + side - Vector((0, 0, w * .5))]
        faces = [(3 * k + q, 3 * k + q + 1, 3 * k + q + 4, 3 * k + q + 3) for k in range(4) for q in (0, 1)]
        mesh(f"palmier_palme_{i}", verts, faces, m["feuille"], False)


def fire_bowl(m, rng):
    """Vasque de feu de la cour : laiton gravé, braises hautes."""
    lathe("vasque_pied", [(.7, -.2), (.65, .25), (.3, .45), (.28, .8), (.5, 1.0)], m["laiton"], 20)
    lathe("vasque_coupe", [(.4, .95), (1.0, 1.2), (1.15, 1.6), (1.05, 1.62), (.9, 1.35), (0, 1.3)], m["laiton"], 28)
    for i in range(5):
        vent.crystal(f"vasque_flamme_{i}", polar(TAU * i / 4, .4 if i < 4 else 0, 1.8 if i < 4 else 2.1), .24, .8 if i < 4 else 1.4, m["ambre"])


def great_drum(m, rng):
    """Grand tambour de la cour, couché sur son bâti."""
    lathe("tambour_caisse", [(.95, -.9), (1.15, -.4), (1.18, 0), (1.15, .4), (.95, .9)], m["bois"], 28)
    import bpy
    names = ["tambour_caisse"]
    for s in (-1, 1):
        lathe(f"tambour_peau_{s}", [(0, s * .93), (.93, s * .9)] if s > 0 else [(.93, -.9), (0, -.93)], m["blanc"], 28)
        lathe(f"tambour_cercle_{s}", [(.97, s * .9 - .06), (1.02, s * .9), (.97, s * .9 + .06)], m["laiton"], 28)
        names += [f"tambour_peau_{s}", f"tambour_cercle_{s}"]
    for ob in [bpy.context.scene.objects[n] for n in names]:
        ob.rotation_euler, ob.location = (math.radians(68), 0, 0), (0, 0, 1.35)
    for s in (-1, 1):
        box(f"tambour_bati_{s}", (s * 1.0, .1, .4), (.18, 1.7, .9), m["bois"])
