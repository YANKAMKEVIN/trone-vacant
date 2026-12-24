"""Pièces des Monts Voilés (chapitres 1 et 2), science du souffle : des anneaux de pierre et de bronze écartent les nuages, les stèles respirent.

D'après les images cibles `CH1_*` et `CH2_*` : murs de terre ocre sur pierre sèche, toits de chaume épais, bannières indigo, dalles et stèles gravées."""
import math

from mathutils import Vector, noise

import vent
from ardoise import course
from brousse import _lump
from lieux_vent import box, loft
from nature_savanes import _limb
from pieces import F, TAU, glow, lathe, mesh, painted, polar, tube


def colors(m):
    m.update({
        "terre": painted("terre", "8a4e2a", "d08c50", .95, 1.7, .4, 30),
        "terre_claire": painted("terre_claire", "a8693c", "e2ac72", .95, 1.7, .4, 30),
        "pierre": painted("pierre", "54585c", "a2a49e", .95, 2.2, .7, 14),
        "ardoise": painted("ardoise", "3c4248", "7c858c", .85, 2.2, .6, 16),
        "chaume": painted("chaume", "665030", "bc9a5e", 1.0, 5, .9, 46, stretch=(1, 1, .16)),
        "chaume_bord": painted("chaume_bord", "4e3a20", "94713e", 1.0, 5, .9, 46),
        "bois": painted("bois", "38281e", "7a5a40", .85, 3, .5, 20, stretch=(1, 1, .12)),
        "indigo": painted("indigo", "1c2a58", "3c5694", .95, 5, .4, 60),
        "blanc": painted("blanc", "b8b4a6", "f0ece0", .95, 5, .3, 60),
        "laiton": painted("laiton", "8a6430", "d8ae62", .4, 5, .12, 60, metal=.9),
        "aiguille": painted("aiguille", "1c3428", "5a7c4c", .9, 3, .6, 40),
        "aiguille_claire": painted("aiguille_claire", "2f5238", "86a05e", .9, 3, .6, 40),
        "ecorce": painted("ecorce", "3a2a20", "8a6448", .95, 4, 1.0, 20, stretch=(1, 1, .3)),
        "mousse": painted("mousse", "3a4a28", "7e9048", 1.0, 3, .8, 30),
        "sable": painted("sable", "b08a5c", "e6c694", 1.0, 2, .3, 60),
        "fer": painted("fer", "26282c", "666c74", .5, 4, .3, 40, metal=.6),
        "charbon": painted("charbon", "0e0e10", "3a3a40", .9, 5, .8, 20),
        "toile": painted("toile", "6a5236", "b8966a", .95, 4, .5, 50),
        "brindille": painted("brindille", "4a3620", "9a7a50", 1.0, 6, 1.0, 40),
        "ambre": glow("ambre", "ffa040", 1.8),
    })
    return m


def thatch(name, m, at, hx, hy, tall, mat="chaume", eave=.55):
    """Toit de chaume en croupe, épais, l'égout qui retombe."""
    n = 40 if F["plein"] else 24 if F["tour"] > .15 else 14
    c, rows = Vector(at), ((1.0, 0, 1.0), (1.02, .16, 1.0), (.78, .42, .8), (.45, .76, .52), (.16, .97, .3), (.02, 1.0, .24))
    verts = []
    for k, (sy, z, sx) in enumerate(rows):
        for i in range(n):
            a = TAU * i / n
            u, v = math.copysign(abs(math.cos(a)) ** .42, math.cos(a)), math.copysign(abs(math.sin(a)) ** .42, math.sin(a))
            wave = .05 * noise.noise(Vector((u * 3, v * 3, k * 1.7 + hx))) if F["plein"] else 0
            verts.append(c + Vector((u * (hx + eave) * sx, v * (hy + eave) * sy, z * tall - (.18 if k == 0 else 0) + wave)))
    faces = [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for k in range(len(rows) - 1) for i in range(n)]
    mesh(name, verts, faces + [tuple(range((len(rows) - 1) * n, len(rows) * n))], m[mat])
    mesh(name + "_dessous", [v.copy() for v in verts[:n]], [tuple(range(n))[::-1]], m["chaume_bord"], False)
    ridge = hx * .24
    tube(name + "_faite", [[c + Vector((-ridge, 0, tall * 1.0)), c + Vector((0, 0, tall * 1.04)), c + Vector((ridge, 0, tall * 1.0))]], .17, m["chaume_bord"], res=1)


def walls(name, m, rng, at, hx, hy, tall, mat="terre", base=.75):
    """Murs de terre bombés sur un soubassement de pierres sèches."""
    c = Vector(at)
    loft(name, [(c + Vector((0, 0, z)), hx - .05 * z, hy - .05 * z) for z in (base * .6, tall * .5, tall)], m[mat], 9, 32)
    loft(name + "_socle", [(c + Vector((0, 0, z)), hx + .1, hy + .1) for z in (-.6, base)], m["ardoise"], 10, 28)
    for face, (dx, dy, wide, far) in enumerate(((1, 0, hx, hy), (0, 1, hy, hx), (-1, 0, hx, hy), (0, -1, hy, hx))):
        out = Vector((dy, -dx, 0))
        course(f"{name}_pierres_{face}", lambda u, v, o, d=Vector((dx, dy, 0)), w=wide, f=far, n=out: c + d * (u - w - .1) + n * (f + .08 + o * .3) + Vector((0, 0, v)), 2 * wide + .2, 2, "pierre", m, rng, base / 2, .7, .3)


def door(name, m, at, wide=.55, tall=1.9):
    c = Vector(at)
    mesh(name + "_ombre", [c + Vector((x, 0, z)) for x, z in ((-wide, 0), (wide, 0), (wide, tall), (-wide, tall))], [(0, 1, 2, 3)], m["foyer"], False)
    for s in (-1, 1):
        box(f"{name}_montant_{s}", tuple(c + Vector((s * (wide + .1), -.05, tall / 2))), (.18, .2, tall + .1), m["bois"])
    box(name + "_linteau", tuple(c + Vector((0, -.06, tall + .1))), (2 * wide + .7, .24, .2), m["bois"])
    box(name + "_seuil", tuple(c + Vector((0, -.35, .05))), (2 * wide + .8, .7, .22), m["pierre"])


def window(name, m, at, turn=0.0, size=.42):
    c, s = math.cos(turn), math.sin(turn)
    spot = lambda x, y, z: Vector(at) + Vector((x * c - y * s, x * s + y * c, z))
    mesh(name + "_lueur", [spot(x, 0, z) for x, z in ((-size, -size), (size, -size), (size, size), (-size, size))], [(0, 1, 2, 3)], m["foyer"], False)
    tube(name + "_cadre", [[spot(x, -.03, z) for x, z in ((-size, -size), (size, -size), (size, size), (-size, size), (-size, -size))]], .06, m["bois"], res=1)
    if F["tour"] > .15:
        tube(name + "_barreaux", [[spot(x, -.03, -size), spot(x, -.03, size)] for x in (-size / 3, size / 3)], .03, m["bois"], res=1)


def banner(name, m, at, long=2.4, wide=.62, turn=0.0):
    """Bannière indigo de l'École : l'éclair blanc entre deux chevrons."""
    c, s = math.cos(turn), math.sin(turn)
    spot = lambda x, z, y=0.0: Vector(at) + Vector((x * c + y * s, x * s - y * c, z))
    n = 7 if F["plein"] else 3
    wave = lambda t: .07 * math.sin(t * 5)
    verts = [spot(x * wide / 2, -long * k / n, wave(k / n)) for k in range(n + 1) for x in (-1, 1)] + [spot(0, -long * 1.12, wave(1))]
    mesh(name + "_toile", verts, [(2 * k, 2 * k + 1, 2 * k + 3, 2 * k + 2) for k in range(n)] + [(2 * n, 2 * n + 1, 2 * n + 2)], m["indigo"], False)
    if F["tour"] > .15:
        for z, mat in ((.3, "blanc"), (.72, "blanc")):
            mesh(f"{name}_chevron_{z}", [spot(x * wide, -long * (z + dz), .03 + wave(z)) for x, dz in ((-.36, 0), (0, .09), (.36, 0), (.36, .05), (0, .14), (-.36, .05))], [(0, 1, 4, 5), (1, 2, 3, 4)], m[mat], False)
        vent.crystal(name + "_eclair", spot(0, -long * .56, .05), .06, .34, m["cristal"])
    tube(name + "_barre", [[spot(-wide / 2 - .1, .03), spot(wide / 2 + .1, .03)]], .035, m["laiton"], res=1)


def house(m, rng):
    """Maison des Monts : terre ocre sur pierre sèche, chaume épais, une fenêtre allumée."""
    walls("maison", m, rng, (0, 0, 0), 2.9, 2.3, 2.7)
    door("maison_porte", m, (-.6, -2.33, .05))
    window("maison_fenetre", m, (1.45, -2.3, 1.55))
    window("maison_fenetre_b", m, (2.87, .3, 1.6), math.pi / 2)
    thatch("maison_toit", m, (0, 0, 2.62), 2.9, 2.3, 2.1)
    banner("maison_banniere", m, (.55, -2.42, 2.5), 1.6, .5)


def tall_house(m, rng):
    """Maison à étage : galerie de bois au-dessus de la cour, deux toits."""
    walls("etage_bas", m, rng, (0, 0, 0), 3.3, 2.7, 2.7)
    walls("etage_haut", m, rng, (0, .25, 2.7), 2.8, 2.2, 2.4, "terre_claire", .1)
    box("etage_plancher", (0, -.55, 2.74), (7.4, 6.4, .2), m["bois"])
    for x in (-3.4, -1.15, 1.15, 3.4):
        tube(f"etage_poteau_{x}", [[Vector((x, -3.55, -.2)), Vector((x, -3.55, 5.0))]], .1, m["bois"], res=1)
    tube("etage_rampe", [[Vector((x, -3.55, z)) for x in (-3.5, 3.5)] for z in (3.15, 3.6)], .05, m["bois"], res=1)
    door("etage_porte", m, (0, -2.74, .05), .65, 2.0)
    for x in (-1.6, 1.6):
        window(f"etage_fenetre_{x}", m, (x, -2.0, 4.1))
    thatch("etage_toit", m, (0, -.4, 5.05), 3.5, 3.2, 2.2)
    for x in (-2.3, 2.3):
        banner(f"etage_banniere_{x}", m, (x, -3.68, 2.62), 1.9, .55)


def great_house(m, rng):
    """La grande maison de l'École : un corps large, deux ailes, un étage, un perron de dalles ; quatre bannières."""
    walls("grande", m, rng, (0, .6, .9), 4.6, 3.2, 3.2)
    walls("grande_haut", m, rng, (0, 1.0, 4.1), 3.2, 2.3, 2.0, "terre_claire", .1)
    for s in (-1, 1):
        walls(f"grande_aile_{s}", m, rng, (s * 6.4, 1.3, .3), 2.3, 2.3, 2.6)
        thatch(f"grande_aile_toit_{s}", m, (s * 6.4, 1.3, 2.85), 2.3, 2.3, 1.7)
        window(f"grande_aile_fenetre_{s}", m, (s * 6.4, -1.02, 1.8))
        banner(f"grande_banniere_{s}", m, (s * 3.4, -2.75, 3.8), 2.5, .8)
        window(f"grande_fenetre_{s}", m, (s * 1.7, -1.32, 5.1), size=.36)
        lathe(f"grande_vasque_{s}", [(.28, .9), (.2, 1.5), (.42, 1.9), (.36, 2.0)], m["laiton"], 20).location = (s * 1.9, -3.5, 0)
        vent.crystal(f"grande_flamme_{s}", Vector((s * 1.9, -3.5, 2.35)), .2, .8, m["ambre"])
    thatch("grande_toit", m, (0, .6, 3.95), 4.7, 3.3, 1.0, eave=.9)
    thatch("grande_toit_haut", m, (0, 1.0, 6.0), 3.3, 2.4, 2.1, eave=.7)
    door("grande_porte", m, (0, -2.63, .95), .85, 2.3)
    loft("grande_terrasse", [(Vector((0, -.4, z)), 5.4, 3.9) for z in (-1.2, .9)], m["pierre"], 8, 36)
    for k in range(5):
        box(f"grande_marche_{k}", (0, -4.5 - .42 * k, .72 - .18 * k), (3.6 + .3 * k, .5, .2), m["pierre"])


def shelter(m, rng):
    """Abri ouvert : quatre poteaux, un toit de chaume bas ; on y palabre, on y forge."""
    for x in (-2.1, 2.1):
        for y in (-1.6, 1.6):
            _limb(f"abri_poteau_{x}_{y}", [(x, y, -.4), (x * .98, y, 1.2), (x * .96, y * .96, 2.35)], .17, .13, m["bois"], 10)
    thatch("abri_toit", m, (0, 0, 2.25), 2.2, 1.7, 1.7, eave=.7)
    box("abri_banc", (0, 1.2, .24), (3.4, .5, .44), m["pierre"])


def gate(m, rng):
    """Porte de l'École : deux piliers de pierre sèche, un linteau de bois, un toit de chaume."""
    for s in (-1, 1):
        loft(f"porte_pilier_{s}", [(Vector((s * 2.7, 0, z)), .75, .75) for z in (-1.2, 3.6)], m["ardoise"], 9, 24)
        for face in range(4):
            c, q = math.cos(TAU * face / 4), math.sin(TAU * face / 4)
            course(f"porte_pierres_{s}_{face}", lambda u, v, o, c=c, q=q, s=s: Vector((s * 2.7 + (u - .75) * c + (.75 + o * .3) * q, (u - .75) * q - (.75 + o * .3) * c, v)), 1.5, 9, "pierre", m, rng, .4, .6)
        banner(f"porte_banniere_{s}", m, (s * 2.7, -.98, 3.4), 2.3, .7)
        vent.crystal(f"porte_lampe_{s}", Vector((s * 1.75, -.5, 2.9)), .13, .4, m["ambre"])
    for z in (3.75, 4.25):
        box(f"porte_linteau_{z}", (0, 0, z), (7.4, .5, .3), m["bois"])
    thatch("porte_toit", m, (0, 0, 4.4), 3.7, 1.0, 1.4, eave=.7)


def low_wall(m, rng, long=8.0):
    """Muret de pierres sèches, huit mètres."""
    box("muret_noyau", (0, 0, .15), (long, .5, 1.5), m["ardoise"])
    for s in (-1, 1):
        course(f"muret_pierres_{s}", lambda u, v, o, s=s: Vector(((u - long / 2) * -s, s * (.24 + o * .4), v)), long, 3, "pierre", m, rng, .32, .7)
    course("muret_dessus", lambda u, v, o: Vector((u - long / 2, -.36 + v, .92 + o * .3)), long, 1, "pierre", m, rng, .72, .8)


def stele(m, rng, tall=2.7, wide=.48, name="stele"):
    """Stèle gravée : un chemin de losanges, une veine qui respire."""
    loft(name, [(Vector((0, 0, z)), hx, hy) for z, hx, hy in ((-.6, wide * 1.1, wide * .6), (tall * .5, wide, wide * .52), (tall * .86, wide * .8, wide * .45), (tall, wide * .3, wide * .3))], m["pierre"], 4, 20)
    n = 5 if F["tour"] > .15 else 2
    face = lambda z: -(wide * .56 + .015)
    tube(name + "_losanges", [[Vector((x * wide * .55, face(0), tall * (.18 + .13 * k) + z * tall * .06)) for x, z in ((0, -1), (1, 0), (0, 1), (-1, 0), (0, -1))] for k in range(n)], .025, m["ardoise"], res=1)
    tube(name + "_veine", [[Vector((.03 * math.sin(k * 2.2), face(0) - .01, tall * (.1 + .07 * k))) for k in range(10)]], .02, m["veine"], res=1)
    _lump(name + "_mousse", (wide * .3, 0, .02), (wide * 1.4, wide * 1.1, .2), m["mousse"], tall * 3.1, .6, rings=(9, 5))


def great_stele(m, rng):
    """Grande stèle des Rois, six mètres."""
    stele(m, rng, 6.0, 1.15, "grande_stele")
    lathe("grande_stele_socle", [(2.3, -.5), (2.2, .2), (1.6, .34), (0, .36)], m["ardoise"], 28)
    for i in range(3):
        vent.crystal(f"grande_stele_glyphe_{i}", Vector((0, -.74, 1.7 + 1.3 * i)), .13, .5, m["cristal"])
