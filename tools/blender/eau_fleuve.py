"""Suite des pièces du Grand Fleuve ([eau.py]) : la tour de la chaîne, les vannes, la mangrove et ce qui flotte."""
import math

from mathutils import Vector

import vent
from brousse import _lump
from eau import pearl
from lieux_vent import box, loft
from nature_savanes import _limb
from pieces import F, TAU, lathe, mesh, polar, tube


def _link(name, at, mat, turn, r=.55, thick=.13):
    """Maillon : un anneau étiré, couché ou debout."""
    n = 14 if F["plein"] else 8
    ring = [Vector((1.5 * r * math.cos(TAU * i / n), r * math.sin(TAU * i / n), 0)) for i in range(n)]
    ob = tube(name, [ring], thick, mat, closed=True, res=2)
    ob.location, ob.rotation_euler = at, turn
    return ob


def chain(m, rng, long=44.0):
    """La chaîne du péage : quarante-quatre mètres de maillons qui trempent dans le fleuve. Attachée aux deux bouts à z = 0."""
    count = round(long / 1.32)
    for i in range(count):
        t = (i + .5) / count
        z, slope = -5.4 * (1 - (2 * t - 1) ** 2), 5.4 * 4 * (2 * t - 1) / long
        if F["tour"] < .15 and i % 2:
            continue
        _link(f"chaine_{i}", ((t - .5) * long, 0, z), m["fer"], (math.pi / 2 * (i % 2), -math.atan(slope), 0), thick=.13 if F["tour"] > .15 else .2)
    for i in range(1, 6):
        t = i / 6
        pearl(f"chaine_flotteur_{i}", Vector(((t - .5) * long, 0, -5.4 * (1 - (2 * t - 1) ** 2) + .9)), .42, m, 0)


def chain_tower(m, rng):
    """Tour de la chaîne, 17 m : un phare de terre cerclé de fer, deux grands treuils, un œil d'eau captive au sommet."""
    lathe("tour_fut", [(4.2, -2.0), (4.3, .4), (3.5, 2.2), (2.9, 6.5), (2.6, 10.5), (3.3, 12.2), (3.5, 12.6), (2.4, 12.6), (2.3, 11.4)], m["terre"], 60)
    for z, r in ((.8, 4.15), (4.0, 3.3), (8.0, 2.82), (11.9, 3.25)):
        vent.band(f"tour_cercle_{z}", r + .06, .42, .12, m["fer"]).location = (0, 0, z)
    for i in range(10):
        a = TAU * i / 10
        lathe(f"tour_merlon_{i}", [(.42, 12.5), (.36, 13.3), (0, 13.6)], m["terre"], 10).location = polar(a, 3.0)
    for i in range(4):
        a = TAU * i / 4 + .4
        _limb(f"tour_serre_{i}", [polar(a, 2.5, 12.4), polar(a, 2.7, 14.6), polar(a, 1.4, 16.6)], .18, .06, m["laiton"], 12)
    pearl("tour_oeil", Vector((0, 0, 14.9)), 1.05, m, 2)
    for s in (-1, 1):  # les treuils
        hub = vent.empty(f"tour_treuil_{s}", (s * 3.9, -1.2, 4.6), (0, math.pi / 2, 0))
        for k in (-.5, .5):
            wheel = vent.band(f"tour_roue_{s}_{k}", 1.25, .16, .2, m["fer"])
            wheel.parent, wheel.location = hub, (0, 0, k)
        lathe(f"tour_tambour_{s}", [(.7, -.5), (.7, .5)], m["bois"], 20).parent = hub
        for i in range(4):
            tube(f"tour_rais_{s}_{i}", [[polar(TAU * i / 4, .1, .5), polar(TAU * i / 4, 1.7, .5)]], .07, m["bois"]).parent = hub
        box(f"tour_console_{s}", (s * 3.4, -1.2, 3.3), (1.8, .5, .4), m["bois"])
    arch = [Vector((-.9 * math.cos(math.pi * k / 10), -4.25 + .35 * math.sin(math.pi * k / 10), 1.6 + .9 * math.sin(math.pi * k / 10))) for k in range(11)]
    tube("tour_porte_arc", [[Vector((-.9, -4.35, 0))] + arch + [Vector((.9, -4.35, 0))]], .16, m["laiton"])
    mesh("tour_porte", [Vector((-.86, -4.2, 0))] + [p + Vector((0, .08, 0)) for p in arch] + [Vector((.86, -4.2, 0))], [tuple(range(13))], m["foyer"], False)


def chain_post(m, rng):
    """L'autre bout de la chaîne : un pilier de pierre dans le courant, un grand anneau."""
    lathe("pilier_fut", [(2.2, -4), (1.9, 0), (1.4, 5.0), (1.7, 5.6), (1.7, 6.2), (0, 6.4)], m["pierre"], 32)
    vent.band("pilier_cercle", 1.62, .4, .12, m["fer"]).location = (0, 0, 3.8)
    _link("pilier_anneau", (0, -1.75, 4.6), m["fer"], (0, math.pi / 2, 0), .8, .18)
    vent.crystal("pilier_feu", Vector((0, 0, 7.2)), .28, 1.1, m["cristal"])


def toll_house(m, rng):
    """Bureau du péage : maison haute de terre et de fer, comptoir, lanternes rouges de la Lance."""
    loft("peage_corps", [(Vector((0, 0, z)), hx, hy) for z, hx, hy in ((-.6, 4.4, 3.2), (.3, 4.3, 3.1), (4.6, 3.8, 2.7), (5.0, 4.1, 3.0), (5.4, 4.1, 3.0))], m["terre"], 5, 48)
    for x in (-3, -1.5, 1.5, 3):
        box(f"peage_nervure_{x}", (x, -2.95, 2.5), (.26, .34, 5.0), m["fer"], (-.09, 0, 0))
    box("peage_toit", (0, 0, 5.5), (8.6, 6.4, .2), m["fer"])
    lathe("peage_dome", [(2.4, 5.5), (2.0, 6.6), (1.1, 7.4), (.2, 7.8)], m["coque"], 36)
    arch = [Vector((-1.1 * math.cos(math.pi * k / 10), -3.12, 2.0 + 1.1 * math.sin(math.pi * k / 10))) for k in range(11)]
    tube("peage_arc", [[Vector((-1.1, -3.15, 0))] + arch + [Vector((1.1, -3.15, 0))]], .17, m["laiton"])
    mesh("peage_porte", [Vector((-1.05, -3.05, 0))] + [p + Vector((0, .06, 0)) for p in arch] + [Vector((1.05, -3.05, 0))], [tuple(range(13))], m["foyer"], False)
    for s in (-1, 1):
        box(f"peage_comptoir_{s}", (s * 2.9, -3.7, .55), (2.0, .7, 1.1), m["bois"])
        vent.crystal(f"peage_lanterne_{s}", Vector((s * 1.8, -3.5, 3.6)), .16, .55, m["braise"])


def sluice(m, rng, wide=8.0):
    """Vanne : deux piles de pierre, une pelle de cuivre levée à demi, l'eau qui file dessous, roue de manœuvre."""
    for s in (-1, 1):
        loft(f"vanne_pile_{s}", [(Vector((s * wide / 2, 0, z)), hx, hx * 1.5) for z, hx in ((-3, 1.0), (0, .85), (3.6, .7), (4.0, .8))], m["pierre"], 5)
        vent.crystal(f"vanne_feu_{s}", Vector((s * wide / 2, 0, 4.7)), .18, .7, m["cristal"])
    box("vanne_poutre", (0, 0, 3.9), (wide + 1.0, .7, .5), m["bois"])
    box("vanne_pelle", (0, 0, 1.4), (wide - 1.6, .22, 2.6), m["laiton"])
    for x in (-2, 0, 2):
        box(f"vanne_nervure_{x}", (x, -.15, 1.4), (.2, .2, 2.6), m["fer"])
        tube(f"vanne_vis_{x}", [[Vector((x, 0, 2.6)), Vector((x, 0, 4.6))]], .07, m["fer"])
    hub = vent.empty("vanne_volant", (0, -.7, 4.6), (math.pi / 2, 0, 0))
    vent.band("vanne_roue", .8, .12, .1, m["laiton"]).parent = hub
    for i in range(4):
        tube(f"vanne_rais_{i}", [[polar(TAU * i / 4, .05), polar(TAU * i / 4, .8)]], .045, m["laiton"]).parent = hub
    mesh("vanne_eau", [Vector((-wide / 2 + .8, -.1, .12)), Vector((wide / 2 - .8, -.1, .12)), Vector((wide / 2 - 1.2, -2.4, -1.2)), Vector((-wide / 2 + 1.2, -2.4, -1.2))], [(0, 1, 2, 3)], m["souffle"], False)


def mangrove(name, m, rng, tall=7.0, roots=9, spread=3.2):
    """Palétuvier : le tronc commence à trois mètres, porté par des racines en arceaux."""
    knot = 2.4 + tall * .1
    for i in range(roots if F["tour"] > .15 else 5):
        a, r = TAU * i / roots + rng.uniform(-.25, .25), rng.uniform(1.6, 2.9)
        _limb(f"{name}_racine_{i}", [polar(a, .12, knot + rng.uniform(-.5, .5)), polar(a, r * .55, knot * .82), polar(a, r * .92, knot * .34), polar(a, r, -.9)], .13, .07, m["racine"], 10)
    _limb(name + "_tronc", [(0, 0, knot - .6), (.15, .1, knot + 1.4), (-.1, 0, tall * .82)], .3, .13, m["racine"], 14)
    heads = []
    for i in range(6):
        a, z = TAU * i / 6 + rng.uniform(-.3, .3), tall * rng.uniform(.62, .95)
        tip = polar(a, spread * rng.uniform(.55, 1.0), z)
        _limb(f"{name}_branche_{i}", [(0, 0, z - 1.0), tip * .5 + Vector((0, 0, (z - .5) * .5)), tip], .1, .04, m["racine"], 8)
        heads.append((tip, rng.uniform(1.2, 1.7)))
    heads.append((Vector((0, 0, tall)), 1.8))
    share, wide = {1.0: (1, 1), .42: (.5, 1.4), .2: (.2, 2.1), .1: (.06, 3.4)}[F["tour"]]
    verts, faces = [], []
    for k, (at, r) in enumerate(heads):
        _lump(f"{name}_coeur_{k}", at, (r * .78, r * .74, r * .42), m["mangrove"], k * 3.1, .5, rings=(12, 6))
        for _ in range(round(230 * share)):
            a, q = rng.uniform(0, TAU), 1.05 * rng.random() ** .3
            c = at + Vector((math.cos(a) * q * r, math.sin(a) * q * r, (rng.gauss(0, .2) + .35 * (1 - q * q)) * r))
            u = Vector((rng.gauss(0, 1), rng.gauss(0, 1), rng.gauss(0, .5))).normalized()
            v = u.cross(Vector((rng.gauss(0, .5), rng.gauss(0, .5), 1))).normalized()
            s, b = .2 * wide * rng.uniform(.7, 1.3), len(verts)
            verts += [c - u * s, c + v * s * .5, c + u * s, c - v * s * .5]
            faces.append((b, b + 1, b + 2, b + 3))
    mesh(name + "_feuilles", verts, faces, m["mangrove"], False)


def papyrus(m, rng):
    """Touffe de papyrus, 2,4 m : hampes triangulaires, ombelles en feu d'artifice."""
    verts, faces = [], []
    for i in range(9 if F["tour"] > .15 else 5):
        a, r, z = TAU * i * .382, rng.uniform(.05, .5), rng.uniform(1.5, 2.5)
        foot, top, side = polar(a, r * .5, -.4), polar(a, r * 1.5, z), polar(a + 1.57, .025)
        b = len(verts)
        verts += [foot - side, foot + side, top + side, top - side]
        faces.append((b, b + 1, b + 2, b + 3))
        for k in range(12 if F["plein"] else 6):
            q, b = TAU * k / (12 if F["plein"] else 6) + i, len(verts)
            tip = top + polar(q, rng.uniform(.28, .42), rng.uniform(-.05, .24))
            off = polar(q + 1.57, .035 if F["plein"] else .07)
            verts += [top, tip + off, tip - off]
            faces.append((b, b + 1, b + 2))
    mesh("papyrus_tiges", verts, faces, m["papyrus"], False)


def lilies(m, rng):
    """Nénuphars géants : cinq plateaux au bord relevé, deux lotus."""
    for i in range(5):
        a, r, k = TAU * i / 5 + rng.uniform(-.3, .3), rng.uniform(.8, 1.9), rng.uniform(.45, .85)
        gap = (rng.uniform(0, TAU), .22)
        lathe(f"nenuphar_{i}", [(.02, .02), (k * .9, .03), (k, .1)], m["nenuphar"], 26, gap=gap).location = polar(a, r)
    for i in range(2):
        a = 2.2 * i + .4
        for k in range(7 if F["tour"] > .15 else 4):
            q = TAU * k / 7
            c = polar(a, 1.1)
            mesh(f"lotus_{i}_{k}", [c + Vector((0, 0, .08)), c + polar(q - .4, .13, .24), c + polar(q, .2, .4), c + polar(q + .4, .13, .24)], [(0, 1, 2, 3)], m["lotus"], False)


def river_rock(m, rng):
    """Rochers ronds du gué, polis par l'eau, mousse au pied."""
    _lump("galet_a", (0, 0, .2), (1.3, 1.0, .75), m["pierre"], 1.7, .25, rings=(14, 8))
    _lump("galet_b", (1.3, .4, .05), (.75, .6, .45), m["pierre"], 6.1, .25, rings=(11, 6))


def reeds(m, rng):
    """Roselière : quarante lames droites."""
    verts, faces = [], []
    for i in range({1.0: 60, .42: 34, .2: 16, .1: 8}[F["tour"]]):
        a, r, z, w = rng.uniform(0, TAU), rng.uniform(0, .75), rng.uniform(1.0, 2.1), .03 * (1 if F["plein"] else 1.8)
        at, lean, side, b = polar(a, r, -.4), polar(rng.uniform(0, TAU), rng.uniform(.05, .35)), polar(rng.uniform(0, TAU), w), len(verts)
        verts += [at - side, at + side, at + lean * .4 + side + Vector((0, 0, z * .6 + .4)), at + lean * .4 - side + Vector((0, 0, z * .6 + .4)), at + lean + Vector((0, 0, z + .4))]
        faces += [(b, b + 1, b + 2, b + 3), (b + 3, b + 2, b + 4)]
    mesh("roseaux", verts, faces, m["papyrus"], False)
