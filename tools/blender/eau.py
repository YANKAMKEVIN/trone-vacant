"""Pièces du Grand Fleuve (chapitre 9), science de l'eau : l'eau monte seule, tient en perles, éclaire et porte.

Toits en coques de pirogues retournées, quais de rondins, filets, cuivre verdi, étoffes indigo, sel blanc."""
import math

from mathutils import Vector

import vent
from brousse import _lump
from lieux_vent import box, loft, pennants
from maisons_vent import _door
from nature_savanes import _limb
from pieces import F, TAU, glass, glow, lathe, mesh, painted, polar, smooth_path, tube


def colors(m):
    m.update({
        "terre": painted("terre", "6b4a30", "b08a60", .92, 1.6, .45, 30),
        "argile": painted("argile", "5a3524", "94603c", .92, 2.0, .45, 30),
        "pierre": painted("pierre", "4a4a44", "87877a", .95, 2.2, .8, 14),
        "bois": painted("bois", "3c2b20", "7e6248", .8, 3, .5, 20, stretch=(1, 1, .12)),
        "bois_gris": painted("bois_gris", "55493e", "a08f7c", .85, 3, .5, 20, stretch=(1, .3, 1)),
        "laiton": painted("laiton", "3f6a5e", "b98a48", .42, 3, .12, 60, metal=.75),
        "coque": painted("coque", "2b2622", "6a5140", .7, 3, .5, 20, stretch=(.2, 1, 1)),
        "coque_bleue": painted("coque_bleue", "1c3350", "3f6f8e", .7, 4, .4, 24, stretch=(.2, 1, 1)),
        "roseau": painted("roseau", "7e6636", "d2ac62", .95, 5, .5, 60, stretch=(1, 1, .1)),
        "filet": painted("filet", "6a6a58", "b8b49a", 1.0, 8, .3, 80),
        "racine": painted("racine", "4a3a30", "8c7462", .9, 3, .6, 18, stretch=(1, 1, .3)),
        "mangrove": painted("mangrove", "20402a", "5f8a42", .8, .7, .3),
        "papyrus": painted("papyrus", "3c5a2a", "93a850", .85, 2, .2),
        "nenuphar": painted("nenuphar", "235034", "5c9450", .5, 1.5, .2),
        "lotus": painted("lotus", "c0688a", "f4c8d6", .7, 5, .2),
        "sel": painted("sel", "c9c4c0", "ffffff", .7, 4, .6, 40),
        "saumure": painted("saumure", "a8625e", "e6b0a0", .3, 1.2, .1),
        "limon": painted("limon", "5a4430", "8b6b43", .9, 2, .5, 20),
        "fer": painted("fer", "2a2a2c", "66605c", .55, 4, .3, 40, metal=.5),
        "perle": glass("perle", "6fd8e0", "1c94a8", .6, .55),
        "ambre": glow("ambre", "ff9a34", 1.6),
    })
    return m


def hull(name, long, wide, high, mat, at=(0, 0, 0), flip=1, sheer=.35, n=(14, 9)):
    """Coque de pirogue : fuseau creux, les bouts relevés. flip = -1 : retournée, elle fait un toit."""
    nu, nv = (n[0], n[1]) if F["plein"] else (n[0] * 4 // 7, 5 if F["tour"] > .15 else 4)
    verts, faces = [], []
    for i in range(nu + 1):
        t = 2 * i / nu - 1
        w = wide / 2 * max(.02, (1 - abs(t) ** 2.4)) ** .8
        d = high * max(.05, (1 - abs(t) ** 3)) ** .7
        rise = sheer * abs(t) ** 2.4
        for j in range(nv + 1):
            a = math.pi * j / nv
            verts.append(Vector(at) + Vector((t * long / 2, -math.cos(a) * w, flip * (rise + high - d * math.sin(a) ** .8 - (0 if flip > 0 else high) + (0 if flip > 0 else -rise * .4)))))
    for i in range(nu):
        for j in range(nv):
            a = i * (nv + 1) + j
            faces.append((a, a + 1, a + nv + 2, a + nv + 1))
    return mesh(name, verts, faces, mat)


def pearl(name, at, r, m, rings=2):
    """Perle d'eau tenue par ses anneaux de cuivre verdi."""
    lathe(name + "_eau", [(r * math.sin(math.pi * k / 10), -r * math.cos(math.pi * k / 10)) for k in range(11)], m["perle"], 30).location = at
    for i in range(rings):
        hub = vent.empty(f"{name}_cercle_{i}", at, (.5 - i * 1.1, .3 * i, 0))
        vent.band(f"{name}_anneau_{i}", r * (1.22 + .16 * i), r * .13, r * .06, m["laiton"]).parent = hub


def _roof(name, m, long, wide, high, z, mat):
    """Toit : une coque retournée, sa quille, ses membrures, une frange de roseaux."""
    verts, faces = [], []
    nu, nv = (16, 8) if F["plein"] else ((9, 5) if F["tour"] > .15 else (6, 4))
    line = lambda t: (wide / 2 * max(.03, 1 - abs(t) ** 2.6) ** .75, high * max(.12, 1 - .75 * abs(t) ** 2.2), .55 * abs(t) ** 3)
    spot = lambda t, a, lift=0: Vector((t * long / 2, -math.cos(a) * (line(t)[0] + lift), z + line(t)[2] + math.sin(a) ** .8 * (line(t)[1] + lift)))
    for i in range(nu + 1):
        for j in range(nv + 1):
            verts.append(spot(2 * i / nu - 1, math.pi * j / nv))
    for i in range(nu):
        for j in range(nv):
            a = i * (nv + 1) + j
            faces.append((a, a + nv + 1, a + nv + 2, a + 1))
    mesh(name + "_coque", verts, faces, m[mat])
    tube(name + "_quille", [[spot(t, math.pi / 2, .06) for t in [k / 8 - 1 for k in range(17)]]], .1, m["laiton"])
    for t in (-.72, -.36, 0, .36, .72):
        tube(f"{name}_membrure_{t}", [[spot(t, math.pi * k / 10, .03) for k in range(11)]], .05, m["bois"])
    for s in (-1, 1):  # les bouts relevés portent une perle
        end = spot(s, math.pi / 2)
        _limb(f"{name}_proue_{s}", [end - Vector((s * .3, 0, .1)), end + Vector((s * .5, 0, .35)), end + Vector((s * .72, 0, .95))], .1, .05, m["laiton"], 10)
        vent.crystal(f"{name}_goutte_{s}", end + Vector((s * .72, 0, 1.15)), .1, .36, m["cristal"])


def stilt_house(m, rng, tall=2.5, mat="coque", high=False):
    """Case du fleuve : plancher sur pieux, murs de roseaux tressés, toit en coque retournée. Façade vers -y."""
    base = .7 if not high else 2.6
    for x in (-2.3, 0, 2.3):
        for y in (-1.45, 1.45):
            _limb(f"case_pieu_{x}_{y}", [(x, y, -.6), (x * 1.0, y, base)], .13, .11, m["bois"], 10)
    box("case_plancher", (0, 0, base), (5.8, 3.9, .16), m["bois_gris"])
    loft("case_mur", [(Vector((0, .15, base + z)), 2.45 - .05 * z, 1.45 - .04 * z) for z in (0, .9, 1.8, tall)], m["roseau"], 4.5, 40, cap=False)
    for z in (.35, tall - .55):
        path = [Vector((0, .15, base + z)) + Vector((2.5 * math.copysign(abs(math.cos(TAU * k / 40)) ** .45, math.cos(TAU * k / 40)), 1.5 * math.copysign(abs(math.sin(TAU * k / 40)) ** .45, math.sin(TAU * k / 40)), 0)) for k in range(40)]
        tube(f"case_ceinture_{z:.2f}", [path], .07, m["indigo" if z < 1 else "laiton"], closed=True)
    _door("case_porte", m, (0, -1.36, base + .08), .48, 1.2, .42)
    _roof("case_toit", m, 7.4, 4.9, 1.5, base + tall - .15, mat)
    steps = 3 if not high else 9
    for i in range(steps):
        box(f"case_marche_{i}", (0, -2.05 - .3 * i, base - (i + 1) * base / (steps + 1)), (1.3, .3, .08), m["bois_gris"])
    net = [Vector((1.2 + 1.5 * k / 6, -1.98, base + tall - .1 - .55 * math.sin(math.pi * k / 6))) for k in range(7)]
    mesh("case_filet", net + [p - Vector((0, 0, .8 + .2 * math.sin(i * 2.1))) for i, p in enumerate(net)], [(i, i + 1, i + 8, i + 7) for i in range(6)], m["filet"], False)
    for x, y, turn in ((-1.2, 1.62, 0), (1.2, 1.62, 0), (2.5, .15, math.pi / 2), (-2.5, .15, math.pi / 2)):  # hublots : on les voit de l'eau
        for part, line, mat_ in (("rond", [(0, .02), (.34, 0)], "foyer"), ("cercle", [(.34, -.05), (.44, 0), (.34, .06)], "laiton")):
            ob = lathe(f"case_hublot_{part}_{x}_{y}", line, m[mat_], 20)
            ob.location, ob.rotation_euler = (x, y, base + 1.35), (-math.pi / 2 if not turn else 0, turn if x > 0 else -turn, 0)
    vent.crystal("case_lampe", Vector((-1.25, -1.95, base + tall - .5)), .13, .4, m["ambre"])


def quay(m, rng, long=8.0, wide=5.0, deep=2.6):
    """Quai de rondins, huit mètres : planches dessus (z = 0), pieux serrés sur les flancs, bittes d'amarrage."""
    n = round(long / (.42 if F["tour"] > .15 else 1.3))
    verts, faces = [], []
    for i in range(n):
        x0, x1, dz, over = -long / 2 + long * i / n + .02, -long / 2 + long * (i + 1) / n - .02, rng.uniform(-.015, .015), rng.uniform(-.08, .12)
        b, y = len(verts), wide / 2 + over
        verts += [Vector((x0, -y, dz)), Vector((x1, -y, dz)), Vector((x1, y, dz)), Vector((x0, y, dz)), Vector((x0, -y, dz - .1)), Vector((x1, -y, dz - .1)), Vector((x1, y, dz - .1)), Vector((x0, y, dz - .1))]
        faces += [(b, b + 1, b + 2, b + 3), (b + 4, b + 5, b + 1, b), (b + 3, b + 2, b + 6, b + 7)]
    mesh("quai_planches", verts, faces, m["bois_gris"], False)
    count = round(long / (.5 if F["plein"] else .8 if F["tour"] > .15 else 2))
    for s in (-1, 1):
        for i in range(count):
            x = -long / 2 + long * (i + .5) / count
            lathe(f"quai_pieu_{s}_{i}", [(long / count * .52, -deep), (long / count * .5, -.06 - rng.uniform(0, .12))], m["bois"], 14).location = (x, s * (wide / 2 - .1), 0)
        for x in (-long * .32, long * .32):
            lathe(f"quai_bitte_{s}_{x}", [(.12, -.3), (.12, .5), (.17, .55), (.17, .68), (0, .74)], m["bois"], 16).location = (x, s * (wide / 2 - .02), 0)


def terrace(m, rng, r=10.0, deep=2.6):
    """Terrasse ronde sur l'eau : planches en rayons, couronne de rondins, cercle de cuivre."""
    rings = [(0, 2.2), (2.2, 4.8), (4.8, 7.4), (7.4, r)]
    verts, faces = [], []
    for a0, a1 in rings:
        n = max(8, round((8 + a1 * 3.4) * (1 if F["plein"] else .6 if F["tour"] > .15 else .35)))
        for i in range(n):
            t0, t1, dz, b = TAU * i / n, TAU * (i + 1) / n - .012, rng.uniform(-.012, .012), len(verts)
            verts += [polar(t0, a0 + .02, dz), polar(t0, a1 - .02, dz), polar(t1, a1 - .02, dz), polar(t1, a0 + .02, dz)]
            faces.append((b, b + 1, b + 2, b + 3))
    mesh("terrasse_planches", verts, faces, m["bois_gris"], False)
    count = round(TAU * r / (.55 if F["plein"] else .95 if F["tour"] > .15 else 2.2))
    for i in range(count):
        a = TAU * i / count
        lathe(f"terrasse_pieu_{i}", [(TAU * r / count * .53, -deep), (TAU * r / count * .5, -.04 - rng.uniform(0, .1))], m["bois"], 12).location = polar(a, r - .05)
    for q in (2.2, r - .12):
        vent.ring(f"terrasse_cercle_{q}", q, .05, m["laiton"], 72).location = (0, 0, .02)


def water_heart(m, rng):
    """Cœur d'eau d'Itôndo, 10 m : une colonne d'eau monte d'une vasque et se noue en grande perle au-dessus du village."""
    lathe("coeur_vasque", [(2.3, -.2), (2.4, .45), (2.15, .75), (1.95, .7), (1.8, .4)], m["pierre"], 60)
    lathe("coeur_nappe", [(0, .58), (1.9, .56)], m["perle"], 40)
    for i in range(3):
        a = TAU * i / 3
        _limb(f"coeur_bras_{i}", [polar(a, 2.1, .3), polar(a, 2.7, 3.2), polar(a, 2.35, 6.0), polar(a, 1.55, 7.5)], .2, .09, m["laiton"], 16)
        vent.crystal(f"coeur_cle_{i}", polar(a, 1.5, 7.85), .13, .5, m["cristal"])
    lathe("coeur_colonne", [(.5, .5), (.22, 1.4), (.16, 3.2), (.24, 5.2), (.6, 6.4)], m["perle"], 24)
    for i in range(3):  # filets qui s'enroulent
        tube(f"coeur_filet_{i}", [[polar(TAU * i / 3 + t * 7, .55 + .25 * math.sin(t * 6), .7 + t * 5.6) for t in [k / 24 for k in range(25)]]], .04, m["souffle"])
    pearl("coeur_perle", Vector((0, 0, 7.9)), 1.35, m, 3)


def lamp(m, rng):
    """Lampe de quai : un jonc de cuivre courbé, une perle d'eau qui éclaire."""
    _limb("lampe_jonc", [(0, 0, -.3), (-.06, 0, 1.3), (.12, 0, 2.35), (.52, 0, 2.62)], .055, .03, m["laiton"], 10)
    lathe("lampe_perle", [(.13 * math.sin(math.pi * k / 6), 2.28 - .13 * math.cos(math.pi * k / 6)) for k in range(7)], m["ambre"], 14).location = (.55, 0, 0)
    vent.ring("lampe_cercle", .22, .018, m["laiton"], 20).location = (.55, 0, 2.28)


def canoe(m, rng):
    """Pirogue de six mètres, une perche, un panier."""
    hull("pirogue_coque", 6.2, 1.15, .55, m["coque"], (0, 0, -.12), 1, .5)
    hull("pirogue_bord", 6.24, 1.2, .16, m["indigo"], (0, 0, .28), 1, .5, (14, 5))
    for x in (-1.5, .2, 1.7):
        box(f"pirogue_banc_{x}", (x, 0, .3), (.24, .9, .05), m["bois_gris"])
    tube("pirogue_perche", [[Vector((-2.2, .2, .42)), Vector((2.6, -.25, .5))]], .035, m["bois"])
    lathe("pirogue_panier", [(.2, .05), (.3, .4), (.26, .42)], m["roseau"], 20).location = (.9, .05, 0)


def royal_barge(m, rng):
    """Pirogue royale, 13 m, échouée dans la vase : glyphes encore vifs, dais de cuivre."""
    hull("royale_coque", 13.0, 2.4, 1.3, m["coque_bleue"], (0, 0, -.5), 1, 1.5)
    hull("royale_bord", 13.1, 2.5, .3, m["laiton"], (0, 0, .5), 1, 1.5, (16, 5))
    for s in (-1, 1):
        for i in range(9):
            t = (i - 4) / 5.6
            vent.crystal(f"royale_glyphe_{s}_{i}", Vector((t * 6, s * 1.2 * (1 - abs(t) ** 2.4) ** .8 + s * .02, .45 + 1.3 * abs(t) ** 2.4)), .09, .34, m["cristal"])
        _limb(f"royale_proue_{s}", [(s * 6.3, 0, 1.3), (s * 7.0, 0, 2.6), (s * 6.6, 0, 3.9), (s * 5.9, 0, 4.1)], .24, .07, m["laiton"], 14)
    for i in range(3):
        x = -1.6 + 1.6 * i
        tube(f"royale_dais_{i}", [[Vector((x, 1.15 * math.cos(math.pi * k / 10), .5 + 2.3 * math.sin(math.pi * k / 10))) for k in range(11)]], .07, m["laiton"])


def net_rack(m, rng):
    """Séchoir à filets et à poissons."""
    for x in (-1.8, 1.8):
        for s in (-1, 1):
            tube(f"sechoir_pied_{x}_{s}", [[Vector((x, s * .8, -.1)), Vector((x, 0, 2.2))]], .06, m["bois"])
    tube("sechoir_barre", [[Vector((-2.2, 0, 2.15)), Vector((2.2, 0, 2.15))]], .06, m["bois"])
    n = 9
    top = [Vector((-1.9 + 3.8 * i / n, 0, 2.12)) for i in range(n + 1)]
    low = [Vector((-1.8 + 3.6 * i / n, .5 + .2 * math.sin(i * 1.7), .35 + .22 * math.sin(i * 2.3))) for i in range(n + 1)]
    mesh("sechoir_filet", top + low, [(i, i + 1, i + n + 2, i + n + 1) for i in range(n)], m["filet"], False)
    for i in range(8 if F["tour"] > .15 else 0):
        x = -1.7 + i * .48
        mesh(f"sechoir_poisson_{i}", [Vector((x, -.05, 2.05)), Vector((x + .1, -.06, 1.75)), Vector((x, -.05, 1.45)), Vector((x - .1, -.06, 1.75))], [(0, 1, 2, 3)], m["laiton"], False)


def salt_pan(m, rng, side=7.0):
    """Bassin de sel : quatre levées de limon, saumure rose, croûte blanche sur les bords."""
    h = side / 2
    for i in range(4):
        a = TAU * i / 4
        c, s = round(math.cos(a)), round(math.sin(a))
        size = (side + .5, .5, .4) if s else (.5, side + .5, .4)
        box(f"bassin_levee_{i}", (c * h, s * h, .06), size, m["limon"], bevel=.12)
        box(f"bassin_croute_{i}", (c * (h - .34), s * (h - .34), .1), (size[0] - .9 if s else .3, size[1] - .9 if c else .3, .1), m["sel"])
    mesh("bassin_saumure", [Vector((-h, -h, .1)), Vector((h, -h, .1)), Vector((h, h, .1)), Vector((-h, h, .1))], [(0, 1, 2, 3)], m["saumure"], False)
    for i in range(3):
        _lump(f"bassin_ilot_{i}", (rng.uniform(-2.2, 2.2), rng.uniform(-2.2, 2.2), .08), (rng.uniform(.4, .9), rng.uniform(.3, .7), .08), m["sel"], i * 3.3, .5, rings=(12, 5))


def salt_heap(m, rng):
    """Cônes de sel, le plus grand à hauteur d'homme."""
    for i, (x, y, r, z) in enumerate(((0, 0, 1.3, 1.7), (1.7, .6, .9, 1.1), (-1.2, 1.2, .8, 1.0))):
        lathe(f"sel_cone_{i}", [(r, -.05), (r * .72, z * .4), (r * .3, z * .82), (.04, z)], m["sel"], 28).location = (x, y, 0)
    tube("sel_pelle", [[Vector((.7, -.9, 0)), Vector((.35, -.4, 1.5))]], .035, m["bois"])


def salt_barn(m, rng):
    """Grenier à sel : une jarre de vannerie sur quatre pieds, couvercle en coque."""
    for i in range(4):
        _limb(f"grenier_pied_{i}", [polar(TAU * i / 4 + .78, 1.25, -.3), polar(TAU * i / 4 + .78, 1.0, 1.0)], .13, .11, m["bois"], 10)
    lathe("grenier_panse", [(.6, .85), (1.35, 1.2), (1.6, 2.1), (1.45, 3.0), (1.1, 3.4)], m["roseau"], 40)
    for z, r in ((1.3, 1.42), (2.1, 1.63), (2.9, 1.5)):
        vent.band(f"grenier_cercle_{z}", r, .16, .07, m["indigo" if z == 2.1 else "laiton"]).location = (0, 0, z)
    lathe("grenier_toit", [(1.9, 3.25), (1.3, 3.75), (.6, 4.3), (.12, 4.8)], m["coque"], 32)
    lathe("grenier_sel", [(.55, 0), (.3, .3), (0, .5)], m["sel"], 18).location = (1.3, -1.2, 0)
