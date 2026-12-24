"""Pièces des Collines de fer (chapitre 7), science de la foudre : le fer se laisse porter, la foudre court dans le cuivre.

Terre noire scarifiée, tôles qui se recouvrent, cuivre qui conduit, braise dans les forges, éclair turquoise captif des anciens rois."""
import math

from mathutils import Vector, noise

import vent
from brousse import _lump
from lieux_vent import box, loft
from maisons_vent import _door
from nature_savanes import _limb
from pieces import F, TAU, glow, lathe, mesh, painted, polar, smooth_path, tube


def colors(m):
    """Le nuancier commun, passé à la forge : la terre noircit, le laiton devient cuivre."""
    m.update({
        "terre": painted("terre", "271b19", "57392f", .92, 1.6, .45, 30),
        "argile": painted("argile", "4a1f16", "7d3a28", .92, 2.0, .45, 30),
        "pierre": painted("pierre", "2b2828", "5c5350", .95, 2.2, .8, 14),
        "laiton": painted("laiton", "7c3d1f", "cf8450", .4, 5, .12, 60, metal=.9),
        "fer": painted("fer", "26252a", "5f5a64", .45, 4, .3, 40, metal=.55),
        "tole": painted("tole", "2f2d33", "6b5f60", .6, 2.4, .3, 30, metal=.3),
        "rouille": painted("rouille", "5a2614", "a6562c", .9, 3, .5, 24),
        "roche_fer": painted("roche_fer", "1f1a1d", "503a35", .95, 1.3, .8, 12),
        "scorie": painted("scorie", "151214", "4a4142", .8, 5, .9, 20),
        "bois": painted("bois", "2a1a14", "5e4030", .8, 3, .5, 20, stretch=(1, 1, .12)),
        "euphorbe": painted("euphorbe", "2c4426", "7a9350", .8, 2.4, .4, 24),
        "aloes": painted("aloes", "38543e", "8aa06a", .7, 3, .3, 24),
        "fleur": painted("fleur", "b5331a", "f0702a", .7, 6, .3, 40),
        "ecorce_seche": painted("ecorce_seche", "3b302c", "8a786c", .95, 3, .8, 20),
        "cendre": painted("cendre", "2a2526", "6b6060", 1.0, 3, .6, 20),
        "fonte": glow("fonte", "ff8a20", 3.0),
        "gueule": glow("gueule", "ff5a10", 2.4),
    })
    return m


def plates(name, rows, mat, rng, reach=.4, lip=.05):
    """Tôles rivetées qui se recouvrent : rows = [(rayon bas, z bas, rayon haut, z haut, nombre)], du bord vers le faîte."""
    verts, faces = [], []
    for k, (r0, z0, r1, z1, n) in enumerate(rows):
        n = max(7, round(n * (1 if F["tour"] > .15 else .6)))
        for i in range(n):
            a, half, tilt = TAU * (i + .5 * (k % 2)) / n, TAU / n * .58, rng.uniform(-.02, .05)
            b, long = len(verts), 1 + rng.uniform(0, reach) * .18
            foot = lambda t, up=0: polar(a + t * half, r0 * long, z0 + tilt + up - .06 * abs(t))
            verts += [foot(-1), foot(0, .05), foot(1), polar(a + half * .9, r1, z1 + .02), polar(a, r1, z1 + .07), polar(a - half * .9, r1, z1 + .02)]
            faces += [(b, b + 1, b + 4, b + 5), (b + 1, b + 2, b + 3, b + 4)]
            if F["plein"]:
                verts += [v - Vector((0, 0, lip)) for v in verts[b:b + 3]]
                faces += [(b + 6, b + 7, b + 1, b), (b + 7, b + 8, b + 2, b + 1)]
    return mesh(name, verts, faces, mat, smooth=False)


def scars(name, radius, z0, z1, count, mat, thick=.045, wave=.16):
    """Scarifications : filets de terre qui montent en vagues sur un corps rond ; radius(z)."""
    paths = []
    for i in range(count if F["tour"] > .15 else 0):
        a = TAU * i / count
        paths.append([polar(a + wave * math.sin(t * TAU * 1.5) / count * 4, radius(z0 + (z1 - z0) * t) + .01, z0 + (z1 - z0) * t) for t in [q / 14 for q in range(15)]])
    return tube(name, paths, thick, mat, res=2) if paths else None


def hoop(name, r, z, m, width=.14, mat="fer"):
    vent.band(name, r, width, .07, m[mat]).location = (0, 0, z)


def house(m, rng, tall=2.7, r=2.7, door=True):
    """Case de forgeron : terre noire cerclée de fer, toit de tôles en écailles, cheminée qui rougeoie."""
    wall = lambda z: r * (1 - .10 * (z / tall) ** 2)
    lathe("case_mur", [(wall(max(z, 0)) + (.12 if z <= 0 else 0), z) for z in (-.4, 0, .35, 1.1, 1.9, tall)], m["terre"], 60)
    scars("case_scarif", wall, .55, tall - .55, 16, m["rouille"])
    for z in (.4, tall - .4):
        hoop(f"case_cercle_{z:.1f}", wall(z) + .03, z, m)
    eave = r + .75
    rows = [(eave * (1 - k * .245), tall - .28 + k * .58, eave * (1 - (k + 1.18) * .245), tall - .28 + (k + 1.12) * .58, 15 - 3 * k) for k in range(4)]
    plates("case_toles", rows[:3], m["tole"], rng)
    plates("case_toles_rouille", rows[3:], m["rouille"], rng)
    top = tall - .28 + 4 * .58
    lathe("case_cheminee", [(.34, top - .7), (.32, top + .35), (.42, top + .4), (.42, top + .52), (.24, top + .5), (.22, top + .3)], m["argile"], 28)
    lathe("case_rougeoie", [(.0, top + .42), (.23, top + .42)], m["gueule"], 16)
    hoop("case_cheminee_cercle", .36, top + .1, m, .1, "laiton")
    if door:
        _door("case_porte", m, (0, -wall(1) - .02, 0))
    for i in range(3):  # sous l'avant-toit, trois éclairs captifs dans leurs cages de cuivre
        a = -math.pi / 2 + (i - 1) * .85
        vent.crystal(f"case_eclair_{i}", polar(a, eave - .35, tall - .62), .07, .34, m["cristal"])


def forge(m, rng):
    """Forge ouverte : quatre poteaux de fer tordu, toit de tôles, foyer, soufflet, enclume qui flotte sur son socle."""
    for i in range(4):
        a = TAU * i / 4 + math.pi / 4
        _limb(f"forge_poteau_{i}", [polar(a, 2.5, -.3), polar(a + .06, 2.35, 1.4), polar(a, 2.5, 2.9)], .11, .08, m["fer"], 16)
    plates("forge_toles", [(3.5 - k * .95, 2.75 + k * .42, 3.5 - (k + 1.15) * .95, 2.75 + (k + 1.1) * .42, 14 - 3 * k) for k in range(3)], m["tole"], rng)
    lathe("forge_foyer", [(.95, -.1), (.98, .5), (.86, .78), (.7, .78), (.62, .6)], m["pierre"], 36).location = (-.9, .7, 0)
    lathe("forge_braise", [(0, .74), (.4, .72), (.68, .62)], m["gueule"], 24).location = (-.9, .7, 0)
    lathe("forge_hotte", [(1.0, 1.7), (.45, 2.35), (.34, 3.7), (.42, 3.75)], m["rouille"], 28).location = (-.9, .7, 0)
    lathe("forge_socle", [(.42, -.1), (.36, .45), (.3, .5)], m["pierre"], 24).location = (1.0, -.7, 0)
    vent.ring("forge_aimant", .3, .035, m["veine"], 32).location = (1.0, -.7, .56)
    for name, at, size in (("corps", (1.0, -.7, .82), (.72, .3, .2)), ("table", (1.0, -.7, .96), (.95, .36, .1)), ("pied", (1.0, -.7, .7), (.42, .3, .1))):
        box("forge_enclume_" + name, at, size, m["fer"])
    bag = lathe("forge_soufflet", [(.05, 0), (.42, .12), (.46, .3), (.3, .5), (.12, .62)], m["corde"], 24)
    bag.location, bag.rotation_euler = (-1.9, -.4, .5), (0, 1.2, .6)
    box("forge_etabli", (1.1, 1.5, .8), (1.9, .6, .1), m["bois"])
    for x in (.3, 1.9):
        box(f"forge_tret_{x}", (x, 1.5, .38), (.1, .5, .76), m["bois"])
    for i in range(5):  # lames à livrer
        box(f"forge_lame_{i}", (.45 + i * .3, 1.45, .88), (.07, .5, .03), m["fer"], (0, 0, .12 * (i - 2)))


def furnace(m, rng, tall=5.2):
    """Bas fourneau des anciens : une femme de terre, le ventre plein de feu ; tuyères au pied, col ouvert."""
    line = [(1.75, -.3), (1.8, .4), (1.55, 1.4), (1.62, 2.2), (1.2, 3.3), (.78, 4.2), (.86, tall - .25), (1.0, tall), (.72, tall - .05), (.62, tall - .5)]
    lathe("four_corps", line, m["argile"], 56)
    at = lambda z: next(a[0] + (b[0] - a[0]) * (z - a[1]) / (b[1] - a[1]) for a, b in zip(line, line[1:]) if a[1] <= z <= b[1])
    scars("four_scarif", at, 1.5, 4.0, 14, m["terre"], .06, .3)
    for z in (.5, 2.2, 4.25):
        hoop(f"four_cercle_{z}", at(z) + .03, z, m, .16, "laiton")
    lathe("four_feu", [(0, tall - .42), (.64, tall - .45)], m["gueule"], 24)
    mouth = [Vector((.52 * math.cos(math.pi * k / 10), -1.83 + .16 * math.sin(math.pi * k / 10), .12 + .85 * math.sin(math.pi * k / 10))) for k in range(11)]
    mesh("four_gueule", mouth, [tuple(range(11))], m["fonte"], False)
    tube("four_arc", [mouth], .1, m["terre"])
    for i in range(6):
        a = -math.pi / 2 + TAU * (i + .5) / 6
        _limb(f"four_tuyere_{i}", [polar(a, 1.6, .45), polar(a, 2.4, .3), polar(a, 2.9, .12)], .16, .1, m["terre"], 14)
    _lump("four_scories", (0, -2.9, .02), (.9, .5, .22), m["scorie"], 3.1, .5, rings=(10, 6))


def pylon(m, rng, tall=13.5):
    """Paratonnerre des anciens rois : trois racines de fer torsadées, anneaux de cuivre qui flottent, éclair pris dans la pointe."""
    lathe("para_socle", [(1.9, -.5), (1.85, .3), (1.35, .55), (1.3, .9), (.9, 1.05)], m["pierre"], 36)
    for i in range(3):
        a = TAU * i / 3
        _limb(f"para_jambe_{i}", [polar(a + t * 3.4, 1.25 * (1 - t) ** 1.2 + .14, .2 + t * (tall - 1.8)) for t in (0, .2, .4, .6, .8, 1)], .2, .07, m["fer"], 16)
    tube("para_ame", [[Vector((0, 0, .9)), Vector((0, 0, tall - 1))]], .07, m["laiton"])
    for k, (z, r) in enumerate(((4.2, 1.15), (7.2, .95), (9.9, .75))):
        hub = vent.empty(f"para_anneau_{k}", (0, 0, z), (.12 - .1 * k, .08, 0))
        vent.band(f"para_cuivre_{k}", r, .3, .08, m["laiton"]).parent = hub
        vent.ring(f"para_filet_{k}", r + .06, .025, m["veine"], 48).parent = hub
    for i in range(4):
        a = TAU * i / 4
        _limb(f"para_griffe_{i}", [polar(a, .12, tall - 1.9), polar(a, .62, tall - .9), polar(a, .42, tall + .2), polar(a, .12, tall + .7)], .06, .02, m["laiton"], 10)
    vent.crystal("para_eclair", Vector((0, 0, tall - .35)), .34, 1.5, m["cristal"])


def cable(m, rng, long=30.0):
    """Câble de cuivre entre deux paratonnerres : il pend, et l'éclair y voyage de perle en perle."""
    sag = lambda t: -2.6 * (1 - (2 * t - 1) ** 2)
    points = [Vector(((t - .5) * long, 0, sag(t))) for t in [k / 22 for k in range(23)]]
    tube("cable_cuivre", [points], .055, m["laiton"])
    for i in range(1, 10):
        t = i / 10
        vent.crystal(f"cable_perle_{i}", Vector(((t - .5) * long, 0, sag(t) - .05)), .09, .34, m["cristal"])


def headframe(m, rng):
    """Chevalement de la mine : deux jambes de force, la grande roue, la cage qui descend. 9 m."""
    for s in (-1, 1):
        for y, top in ((-2.6, -.35), (2.6, .35)):
            _limb(f"chev_jambe_{s}_{y}", [(s * 1.7, y, -.4), (s * 1.0, top, 8.2)], .17, .12, m["fer"], 12)
        for z in (2.2, 4.6, 6.6):
            w = 2.6 * (1 - z / 9.2) + .1
            tube(f"chev_croix_{s}_{z}", [[Vector((s * (1.7 - .085 * z), -w, z)), Vector((s * (1.7 - .085 * z), w, z))]], .07, m["rouille"])
    hub = vent.empty("chev_roue", (0, 0, 8.3), (0, math.pi / 2, 0))
    vent.band("chev_jante", 1.3, .22, .12, m["laiton"]).parent = hub
    for i in range(5):
        tube(f"chev_rayon_{i}", [[polar(TAU * i / 5, .1), polar(TAU * i / 5, 1.28)]], .05, m["fer"]).parent = hub
    box("chev_axe", (0, 0, 8.3), (2.3, .2, .2), m["fer"])
    lathe("chev_margelle", [(1.7, -.3), (1.75, .5), (1.4, .55), (1.35, .1)], m["pierre"], 36)
    lathe("chev_puits", [(0, .12), (1.36, .12)], m["noir"], 24)
    for s in (-.6, .6):
        tube(f"chev_cable_{s}", [[Vector((0, s * 2, 8.3)), Vector((0, s, 1.4))]], .04, m["laiton"])
    lathe("chev_cage", [(.75, 1.4), (.75, .5)], m["rouille"], 14)


def wagon(m, rng):
    """Wagonnet : il ne touche pas son rail, deux aimants le portent. Minerai à ras bord."""
    for s in (-.45, .45):
        box(f"wagon_rail_{s}", (0, s, .06), (2.6, .12, .12), m["laiton"])
    for i in range(4):
        box(f"wagon_traverse_{i}", (-1.05 + i * .7, 0, .01), (.2, 1.3, .08), m["bois"])
    loft("wagon_caisse", [(Vector((0, 0, .42)), .62, .42), (Vector((0, 0, 1.15)), .92, .62), (Vector((0, 0, 1.2)), .96, .66)], m["rouille"], 5)
    _lump("wagon_minerai", (0, 0, 1.15), (.82, .54, .32), m["roche_fer"], 7.7, .5, rings=(12, 7))
    for s in (-.45, .45):
        box(f"wagon_aimant_{s}", (0, s, .32), (1.3, .14, .1), m["veine"])


def rails(m, rng, long=12.0):
    """Voie de cuivre, douze mètres, sur ses traverses."""
    for s in (-.45, .45):
        box(f"rail_{s}", (0, s, .07), (long, .12, .12), m["laiton"])
    for i in range(round(long / (.75 if F["tour"] > .15 else 3))):
        box(f"rail_traverse_{i}", (-long / 2 + .4 + i * (.75 if F["tour"] > .15 else 3), 0, .02), (.2, 1.35 + rng.uniform(-.1, .1), .1), m["bois"])


def mine_mouth(m, rng):
    """Bouche de la mine profonde : linteau de fer, étais, noir, et une veine turquoise qui s'en échappe."""
    for s in (-1, 1):
        loft(f"mine_pied_{s}", [(Vector((s * 1.9, .2, z)), hx, hy) for z, hx, hy in ((-.4, .6, 1.2), (1.6, .5, 1.1), (3.0, .46, 1.0))], m["pierre"], power=5)
        box(f"mine_etai_{s}", (s * 1.3, -.75, 1.5), (.24, .24, 3.1), m["bois"], (0, .05 * s, 0))
        vent.crystal(f"mine_lampe_{s}", Vector((s * 1.9, -1.2, 2.5)), .12, .5, m["fonte"])
    box("mine_linteau", (0, -.6, 3.2), (4.9, .8, .5), m["fer"])
    for i in range(7):
        lathe(f"mine_rivet_{i}", [(0, .06), (.08, .03), (.1, 0)], m["laiton"], 10).location = (-1.8 + .6 * i, -1.02, 3.2)
    mesh("mine_noir", [Vector((-1.5, .4, -.4)), Vector((1.5, .4, -.4)), Vector((1.5, .4, 3.1)), Vector((-1.5, .4, 3.1))], [(0, 1, 2, 3)], m["noir"], False)
    tube("mine_veine", [smooth_path([(-1.4, -.3, .05), (-.4, -1.0, .06), (.5, -1.7, .05), (.3, -2.8, .04)], 14), smooth_path([(1.2, -.2, .06), (.8, -1.1, .05), (1.4, -2.0, .04)], 10)], .05, m["veine"])
    for i, (x, y, z, s) in enumerate(((3.0, .2, .4, 1.1), (-3.1, .4, .4, 1.3), (0, 1.3, 3.3, 2.0), (-2.4, 1.4, 2.6, 1.6), (2.5, 1.5, 2.7, 1.5))):
        _lump(f"mine_roc_{i}", (x, y, z), (s, s * .8, s * .75), m["roche_fer"], i * 5.3, .6, rings=(11, 7))


def gallows(m, rng):
    """Le gibet de Bilé : trois poutres de fer, une corde, rien d'autre. Personne ne le regarde."""
    for s in (-1, 1):
        box(f"gibet_poteau_{s}", (s * 1.7, 0, 2.3), (.26, .26, 4.8), m["bois"])
        box(f"gibet_pied_{s}", (s * 1.7, 0, .15), (.8, .8, .4), m["pierre"])
        tube(f"gibet_force_{s}", [[Vector((s * 1.7, 0, 3.6)), Vector((s * .9, 0, 4.5))]], .07, m["fer"])
    box("gibet_traverse", (0, 0, 4.6), (4.2, .3, .3), m["bois"])
    tube("gibet_corde", [[Vector((0, 0, 4.5)), Vector((0, 0, 2.7))]], .045, m["corde"])
    hoop("gibet_fer", .28, 4.55, m)


def lamp(m, rng):
    """Lampe de chemin : une tige de fer courbée, sa braise en cage."""
    _limb("lampe_tige", [(0, 0, -.2), (-.05, 0, 1.2), (.1, 0, 2.2), (.55, 0, 2.5)], .06, .035, m["fer"], 10)
    for i in range(4 if F["tour"] > .15 else 0):
        a = TAU * i / 4
        tube(f"lampe_cage_{i}", [[Vector((.55, 0, 2.5)), Vector((.55, 0, 0)) + polar(a, .17, 2.3), Vector((.55, 0, 0)) + polar(a, .15, 2.02), Vector((.55, 0, 1.95))]], .021, m["laiton"])
    vent.crystal("lampe_braise", Vector((.55, 0, 2.18)), .12, .3, m["fonte"])


def channel(m, rng, long=8.0):
    """Rigole de fonte, huit mètres : deux bords de terre cuite, le fer liquide au milieu."""
    n = 16 if F["plein"] else 6
    for s in (-1, 1):
        rows = [[Vector((-long / 2 + long * i / n, s * (y + .06 * noise.noise(Vector((i * .8, s * 3, 0)))), z)) for i in range(n + 1)] for y, z in ((1.25, -.25), (1.05, .22), (.72, .26), (.62, -.05))]
        verts = [p for row in rows for p in row]
        mesh(f"rigole_bord_{s}", verts, [(k * (n + 1) + i, k * (n + 1) + i + 1, (k + 1) * (n + 1) + i + 1, (k + 1) * (n + 1) + i) for k in range(3) for i in range(n)], m["scorie"])
    mesh("rigole_fonte", [Vector((-long / 2, -.66, .06)), Vector((long / 2, -.66, .06)), Vector((long / 2, .66, .06)), Vector((-long / 2, .66, .06))], [(0, 1, 2, 3)], m["fonte"], False)
    for i in range(5):  # croûtes refroidies qui dérivent
        _lump(f"rigole_croute_{i}", (rng.uniform(-3.6, 3.6), rng.uniform(-.4, .4), .06), (rng.uniform(.2, .45), rng.uniform(.12, .25), .04), m["scorie"], i * 2.3, .5, rings=(8, 4))


def bridge(m, rng, long=16.0, wide=3.2):
    """Pont de tôle : deux grands arcs de cuivre, un tablier riveté. Dessus à z = 0."""
    for i in range(8):
        box(f"pont_tole_{i}", (-long / 2 + long * (i + .5) / 8, 0, -.09), (long / 8 - .03, wide, .16), m["tole"])
    for s in (-1, 1):
        arc = [Vector((x, s * (wide / 2 + .12), 1.9 * (1 - (2 * x / long) ** 2) - .1)) for x in [-long / 2 + long * k / 16 for k in range(17)]]
        tube(f"pont_arc_{s}", [arc], .12, m["laiton"])
        for k in range(2, 15, 2):
            tube(f"pont_tirant_{s}_{k}", [[arc[k], Vector((arc[k].x, arc[k].y, -.1))]], .05, m["fer"])
        vent.crystal(f"pont_eclair_{s}", Vector((0, s * (wide / 2 + .12), 2.35)), .14, .6, m["cristal"])
        for x in (-1, 1):
            loft(f"pont_culee_{s}_{x}", [(Vector((x * (long / 2 - .3), s * (wide / 2), z)), hx, hx) for z, hx in ((-3.0, .8), (-.2, .55), (.35, .5))], m["pierre"], 5)
