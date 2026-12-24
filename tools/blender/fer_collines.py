"""Suite des pièces des Collines de fer ([fer.py]) : le Grand Fourneau, la roche aimantée, la végétation des crêtes."""
import math

from mathutils import Vector

import vent
from brousse import _lump
from fer import hoop, plates, scars
from lieux_vent import box, loft
from nature_savanes import _limb
from pieces import F, TAU, lathe, mesh, polar, tube


def great_furnace(m, rng):
    """Le Grand Fourneau, 27 m : ventre de terre et de fer, douze tuyères, une gueule qui éclaire la cour, la foudre au sommet.

    Origine : pied de la façade (y = 0) ; le corps est derrière. La porte de la garnison est au centre, la galerie à gauche."""
    line = [(9.4, -1.5), (9.5, 1.5), (8.6, 5.0), (8.9, 8.0), (7.4, 12.5), (5.2, 17.0), (4.0, 20.5), (4.4, 23.0), (5.0, 24.0), (4.2, 24.0), (3.7, 22.0)]
    at = lambda z: next(a[0] + (b[0] - a[0]) * (z - a[1]) / (b[1] - a[1]) for a, b in zip(line, line[1:]) if a[1] <= z <= b[1])
    before = set(__import__("bpy").context.scene.objects)
    lathe("gf_corps", line, m["terre"], 72)
    scars("gf_scarif", at, 5.4, 16.5, 22, m["rouille"], .16, .5)
    for z in (1.6, 5.0, 8.1, 12.6, 17.1, 20.6):
        hoop(f"gf_cercle_{z}", at(z) + .1, z, m, .6)
        for i in range(round(26 * F["tour"] * 2) if F["plein"] else 0):
            lathe(f"gf_rivet_{z}_{i}", [(0, .16), (.12, .1), (.16, 0)], m["laiton"], 14).location = polar(TAU * i / 22, at(z) + .16, z)
    lathe("gf_feu", [(0, 22.6), (3.8, 22.2)], m["gueule"], 32)
    for i in range(9):  # grands contreforts de fer, comme des doigts qui tiennent la jarre
        a = TAU * i / 9 + .2
        if abs(math.sin(a) + 1) < .12:
            continue
        _limb(f"gf_doigt_{i}", [polar(a, 11.4, -1.5), polar(a, 10.4, 5), polar(a, 9.3, 11), polar(a, 6.4, 17), polar(a, 5.4, 21)], .62, .3, m["fer"], 14)
    # La gueule : un arc où l'on entre, et le métal qui en sort.
    for s in (-1, 1):
        loft(f"gf_pilier_{s}", [(Vector((s * 2.6, -9.6, z)), hx, hx * 1.2) for z, hx in ((-1.0, 1.0), (2.5, .85), (4.8, .8))], m["pierre"], 5)
        vent.crystal(f"gf_garde_{s}", Vector((s * 2.6, -10.7, 5.8)), .35, 1.5, m["cristal"])
    arch = [Vector((-1.9 * math.cos(math.pi * k / 12), -9.9, 3.0 + 1.9 * math.sin(math.pi * k / 12))) for k in range(13)]
    tube("gf_arc", [[Vector((-1.9, -9.9, 0))] + arch + [Vector((1.9, -9.9, 0))]], .28, m["laiton"])
    mesh("gf_porte", [Vector((-1.8, -9.75, 0))] + [p + Vector((0, .15, 0)) for p in arch] + [Vector((1.8, -9.75, 0))], [tuple(range(15))], m["gueule"], False)
    for x in (-1.2, -.6, 0, .6, 1.2):
        box(f"gf_grille_{x}", (x, -9.9, 2.2), (.16, .16, 4.6), m["fer"])
    for i in range(7):  # tuyères du haut, d'où souffle le feu
        a = -math.pi / 2 + (i - 3) * .42
        c = polar(a, at(9.6) - .3, 9.6)
        _limb(f"gf_tuyere_{i}", [c, c + polar(a, 1.2, -.1), c + polar(a, 2.0, .1)], .62, .5, m["argile"], 16)
        eye = lathe(f"gf_oeil_{i}", [(0, 0), (.42, 0)], m["fonte"], 16)
        eye.location, eye.rotation_euler = c + polar(a, 2.03, .1), (0, math.pi / 2, a)
    for k, (z, r) in enumerate(((25.4, 3.3), (27.2, 2.4))):
        hub = vent.empty(f"gf_anneau_{k}", (0, 0, z), (.1, .06 * k, 0))
        vent.band(f"gf_couronne_{k}", r, .5, .14, m["laiton"]).parent = hub
        vent.ring(f"gf_foudre_{k}", r + .1, .06, m["veine"], 48).parent = hub
    vent.crystal("gf_eclair", Vector((0, 0, 27.0)), .8, 3.4, m["cristal"])
    for ob in set(__import__("bpy").context.scene.objects) - before:  # tout recule derrière la façade
        if ob.parent is None:
            ob.location.y += 10.6


def rampart(m, rng, long=12.0):
    """Pan de muraille du Fourneau, douze mètres : terre noire fuyante, chaperon de fer, pointes de cuivre."""
    loft("mur_corps", [(Vector((0, 0, z)), long / 2, hy) for z, hy in ((-1.5, 1.2), (0, 1.0), (3.4, .7))], m["terre"], 14, 28)
    box("mur_chaperon", (0, 0, 3.5), (long + .1, 1.7, .22), m["fer"])
    for i in range(5):
        x = -long / 2 + long * (i + .5) / 5
        box(f"mur_nervure_{i}", (x, -.92, 1.6), (.28, .3, 3.6), m["rouille"], (-.09, 0, 0))
        lathe(f"mur_pointe_{i}", [(.16, 0), (.1, .5), (0, 1.1)], m["laiton"], 12).location = (x, 0, 3.6)


def lodestone(m, rng):
    """Roche aimantée : un bloc de minerai qui flotte au-dessus de son socle, ses éclats autour de lui."""
    _lump("aimant_socle", (0, 0, .2), (2.0, 1.7, .7), m["roche_fer"], 1.3, .5, rings=(14, 8))
    vent.ring("aimant_champ", 1.25, .05, m["veine"], 48).location = (0, 0, 1.05)
    _lump("aimant_bloc", (0, 0, 3.6), (1.6, 1.35, 1.9), m["roche_fer"], 8.4, .4, rings=(16, 11))
    for i in range(6):
        a = TAU * i / 6 + rng.uniform(-.3, .3)
        r, z = rng.uniform(1.7, 2.5), rng.uniform(1.6, 5.0)
        _lump(f"aimant_eclat_{i}", tuple(polar(a, r, z)), (rng.uniform(.18, .42),) * 2 + (rng.uniform(.2, .5),), m["roche_fer"], i * 3.1, .7, rings=(8, 6))


def slag(m, rng):
    """Tas de scories, 2 m : coulées figées, noires et vitreuses."""
    for i in range(5):
        a = TAU * i / 5
        _lump(f"scorie_{i}", tuple(polar(a, .8 * (i > 0), .25)), (rng.uniform(.7, 1.2), rng.uniform(.6, 1.0), rng.uniform(.35, .85)), m["scorie"], i * 4.7, .8, rings=(12, 7))


def rock(m, rng):
    """Bloc de roche noire striée de rouille, 3 m."""
    _lump("roc_a", (0, 0, .7), (1.6, 1.2, 1.5), m["roche_fer"], 2.2, .42, rings=(15, 9))
    _lump("roc_b", (1.3, .5, .3), (.9, .8, .8), m["roche_fer"], 9.2, .4, rings=(11, 7))
    _lump("roc_c", (-1.2, -.5, .1), (.7, .6, .5), m["rouille"], 5.2, .7, rings=(9, 6))


def euphorbia(m, rng):
    """Euphorbe candélabre, 5 m : un tronc, puis vingt bras qui montent droit."""
    _limb("euph_tronc", [(0, 0, -.2), (.04, 0, 1.0), (0, .05, 1.9)], .26, .2, m["ecorce_seche"], 14)
    for i in range(14 if F["tour"] > .15 else 8):
        a, r, top = TAU * i * .382, .5 + 1.15 * ((i % 7) / 6), rng.uniform(3.6, 5.2)
        _limb(f"euph_bras_{i}", [(0, 0, 1.6 + .03 * i), polar(a, r * .7, 2.0 + .1 * (i % 3)), polar(a, r, 3.0), polar(a, r * .94, top)], .15, .09, m["euphorbe"], 12)


def aloe(m, rng):
    """Aloès : rosette de lames épaisses, hampe rouge."""
    verts, faces = [], []
    for i in range(16 if F["plein"] else 9):
        a, long, high, b = TAU * i * .382, rng.uniform(.55, .85), rng.uniform(.35, .8), len(verts)
        side = polar(a + math.pi / 2, .085)
        verts += [polar(a, .06) - side, polar(a, .06) + side, polar(a, long * .55, high * .75) + side * .8, polar(a, long * .55, high * .75) - side * .8, polar(a, long, high)]
        faces += [(b, b + 1, b + 2, b + 3), (b + 3, b + 2, b + 4)]
    mesh("aloes_lames", verts, faces, m["aloes"], False)
    if F["tour"] > .15:
        tube("aloes_hampe", [[Vector((0, 0, .2)), Vector((.05, 0, 1.15))]], .025, m["ecorce_seche"])
        lathe("aloes_fleur", [(.03, 1.0), (.09, 1.12), (.06, 1.4), (0, 1.6)], m["fleur"], 14).location = (.05, 0, 0)


def dead_tree(m, rng):
    """Arbre foudroyé, 6 m : noir d'un côté, nu, la pointe éclatée."""
    _limb("mort_tronc", [(0, 0, -.3), (.15, .1, 1.8), (-.1, .2, 3.6), (.2, .1, 5.8)], .34, .08, m["ecorce_seche"], 14)
    for i in range(6):
        a, z = TAU * i * .382, 2.1 + i * .55
        _limb(f"mort_branche_{i}", [(0, .1, z), polar(a, .9, z + .7), polar(a + .3, 1.7, z + 1.0), polar(a + .1, 2.1, z + 1.9)], .11, .02, m["ecorce_seche" if i % 2 else "scorie"], 8)


def rack(m, rng):
    """Râtelier à lances : le quota de la Lance, prêt à partir."""
    for s in (-1, 1):
        box(f"rat_pied_{s}", (s * 1.3, 0, .85), (.12, .5, 1.8), m["bois"])
    for z in (.7, 1.55):
        box(f"rat_barre_{z}", (0, 0, z), (2.8, .1, .1), m["fer"])
    for i in range(9):
        x = -1.15 + i * .29
        tube(f"rat_lance_{i}", [[Vector((x, -.3, 0)), Vector((x + .03, .12, 2.5))]], .028, m["bois"])
        mesh(f"rat_fer_{i}", [Vector((x + .03, .12, 2.95)), Vector((x - .05, .11, 2.6)), Vector((x + .03, .1, 2.45)), Vector((x + .11, .11, 2.6))], [(0, 1, 2, 3)], m["fer"], False)


def ingots(m, rng):
    """Pile de lingots et tas de charbon."""
    for k in range(3):
        for i in range(4 - k):
            box(f"lingot_{k}_{i}", (-.6 + i * .42 + k * .2, 0, .12 + k * .2), (.36, .9, .17), m["fer"])
    _lump("charbon", (1.6, .1, .1), (.8, .7, .5), m["scorie"], 6.6, .9, rings=(12, 7))
    box("lingot_palette", (0, 0, .02), (1.9, 1.1, .06), m["bois"])
