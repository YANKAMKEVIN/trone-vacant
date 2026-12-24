"""Pièces d'Ekondo, la capitale (chapitres 12 à 14) : latérite gravée, chaume, laiton, et la science des rois au-dessus de tout, un anneau qui
flotte sur le palais. D'après l'image cible `DA_CAPITALE` (proposition) et la cour du prologue."""
import math

from mathutils import Vector

import vent
from brousse import _lump
from lieux_vent import box, loft
from monts import thatch
from nature_savanes import _limb
from pieces import F, TAU, glow, lathe, mesh, painted, polar, tube


def colors(m):
    m.update({
        "terre": painted("terre", "7e4a30", "c47e54", .95, 1.7, .4, 30),
        "terre_claire": painted("terre_claire", "9c6440", "dca474", .95, 1.7, .4, 30),
        "ivoire": painted("ivoire", "a89c84", "ece2cc", .92, 1.6, .4, 30),
        "pierre": painted("pierre", "504a4c", "a09690", .95, 2.2, .7, 14),
        "dalle": painted("dalle", "6e5a4c", "b8a088", .95, 2.2, .6, 16),
        "chaume": painted("chaume", "664c26", "c89c54", 1.0, 5, .9, 46, stretch=(1, 1, .16)),
        "chaume_bord": painted("chaume_bord", "4a3418", "94703a", 1.0, 5, .9, 46),
        "bois": painted("bois", "38231a", "7c5236", .85, 3, .5, 20, stretch=(1, 1, .12)),
        "laiton": painted("laiton", "8a6028", "e4b65c", .38, 5, .12, 60, metal=.9),
        "pourpre": painted("pourpre", "3c1c4c", "7a4490", .95, 5, .4, 60),
        "indigo": painted("indigo", "1a2656", "3c549a", .95, 5, .4, 60),
        "or": painted("or", "a87020", "f0b84c", .9, 5, .3, 60),
        "blanc": painted("blanc", "b8b0a0", "f2eadc", .95, 5, .3, 60),
        "feuille": painted("feuille", "234c26", "6c9c3e", .6, 2, .2, 30),
        "fleur": painted("fleur", "b03048", "f07880", .7, 6, .2),
        "ambre": glow("ambre", "ffb058", 1.9),
        "foyer": glow("foyer", "ff9a3c", 1.4),
    })
    return m


def lozenges(name, spot, m, count, wide, high, mat="laiton", rows=1):
    """Frise de losanges : spot(u, v) rend un point du mur (u le long, v en hauteur)."""
    if F["tour"] < .15:
        return
    verts, faces = [], []
    for j in range(rows):
        for i in range(count):
            u, v, b = (i + .5) / count, j, len(verts)
            verts += [spot(u - wide, v), spot(u, v - high), spot(u + wide, v), spot(u, v + high)]
            faces.append((b, b + 1, b + 2, b + 3))
    mesh(name, verts, faces, m[mat], False)


def wall(m, rng, long=16.0):
    """Rempart de latérite, seize mètres, sept de haut : talus, frise gravée en creux, créneaux ronds, une veine sous la couronne."""
    prof = [(-3.0, 1.7), (0.0, 1.55), (6.2, 1.05), (6.25, 1.3), (6.9, 1.3)]
    for s in (-1, 1):
        verts = [Vector((x, s * w, z)) for z, w in prof for x in (-long / 2, long / 2)]
        mesh(f"rempart_face_{s}", verts, [(2 * k, 2 * k + 1, 2 * k + 3, 2 * k + 2)[::-s] for k in range(4)], m["terre"], False)
        lozenges(f"rempart_frise_{s}", lambda u, v, s=s: Vector(((u - .5) * long, s * (1.57 - .0806 * (3.2 + v)), 3.2 + v)), m, 8, .05, .75, "terre_claire")
        tube(f"rempart_veine_{s}", [[Vector((-long / 2, s * 1.33, 6.55)), Vector((0, s * 1.33, 6.55)), Vector((long / 2, s * 1.33, 6.55))]], .06, m["veine"], res=1)
    mesh("rempart_chemin", [Vector((x, y, 6.9)) for x, y in ((-long / 2, -1.3), (long / 2, -1.3), (long / 2, 1.3), (-long / 2, 1.3))], [(0, 1, 2, 3)], m["dalle"], False)
    n = 8 if F["tour"] > .15 else 4
    for i in range(n):
        loft(f"rempart_creneau_{i}", [(Vector((-long / 2 + long * (i + .5) / n, 0, z)), long / n * .3 * k, 1.2 * k) for z, k in ((6.8, 1.0), (7.5, .96), (7.85, .6))], m["terre"], 3, 14)


def tower(m, rng):
    """Tour du rempart, dix mètres : cône tronqué, chambre de guet, chaume, lampes."""
    loft("tour_corps", [(Vector((0, 0, z)), r, r) for z, r in ((-3, 3.1), (0, 2.9), (7.4, 2.2), (7.5, 2.6), (8.1, 2.6))], m["terre"], 4.5, 32)
    lozenges("tour_frise", lambda u, v: Vector(((u - .5) * 3.6, -2.62 + .05 * v, 3.4 + v * 1.9)), m, 3, .13, .8, "terre_claire", 2)
    for a in (45, 135, 225, 315):
        x, y = 1.9 * math.cos(math.radians(a)), 1.9 * math.sin(math.radians(a))
        _limb(f"tour_poteau_{a}", [(x, y, 8.0), (x, y, 10.1)], .16, .14, m["bois"], 8)
    thatch("tour_chaume", m, (0, 0, 9.9), 2.1, 2.1, 2.7)
    box("tour_braise", (0, 0, 8.5), (1.0, 1.0, .7), m["laiton"])
    vent.crystal("tour_feu", Vector((0, 0, 9.3)), .3, .8, m["ambre"])


def gatehouse(m, rng):
    """Grande porte d'Ekondo : deux piles gravées, une arche profonde, deux pavillons de chaume, le soleil de laiton."""
    for s in (-1, 1):
        loft(f"porte_pile_{s}", [(Vector((s * 5.4, 0, z)), hx, hy) for z, hx, hy in ((-3, 2.9, 3.2), (0, 2.8, 3.1), (9.0, 2.2, 2.5), (9.1, 2.6, 2.9), (9.8, 2.6, 2.9))], m["terre"], 6, 32)
        lozenges(f"porte_frise_{s}", lambda u, v, s=s: Vector((s * 5.4 + (u - .5) * 3.4, -2.92 + .066 * (2.4 + v * 2.2), 2.4 + v * 2.2)), m, 2, .2, .95, "terre_claire", 3)
        tube(f"porte_veine_{s}", [[Vector((s * 3.4, -3.0, .2)), Vector((s * 3.3, -2.86, 3.5)), Vector((s * 3.25, -2.7, 5.4))]], .1, m["veine"], res=1)
        thatch(f"porte_chaume_{s}", m, (s * 5.4, 0, 11.6), 2.2, 2.4, 3.0)
        for x in (-1.7, 1.7):
            for y in (-1.8, 1.8):
                _limb(f"porte_poteau_{s}_{x}_{y}", [(s * 5.4 + x, y, 9.7), (s * 5.4 + x, y, 11.8)], .17, .15, m["bois"], 8)
        vent.crystal(f"porte_feu_{s}", Vector((s * 5.4, 0, 10.6)), .3, .8, m["ambre"])
    k = 14
    for name, r0, r1, y0, y1, mat in (("arche", 2.7, 4.4, -2.5, 2.5, "terre"), ("arche_or", 2.62, 2.95, -2.66, -2.4, "laiton")):
        ring = []
        for y in (y0, y1):
            for r in (r0, r1):
                ring.append([Vector((r * math.cos(math.pi * i / k), y, 4.2 + r * math.sin(math.pi * i / k))) for i in range(k + 1)])
        verts = [v for row in ring for v in row]
        n = k + 1
        faces = []
        for i in range(k):
            faces += [(i, i + 1, n + i + 1, n + i)[::-1], (2 * n + i, 2 * n + i + 1, 3 * n + i + 1, 3 * n + i), (i, i + 1, 2 * n + i + 1, 2 * n + i), (n + i, n + i + 1, 3 * n + i + 1, 3 * n + i)[::-1]]
        mesh("porte_" + name, verts, faces, m[mat], False)
    box("porte_linteau", (0, 0, 9.0), (6.4, 4.4, 1.7), m["terre"])
    for r, w in ((1.15, .12), (.7, .09)):
        tube(f"porte_soleil_{r}", [[Vector((r * math.cos(TAU * i / 24), -2.6, 8.9 + r * math.sin(TAU * i / 24))) for i in range(25)]], w, m["laiton"], res=1)
    vent.crystal("porte_coeur", Vector((0, -2.7, 8.9)), .3, .7, m["cristal"])


def house(m, rng, r=2.8, tall=3.0, roof=3.0, mat="terre", loft_=False):
    """Maison ronde d'Ekondo : latérite, frise claire, chaume, porte et fenêtres allumées ; `loft_` : un étage en galerie."""
    lathe("maison_mur", [(r + .22, -1.2), (r + .2, .3), (r, .4), (r - .12, tall)], m[mat], 36)
    lathe("maison_frise", [(r + .02, tall * .72), (r + .03, tall * .86)], m["ivoire" if mat == "terre" else "pourpre"], 36)
    top = tall
    if loft_:
        lathe("maison_balcon", [(r - .2, tall - .05), (r + .85, tall), (r + .85, tall + .16), (0, tall + .16)], m["bois"], 32)
        lathe("maison_etage", [(r - .5, tall), (r - .6, tall + 2.2)], m["ivoire"], 32)
        n = 14 if F["tour"] > .15 else 7
        for i in range(n):
            _limb(f"maison_colonne_{i}", [polar(TAU * i / n, r + .72, tall + .1), polar(TAU * i / n, r + .7, tall + 2.2)], .07, .06, m["bois"], 6)
        tube("maison_lisse", [[polar(TAU * i / 24, r + .72, tall + .85) for i in range(25)]], .05, m["laiton"], res=1)
        top = tall + 2.2
        for a in (-2.2, -.94):
            mesh(f"maison_lueur_{a}", [polar(a - .16, r - .5, tall + .5), polar(a + .16, r - .5, tall + .5), polar(a + .16, r - .54, tall + 1.7), polar(a - .16, r - .54, tall + 1.7)], [(0, 1, 2, 3)], m["foyer"], False)
    thatch("maison_chaume", m, (0, 0, top - .1), r + .1, r + .1, roof)
    lathe("maison_epi", [(.16, top + roof - .1), (.09, top + roof + .5), (.2, top + roof + .7), (0, top + roof + 1.1)], m["laiton"], 12)
    pts = [Vector((x, -r - .24, z)) for x, z in ((-.6, 0), (-.6, 1.5), (-.35, 1.95), (0, 2.1), (.35, 1.95), (.6, 1.5), (.6, 0))]
    mesh("maison_porte", pts, [tuple(range(7))[::-1]], m["foyer"], False)
    tube("maison_cadre", [[p + Vector((0, -.03, 0)) for p in pts]], .1, m["laiton"], res=1)
    for a in (-2.35, -.79):
        mesh(f"maison_fenetre_{a}", [polar(a - .13, r + .03, 1.2), polar(a + .13, r + .03, 1.2), polar(a + .13, r, 1.85), polar(a - .13, r, 1.85)], [(0, 1, 2, 3)], m["foyer"], False)


def long_house(m, rng):
    """Maison à arcades : un rez-de-chaussée à trois voûtes, une terrasse plantée, un pavillon de chaume au-dessus."""
    box("arcade_corps", (0, .4, 1.2), (8.6, 5.0, 4.8), m["terre"])
    box("arcade_corniche", (0, .4, 3.7), (9.1, 5.5, .3), m["ivoire"])
    for x in (-2.7, 0, 2.7):
        arc = [Vector((x + 1.0 * math.cos(math.pi * i / 8), -2.12, 1.7 + 1.0 * math.sin(math.pi * i / 8))) for i in range(9)] + [Vector((x - 1.0, -2.12, 0)), Vector((x + 1.0, -2.12, 0))]
        mesh(f"arcade_ombre_{x}", arc, [tuple(range(11))], m["foyer" if x == 0 else "noir"], False)
        tube(f"arcade_cadre_{x}", [[arc[10]] + arc[:9] + [arc[9]]], .11, m["laiton" if x == 0 else "ivoire"], res=1)
    lozenges("arcade_frise", lambda u, v: Vector(((u - .5) * 8.4, -2.13, 3.2)), m, 12, .03, .2, "ivoire")
    for x in (-3.5, 3.5):
        _lump(f"arcade_buisson_{x}", (x, -1.2, 4.1), (.8, .7, .55), m["feuille"], x, .6, rings=(9, 5))
    lathe("arcade_pavillon", [(2.0, 3.8), (1.95, 5.9)], m["terre_claire"], 28).location = (.6, .8, 0)
    thatch("arcade_chaume", m, (.6, .8, 5.8), 2.1, 2.1, 2.4)


def palace(m, rng):
    """Palais d'Ekondo, façade de quarante-six mètres : socle gravé, galeries, cinq toits de chaume, la porte du soleil."""
    loft("palais_socle", [(Vector((0, 0, z)), hx, hy) for z, hx, hy in ((-3, 23.4, 8.2), (0, 23.2, 8.0), (3.2, 22.6, 7.5), (3.3, 23.0, 7.9), (3.7, 23.0, 7.9))], m["terre"], 9, 56)
    lozenges("palais_frise", lambda u, v: Vector(((u - .5) * 42, -8.0 + .15 * 1.6 / 3.2 - .08, 1.7)), m, 22, .017, .9, "terre_claire")
    blocks = [(-16.5, 5.0, 5.2, 8.6, 4.6), (16.5, 5.0, 5.2, 8.6, 4.6), (-8.4, 4.2, 5.6, 10.6, 5.0), (8.4, 4.2, 5.6, 10.6, 5.0), (0, 5.6, 6.2, 13.4, 6.8)]
    for i, (x, hx, hy, z, roof) in enumerate(blocks):
        box(f"palais_corps_{i}", (x, .6, (3.6 + z) / 2), (hx * 2 - 1.2, hy * 2 - 1.2, z - 3.6), m["terre" if i % 2 else "terre_claire"])
        thatch(f"palais_chaume_{i}", m, (x, .6, z - .1), hx, hy, roof, eave=.9)
        lathe(f"palais_epi_{i}", [(.3, z + roof - .2), (.16, z + roof + 1.0), (.4, z + roof + 1.4), (0, z + roof + 2.4)], m["laiton"], 14).location = (x, .6, 0)
        cols = max(3, int(hx))
        for k in range(cols if F["tour"] > .15 else 2):
            u = x - hx + .4 + (2 * hx - .8) * k / ((cols if F["tour"] > .15 else 2) - 1)
            _limb(f"palais_colonne_{i}_{k}", [(u, -hy + .3, 3.6), (u, -hy + .3, z + .1)], .24, .2, m["bois"], 10)
        for k in range(3 if i < 4 else 0):
            u = x + (k - 1) * hx * .55
            mesh(f"palais_lueur_{i}_{k}", [Vector((u + a, -hy + 1.16, zz)) for a, zz in ((-.55, z - 3.4), (.55, z - 3.4), (.55, z - 1.4), (-.55, z - 1.4))], [(0, 1, 2, 3)], m["foyer"], False)
    for s in (-1, 1):
        loft(f"palais_pylone_{s}", [(Vector((s * 3.9, -7.4, z)), hx, hx) for z, hx in ((-1, 1.2), (12.0, .9), (12.2, 1.2), (12.8, 1.2))], m["pierre"], 6, 24)
        tube(f"palais_veine_{s}", [[Vector((s * 3.9 + .5 * math.cos(k * 1.57), -8.62 + .024 * k * 2, 1.0 + k * .9)) for k in range(12)]], .09, m["veine"], res=1)
        mesh(f"palais_banniere_{s}", [Vector((s * 6.3 + x, -7.0, z)) for x, z in ((-.8, 11.0), (.8, 11.0), (.8, 5.0), (0, 4.2), (-.8, 5.0))], [(0, 1, 2, 3, 4)], m["pourpre"], False)
    arc = [Vector((2.5 * math.cos(math.pi * i / 12), -8.15, 4.6 + 3.4 * math.sin(math.pi * i / 12))) for i in range(13)] + [Vector((-2.5, -8.15, 0)), Vector((2.5, -8.15, 0))]
    mesh("palais_porte", arc, [tuple(range(15))], m["bois"], False)
    tube("palais_porte_cadre", [[arc[14]] + arc[:13] + [arc[13]]], .3, m["laiton"], res=1)
    for r in (1.5, .95):
        tube(f"palais_soleil_{r}", [[Vector((r * math.cos(TAU * i / 24), -8.3, 4.4 + r * math.sin(TAU * i / 24))) for i in range(25)]], .1, m["laiton"], res=1)
    vent.crystal("palais_coeur", Vector((0, -8.4, 4.4)), .34, .8, m["cristal"])


def crown(m, rng, r=30.0):
    """L'anneau d'Ekondo : seize blocs de pierre royale qui tournent lentement au-dessus du palais, leurs glyphes éteints ou vifs."""
    hub = vent.empty("tourne_anneau", (0, 0, 0))
    n = 16
    for i in range(n):
        a0, a1 = TAU * (i + .04) / n, TAU * (i + .96) / n
        k = 4 if F["tour"] > .15 else 2
        verts = [polar(a0 + (a1 - a0) * j / k, rr, z) for j in range(k + 1) for rr, z in ((r - 1.6, -1.5), (r + 1.6, -1.9), (r + 1.6, 1.9), (r - 1.6, 1.5))]
        faces = [(4 * j + q, 4 * j + (q + 1) % 4, 4 * j + 4 + (q + 1) % 4, 4 * j + 4 + q)[::-1] for j in range(k) for q in range(4)] + [(0, 1, 2, 3), tuple(4 * k + q for q in (3, 2, 1, 0))]
        mesh(f"anneau_bloc_{i}", verts, faces, m["pierre" if i % 4 else "laiton"], False).parent = hub
        am = (a0 + a1) / 2
        d = .075
        path = [polar(am - 2 * d, r + 1.72, 0), polar(am - d, r + 1.72, .9), polar(am, r + 1.72, 0), polar(am + d, r + 1.72, .9), polar(am + 2 * d, r + 1.72, 0)]
        tube(f"anneau_glyphe_{i}", [path, [Vector((p.x, p.y, -p.z)) for p in path]], .14, m["veine"], res=1).parent = hub
        if F["tour"] > .15:
            tube(f"anneau_filet_{i}", [[polar(a0 + (a1 - a0) * j / 4, r - 1.72, 0) for j in range(5)]], .12, m["veine"], res=1).parent = hub
