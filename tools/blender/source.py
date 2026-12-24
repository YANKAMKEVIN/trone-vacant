"""Pièces du sanctuaire de la Source (chapitres 3 et 4), science de l'eau qui soigne : elle monte en gouttes, elle éclaire les glyphes, elle se souvient.

D'après les images cibles `CH3_*` et `CH4_*` : cases ivoire à chaumes étagés, soubassement indigo, pierre moussue, canaux, frangipaniers ; à Kossa, terre et pilotis."""
import math

from mathutils import Vector, noise

import vent
from ardoise import course
from brousse import _lump
from lieux_vent import box, loft
from nature_savanes import _limb
from pieces import F, TAU, glass, glow, lathe, mesh, painted, polar, tube


def colors(m):
    m.update({
        "ivoire": painted("ivoire", "b8aa8c", "f4ecd8", .92, 1.6, .35, 30),
        "indigo": painted("indigo", "18284e", "3a5a96", .85, 2.4, .3, 40),
        "terre": painted("terre", "74492c", "b88454", .95, 1.7, .5, 28),
        "pierre": painted("pierre", "6a6c60", "b4b2a0", .95, 2.2, .7, 14),
        "dalle": painted("dalle", "8c8870", "cfc8b0", .95, 2.2, .6, 16),
        "chaume": painted("chaume", "5c4628", "b08c54", 1.0, 5, .9, 46, stretch=(1, 1, .16)),
        "chaume_sombre": painted("chaume_sombre", "443420", "86683e", 1.0, 5, .9, 46, stretch=(1, 1, .16)),
        "mousse": painted("mousse", "3a5224", "88a048", 1.0, 3, .8, 30),
        "bois": painted("bois", "3e2f22", "806448", .85, 3, .5, 20, stretch=(1, 1, .12)),
        "bois_mort": painted("bois_mort", "4a4238", "948674", .95, 3, .9, 16, stretch=(1, 1, .3)),
        "osier": painted("osier", "5a4428", "a88450", .95, 6, .8, 50),
        "paille": painted("paille", "9a7434", "e2bc6c", 1.0, 8, .8, 50, stretch=(.2, .2, 1)),
        "laiton": painted("laiton", "8a6430", "d8ae62", .4, 5, .12, 60, metal=.9),
        "feuille": painted("feuille", "2c5a2c", "78a448", .6, 2, .2, 30),
        "fleur": painted("fleur", "e8d090", "fffaf0", .7, 6, .2),
        "fleur_rose": painted("fleur_rose", "c86a8a", "f6c8d4", .7, 6, .2),
        "goutte": glass("goutte", "a8f0f4", "3cc0d0", 1.0, .5),
        "ambre": glow("ambre", "ffb058", 1.7),
    })
    return m


def tiered(name, m, r, z, tall, tiers=3, mat="chaume"):
    """Chaume étagé : des jupes qui débordent l'une sur l'autre."""
    n = 36 if F["plein"] else 22 if F["tour"] > .15 else 12
    for k in range(tiers):
        t0, t1 = k / tiers, (k + 1) / tiers
        r0, r1 = r * (1 - t0 * .92) * (1.06 if k else 1.0), r * (1 - t1 * .92) * .92
        z0, z1 = z + tall * t0 - .16, z + tall * t1 + .1
        verts = []
        for row, (q, h) in enumerate(((r0, z0), (r0 * 1.02, z0 + .22), ((r0 + r1) / 2 * 1.03, (z0 + z1) / 2 + .06), (r1, z1))):
            verts += [polar(TAU * i / n, q * (1 + .025 * noise.noise(Vector((i * .9, k * 3.1, row)))), h + (.05 * math.sin(i * 2.3 + k) if row == 0 else 0)) for i in range(n)]
        faces = [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for j in range(3) for i in range(n)]
        mesh(f"{name}_{k}", verts, faces + [tuple(range(n))[::-1]], m[mat if k % 2 == 0 else "chaume_sombre"])
    lathe(name + "_pointe", [(r * .1, z + tall - .1), (.12, z + tall + .3), (.02, z + tall + .7)], m["chaume_sombre"], 12)


def round_door(name, m, y, wide=.55, tall=1.85, frame="indigo"):
    pts = [Vector((x, y, z)) for x, z in [(-wide, 0), (-wide, tall * .62)] + [(-wide * math.cos(math.pi * k / 8), tall * .62 + wide * .9 * math.sin(math.pi * k / 8)) for k in range(1, 8)] + [(wide, tall * .62), (wide, 0)]]
    mesh(name + "_ombre", pts, [tuple(range(len(pts)))[::-1]], m["foyer"], False)
    tube(name + "_cadre", [[p + Vector((0, -.03, 0)) for p in pts]], .1, m[frame], res=1)


def hut(m, rng, r=2.4, tall=2.6, roof=3.2):
    """Case des novices : tambour ivoire, frise indigo, chaume à trois étages."""
    lathe("case_socle", [(r + .3, -.6), (r + .28, .25), (r + .06, .32)], m["dalle"], 36)
    lathe("case_frise", [(r + .05, .25), (r + .05, .85), (r, .9)], m["indigo"], 40)
    lathe("case_mur", [(r, .8), (r - .06, tall * .6), (r - .16, tall)], m["ivoire"], 40)
    tiered("case_chaume", m, r + .85, tall - .15, roof)
    round_door("case_porte", m, -r - .1)
    n = 16 if F["plein"] else 8
    for i in range(n):
        a = TAU * (i + .5) / n
        if abs(math.sin(a) + 1) < .12 or F["tour"] < .15:
            continue
        mesh(f"case_losange_{i}", [polar(a, r + .075, .38), polar(a + .06, r + .075, .56), polar(a, r + .075, .74), polar(a - .06, r + .075, .56)], [(0, 1, 2, 3)], m["laiton"], False)
    for a in (.35, math.pi - .35):
        mesh(f"case_fenetre_{a}", [polar(a - .1, r + .02, 1.5), polar(a + .1, r + .02, 1.5), polar(a + .1, r, 2.05), polar(a - .1, r, 2.05)], [(0, 1, 2, 3)], m["foyer"], False)


def hall(m, rng):
    """Maison des soins : une longue nef ivoire aux bouts ronds, un chaume double, des ouvertures ajourées."""
    long, wide = 5.6, 2.7
    loft("soins_socle", [(Vector((0, 0, z)), long + .3, wide + .3) for z in (-.7, .3)], m["dalle"], 3.2, 48)
    loft("soins_frise", [(Vector((0, 0, z)), long + .05, wide + .05) for z in (.25, .95)], m["indigo"], 3.2, 48)
    loft("soins_mur", [(Vector((0, 0, z)), long - .05 * z, wide - .05 * z) for z in (.9, 3.0)], m["ivoire"], 3.2, 48)
    for k, (z, k0, k1, high) in enumerate(((2.75, 1.0, .62, 1.5), (4.0, .72, .12, 1.7))):
        loft(f"soins_chaume_{k}", [(Vector((0, 0, z - .15)), (long + .9) * k0, (wide + .95) * k0), (Vector((0, 0, z + .1)), (long + .92) * k0, (wide + .97) * k0), (Vector((0, 0, z + high)), (long + .4) * k1 + (.9 if k else 0), (wide + .9) * k1)], m["chaume" if k == 0 else "chaume_sombre"], 2.8, 48)
    round_door("soins_porte", m, -wide - .1, .8, 2.3)
    for x in (-3.6, -2.0, 2.0, 3.6):
        mesh(f"soins_claustra_{x}", [Vector((x + dx, -wide - .02, z)) for dx, z in ((-.42, 1.4), (.42, 1.4), (.42, 2.3), (-.42, 2.3))], [(0, 1, 2, 3)], m["foyer"], False)
        if F["tour"] > .15:
            tube(f"soins_treillis_{x}", [[Vector((x - .42 + d, -wide - .05, 1.4)), Vector((x + .42 if d < .42 else x + .42, -wide - .05, 2.3 - max(0, d - .0)))] for d in (0, .28, .56)] + [[Vector((x + .42 - d, -wide - .05, 1.4)), Vector((x - .42, -wide - .05, 2.3 - d))] for d in (0, .28, .56)], .03, m["ivoire"], res=1)


def sacred_basin(m, rng):
    """Bassin de la Source : une vasque sculptée dans un anneau d'eau, les gouttes montent au-dessus et tournent."""
    lathe("bassin_marche", [(4.6, -.6), (4.55, .12), (4.0, .16), (3.95, .3)], m["dalle"], 48)
    lathe("bassin_anneau", [(2.0, .2), (3.95, .2)], m["eau"], 48)
    lathe("bassin_vasque", [(2.15, .1), (2.1, .9), (2.3, 1.05), (2.32, 1.25), (1.95, 1.25), (1.9, .95)], m["ivoire"], 48)
    lathe("bassin_eau", [(0, 1.1), (1.92, 1.1)], m["eau"], 40)
    n = 16 if F["plein"] else 10 if F["tour"] > .15 else 0
    for i in range(n):  # volutes de la vasque
        a = TAU * i / n
        tube(f"bassin_volute_{i}", [[polar(a + .12 * math.cos(q) * (1 - q / 9), 2.17, .5 + .26 * math.sin(q) * (1 - q / 9)) for q in [k * .8 for k in range(8)]]], .025, m["laiton"], res=1)
    for ring, (r, z, count) in enumerate(((1.2, 1.9, 7), (.8, 2.7, 5), (.4, 3.4, 3))):
        hub = vent.empty(f"tourne_gouttes_{ring}", (0, 0, z))
        for i in range(count):
            a = TAU * i / count
            lathe(f"bassin_goutte_{ring}_{i}", [(0, -.14), (.08, -.06), (.09, .02), (.04, .14), (0, .24)], m["goutte"], 10).parent = hub
            import bpy
            bpy.context.scene.objects[f"bassin_goutte_{ring}_{i}"].location = polar(a, r)
    vent.crystal("bassin_coeur", Vector((0, 0, 1.6)), .16, .7, m["cristal"])


def glyph_pillar(m, rng, tall=4.6):
    """Pilier du Bassin : ivoire sur socle indigo, la mousse au sommet, trois glyphes d'eau."""
    loft("pilier_socle", [(Vector((0, 0, z)), .72, .72) for z in (-.6, 1.3)], m["indigo"], 6, 24)
    box("pilier_bague", (0, 0, 1.36), (1.6, 1.6, .16), m["laiton"])
    loft("pilier_fut", [(Vector((.03 * z, 0, z)), .6 - .02 * z, .6 - .02 * z) for z in (1.4, tall * .8, tall)], m["ivoire"], 5, 24)
    box("pilier_tete", (.12, 0, tall + .12), (1.35, 1.35, .3), m["ivoire"], (0, .03, 0))
    _lump("pilier_mousse", (.1, .1, tall + .28), (.72, .7, .22), m["mousse"], 4.2, .5, rings=(10, 5))
    for k, z in enumerate((2.0, 2.8, 3.6)):
        ring = [Vector((.2 * math.cos(TAU * i / 10) + .03 * z, -.62 + .02 * z, z + .24 * math.sin(TAU * i / 10))) for i in range(9 - k)]
        tube(f"pilier_glyphe_{k}", [ring, [ring[0] + Vector((.0, 0, -.2)), ring[0] + Vector((0, 0, .2))]], .03, m["veine"], res=1)


def glyph_stone(m, rng):
    """Pierre à glyphes, 1,9 m, ronde et moussue."""
    loft("borne", [(Vector((0, .05 * z, z)), hx, hy) for z, hx, hy in ((-.5, .72, .5), (.6, .74, .5), (1.5, .55, .4), (1.9, .2, .2))], m["ivoire"], 2.6, 22)
    loft("borne_pied", [(Vector((0, 0, z)), hx, hy) for z, hx, hy in ((-.5, .78, .56), (.45, .78, .55), (.55, .74, .52))], m["indigo"], 2.6, 22)
    tube("borne_glyphe", [[Vector((.26 * math.cos(q) * (1 - q / 14), -.5 - .02 * q * 0 + .03, 1.05 + .26 * math.sin(q) * (1 - q / 14))) for q in [k * .7 for k in range(12)]]], .03, m["veine"], res=1)
    _lump("borne_mousse", (.2, .2, 1.65), (.4, .34, .18), m["mousse"], 8.3, .5, rings=(8, 5))


def altar(m, rng):
    """Autel des pèlerins : pierre moussue, nappe, calebasses, une veilleuse."""
    loft("autel_table", [(Vector((0, 0, z)), .85, .55) for z in (-.4, .8)], m["dalle"], 7, 24)
    box("autel_dalle", (0, 0, .88), (2.0, 1.35, .18), m["pierre"])
    mesh("autel_nappe", [Vector((x, y, z)) for x in (-.4, .4) for y, z in ((.5, .99), (-.69, .99), (-.71, .45))], [(0, 1, 4, 3), (1, 2, 5, 4)], m["indigo"], False)
    loft("autel_stele", [(Vector((0, .45, z)), hx, .2) for z, hx in ((.9, .45), (1.7, .4), (2.1, .16))], m["pierre"], 3.5, 18)
    for i, (x, y, r) in enumerate(((-.62, -.1, .17), (.6, .1, .2), (.42, -.35, .13))):
        lathe(f"autel_calebasse_{i}", [(.02, .96), (r, 1.05), (r * .95, 1.05 + r), (r * .4, 1.05 + r * 1.7), (r * .45, 1.05 + r * 2.3)], m["terre" if i % 2 else "paille"], 16).location = (x, y, 0)
    vent.crystal("autel_flamme", Vector((-.15, -.3, 1.12)), .06, .24, m["ambre"])
    _lump("autel_mousse", (.5, .3, .02), (.9, .7, .2), m["mousse"], 3.4, .6, rings=(9, 5))


def beehive(m, rng):
    """Ruche de paille sur son banc."""
    box("ruche_banc", (0, 0, .5), (1.2, .7, .1), m["bois"])
    for x in (-.5, .5):
        for y in (-.25, .25):
            tube(f"ruche_pied_{x}_{y}", [[Vector((x, y, -.2)), Vector((x * .95, y, .5))]], .05, m["bois"], res=1)
    rows = 8 if F["plein"] else 5
    prof = []
    for k in range(rows):
        t = k / rows
        r = .44 * math.sqrt(max(.02, 1 - t ** 2.2))
        prof += [(r + .035, .56 + .8 * t + .04), (r - .01, .56 + .8 * (t + 1 / rows))]
    lathe("ruche_corps", [(0, .55), (.44, .55)] + prof + [(0, 1.38)], m["paille"], 22)
    mesh("ruche_trou", [Vector((.09 * math.cos(TAU * i / 8), -.47, .72 + .09 * math.sin(TAU * i / 8))) for i in range(8)], [tuple(range(8))], m["noir"], False)


def frangipani(m, rng):
    """Frangipanier, 4 m : branches grises en candélabre, bouquets de feuilles, fleurs crème."""
    _limb("frangi_tronc", [(0, 0, -.4), (.08, 0, .7), (0, .05, 1.4)], .2, .17, m["bois_mort"], 12)
    tips = []
    for i in range(5):
        a = TAU * i / 5 + .3
        mid, end = polar(a, .8, 2.2), polar(a + .2, 1.45, 3.0 + .3 * (i % 2))
        _limb(f"frangi_branche_{i}", [(0, .05, 1.35), mid, end], .12, .07, m["bois_mort"], 10)
        side = polar(a - .6, 1.2, 2.9)
        _limb(f"frangi_rameau_{i}", [mid, side], .07, .05, m["bois_mort"], 6)
        tips += [end, side]
    tips.append(Vector((0, 0, 3.3)))
    for i, tip in enumerate(tips):
        n = 9 if F["plein"] else 6 if F["tour"] > .15 else 4
        verts, faces = [], []
        for k in range(n):
            a, b = TAU * k / n + i, len(verts)
            side = polar(a + math.pi / 2, .15 * 9 / n)
            verts += [tip, tip + polar(a, .42, .16) - side, tip + polar(a, .85, .02), tip + polar(a, .42, .16) + side]
            faces.append((b, b + 1, b + 2, b + 3))
        mesh(f"frangi_feuilles_{i}", verts, faces, m["feuille"], False)
        if F["tour"] > .15:
            verts, faces = [], []
            for f in range(3):
                c = tip + polar(f * 2.1 + i, .2, .2 + .05 * f)
                b = len(verts)
                verts += [c] + [c + polar(TAU * q / 5 + f, .15, .05) for q in range(5)]
                faces += [(b, b + 1 + q, b + 1 + (q + 1) % 5) for q in range(5)]
            mesh(f"frangi_fleurs_{i}", verts, faces, m["fleur"], False)
