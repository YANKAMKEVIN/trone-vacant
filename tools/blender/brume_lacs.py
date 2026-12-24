"""Suite des Lacs de brume ([brume.py]) : filets à brume, pontons et pirogues de roseaux, abri des brûlés, camp de la Lance, arbres, riz, héron."""
import math

from mathutils import Vector

import vent
from betes_savanes import _body
from brousse import _lump
from brume import keyhole
from lieux_vent import box, loft
from nature_savanes import _limb
from pieces import F, TAU, lathe, mesh, polar, tube


def fog_net(m, rng):
    """Filet à brume, 5 m : une voile de mailles, des perles d'eau, la jarre qui se remplit."""
    for s in (-1, 1):
        _limb(f"filet_mat_{s}", [(s * 2.4, 0, -.5), (s * 2.6, 0, 2.6), (s * 2.2, 0, 5.0)], .1, .06, m["bois"], 12)
    at = lambda u, v: Vector((-2.35 + 4.7 * u, .45 * math.sin(math.pi * u) * math.sin(math.pi * v), 1.2 + 3.5 * v - .35 * math.sin(math.pi * u) * (1 - v)))
    n = 10 if F["plein"] else 6 if F["tour"] > .15 else 3
    lines = [[at(i / n, k / 4) for k in range(5)] for i in range(n + 1)] + [[at(k / 6, j / (n * .7)) for k in range(7)] for j in range(int(n * .7) + 1)]
    tube("filet_mailles", lines, .02 if F["plein"] else .03, m["filet"], res=1)
    for i in range(12 if F["plein"] else 6):
        p = at(rng.random(), rng.random())
        vent.crystal(f"filet_perle_{i}", p, .06, .14, m["cristal"])
    tube("filet_gouttiere", [[at(0, 0) - Vector((0, 0, .08)), at(.5, 0) - Vector((0, 0, .2)), at(1, 0) - Vector((0, 0, .08))]], .07, m["celadon"])
    lathe("filet_jarre", [(.28, 0), (.5, .3), (.48, .6), (.3, .82), (.36, .9)], m["celadon"], 24)


def lamp(m, rng):
    """Lampe des lacs : une tige de roseaux liés, une goutte vernissée ouverte sur sa flamme."""
    _limb("lampe_tige", [(0, 0, -.3), (.03, 0, 1.0), (.0, 0, 1.75)], .07, .05, m["roseau"], 10)
    for z in (.5, 1.2):
        vent.ring(f"lampe_lien_{z}", .08, .02, m["ocre"], 14).location = (0, 0, z)
    lathe("lampe_goutte", [(.05, 1.7), (.24, 1.85), (.28, 2.02)], m["celadon"], 20)
    lathe("lampe_toit", [(.24, 2.3), (.12, 2.45), (.02, 2.72)], m["celadon"], 20)
    for i in range(3):
        a = TAU * i / 3
        tube(f"lampe_bras_{i}", [[polar(a, .26, 2.02), polar(a, .22, 2.32)]], .02, m["laiton"])
    vent.crystal("lampe_flamme", Vector((0, 0, 2.16)), .11, .34, m["ambre"])


def reed_quay(m, rng, long=8.0, wide=2.7):
    """Tronçon de ponton : bottes de roseaux liées. Dessus à z = 0."""
    n = 9 if F["plein"] else 6 if F["tour"] > .15 else 4
    for i in range(n):
        y = -wide / 2 + wide * (i + .5) / n
        _limb(f"ponton_botte_{i}", [(x, y + .05 * math.sin(x + i), -.17 + .02 * math.sin(x * 2 + i * 2)) for x in (-long / 2, -long / 6, long / 6, long / 2)], wide / n * .56, wide / n * .52, m["roseau_couche"], 8 if F["plein"] else 6)
    for k in range(5 if F["tour"] > .15 else 3):
        x = -long / 2 + long * (k + .5) / (5 if F["tour"] > .15 else 3)
        box(f"ponton_lien_{k}", (x, 0, -.12), (.12, wide + .1, .3), m["ocre"])
    for s in (-1, 1):
        _limb(f"ponton_pieu_{s}", [(s * long * .32, s * (wide / 2 + .12), -2.2), (s * long * .32, s * (wide / 2 + .16), .55)], .1, .08, m["bois"], 8)


def gate(m, rng):
    """Porte des lacs : deux cornes d'argile, une goutte de brume suspendue entre leurs pointes."""
    for s in (-1, 1):
        _limb(f"porte_corne_{s}", [(s * 2.9, 0, -.8), (s * 3.3, 0, 1.8), (s * 2.9, 0, 3.9), (s * 1.3, 0, 5.4)], .5, .1, m["engobe"], 22)
        lathe(f"porte_pied_{s}", [(.95, -.6), (.9, .3), (.6, .55)], m["celadon"], 24).location = (s * 2.95, 0, 0)
        for k, z in enumerate((1.4, 2.4, 3.4)):
            vent.crystal(f"porte_glyphe_{s}_{k}", Vector((s * (3.25 - .1 * k * k), -.44 + .06 * k, z)), .06, .24, m["cristal"])
    hub = vent.empty("tourne_goutte", (0, 0, 5.1))
    lathe("porte_goutte", [(0, -.75), (.32, -.5), (.42, -.2), (.28, .2), (.08, .6), (0, .8)], m["brume"], 20).parent = hub
    vent.ring("porte_anneau", .7, .04, m["laiton"], 32).parent = hub


def reed_boat(m, rng):
    """Pirogue de roseaux, 5 m : trois bottes liées, la proue relevée."""
    prow = lambda y, r: [(-2.5, y * .3, 1.15), (-2.1, y * .6, .5), (-1.2, y, .16), (0, y, .1), (1.2, y, .16), (2.0, y * .7, .4), (2.35, y * .4, .7)]
    for i, (y, r) in enumerate(((-.42, .24), (.42, .24), (0, .2))):
        tube(f"pirogue_botte_{i}", [[Vector(p) - Vector((0, 0, .1 * (i == 2))) for p in prow(y, r)]], r, m["roseau_couche"], res=2 if F["plein"] else 1)
    for x in (-1.7, -.8, .1, 1.0, 1.7):
        box(f"pirogue_lien_{x}", (x, 0, .22), (.08, 1.3 - .12 * abs(x), .34), m["ocre"])
    _limb("pirogue_perche", [(-1.8, .5, .5), (1.9, .62, .62)], .035, .03, m["bois"], 6)


def shelter(m, rng):
    """Abri des brûlés : un toit de nattes sur six perches, quatre couches, des bassines."""
    for x in (-3, 0, 3):
        for y in (-1.7, 1.7):
            tube(f"abri_perche_{x}_{y}", [[Vector((x, y, -.2)), Vector((x, y * .96, 2.3 + (.5 if y > 0 else 0)))]], .06, m["bois"])
    n = 8 if F["plein"] else 4
    verts = [Vector((-3.6 + 7.2 * i / n, y, z - .16 * math.sin(math.pi * ((i / n * 2) % 1)))) for i in range(n + 1) for y, z in ((-2.3, 2.2), (0, 2.75), (2.3, 2.95))]
    mesh("abri_nattes", verts, [(3 * i + k, 3 * i + k + 1, 3 * i + k + 4, 3 * i + k + 3) for i in range(n) for k in range(2)], m["natte"], False)
    for i, x in enumerate((-2.4, -.8, .8, 2.4)):
        box(f"abri_couche_{i}", (x, .3, .12), (1.0, 2.1, .2), m["engobe" if i % 2 else "natte"])
        box(f"abri_drap_{i}", (x, -.1, .27), (.94, 1.2, .14), m["celadon" if i == 1 else "engobe"])
    for x in (-1.6, 1.6):
        lathe(f"abri_bassine_{x}", [(.15, 0), (.34, .16), (.38, .26), (.3, .22), (0, .2)], m["celadon"], 20).location = (x, -1.5, 0)


def palisade(m, rng, long=6.0):
    """Palissade du camp : pieux taillés, chaîne, boucliers rouge sombre."""
    n = 13 if F["tour"] > .15 else 7
    for i in range(n):
        x = -long / 2 + long * (i + .5) / n
        high = 2.7 + rng.uniform(-.2, .25)
        loft(f"palissade_pieu_{i}", [(Vector((x, 0, -.8)), .19 * 13 / n, .16), (Vector((x, rng.uniform(-.05, .05), high - .4)), .17 * 13 / n, .15), (Vector((x, 0, high)), .02, .02)], m["bois"], 3, 8)
    for z in (.8, 1.9):
        box(f"palissade_lisse_{z}", (0, -.2, z), (long, .1, .14), m["fer"])
    for x in (-1.6, 1.6):
        ob = lathe(f"palissade_bouclier_{x}", [(0, .16), (.35, .1), (.52, 0)], m["lance"], 20)
        ob.rotation_euler, ob.location = (math.pi / 2, 0, 0), (x, -.26, 1.45)


def cage(m, rng):
    """Enclos des otages : une cage de perches, sa porte ouverte."""
    for i in range(18 if F["tour"] > .15 else 10):
        k = 18 if F["tour"] > .15 else 10
        a = TAU * (i + .5) / k
        if abs(math.sin(a) + 1) < .12:
            continue
        tube(f"cage_perche_{i}", [[polar(a, 2.6, -.4), polar(a, 2.6, 2.3)]], .06, m["bois"])
    for z in (.7, 2.1):
        tube(f"cage_cercle_{z}", [[polar(-math.pi / 2 + .42 + (TAU - .84) * k / 24, 2.6, z) for k in range(25)]], .05, m["fer"])


def torch(m, rng):
    """Torche de la Lance : un trépied de fer, une vasque qui brûle la brume."""
    for i in range(3):
        a = TAU * i / 3
        tube(f"torche_pied_{i}", [[polar(a, .5, -.2), polar(a, .1, 1.5)]], .035, m["fer"])
    lathe("torche_vasque", [(.08, 1.4), (.34, 1.6), (.4, 1.8), (.3, 1.72), (0, 1.7)], m["fer"], 18)
    vent.crystal("torche_flamme", Vector((0, 0, 2.1)), .2, .8, m["braise"])


def willow(m, rng):
    """Saule des lacs, 7 m : la couronne retombe en longs rideaux."""
    _limb("saule_tronc", [(0, 0, -.5), (.3, .1, 1.4), (.0, .2, 3.0), (.3, 0, 4.6)], .42, .24, m["ecorce"], 18)
    heads = [(.3, 0, 5.2, 1.7), (-1.5, .5, 4.7, 1.3), (1.7, .7, 4.5, 1.3), (.2, -1.6, 4.6, 1.3)]
    for i, (x, y, z, r) in enumerate(heads):
        if i:
            _limb(f"saule_branche_{i}", [(.1, .1, 3.0), (x * .6, y * .6, 4.0), (x, y, z)], .18, .08, m["ecorce"], 10)
        _lump(f"saule_tete_{i}", (x, y, z), (r, r, r * .62), m["saule"], i * 3.3, .3, rings=(14, 8))
        n = 16 if F["plein"] else 9 if F["tour"] > .15 else 6
        verts, faces = [], []
        for k in range(n):
            a, long, b = TAU * (k + .3 * i) / n, rng.uniform(1.6, 3.0), len(verts)
            side = polar(a + math.pi / 2, .17 * 16 / n)
            top, mid, end = Vector((x, y, z)) + polar(a, r * .8, .1), Vector((x, y, z)) + polar(a, r * 1.12, -long * .45), Vector((x, y, z)) + polar(a, r * 1.06, -long)
            verts += [top - side, top + side, mid + side, mid - side, end]
            faces += [(b, b + 1, b + 2, b + 3), (b + 3, b + 2, b + 4)]
        mesh(f"saule_rideau_{i}", verts, faces, m["saule"], False)


def rice(m, rng):
    """Touffe de riz, épis lourds."""
    verts, faces = [], []
    n = 16 if F["plein"] else 9 if F["tour"] > .15 else 5
    for k in range(n):
        a, h, b = TAU * k * .382, rng.uniform(.5, .85), len(verts)
        foot, side = polar(a, .1 * (k % 3)), polar(a + 1.57, .035 * 16 / n)
        verts += [foot - side, foot + side, foot + polar(a, .12, h * .8), foot + polar(a, .34, h * .82)]
        faces += [(b, b + 1, b + 2), (b + 1, b + 3, b + 2)]
    mesh("riz_brins", verts, faces, m["riz"], False)


def boulder(m, rng):
    """Galet géant, pâle, une ceinture de mousse."""
    _lump("galet", (0, 0, .5), (1.4, 1.15, .85), m["pierre"], 6.2, .28, rings=(14, 9))
    _lump("galet_b", (1.3, .6, .2), (.7, .6, .45), m["pierre"], 8.8, .3, rings=(10, 6))
    _lump("galet_mousse", (-.2, .2, .95), (1.0, .8, .42), m["mousse"], 2.2, .4, rings=(10, 6))


def heron(m, rng):
    """Héron de brume, 1,5 m. Mêmes nœuds que le zébu ([LivingPiece]) : la tête pêche, les pattes marchent."""
    _body("heron_corps", [(0, .55, .92), (0, .25, 1.0), (0, -.1, 1.02), (0, -.3, 1.05)], [(.03, .04), (.13, .13), (.16, .17), (.08, .09)], m["plume"])
    for s in (-1, 1):
        _body(f"heron_aile_{s}", [(s * .13, .62, .86), (s * .16, .3, 1.0), (s * .13, -.12, 1.08)], [(.01, .05), (.04, .14), (.03, .08)], m["encre"], 10)
    head = vent.empty("tete", (0, -.28, 1.06))
    parts = [_limb("heron_cou", [(0, 0, 0), (0, -.16, .2), (0, -.06, .42), (0, -.12, .6)], .06, .035, m["plume"], 14), _lump("heron_tete", (0, -.16, .62), (.055, .1, .055), m["plume"], 1.1, .1, rings=(8, 5)),
             _limb("heron_bec", [(0, -.23, .62), (0, -.52, .57)], .025, .006, m["bec"], 8), _limb("heron_huppe", [(0, -.1, .66), (0, .08, .66), (0, .2, .58)], .022, .006, m["encre"], 8)]
    for ob in parts:
        ob.parent = head
    for name, x in (("patte_ag", -.07), ("patte_ad", .07)):
        hub = vent.empty(name, (x, .06, .9))
        _limb("heron_" + name, [(0, 0, 0), (0, .05, -.42), (0, 0, -.86), (0, -.14, -.89)], .022, .014, m["bec"], 8).parent = hub
    tail = vent.empty("queue", (0, .5, .92))
    _limb("heron_queue", [(0, 0, 0), (0, .2, -.06)], .05, .015, m["encre"], 6).parent = tail


def paddy(m, rng, long=8.4, wide=6.0):
    """Casier de rizière : une diguette de terre, une lame d'eau, des rangs de riz."""
    n = 26 if F["plein"] else 14 if F["tour"] > .15 else 8
    path = [Vector((long / 2 * math.copysign(abs(math.cos(a)) ** .5, math.cos(a)) * (1 + .03 * math.sin(3 * a)), wide / 2 * math.copysign(abs(math.sin(a)) ** .5, math.sin(a)), .02)) for a in [TAU * k / n for k in range(n)]]
    tube("riziere_diguette", [path], .3, m["terre"], closed=True, res=1)
    mesh("riziere_eau", [p + Vector((0, 0, .08)) for p in path], [tuple(range(n))], m["eau"], False)
    rows = (6, 9) if F["plein"] else (4, 6) if F["tour"] > .15 else (2, 4)
    verts, faces = [], []
    for i in range(rows[0]):
        for j in range(rows[1]):
            x, y = -long * .4 + long * .8 * (j + .5) / rows[1] + rng.uniform(-.12, .12), -wide * .36 + wide * .72 * (i + .5) / rows[0]
            for k in range(4 if F["plein"] else 3):
                a, h, b = rng.uniform(0, TAU), rng.uniform(.42, .68), len(verts)
                side, foot = polar(a + 1.57, .06 * 9 / rows[1]), Vector((x, y, .08))
                verts += [foot - side, foot + side, foot + polar(a, .2, h)]
                faces.append((b, b + 1, b + 2))
    mesh("riziere_riz", verts, faces, m["riz"], False)
