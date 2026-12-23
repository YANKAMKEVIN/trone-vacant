"""Bêtes des Savanes, en pièces articulées (animées par [LivingPiece], sans squelette) :

- `voilier` : le grand oiseau des tours, 4,6 m d'envergure ; ses ailes sont tendues comme des voiles ;
- `zebu` : bœuf à bosse, cornes en lyre, un fanon et une clochette.

Les parties mobiles sont des vides nommés."""
import math

from mathutils import Vector

from brousse import _lump
from nature_savanes import _limb
from pieces import F, TAU, lathe, mesh, polar, smooth_path, tube
from vent import crystal, empty


def _body(name, line, size, mat, n=22):
    """Corps d'une seule peau : ellipses le long de l'axe Y (`size` = largeur, hauteur)."""
    n = max(10, round(n * F["tour"] * 2.2))
    verts = []
    for p, (w, h) in zip(line, size):
        for i in range(n):
            a = TAU * i / n
            verts.append(Vector(p) + Vector((math.cos(a) * w, 0, math.sin(a) * h)))
    rows = len(line)
    faces = [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for k in range(rows - 1) for i in range(n)]
    faces += [tuple(range(n)), tuple((rows - 1) * n + i for i in range(n))]
    return mesh(name, verts, faces, mat)


def _feathers(name, spots, mat):
    """Plumes plates, en losange long : (racine, pointe, demi-largeur)."""
    verts, faces = [], []
    for root, tip, w in spots:
        along = tip - root
        side = along.cross(Vector((0, 0, 1))).normalized() * w
        b = len(verts)
        verts += [root - side * .5, root + side * .5, root + along * .72 + side, tip, root + along * .72 - side]
        faces.append((b, b + 1, b + 2, b + 3, b + 4))
    return mesh(name, verts, faces, mat, False)


def sail_bird(m, rng):
    """Le voilier : cou de grue, huppe à trois plumes, ailes rayées comme les voiles des tours."""
    _body("voilier_corps", [(0, .55, .02), (0, .35, .0), (0, .05, -.02), (0, -.25, .02), (0, -.42, .08)],
          [(.05, .04), (.15, .13), (.2, .19), (.15, .15), (.07, .08)], m["plume"])
    neck = empty("cou", (0, -.38, .08))
    parts = [_limb("voilier_cou", [(0, 0, 0), (0, -.22, .2), (0, -.3, .5), (0, -.44, .68)], .075, .042, m["plume_claire"], 20),
             _lump("voilier_tete", (0, -.50, .70), (.06, .10, .065), m["plume"], 2, .05, rings=(12, 8)),
             lathe("voilier_bec", [(.028, 0), (.02, .12), (0, .3)], m["ocre"], 14)]
    parts[2].location, parts[2].rotation_euler = (0, -.58, .69), (math.radians(97), 0, 0)
    parts.append(_feathers("voilier_huppe", [(Vector((x * .02, -.44, .75)), Vector((x * .10, -.24, .92 - abs(x) * .05)), .018) for x in (-1, 0, 1)], m["safran"]))
    for s in (-1, 1):
        parts.append(crystal(f"voilier_oeil_{s}", Vector((s * .052, -.54, .72)), .011, .02, m["noir"]))
    for ob in parts:
        ob.parent = neck
    tail = empty("queue", (0, .5, .02))
    fan = [(Vector((0, 0, 0)), Vector((math.sin(a) * .8, math.cos(a) * .85, .02)), .075) for a in [(-3 + k) * .2 for k in range(7)]]
    _feathers("voilier_queue", fan, m["indigo"]).parent = tail
    _feathers("voilier_queue_bout", [(r + (t - r) * .62, t * 1.04, .07) for r, t, _ in fan], m["safran"]).parent = tail
    for s, side in ((-1, "g"), (1, "d")):
        near = empty(f"aile_{side}", (s * .15, -.14, .10))
        far = empty(f"main_{side}", (s * .92, 0, 0))
        far.parent = near
        for hub, x0, x1, chord0, chord1, count in ((near, 0, .92, .62, .60, 5), (far, 0, 1.25, .60, .10, 6)):
            tube(f"voilier_os_{side}_{x1}", [[Vector((s * x0, 0, 0)), Vector((s * (x0 + x1) / 2, -.05, .03)), Vector((s * x1, .02 if hub is near else .16, 0))]], .032 if hub is near else .02,
                 m["plume"], res=2).parent = hub
            # Membranes de plumes par bandes : indigo, clair, safran au bord, bombées comme une voile.
            for band, (key, v0, v1) in enumerate((("plume_claire", 0, .4), ("indigo", .4, .78), ("safran", .78, 1.0))):
                verts, faces = [], []
                for k in range(count + 1):
                    t = k / count
                    x = x0 + (x1 - x0) * t
                    lead = -.05 * math.sin(math.pi * t) if hub is near else .16 * t * t
                    chord = chord0 + (chord1 - chord0) * (t if hub is near else t ** 1.6)
                    cut = .06 * (k % 2) if band == 2 else 0
                    for v in (v0, v1):
                        verts.append(Vector((s * x, lead + chord * (v - (cut if v == 1.0 else 0)), .07 * math.sin(math.pi * v) * (1 - .5 * t) - .02)))
                    if k:
                        b = 2 * k
                        faces.append((b - 2, b - 1, b + 1, b))
                mesh(f"voilier_aile_{side}_{x1}_{band}", verts, faces, m[key]).parent = hub
        leg = empty(f"patte_{side}", (s * .07, .12, -.12))
        _limb(f"voilier_patte_{side}", [(0, 0, 0), (0, .03, -.3), (0, -.03, -.62)], .022, .013, m["ocre"], 10).parent = leg
        tube(f"voilier_doigts_{side}", [[Vector((0, -.03, -.62)), Vector((x, -.03 + y, -.63))] for x, y in ((-.06, -.11), (0, -.14), (.06, -.11), (0, .08))], .009, m["ocre"], res=1).parent = leg


def zebu(m, rng):
    """Zébu, 1,55 m au garrot : robe fauve, bosse, cornes en lyre serties de laiton."""
    _body("zebu_corps", [(0, .92, 1.02), (0, .78, 1.05), (0, .4, 1.0), (0, 0, .98), (0, -.45, 1.02), (0, -.72, 1.12), (0, -.86, 1.2)],
          [(.08, .12), (.25, .30), (.31, .36), (.33, .38), (.29, .37), (.2, .28), (.12, .18)], m["robe"])
    _lump("zebu_bosse", (0, -.38, 1.36), (.14, .32, .22), m["robe"], 3, .08, rings=(14, 9))
    head = empty("tete", (0, -.82, 1.24))
    skin = [_body("zebu_cou", [(0, .05, -.04), (0, -.2, .08), (0, -.36, .14)], [(.13, .2), (.11, .16), (.09, .11)], m["robe"]),
            _body("zebu_tete", [(0, -.28, .16), (0, -.4, .14), (0, -.62, .0), (0, -.78, -.1), (0, -.82, -.12)], [(.09, .09), (.135, .13), (.105, .11), (.09, .085), (.05, .05)], m["robe"]),
            _body("zebu_mufle", [(0, -.74, -.08), (0, -.83, -.125)], [(.094, .09), (.06, .06)], m["noir"])]
    fold = [Vector((0, .02 - .36 * k / 6, -.18 - .20 * math.sin(math.pi * k / 6))) for k in range(7)]
    top = [Vector((0, .02 - .36 * k / 6, -.02 + .1 * k / 6)) for k in range(7)]
    skin.append(mesh("zebu_fanon", fold + top, [(k, k + 1, k + 8, k + 7) for k in range(6)], m["robe"]))
    for s in (-1, 1):
        horn = smooth_path([(s * .07, -.33, .24), (s * .22, -.30, .36), (s * .30, -.33, .62), (s * .2, -.38, .88)], 12)
        skin.append(_limb(f"zebu_corne_{s}", [horn[0], horn[4], horn[8], horn[12]], .042, .012, m["corne"], 16))
        tip = horn[9]
        ring = tube(f"zebu_bague_{s}", [[tip + polar(TAU * i / 12, .032) for i in range(12)]], .008, m["laiton"], closed=True)
        skin.append(ring)
        skin.append(_feathers(f"zebu_oreille_{s}", [(Vector((s * .09, -.33, .15)), Vector((s * .30, -.28, .08)), .05)], m["robe"]))
        skin.append(crystal(f"zebu_oeil_{s}", Vector((s * .098, -.47, .12)), .018, .03, m["noir"]))
    bell = lathe("zebu_cloche", [(.055, -.40), (.045, -.33), (.02, -.29), (0, -.285)], m["laiton"], 16)
    bell.location = (0, -.2, .02)
    skin.append(bell)
    skin.append(tube("zebu_collier", [[Vector((math.cos(TAU * i / 18) * .135, -.16, .05 + math.sin(TAU * i / 18) * .2)) for i in range(18)]], .016, m["corde"], closed=True))
    for ob in skin:
        ob.parent = head
    for name, x, y in (("patte_ag", -.17, -.5), ("patte_ad", .17, -.5), ("patte_rg", -.18, .66), ("patte_rd", .18, .66)):
        hub = empty(name, (x, y, .92))
        _limb("zebu_" + name, [(0, 0, .02), (0, .03 if y < 0 else -.05, -.36), (0, .0 if y < 0 else .05, -.62), (0, 0, -.88)], .12 if y > 0 else .1, .042, m["robe"], 18).parent = hub
        lathe("zebu_sabot_" + name, [(.06, -.92), (.05, -.84), (0, -.83)], m["noir"], 14).parent = hub
    tail = empty("queue", (0, .92, 1.16))
    _limb("zebu_queue", [(0, 0, 0), (0, .08, -.28), (0, .05, -.62)], .026, .014, m["robe"], 10).parent = tail
    _lump("zebu_toupet", (0, .05, -.70), (.04, .04, .1), m["noir"], 5, .3, rings=(8, 6)).parent = tail
