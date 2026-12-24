"""Suite de la Source ([source.py]) : canaux, murets, jardins, la gorge ; Kossa sur ses pilotis, son arbre, la digue tressée."""
import math

from mathutils import Vector

import vent
from ardoise import course
from brousse import _lump
from lieux_vent import box, loft
from nature_savanes import _limb
from pieces import F, TAU, lathe, mesh, polar, tube
from source import round_door, tiered


def channel(m, rng, long=8.0):
    """Canal de pierre, huit mètres, l'eau au ras du bord."""
    for s in (-1, 1):
        course(f"canal_bord_{s}", lambda u, v, o, s=s: Vector((u - long / 2, s * .38 + (v - .19) * 1.0, .24 + o * .25)), long, 1, "dalle", m, rng, .38, .8)
        box(f"canal_flanc_{s}", (0, s * .4, -.1), (long, .36, .66), m["pierre"])
    mesh("canal_eau", [Vector((x, y, .12)) for x, y in ((-long / 2, -.24), (long / 2, -.24), (long / 2, .24), (-long / 2, .24))], [(0, 1, 2, 3)], m["eau"], False)


def mossy_wall(m, rng, long=8.0):
    """Mur de soutènement moussu, huit mètres, un mètre dix."""
    box("muret_noyau", (0, 0, .1), (long, .5, 1.7), m["pierre"])
    for s in (-1, 1):
        course(f"muret_face_{s}", lambda u, v, o, s=s: Vector(((u - long / 2) * -s, s * (.24 + o * .4), v)), long, 3, "dalle", m, rng, .34, .75)
    for i in range(4 if F["tour"] > .15 else 2):
        _lump(f"muret_mousse_{i}", (-long / 2 + long * (i + .5) / 4 + rng.uniform(-.4, .4), 0, 1.02), (.85, .36, .15), m["mousse"], i * 2.7, .6, rings=(9, 4))


def garden(m, rng):
    """Carré de simples : rangs de feuilles et de fleurs, six mètres."""
    loft("jardin_terre", [(Vector((0, 0, z)), 3.0 - z, 1.4 - z * .5) for z in (-.2, .16)], m["terre"], 6, 28)
    rows = 4 if F["plein"] else 3
    n = 9 if F["plein"] else 6 if F["tour"] > .15 else 3
    for j in range(rows):
        verts, faces, petals, caps = [], [], [], []
        for i in range(n):
            c = Vector((-2.6 + 5.2 * i / (n - 1) + rng.uniform(-.1, .1), -1.0 + 2.0 * j / (rows - 1), .15))
            for k in range(5):
                a, b = TAU * k / 5 + i, len(verts)
                side = polar(a + math.pi / 2, .08 * 9 / n)
                verts += [c - side * .4, c + polar(a, .2, .26) - side, c + polar(a, .4, .2), c + polar(a, .2, .26) + side]
                faces.append((b, b + 1, b + 2, b + 3))
            if (i + j) % 2 == 0 and F["tour"] > .15:
                b = len(petals)
                petals += [c + Vector((0, 0, .42))] + [c + polar(TAU * q / 5, .12, .45) for q in range(5)]
                caps += [(b, b + 1 + q, b + 1 + (q + 1) % 5) for q in range(5)]
        mesh(f"jardin_feuilles_{j}", verts, faces, m["feuille"], False)
        if caps:
            mesh(f"jardin_fleurs_{j}", petals, caps, m["fleur_rose" if j % 2 else "fleur"], False)


def lamp(m, rng):
    """Lampe du sanctuaire : une borne ivoire, une coupe d'eau, une goutte de lumière au-dessus."""
    loft("lampe_borne", [(Vector((0, 0, z)), r, r) for z, r in ((-.3, .2), (.9, .15))], m["ivoire"], 4, 14)
    lathe("lampe_bague", [(.17, .55), (.19, .6), (.17, .65)], m["indigo"], 14)
    lathe("lampe_coupe", [(.08, .88), (.26, 1.02), (.28, 1.1), (.22, 1.06), (0, 1.04)], m["laiton"], 18)
    vent.crystal("lampe_flamme", Vector((0, 0, 1.36)), .1, .34, m["ambre"])


def broken_bridge(m, rng):
    """Pont emporté : deux mâts, six planches encore pendues, les cordes dans le vide. Il part vers +x."""
    for s in (-1, 1):
        _limb(f"casse_mat_{s}", [(0, s * 1.3, -1.0), (.05, s * 1.3, 1.7)], .16, .12, m["bois"], 10)
        tube(f"casse_corde_{s}", [[Vector((0, s * 1.3, 1.4)), Vector((1.6, s * 1.25, .7)), Vector((3.0, s * 1.1, -.6)), Vector((3.4, s * 1.0, -2.6))]], .05, m["corde"], res=1)
    for i in range(6):
        x = .35 + .5 * i
        box(f"casse_planche_{i}", (x, rng.uniform(-.08, .08), -.05 - .045 * i * i), (.4, 2.1 if i % 3 else 1.5, .07), m["bois"], (rng.uniform(-.1, .1), .1 * i, rng.uniform(-.08, .08)))


def cave(m, rng):
    """Bouche de la grotte de la gorge : un porche de roche moussue, sept mètres."""
    n = 11 if F["tour"] > .15 else 7
    for i in range(n):
        a = math.pi * i / (n - 1)
        c = Vector((-3.0 * math.cos(a), rng.uniform(-.3, .3), 4.4 * math.sin(a) ** .8))
        _lump(f"grotte_bloc_{i}", tuple(c), (1.25, 1.5, 1.2), m["pierre"], i * 2.9, .35, rings=(10, 7))
        if i % 2:
            _lump(f"grotte_mousse_{i}", tuple(c + Vector((0, -.5, .75))), (.9, .9, .4), m["mousse"], i * 1.7, .5, rings=(8, 5))
    arc = [Vector((-2.5 * math.cos(math.pi * k / 10), .7, 4.0 * math.sin(math.pi * k / 10) ** .8)) for k in range(11)]
    mesh("grotte_noir", arc, [tuple(range(11))[::-1]], m["noir"], False)
    for i in range(5):
        x = -1.9 + .95 * i
        tube(f"grotte_liane_{i}", [[Vector((x, -.9, 4.3 - .3 * abs(x))), Vector((x + .1, -1.0, 3.2 - .3 * (i % 3))), Vector((x, -.95, 2.4 - .5 * (i % 2)))]], .04, m["mousse"], res=1)


def stilt_hut(m, rng, r=2.2):
    """Case de Kossa : tambour de terre sur pilotis, chaume étagé, une échelle et sa galerie."""
    n = 8
    for i in range(n):
        a = TAU * (i + .5) / n
        _limb(f"kossa_pilotis_{i}", [polar(a, r + .55, -2.4), polar(a, r + .5, .0), polar(a, r + .5, .9)], .13, .11, m["bois"], 8)
    lathe("kossa_plancher", [(0, .82), (r + .95, .82), (r + 1.0, .92), (r + .95, 1.0), (0, 1.0)], m["bois"], 32)
    lathe("kossa_mur", [(r, 1.0), (r - .03, 2.0), (r - .14, 3.0)], m["terre"], 36)
    tiered("kossa_chaume", m, r + 1.0, 2.8, 3.0, 4)
    import bpy
    before = set(o.name for o in bpy.context.scene.objects)
    round_door("kossa_porte", m, -r - .06, .5, 1.6, "bois")
    for ob in [o for o in bpy.context.scene.objects if o.name not in before]:
        ob.location.z += 1.0
    if F["tour"] > .15:
        for i in range(12):
            a = TAU * (i + .5) / 12
            if abs(math.sin(a) + 1) < .1:
                continue
            tube(f"kossa_garde_{i}", [[polar(a, r + .9, 1.0), polar(a, r + .9, 1.65)]], .04, m["bois"], res=1)
    tube("kossa_echelle", [[Vector((x, -r - 1.7, -.9)), Vector((x, -r - .85, 1.05))] for x in (-.35, .35)] + [[Vector((-.35, -r - 1.7 + .85 * k, -.9 + 1.95 * k)), Vector((.35, -r - 1.7 + .85 * k, -.9 + 1.95 * k))] for k in (.2, .4, .6, .8)], .05, m["bois"], res=1)


def council_tree(m, rng):
    """Arbre de Kossa : un géant sans feuilles, moussu, ses bancs en cercle."""
    _limb("arbre_tronc", [(0, 0, -.8), (.15, 0, 1.4), (-.1, .1, 3.2), (.1, 0, 5.0)], 1.25, .75, m["bois_mort"], 22)
    for i in range(8):
        a = TAU * i / 8
        _limb(f"arbre_racine_{i}", [polar(a, .7, 1.0), polar(a + .1, 1.7, .25), polar(a + .25, 3.0, -.25)], .4, .14, m["bois_mort"], 10)
    for i in range(7):
        a = TAU * i / 7 + .4
        mid, end = polar(a, 2.2, 6.2 + .5 * (i % 3)), polar(a + .3, 4.2, 7.6 + .9 * (i % 2))
        _limb(f"arbre_branche_{i}", [(0, 0, 4.4 + .1 * i), mid, end], .42, .12, m["bois_mort"], 12)
        for j, turn in enumerate((-.5, .55)):
            _limb(f"arbre_rameau_{i}_{j}", [mid.lerp(end, .4 + .3 * j), polar(a + turn, 3.9 + .6 * j, 7.2 + 1.2 * j), polar(a + turn * 1.5, 4.9, 8.0 + 1.3 * j)], .13, .03, m["bois_mort"], 8)
        _lump(f"arbre_mousse_{i}", tuple(mid + Vector((0, 0, .3))), (.6, .6, .2), m["mousse"], i * 3.1, .5, rings=(8, 4))
    for i in range(6):
        a = TAU * i / 6 + .5
        c, s = math.cos(a), math.sin(a)
        box(f"arbre_banc_{i}", tuple(polar(a, 4.3, .42)), (1.8, .45, .1), m["bois"], (0, 0, a + math.pi / 2))
        for d in (-.7, .7):
            box(f"arbre_pied_{i}_{d}", (4.3 * c - d * s, 4.3 * s + d * c, .18), (.12, .4, .45), m["bois"], (0, 0, a + math.pi / 2))


def wicker(m, rng, long=6.0):
    """Claie de la digue : pieux et osier tressé, six mètres."""
    n = 9 if F["tour"] > .15 else 5
    for i in range(n):
        x = -long / 2 + long * i / (n - 1)
        _limb(f"claie_pieu_{i}", [(x, 0, -1.0), (x + .04, rng.uniform(-.04, .04), .95 + rng.uniform(0, .25))], .07, .05, m["bois"], 6)
    rows = 6 if F["plein"] else 4 if F["tour"] > .15 else 2
    tube("claie_osier", [[Vector((-long / 2 + long * k / (2 * n - 2), .08 * math.sin(math.pi * k / 2 + math.pi * (j % 2) + .78), .1 + .75 * j / rows)) for k in range(2 * n - 1)] for j in range(rows)], .06 if F["plein"] else .08, m["osier"], res=1)


def marsh_tree(m, rng):
    """Arbre du marais : tordu, des barbes de mousse aux branches."""
    _limb("marais_tronc", [(0, 0, -1.0), (.3, .1, 1.0), (-.3, .2, 2.2), (.4, 0, 3.6)], .38, .2, m["bois_mort"], 18)
    for i, (a, up) in enumerate(((.2, 3.0), (1.9, 3.5), (3.3, 3.2), (4.6, 4.2))):
        end = polar(a, 2.0, up + 1.0)
        _limb(f"marais_branche_{i}", [(0, .1, 2.3 + .3 * i), polar(a, 1.1, up), end], .17, .05, m["bois_mort"], 10)
        _lump(f"marais_houppe_{i}", tuple(end), (.95, .95, .38), m["mousse"], i * 2.3, .6, rings=(9, 5))
        n = 6 if F["tour"] > .15 else 3
        verts, faces = [], []
        for k in range(n):
            p, long, b = end + polar(TAU * k / n, .6, -.1), rng.uniform(.7, 1.5), len(verts)
            side = polar(TAU * k / n + 1.57, .12)
            verts += [p - side, p + side, p + Vector((0, 0, -long))]
            faces.append((b, b + 1, b + 2))
        mesh(f"marais_barbe_{i}", verts, faces, m["mousse"], False)


def causeway(m, rng, long=8.0):
    """Passerelle de Kossa : planches sur pieux. Dessus à z = 0."""
    n = 16 if F["plein"] else 9 if F["tour"] > .15 else 4
    for i in range(n):
        box(f"passerelle_planche_{i}", (-long / 2 + long * (i + .5) / n, 0, -.05 + rng.uniform(-.012, .012)), (long / n * .88, 2.3 + rng.uniform(-.12, .12), .08), m["bois"])
    for x in (-long * .36, long * .36):
        for s in (-1, 1):
            _limb(f"passerelle_pieu_{x}_{s}", [(x, s * 1.12, -2.4), (x, s * 1.15, .55)], .1, .08, m["bois"], 7)


def swarm(m, rng):
    """Buisson fleuri des jardins."""
    for i in range(3):
        a = TAU * i / 3
        _lump(f"buisson_{i}", tuple(polar(a, .4, .35)), (.62, .58, .5), m["feuille"], i * 3.7, .6, rings=(10, 6))
    verts, faces = [], []
    for k in range(16 if F["plein"] else 8):
        a, up, b = k * 2.4, .15 + .8 * (k % 5) / 5, len(verts)
        c = polar(a, .98 * math.cos(up), .35 + .62 * math.sin(up))
        verts += [c + polar(a, .05)] + [c + polar(a + 1.57, .11 * math.cos(TAU * q / 4), .11 * math.sin(TAU * q / 4)) for q in range(4)]
        faces += [(b, b + 1 + q, b + 1 + (q + 1) % 4) for q in range(4)]
    mesh("buisson_fleurs", verts, faces, m["fleur_rose"], False)


def landslide(m, rng):
    """Éboulement du sentier d'en bas : blocs et tronc, douze mètres. Il cède avec les années."""
    for i in range(9 if F["tour"] > .15 else 6):
        x = -5.2 + 10.4 * i / (8 if F["tour"] > .15 else 5)
        big = 1.5 + .7 * math.cos(x * .35) + rng.uniform(-.2, .3)
        _lump(f"eboulis_{i}", (x, rng.uniform(-.7, .7), .5 * big - .3), (big, big * .9, big * .95), m["pierre"], i * 3.3, .4, rings=(10, 7))
    for i in range(3):
        _lump(f"eboulis_mousse_{i}", (-3 + 3 * i, -.3, 2.0 + .4 * (i % 2)), (1.2, .9, .4), m["mousse"], i * 2.1, .5, rings=(8, 4))
    _limb("eboulis_tronc", [(-4.6, -1.4, .7), (-.4, -1.7, 1.9), (3.8, -1.2, 3.0)], .42, .26, m["bois_mort"], 12)
