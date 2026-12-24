"""Pièces des Lacs de brume (chapitre 6), science de la brume : on la cueille au filet, on la garde dans des puits vernissés, elle porte la lumière.

Cases-obus de terre crue à côtes, engobe pâle, vernis céladon, roseaux liés, puits à cornes d'où la brume monte en rubans."""
import math

from mathutils import Vector

import vent
from brousse import _lump
from lieux_vent import box, loft
from nature_savanes import _limb
from pieces import F, TAU, glass, glow, lathe, mesh, painted, polar, smooth_path, tube


def colors(m):
    m.update({
        "terre": painted("terre", "6e5442", "ab8a6a", .95, 1.8, .5, 26),
        "argile": painted("argile", "a4836a", "e4cbae", .95, 1.5, .5, 26),
        "engobe": painted("engobe", "b9ad9c", "f1e8d8", .9, 2.2, .3, 40),
        "ocre": painted("ocre", "8c4a30", "c87850", .95, 3, .4, 40),
        "celadon": painted("celadon", "4f8a7c", "a9d3c0", .25, 2.4, .12, 40),
        "pierre": painted("pierre", "6a706e", "b0b4ae", .95, 2.2, .7, 14),
        "bois": painted("bois", "4a4038", "988876", .85, 3, .5, 20, stretch=(1, 1, .12)),
        "roseau": painted("roseau", "857a4c", "d2c48c", .95, 5, .5, 60, stretch=(1, 1, .1)),
        "roseau_couche": painted("roseau_couche", "857a4c", "d2c48c", .95, 5, .5, 60, stretch=(.1, 1, 1)),
        "roseau_vert": painted("roseau_vert", "4a6a34", "a2b85c", .85, 3, .3, 40),
        "riz": painted("riz", "5f8a34", "c2d070", .85, 3, .2, 30),
        "saule": painted("saule", "4a6c48", "a0bc80", .85, 2, .3, 30),
        "ecorce": painted("ecorce", "4c463e", "968a7a", .95, 4, .8, 24, stretch=(1, 1, .3)),
        "filet": painted("filet", "9aa8a4", "dfe8e2", 1.0, 8, .3, 80),
        "laiton": painted("laiton", "7e6236", "d2ae6a", .4, 4, .12, 60, metal=.85),
        "mousse": painted("mousse", "3c4a2c", "7c8c4a", 1.0, 3, .8, 30),
        "natte": painted("natte", "9a6a4a", "dcb890", .95, 6, .5, 60),
        "lance": painted("lance", "3e1518", "7e2c2a", .95, 3, .4, 40),
        "fer": painted("fer", "26282c", "5e646c", .5, 4, .3, 40, metal=.6),
        "plume": painted("plume", "8f9aa6", "e8edf0", .9, 3, .3, 40),
        "encre": painted("encre", "15181c", "3a424c", .8, 3, .3, 40),
        "bec": painted("bec", "a8742a", "e8b850", .6, 4, .2, 40),
        "brume": glass("brume", "d8f4f4", "8fd8dc", .9, .35),
        "ambre": glow("ambre", "ffb560", 1.6),
    })
    return m


def shell(name, m, base, tall, ribs=9, mat="argile", at=(0, 0, 0), sharp=1.9):
    """Coque d'obus : une parabole d'argile, ses côtes en chevrons comme des échelles."""
    c = Vector(at)
    radius = lambda t: base * (1 - t ** sharp) ** .62 * (1 - .1 * math.exp(-t * 9)) + .16
    n = 13 if F["plein"] else 8 if F["tour"] > .15 else 5
    lathe(name, [(radius(k / n), tall * k / n - (.35 if k == 0 else 0)) for k in range(n)] + [(.34, tall * .985), (.3, tall * 1.02), (.2, tall * .97)], m[mat], 44).location = c
    rows = 5 if F["plein"] else 3 if F["tour"] > .15 else 0
    for r in range(rows):
        t0, t1 = .1 + .8 * r / rows, .1 + .8 * (r + .82) / rows
        paths = []
        count = max(6, round(ribs * (1 - .5 * r / rows)))
        for i in range(count):
            a = TAU * (i + .5 * (r % 2)) / count
            h = TAU / count * .36
            paths.append([c + polar(a - h, radius(t0) + .02, tall * t0), c + polar(a, radius(t1) + .02, tall * t1), c + polar(a + h, radius(t0) + .02, tall * t0)])
        tube(f"{name}_cotes_{r}", paths, .075 if F["plein"] else .09, m["engobe"], res=2)
    return radius


def keyhole(name, m, y, at=(0, 0, 0), size=1.0):
    """Porte en trou de serrure, cernée d'un bourrelet vernissé."""
    c = Vector(at)
    line = [(-.42, 0), (-.36, .75), (-.62, 1.25), (-.5, 1.78), (0, 2.02), (.5, 1.78), (.62, 1.25), (.36, .75), (.42, 0)]
    pts = [c + Vector((x * size, y, z * size)) for x, z in line]
    mesh(name + "_ombre", pts, [tuple(range(len(pts)))[::-1]], m["foyer"], False)
    tube(name + "_cadre", [[p + Vector((0, -.04, 0)) for p in pts]], .11 * size, m["celadon"])


def hut(m, rng, base=2.5, tall=4.8):
    """Case-obus : terre crue, côtes en échelle, porte vernissée, un filet de brume au sommet."""
    shell("case", m, base, tall)
    lathe("case_socle", [(base + .55, -.4), (base + .5, .16), (base + .1, .3)], m["ocre"], 40)
    keyhole("case_porte", m, -base - .12)
    lathe("case_col", [(.34, tall * .97), (.44, tall * 1.03), (.38, tall * 1.07), (.24, tall * 1.05)], m["celadon"], 24)
    vent.crystal("case_glyphe", Vector((0, -base * .82 - .18, 2.5)), .08, .3, m["cristal"])


def hut_twin(m, rng):
    """Grande case du conseil : trois obus soudés, un auvent de roseaux entre eux."""
    shell("conseil_a", m, 2.7, 6.2, 10, at=(0, .8, 0))
    shell("conseil_b", m, 1.8, 3.9, 8, at=(-2.9, -.5, 0))
    shell("conseil_c", m, 1.8, 3.9, 8, at=(2.9, -.5, 0))
    lathe("conseil_socle", [(5.0, -.4), (4.95, .16), (4.3, .3), (0, .32)], m["ocre"], 40)
    keyhole("conseil_porte", m, -1.98, size=1.15)
    keyhole("conseil_porte_b", m, -2.42, (-2.9, 0, .2), .85)
    keyhole("conseil_porte_c", m, -2.42, (2.9, 0, .2), .85)
    verts, faces, n = [], [], 9
    for i in range(n):  # auvent en éventail
        a = -math.pi / 2 + (i / (n - 1) - .5) * 1.5
        verts += [Vector((0, .2, 3.3)) + polar(a, 1.7), Vector((0, .2, 2.75)) + polar(a, 4.3)]
    faces = [(2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2) for i in range(n - 1)]
    mesh("conseil_auvent", verts, faces, m["roseau"], False)
    for a in (-2.2, -.94):
        p = polar(a, 4.1)
        tube(f"conseil_poteau_{a}", [[p, p + Vector((0, 0, 2.75))]], .09, m["bois"])
    for x, y, z in ((0, .8, 6.3), (-2.9, -.5, 4.0), (2.9, -.5, 4.0)):
        lathe(f"conseil_col_{x}", [(.34, z - .15), (.46, z + .05), (.36, z + .14), (.22, z + .08)], m["celadon"], 24).location = (x, y, 0)


def granary(m, rng):
    """Grenier à riz : une jarre géante sur ses pieds, coiffée de paille."""
    for i in range(5):
        a = TAU * i / 5
        _limb(f"grenier_pied_{i}", [polar(a, 1.15, -.3), polar(a, .95, .5), polar(a, .8, 1.0)], .2, .24, m["argile"], 10)
    lathe("grenier_panse", [(.5, .75), (1.25, 1.0), (1.55, 1.7), (1.45, 2.4), (.95, 2.9), (.8, 3.0)], m["argile"], 40)
    for z, r in ((1.35, 1.46), (1.9, 1.57)):
        vent.ring(f"grenier_filet_{z}", r, .05, m["celadon"], 40).location = (0, 0, z)
    lathe("grenier_chapeau", [(1.5, 2.75), (1.1, 3.25), (.5, 3.8), (.12, 4.15), (0, 4.2)], m["roseau"], 32)
    box("grenier_trappe", (0, -1.48, 2.05), (.62, .16, .62), m["bois"], (-.1, 0, 0))
    tube("grenier_echelle", [[Vector((x, -1.62 - .5 * (1 - k), 1.9 * k)) for k in (0, 1)] for x in (-.24, .24)] + [[Vector((-.24, -1.62 - .5 * (1 - k), 1.9 * k)), Vector((.24, -1.62 - .5 * (1 - k), 1.9 * k))] for k in (.2, .4, .6, .8)], .035, m["bois"])


def ribbons(prefix, m, r0, tall, count=3, turns=1.1):
    """La brume en rubans qui montent d'un puits ; nœud tournant."""
    hub = vent.empty(prefix, (0, 0, 0))
    n = 22 if F["plein"] else 10 if F["tour"] > .15 else 6
    for i in range(count):
        verts = []
        for k in range(n + 1):
            t = k / n
            a = TAU * (i / count + turns * t)
            r = r0 * (.75 + .5 * math.sin(math.pi * min(1, t * 1.2)))
            w = .34 * r0 * math.sin(math.pi * (.06 + .94 * t)) ** .7
            z = tall * t
            verts += [polar(a, r, z), polar(a + .5 * w / max(r, .1), r, z + w)]
        ob = mesh(f"{prefix}_ruban_{i}", verts, [(2 * k, 2 * k + 1, 2 * k + 3, 2 * k + 2) for k in range(n)], m["brume"])
        ob.parent = hub
    return hub


def _basin(prefix, m, r, broken=False):
    lathe(prefix + "_marche", [(r + 1.3, -.5), (r + 1.25, .16), (r + .75, .22), (r + .7, .42), (r + .1, .46)], m["pierre"], 40)
    lathe(prefix + "_margelle", [(r + .3, .3), (r + .42, .75), (r + .25, 1.0), (r - .05, .98), (r - .16, .5)], m["mousse" if broken else "celadon"], 40)
    lathe(prefix + "_fond", [(0, .62), (r - .12, .62)], m["noir" if broken else "eau"], 28)


def mist_well(m, rng):
    """Puits de brume, 3 m : margelle céladon, cinq cornes, la brume monte en rubans."""
    r = 1.7
    _basin("puits", m, r)
    for i in range(5):
        a = TAU * i / 5 + .3
        _limb(f"puits_corne_{i}", [polar(a, r + .5, .3), polar(a, r + .95, 1.5), polar(a, r + .55, 2.9), polar(a, r - .35, 3.9)], .2, .05, m["engobe"], 14)
        vent.crystal(f"puits_pointe_{i}", polar(a, r - .42, 4.05), .07, .3, m["cristal"])
    ribbons("tourne_brume", m, 1.05, 4.2)
    vent.crystal("puits_coeur", Vector((0, 0, 1.5)), .22, .9, m["cristal"])


def dead_well(m, rng):
    """Puits éteint : les cornes tombées, la mousse sur la margelle."""
    r = 1.7
    _basin("mort", m, r, True)
    for i, bent in enumerate((1.0, .45, .75, .3)):
        a = TAU * i / 5 + .3
        pts = [polar(a, r + .5, .3), polar(a, r + .95, 1.5), polar(a, r + .55, 2.9), polar(a, r - .35, 3.9)]
        keep = max(2, round(4 * bent))
        _limb(f"mort_corne_{i}", pts[:keep], .2, .05 if keep == 4 else .14, m["pierre"], 12)
    _limb("mort_tombee", [(-3.2, -.6, .1), (-2.5, -1.7, .28), (-1.3, -2.5, .14)], .2, .06, m["pierre"], 12)
    for i in range(3):
        _lump(f"mort_mousse_{i}", tuple(polar(1.7 * i + .8, r + .5, .5)), (.6, .5, .25), m["mousse"], i * 4.1, .6, rings=(9, 5))


def great_well(m, rng, r=6.0, tall=24.0):
    """Le Grand Puits : une margelle de douze mètres, six cornes géantes qui se rejoignent, trois anneaux qui flottent. On le voit de tout le pays."""
    lathe("grand_marche", [(r + 1.5, -2.5), (r + 1.4, .2), (r + .8, .26), (r + .75, .55), (r + .1, .6)], m["pierre"], 56)
    lathe("grand_margelle", [(r + .3, .4), (r + .5, 1.0), (r + .3, 1.35), (r - .1, 1.3), (r - .3, .6)], m["celadon"], 56)
    lathe("grand_fond", [(0, .8), (r - .2, .8)], m["eau"], 40)
    for i in range(6):
        a = TAU * i / 6
        path = [polar(a, r + .7, .2), polar(a, r + 2.2, 5), polar(a, r + 2.0, 10.5), polar(a, r - .6, 16.5), polar(a, r * .4, 21), polar(a, .9, tall)]
        _limb(f"grand_corne_{i}", path, .85, .22, m["engobe"], 34)
        for k, (q, z) in enumerate(((r + 2.75, 5.0), (r + 2.4, 10.5), (r - .1, 16.5))):
            vent.crystal(f"grand_glyphe_{i}_{k}", polar(a, q, z), .14, .7, m["cristal"])
    for k, (z, q) in enumerate(((7.5, 5.4), (12.5, 4.6), (17.0, 2.8))):
        hub = vent.empty(f"tourne_anneau_{k}", (0, 0, z), (.07 * (-1) ** k, .05, 0))
        vent.ring(f"grand_anneau_{k}", q, .16, m["laiton"], 64).parent = hub
        vent.ring(f"grand_lueur_{k}", q - .3, .06, m["veine"], 64).parent = hub
    ribbons("tourne_colonne", m, 3.2, 21, 4, 1.4)
    vent.crystal("grand_coeur", Vector((0, 0, tall + 1.4)), .5, 2.4, m["cristal"])
