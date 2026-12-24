"""Suite des Hautes Terres ([ardoise.py]) : la Pierre du serment, les feux-signaux, le fort, la flore des sommets, le mouton."""
import math

from mathutils import Vector

import vent
from ardoise import course, drum
from betes_savanes import _body
from brousse import _lump
from lieux_vent import box, loft
from nature_savanes import _limb
from pieces import F, TAU, lathe, mesh, polar, tube


def oath_stone(m, rng):
    """La Pierre du serment, 9 m : un monolithe fendu, ses éclats en suspens, un cercle de dalles qui chantent."""
    lathe("serment_socle", [(5.2, -.6), (5.2, .18), (4.4, .3), (4.3, .52), (0, .56)], m["pierre_claire"], 44)
    for s, lean in ((-1, .06), (1, -.05)):
        loft(f"serment_bloc_{s}", [(Vector((s * (.95 + lean * z * .5), 0, z)), hx, hy) for z, hx, hy in ((.4, .95, 1.1), (3.0, .85, 1.0), (6.4, .62, .8), (8.6 if s < 0 else 7.6, .25, .4))], m["ardoise"], 4, 20)
    tube("serment_faille", [[Vector((.03 * math.sin(k * 1.9), -.2, .6 + k * .6)) for k in range(12)]], .13, m["veine"])
    for i in range(7):
        a = TAU * i / 7 + .2
        box(f"flotte_eclat_{i}", tuple(polar(a, 1.9 + .3 * (i % 3), 7.4 + .5 * (i % 4))), (.5, .3, .8), m["ardoise"], (a, .4 * i, .3))
    for i in range(9):  # les dalles qui sonnent
        a = TAU * (i + .5) / 9
        if abs(math.sin(a) + 1) < .1:
            continue
        p = polar(a, 7.2)
        loft(f"serment_dalle_{i}", [(p - Vector((0, 0, .6)), .5, .2), (p + Vector((0, 0, 1.4 + .5 * (i % 3))), .42, .17), (p + Vector((0, 0, 2.1 + .5 * (i % 3))), .2, .1)], m["pierre"], 4, 12)
        vent.crystal(f"serment_note_{i}", polar(a, 6.94, 1.2), .07, .3, m["cristal"])


def beacon(m, rng):
    """Tour de feu-signal, 11 m : fût de pierre sèche, escalier dehors, trois miroirs autour du feu des rois."""
    shape = lambda z: 2.3 - .11 * z
    drum("feu", m, rng, shape, 8.0, chevron=(.9,))
    lathe("feu_plateau", [(1.4, 7.9), (2.5, 8.2), (2.5, 8.5), (0, 8.55)], m["ardoise"], 32)
    for i in range(18 if F["plein"] else 9):
        t = i / (18 if F["plein"] else 9)
        a = -math.pi / 2 + t * TAU * .95
        box(f"feu_marche_{i}", tuple(polar(a, shape(t * 7.8) + .42, .2 + t * 7.8)), (.62, .9, .16), m["pierre_claire"], (0, 0, a))
    lathe("feu_vasque", [(.4, 8.5), (.85, 8.9), (.95, 9.15), (.75, 9.1)], m["laiton"], 28)
    vent.crystal("feu_flamme", Vector((0, 0, 9.75)), .42, 1.9, m["phare"])
    hub = vent.empty("feu_miroirs", (0, 0, 9.6))
    for i in range(3):
        a = TAU * i / 3
        ob = lathe(f"feu_miroir_{i}", [(0, .1), (.45, .06), (.72, -.02), (.76, 0)], m["miroir"], 24)
        ob.parent, ob.location, ob.rotation_euler = hub, polar(a, 1.7), (0, -math.pi / 2, a)
        tube(f"feu_bras_{i}", [[polar(a, 1.75), polar(a, 1.9, -1.1)]], .05, m["laiton"]).parent = hub


def fort_gate(m, rng):
    """Porte du fort : deux tours carrées de la Lance, herse de bois ferré levée, boucliers."""
    for s in (-1, 1):
        loft(f"fort_tour_{s}", [(Vector((s * 3.5, 0, z)), hx, hx) for z, hx in ((-1.2, 1.7), (0, 1.6), (6.4, 1.3))], m["ardoise"], 9, 28)
        for face in range(4):
            c, q = math.cos(TAU * face / 4), math.sin(TAU * face / 4)
            wide = 3.1
            course(f"fort_assises_{s}_{face}", lambda u, v, out, c=c, q=q, s=s: Vector((s * 3.5 + (u - wide / 2) * (1 - .024 * v) * c + (1.58 - .046 * v + out * .3) * q, (u - wide / 2) * (1 - .024 * v) * q - (1.58 - .046 * v + out * .3) * c, v)), wide, 17, "pierre", m, rng, .37)
        box(f"fort_hourd_{s}", (s * 3.5, 0, 6.9), (3.5, 3.5, 1.1), m["bois"])
        lathe(f"fort_toit_{s}", [(2.6, 7.4), (1.2, 8.6), (.05, 9.6)], m["ardoise"], 8).location = (s * 3.5, 0, 0)
        vent.crystal(f"fort_lanterne_{s}", Vector((s * 1.75, -1.5, 3.4)), .16, .55, m["braise"])
    box("fort_pont", (0, 0, 5.2), (4.4, 1.8, 1.1), m["bois"])
    for x in range(-3, 4):
        box(f"fort_herse_{x}", (x * .5, -.4, 4.2), (.13, .13, 1.4), m["bois"])
    for x in (-1.1, 1.1):
        lathe(f"fort_bouclier_{x}", [(0, .14), (.4, .08), (.55, 0)], m["laine_rouge"], 20).location = (x, -.98, 5.2)
    import bpy
    for ob in bpy.context.scene.objects:
        if ob.name.startswith("fort_bouclier"):
            ob.rotation_euler = (math.pi / 2, 0, 0)


def rope_bridge(m, rng, long=24.0, wide=2.4):
    """Pont de cordes au-dessus de la gorge : planches, quatre câbles de laine tressée, drapeaux. Dessus à z = 0."""
    n = round(long / (.4 if F["tour"] > .15 else 1.4))
    for i in range(n):
        box(f"pont_planche_{i}", (-long / 2 + long * (i + .5) / n, 0, -.05 + rng.uniform(-.012, .012)), (long / n * .8, wide + rng.uniform(-.1, .1), .08), m["bois"])
    rail = lambda x: 1.0 + .9 * (2 * x / long) ** 2
    for s in (-1, 1):
        tube(f"pont_main_{s}", [[Vector((x, s * (wide / 2 + .1), rail(x))) for x in [-long / 2 + long * k / 16 for k in range(17)]]], .06, m["corde"])
        tube(f"pont_bas_{s}", [[Vector((-long / 2, s * (wide / 2), -.1)), Vector((long / 2, s * (wide / 2), -.1))]], .07, m["corde"])
        for k in range(1, 24 if F["tour"] > .15 else 6):
            x = -long / 2 + long * k / (24 if F["tour"] > .15 else 6)
            tube(f"pont_suspente_{s}_{k}", [[Vector((x, s * (wide / 2 + .1), rail(x))), Vector((x, s * wide / 2, -.1))]], .022, m["corde"])
        for k in range(12 if F["tour"] > .15 else 0):
            x = -long / 2 + long * (k + .5) / 12
            z = rail(x)
            mesh(f"pont_drapeau_{s}_{k}", [Vector((x - .2, s * (wide / 2 + .11), z)), Vector((x + .2, s * (wide / 2 + .11), z)), Vector((x + .02, s * (wide / 2 + .2), z - .5))], [(0, 1, 2)], m[("laine_rouge", "laine", "laine_ocre", "laine_bleue")[k % 4]], False)
        for x in (-long / 2, long / 2):
            _limb(f"pont_mat_{s}_{x}", [(x, s * (wide / 2 + .15), -1.6), (x, s * (wide / 2 + .15), 2.2)], .2, .15, m["pierre_claire"], 10)


def lamp(m, rng):
    """Lampe de chemin : une pierre levée, une niche, une veilleuse derrière une lame de corne."""
    loft("lampe_pierre", [(Vector((0, 0, z)), hx, hy) for z, hx, hy in ((-.3, .24, .18), (.9, .2, .15), (1.35, .17, .13))], m["pierre"], 4, 12)
    box("lampe_toit", (0, 0, 1.82), (.62, .5, .1), m["ardoise"], (.05, .04, 0))
    for s in (-1, 1):
        box(f"lampe_cote_{s}", (s * .19, 0, 1.56), (.06, .3, .44), m["pierre_claire"])
    vent.crystal("lampe_flamme", Vector((0, 0, 1.55)), .1, .32, m["ambre"])


def cairn(m, rng):
    """Cairn, 1,8 m, un ruban de laine."""
    z = 0
    for i in range(7):
        r = .62 * (1 - i / 8.5)
        _lump(f"cairn_{i}", (rng.uniform(-.06, .06), rng.uniform(-.06, .06), z + r * .3), (r, r * .85, r * .42), m["pierre" if i % 2 else "pierre_claire"], i * 3.7, .3, rings=(10, 6))
        z += r * .62
    tube("cairn_ruban", [[Vector((0, 0, z)), Vector((.3, -.1, z - .3)), Vector((.5, -.2, z - .8))]], .03, m["laine_rouge"])


def standing(m, rng):
    """Pierre levée, 2,6 m, lichen au nord."""
    loft("levee", [(Vector((.05 * z, 0, z)), hx, hy) for z, hx, hy in ((-.5, .5, .28), (1.2, .46, .25), (2.3, .3, .2), (2.7, .1, .1))], m["pierre"], 4, 16)
    _lump("levee_lichen", (-.2, .16, 1.5), (.3, .16, .6), m["lichen"], 4.4, .4, rings=(8, 5))


def slate(m, rng):
    """Chaos d'ardoises : des feuillets inclinés sortis de l'herbe."""
    for i in range(6):
        a = TAU * i * .382
        p = polar(a, .5 + .35 * (i % 3), .3)
        loft(f"feuillet_{i}", [(p - Vector((0, 0, .8)), .9, .16), (p + Vector((.35, .1, .5 + .3 * (i % 3))), .75, .13), (p + Vector((.6, .15, 1.0 + .35 * (i % 3))), .3, .08)], m["ardoise"], 5, 12)
    _lump("feuillet_pied", (0, 0, 0), (1.6, 1.3, .35), m["pierre"], 5.5, .5, rings=(12, 6))


def groundsel(m, rng):
    """Séneçon géant, 4,5 m : troncs gainés de feuilles mortes, couronnes de rosettes. L'arbre des sommets."""
    tops = [(Vector((0, 0, 4.2)), .95), (polar(.6, 1.1, 3.7), .8), (polar(2.8, 1.2, 3.5), .8), (polar(4.6, 1.0, 3.9), .75)]
    _limb("senecon_tronc", [(0, 0, -.3), (.06, .04, 1.2), (0, 0, 2.2)], .3, .27, m["senecon_sec"], 12)
    for i, (top, r) in enumerate(tops):
        _limb(f"senecon_bras_{i}", [(0, 0, 1.7), top * .55 + Vector((0, 0, 1.0)), top], .24, .22, m["senecon_sec"], 12)
        verts, faces = [], []
        n = 26 if F["plein"] else 14 if F["tour"] > .15 else 8
        for k in range(n):
            a, up, b = TAU * k * .382, .15 + .85 * k / n, len(verts)
            tip, side = polar(a, r * (1.15 - .75 * up), r * .75 * up - .1), polar(a + 1.57, .13 * (1 if F["plein"] else 1.7))
            verts += [top + polar(a, .1), top + tip * .6 - side, top + tip, top + tip * .6 + side]
            faces.append((b, b + 1, b + 2, b + 3))
        mesh(f"senecon_rosette_{i}", verts, faces, m["senecon"], False)


def lobelia(m, rng):
    """Lobélie géante : une chandelle violette de deux mètres sur sa rosette."""
    verts, faces = [], []
    for k in range(18 if F["plein"] else 9):
        a, b = TAU * k * .382, len(verts)
        side = polar(a + 1.57, .1 if F["plein"] else .16)
        verts += [polar(a, .1, .1), polar(a, .5, .42) - side, polar(a, .95, .3), polar(a, .5, .42) + side]
        faces.append((b, b + 1, b + 2, b + 3))
    mesh("lobelie_rosette", verts, faces, m["senecon"], False)
    lathe("lobelie_chandelle", [(.16, .2), (.24, .7), (.25, 1.3), (.18, 1.9), (.04, 2.3)], m["lobelie"], 20)


def heather(m, rng):
    """Bruyère en coussins."""
    for i in range(4):
        a = TAU * i / 4 + .5
        _lump(f"bruyere_{i}", tuple(polar(a, .35 * (i > 0), .12)), (.42, .38, .3), m["bruyere"], i * 2.9, .7, rings=(10, 6))


def snow(m, rng):
    """Plaque de neige soufflée, à l'abri d'un creux."""
    _lump("neige_plaque", (0, 0, -.06), (1.9, 1.2, .2), m["neige"], 3.1, .35, rings=(16, 6))


def sheep(m, rng):
    """Mouton des Hautes Terres, 80 cm : grosse toison, tête et pattes noires. Mêmes nœuds que le zébu ([LivingPiece])."""
    _lump("mouton_toison", (0, 0, .62), (.34, .52, .33), m["laine"], 2.6, .28, rings=(14, 9))
    head = vent.empty("tete", (0, -.46, .78))
    parts = [_body("mouton_tete", [(0, .06, 0), (0, -.1, .03), (0, -.26, -.06), (0, -.32, -.1)], [(.1, .12), (.1, .11), (.07, .075), (.04, .04)], m["peau"]), _lump("mouton_toupet", (0, -.02, .1), (.12, .13, .08), m["laine"], 5.1, .3, rings=(8, 5))]
    for s in (-1, 1):
        parts.append(_limb(f"mouton_corne_{s}", [(s * .07, -.02, .1), (s * .2, .06, .14), (s * .24, .02, -.02), (s * .17, -.1, -.04)], .035, .012, m["corne"], 10))
    for ob in parts:
        ob.parent = head
    for name, x, y in (("patte_ag", -.15, -.28), ("patte_ad", .15, -.28), ("patte_rg", -.15, .3), ("patte_rd", .15, .3)):
        hub = vent.empty(name, (x, y, .46))
        _limb("mouton_" + name, [(0, 0, .04), (0, .01, -.22), (0, 0, -.45)], .05, .035, m["peau"], 10).parent = hub
    tail = vent.empty("queue", (0, .5, .66))
    _lump("mouton_queue", (0, .04, -.06), (.06, .06, .1), m["laine"], 1.2, .3, rings=(7, 5)).parent = tail
