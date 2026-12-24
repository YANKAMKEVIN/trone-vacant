"""Pièces des Hautes Terres (chapitre 10), science de la pierre : elle tient sans mortier, elle sonne, elle porte la lumière au loin.

Pierre sèche posée en assises et en chevrons, ardoises qui flottent quand on les accorde, laine teinte, feux-signaux à miroirs."""
import math

from mathutils import Vector, noise

import vent
from brousse import _lump
from lieux_vent import box, loft
from nature_savanes import _limb
from pieces import F, TAU, glow, lathe, mesh, painted, polar, tube


def colors(m):
    m.update({
        "terre": painted("terre", "4e5258", "8f9296", .95, 1.8, .6, 16),
        "argile": painted("argile", "454a52", "7c8188", .95, 2.0, .6, 16),
        "pierre": painted("pierre", "474d55", "959a9c", .95, 2.4, .8, 14),
        "pierre_claire": painted("pierre_claire", "7c7d78", "c4c0b2", .95, 2.4, .7, 14),
        "ardoise": painted("ardoise", "3a4048", "717a83", .7, 2.6, .5, 20),
        "lichen": painted("lichen", "6f6a3c", "a79c5c", 1.0, 6, .5, 40),
        "tourbe": painted("tourbe", "44452a", "7f8050", 1.0, 2.2, .8, 22),
        "laine": painted("laine", "b8ab98", "f2eadb", 1.0, 5, .6, 50),
        "laine_rouge": painted("laine_rouge", "6e1f1c", "b5423a", .95, 5, .5, 60),
        "laine_ocre": painted("laine_ocre", "9c6a22", "dba544", .95, 5, .5, 60),
        "laine_bleue": painted("laine_bleue", "22305a", "4a62a0", .95, 5, .5, 60),
        "bois": painted("bois", "33271f", "6e5a48", .85, 3, .5, 20, stretch=(1, 1, .12)),
        "laiton": painted("laiton", "8a6430", "d8ae62", .4, 5, .12, 60, metal=.9),
        "miroir": painted("miroir", "8c9aa8", "dfe8ee", .15, 2, .05, 60, metal=1.0),
        "neige": painted("neige", "c2d0de", "ffffff", .8, 2, .4, 30),
        "senecon": painted("senecon", "4d6a3c", "9cb45c", .8, 3, .3, 30),
        "senecon_sec": painted("senecon_sec", "4a3a2a", "8a7050", 1.0, 5, .8, 40),
        "lobelie": painted("lobelie", "5a5a86", "a8a4d0", .85, 5, .4, 40),
        "bruyere": painted("bruyere", "3c4430", "7d7f56", .95, 3, .6, 40),
        "peau": painted("peau", "1e1a18", "3a322c", .9, 4, .3, 40),
        "ambre": glow("ambre", "ffa040", 1.8),
        "phare": glow("phare", "38e0d0", 3.0),
    })
    return m


def course(name, spot, long, rows, mat, m, rng, high=.34, brick=.75, deep=.32, chevron=()):
    """Assises de pierres sèches sur une surface : spot(u, v, dehors) → point, u et v en mètres. chevron : rangs posés en épi."""
    verts, faces = [], []
    if F["tour"] < .15:
        rows, high, brick = max(1, rows // 3), high * 3, brick * 3.4
    elif not F["plein"]:
        rows, high, brick = max(1, round(rows / 1.7)), high * rows / max(1, round(rows / 1.7)), brick * 1.7
    for r in range(rows):
        slant = r / rows in chevron or any(abs(r / rows - c) < .5 / rows for c in chevron)
        u, n = -rng.uniform(0, brick) * .5, 0
        while u < long:
            w = brick * (rng.uniform(.65, 1.35) if not slant else .5)
            a, b = max(0, u), min(long, u + w)
            if b - a > .08:
                z0, z1 = r * high, (r + 1) * high
                gap, out, lean = .02, deep + rng.uniform(-.05, .07), (high * .55 if n % 2 else -high * .55) if slant else 0
                k = len(verts)
                quad = [(a + gap, z0 + gap), (b - gap, z0 + gap), (b - gap + lean * .5, z1 - gap), (a + gap + lean * .5, z1 - gap)]
                verts += [spot(p, q, 0) for p, q in quad] + [spot((p - (a + b) / 2) * .86 + (a + b) / 2, (q - (z0 + z1) / 2) * .82 + (z0 + z1) / 2, out) for p, q in quad]
                faces += [(k + 4, k + 5, k + 6, k + 7)] + [(k + i, k + (i + 1) % 4, k + 4 + (i + 1) % 4, k + 4 + i) for i in range(4)]
            u, n = u + w, n + 1
    return mesh(name, verts, faces, m[mat], False)


def drum(prefix, m, rng, radius, tall, mat="pierre", chevron=(), high=.36):
    """Mur rond en pierre sèche : radius(z)."""
    line = [(radius(tall * k / 8) - .02, tall * k / 8 - (.4 if k == 0 else 0)) for k in range(9)]
    lathe(prefix + "_noyau", line, m["ardoise"], 44)
    r0 = radius(0)
    course(prefix + "_assises", lambda u, v, out: polar(u / r0, radius(min(v, tall)) + out * .34, v), TAU * r0, max(1, round(tall / high)), mat, m, rng, high, chevron=chevron)


def _hang(name, at, wide, tall, m, colors_, turn=0.0):
    """Tenture de laine à bandes, accrochée à une barre."""
    c, s = math.cos(turn), math.sin(turn)
    spot = lambda x, z: Vector(at) + Vector((x * c, x * s, z)) + Vector((s, -c, 0)) * (.05 * math.sin(x * 5 + z * 3))
    n = len(colors_)
    for i, mat in enumerate(colors_):
        z0, z1 = -tall * i / n, -tall * (i + 1) / n
        cols = 6 if F["plein"] else 2
        verts = [spot(-wide / 2 + wide * k / cols, z) for z in (z0, z1) for k in range(cols + 1)]
        mesh(f"{name}_bande_{i}", verts, [(k, k + 1, k + cols + 2, k + cols + 1) for k in range(cols)], m[mat], False)
    tube(name + "_barre", [[spot(-wide / 2 - .15, .03), spot(wide / 2 + .15, .03)]], .05, m["bois"])


def hut(m, rng, r=2.6, tall=2.2):
    """Case de pierre : tambour en assises, coupole d'ardoises en encorbellement, tourbe et lichen, tenture de laine à la porte."""
    drum("case", m, rng, lambda z: r - .12 * z, tall, chevron=(.75,))
    rows = 7 if F["plein"] else 5 if F["tour"] > .15 else 3
    for k in range(rows):
        t0, t1 = k / rows, (k + 1) / rows
        r0, z0, z1 = (r + .45) * math.cos(t0 * 1.35) ** .9, tall - .15 + 2.1 * math.sin(t0 * 1.45), tall - .15 + 2.1 * math.sin(t1 * 1.45)
        n = max(6, round(16 * (1 - t0 * .72) * (1 if F["plein"] else .7)))
        verts, faces = [], []
        for i in range(n):  # chaque ardoise déborde de celle du dessous
            a, h, b, long = TAU * (i + .5 * (k % 2)) / n, TAU / n * .54, len(verts), rng.uniform(.96, 1.08)
            r1 = max(.1, (r + .45) * math.cos(min(1, t1 + .06) * 1.35) ** .9)
            verts += [polar(a - h, r0 * long, z0 + rng.uniform(-.02, .04)), polar(a + h, r0 * long, z0 + rng.uniform(-.02, .04)), polar(a + h * .9, r1, z1 + .08), polar(a - h * .9, r1, z1 + .08), polar(a - h, r0 * long, z0 - .13), polar(a + h, r0 * long, z0 - .13)]
            faces += [(b, b + 1, b + 2, b + 3), (b + 4, b + 5, b + 1, b)]
        mesh(f"case_ardoises_{k}", verts, faces, m["ardoise" if k % 3 else "tourbe"], False)
    top = tall - .15 + 2.1
    lathe("case_oeil", [(.42, top - .1), (.5, top + .1), (.3, top + .16), (.26, top)], m["pierre_claire"], 20)
    lathe("case_fumee", [(0, top + .05), (.27, top + .05)], m["ambre"], 14)
    for s in (-1, 1):
        box(f"case_jambage_{s}", (s * .68, -r - .06, .85), (.3, .5, 1.9), m["pierre_claire"])
    box("case_linteau", (0, -r - .06, 1.92), (1.9, .56, .3), m["pierre_claire"])
    mesh("case_fond", [Vector((-.55, -r - .1, 0)), Vector((.55, -r - .1, 0)), Vector((.55, -r - .1, 1.78)), Vector((-.55, -r - .1, 1.78))], [(0, 1, 2, 3)], m["foyer"], False)
    _hang("case_tenture", (.32, -r - .3, 1.8), .62, 1.55, m, ("laine_rouge", "laine", "laine_bleue", "laine_ocre"))
    vent.crystal("case_glyphe", Vector((0, -r - .4, 1.95)), .08, .3, m["cristal"])


def tower_house(m, rng):
    """Grande maison du clan : deux tambours étagés, galerie de bois, tentures, coupole."""
    drum("maison", m, rng, lambda z: 3.7 - .1 * z, 3.6, chevron=(.35, .85))
    lathe("maison_corniche", [(3.4, 3.5), (4.0, 3.62), (4.0, 3.82), (2.8, 3.86)], m["ardoise"], 40)
    drum_top = 3.8
    lathe("maison_haut", [(2.7, drum_top), (2.55, drum_top + 2.2)], m["pierre_claire"], 32)
    course("maison_haut_assises", lambda u, v, out: polar(u / 2.7, 2.68 - .06 * v + out * .3, drum_top + v), TAU * 2.7, 6, "pierre_claire", m, rng, .36, chevron=(.5,))
    for i in range(10 if F["plein"] else 6):
        a = TAU * i / (10 if F["plein"] else 6)
        tube(f"maison_poteau_{i}", [[polar(a, 3.75, 3.8), polar(a, 3.75, 5.5)]], .07, m["bois"])
    vent.ring("maison_rampe", 3.75, .05, m["bois"], 40).location = (0, 0, 4.7)
    lathe("maison_toit", [(4.2, 5.45), (3.2, 6.3), (1.9, 7.2), (.6, 7.8), (.1, 7.95)], m["ardoise"], 40)
    lathe("maison_tourbe", [(3.0, 6.5), (1.9, 7.28), (.7, 7.84)], m["tourbe"], 32)
    for k, a in enumerate((-1.9, -1.25)):
        _hang(f"maison_tenture_{k}", tuple(polar(a, 3.86, 3.4)), .9, 2.4, m, ("laine_bleue", "laine", "laine_rouge", "laine", "laine_ocre"), a + math.pi / 2)
    for s in (-1, 1):
        box(f"maison_jambage_{s}", (s * .8, -3.72, 1.0), (.36, .6, 2.3), m["pierre_claire"])
    box("maison_linteau", (0, -3.72, 2.3), (2.3, .66, .36), m["pierre_claire"])
    mesh("maison_porte", [Vector((-.64, -3.75, 0)), Vector((.64, -3.75, 0)), Vector((.64, -3.75, 2.15)), Vector((-.64, -3.75, 2.15))], [(0, 1, 2, 3)], m["foyer"], False)
    vent.crystal("maison_eclair", Vector((0, 0, 8.6)), .2, .9, m["cristal"])


def cone_tower(m, rng):
    """Tour conique du clan, 11 m : pleine, sans porte, un collier de chevrons ; personne ne sait qui l'a montée."""
    shape = lambda z: 2.7 * (1 - (z / 13.5) ** 1.5)
    drum("cone", m, rng, shape, 10.2, "pierre_claire", (.86, .9), .4)
    for i in range(3):
        hub = vent.empty(f"cone_anneau_{i}", (0, 0, 10.9 + i * .55), (.08 * i, .06, 0))
        n = 7 - i
        for k in range(n):  # ardoises accordées, elles tournent sans toucher
            a, r = TAU * k / n, 1.25 - .28 * i
            box(f"cone_ardoise_{i}_{k}", tuple(polar(a, r)), (.5, .12, .34), m["ardoise"], (0, 0, a + math.pi / 2)).parent = hub
    vent.crystal("cone_coeur", Vector((0, 0, 11.6)), .22, 1.0, m["cristal"])


def great_wall(m, rng, long=10.0, tall=4.2):
    """Pan de la Grande Enceinte, dix mètres, légèrement courbe : assises réglées, frise de chevrons, dalles dressées sur la crête."""
    radius = 34.0
    at = lambda u, y, z: Vector(((radius - y) * math.sin((u - long / 2) / radius), (radius - y) * (1 - math.cos((u - long / 2) / radius)) + y, z))
    thick = lambda z: 1.05 - .09 * z
    verts, faces, n = [], [], 6
    for i in range(n + 1):
        u = long * i / n
        verts += [at(u, -thick(0), -1.6), at(u, -thick(tall), tall), at(u, thick(tall), tall), at(u, thick(0), -1.6)]
    for i in range(n):
        faces += [(4 * i + k, 4 * i + 4 + k, 4 * i + 5 + k, 4 * i + 1 + k) for k in range(3)]
    faces += [(0, 1, 2, 3), (4 * n + 3, 4 * n + 2, 4 * n + 1, 4 * n)]
    mesh("mur_noyau", verts, faces, m["ardoise"], False)
    rows = round(tall / .36)
    for side in (-1, 1):
        course(f"mur_assises_{side}", lambda u, v, out, s=side: at(u if s < 0 else long - u, s * (thick(v) + out * .3), v), long, rows, "pierre", m, rng, tall / rows, chevron=(.72, .8))
    for i in range(4):
        u = long * (i + .5) / 4
        p = at(u, 0, tall - .1)
        loft(f"mur_dalle_{i}", [(p, .28, .12), (p + Vector((.04, 0, .9)), .22, .1), (p + Vector((.06, 0, 1.25)), .1, .07)], m["ardoise"], 4, 12)


def gate(m, rng):
    """Porte de la Grande Enceinte : deux bouts de mur arrondis, un linteau qui flotte au-dessus, tenu par le son."""
    for s in (-1, 1):
        shape = lambda z: 1.35 - .08 * z
        before = drum(f"porte_{s}", m, rng, shape, 4.4, chevron=(.72,))
        del before
        import bpy
        for ob in [o for o in bpy.context.scene.objects if o.name.startswith(f"porte_{s}_")]:
            ob.location.x += s * 3.1
        lathe(f"porte_chapeau_{s}", [(1.25, 4.35), (1.3, 4.6), (.5, 4.9), (0, 4.95)], m["ardoise"], 24).location = (s * 3.1, 0, 0)
        vent.ring(f"porte_champ_{s}", .7, .04, m["veine"], 32).location = (s * 3.1, 0, 5.05)
    for i, (x, z, w) in enumerate(((0, 5.75, 6.6), (-1.6, 6.35, 2.4), (1.7, 6.3, 2.2), (0, 6.75, 2.0))):
        box(f"flotte_linteau_{i}", (x, 0, z), (w, .9 - .1 * i, .42), m["pierre_claire" if i % 2 else "ardoise"], (0, .015 * (-1) ** i, 0))
    for i in range(5):
        vent.crystal(f"flotte_glyphe_{i}", Vector((-2.2 + 1.1 * i, -.47, 5.75)), .07, .26, m["cristal"])


def fold(m, rng, long=8.0):
    """Muret d'enclos, huit mètres, un mètre vingt."""
    box("enclos_noyau", (0, 0, .3), (long, .42, 1.5), m["ardoise"])
    for s in (-1, 1):
        course(f"enclos_assises_{s}", lambda u, v, out, s=s: Vector(((u - long / 2) * -s, s * (.2 + out * .4), v)), long, 4, "pierre", m, rng, .28, .6)
    for i in range(round(long / .5) if F["plein"] else 8):
        x = -long / 2 + long * (i + .5) / (round(long / .5) if F["plein"] else 8)
        box(f"enclos_couronne_{i}", (x, 0, 1.2), (.16 if F["plein"] else .3, .5, rng.uniform(.28, .42)), m["pierre_claire"], (0, rng.uniform(-.25, .25), 0))


def barn(m, rng):
    """Bergerie : longue, basse, le toit de tourbe descend jusqu'aux murs."""
    long, wide = 8.4, 4.0
    loft("bergerie_noyau", [(Vector((0, 0, z)), long / 2 - .1, wide / 2 - .1) for z in (-.5, 1.5)], m["ardoise"], 8, 32)
    course("bergerie_face", lambda u, v, out: Vector((u - long / 2, -wide / 2 - out * .3, v)), long, 4, "pierre", m, rng, .38)
    course("bergerie_dos", lambda u, v, out: Vector((long / 2 - u, wide / 2 + out * .3, v)), long, 4, "pierre", m, rng, .38)
    for s in (-1, 1):
        course(f"bergerie_flanc_{s}", lambda u, v, out, s=s: Vector((s * (long / 2 + out * .3), (u - wide / 2) * s, v)), wide, 4, "pierre", m, rng, .38)
    n = 14 if F["plein"] else 6
    verts, faces = [], []
    for i in range(n + 1):
        x = -long / 2 - .4 + (long + .8) * i / n
        sag = .12 * math.sin(math.pi * i / n) - .05 * noise.noise(Vector((x, 0, 0)))
        verts += [Vector((x, -wide / 2 - .55, 1.35)), Vector((x, -wide / 4, 2.35 - sag)), Vector((x, 0, 2.85 - sag)), Vector((x, wide / 4, 2.35 - sag)), Vector((x, wide / 2 + .55, 1.35))]
    faces = [(5 * i + k, 5 * i + k + 1, 5 * i + k + 6, 5 * i + k + 5) for i in range(n) for k in range(4)] + [(0, 5 * 0 + 4, 3, 2, 1), (5 * n, 5 * n + 1, 5 * n + 2, 5 * n + 3, 5 * n + 4)]
    mesh("bergerie_toit", verts, faces, m["tourbe"])
    for x in (-2.4, 0, 2.4):
        mesh(f"bergerie_porte_{x}", [Vector((x - .5, -wide / 2 - .16, 0)), Vector((x + .5, -wide / 2 - .16, 0)), Vector((x + .5, -wide / 2 - .16, 1.15)), Vector((x - .5, -wide / 2 - .16, 1.15))], [(0, 1, 2, 3)], m["foyer" if x == 0 else "noir"], False)


def loom(m, rng):
    """Métier et séchoir à laine : écheveaux teints pendus à la barre."""
    for x in (-1.9, 1.9):
        for s in (-1, 1):
            tube(f"metier_pied_{x}_{s}", [[Vector((x, s * .7, -.1)), Vector((x, 0, 2.3))]], .06, m["bois"])
    tube("metier_barre", [[Vector((-2.3, 0, 2.25)), Vector((2.3, 0, 2.25))]], .06, m["bois"])
    for i, mat in enumerate(("laine", "laine_rouge", "laine", "laine_ocre", "laine_bleue", "laine", "laine_rouge", "laine_ocre")):
        x = -1.7 + i * .48
        lathe(f"metier_echeveau_{i}", [(.05, 2.24), (.13, 2.0), (.16, 1.5), (.12, 1.05), (.03, .95)], m[mat], 14).location = (x, 0, 0)
    _lump("metier_tas", (2.0, -1.2, .1), (.6, .5, .4), m["laine"], 2.2, .4, rings=(12, 7))


def wool_mast(m, rng):
    """Mât de laine, 6,5 m : trois bannières longues que le vent couche, un nœud de laine rouge en haut."""
    _limb("mat_fut", [(0, 0, -.5), (.03, 0, 3), (0, 0, 6.6)], .1, .06, m["bois"], 10)
    _lump("mat_pied", (0, 0, 0), (.45, .45, .3), m["pierre"], 3.3, .4, rings=(10, 6))
    for k, (z, long, tones) in enumerate(((6.3, 3.4, ("laine_rouge", "laine", "laine_rouge", "laine")), (5.2, 2.6, ("laine_ocre", "laine_bleue", "laine_ocre")), (4.3, 2.0, ("laine", "laine_bleue", "laine")))):
        a, n = .5 * k - .3, len(tones) * (3 if F["plein"] else 1)
        spot = lambda t, s: polar(a + .25 * t, .06 + long * t, z - 1.1 * t * t - (.34 - .16 * t) * s + .1 * math.sin(t * 9))
        for i in range(n):
            t0, t1 = i / n, (i + 1) / n
            mesh(f"mat_banniere_{k}_{i}", [spot(t0, 0), spot(t1, 0), spot(t1, 1), spot(t0, 1)], [(0, 1, 2, 3)], m[tones[i * len(tones) // n]], False)
    _lump("mat_noeud", (0, 0, 6.6), (.16, .16, .16), m["laine_rouge"], 7.1, .3, rings=(8, 6))
