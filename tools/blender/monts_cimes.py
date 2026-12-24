"""Suite des Monts Voilés ([monts.py]) : le Cercle des Rois, l'anneau du souffle, la cour d'armes, la forge du sommet, le camp des chasseurs, les pins."""
import math

from mathutils import Vector

import vent
from brousse import _lump
from lieux_vent import box, loft
from monts import banner, thatch
from nature_savanes import _limb
from pieces import F, TAU, lathe, mesh, polar, tube


def _disc(name, m, mat, r0, r1, z, n=64):
    n = n if F["plein"] else n // 2 if F["tour"] > .15 else n // 4
    verts = [polar(TAU * i / n, r, z) for r in (r0, r1) for i in range(n)]
    return mesh(name, verts, [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)], m[mat], False)


def kings_circle(m, rng):
    """Dallage du Cercle des Rois, 16 m : anneaux de laiton, glyphes, la veine turquoise du nord au sud. À poser au ras du sol."""
    lathe("cercle_bord", [(8.6, -.8), (8.5, .1), (8.0, .14)], m["ardoise"], 48)
    for k, (r0, r1, mat) in enumerate(((0, 1.6, "ardoise"), (1.6, 3.6, "pierre"), (3.6, 5.6, "ardoise"), (5.6, 8.05, "pierre"))):
        _disc(f"cercle_dalle_{k}", m, mat, max(r0, .01), r1, .08 + .012 * (k % 2))
    for k, r in enumerate((1.6, 3.6, 5.6, 7.2)):
        _disc(f"cercle_laiton_{k}", m, "laiton", r - .06, r + .06, .115)
    n = 28 if F["plein"] else 14 if F["tour"] > .15 else 0
    for i in range(n):  # l'anneau des signes
        a = TAU * i / n
        c, u, v = polar(a, 6.4, .112), polar(a, .3), polar(a + math.pi / 2, .2)
        mesh(f"cercle_signe_{i}", [c - u, c + v, c + u, c - v] if i % 2 else [c - u - v, c - u + v, c + u * .2], [(0, 1, 2, 3)] if i % 2 else [(0, 1, 2)], m["laiton"], False)
    path = [Vector((.16 * math.sin(k * 1.9), -8 + 16 * k / 24, .13)) for k in range(25)]
    tube("cercle_veine", [path], .06, m["veine"], res=1)
    vent.crystal("cercle_coeur", Vector((0, 0, .2)), .3, .4, m["cristal"])


def breath_ring(m, rng):
    """Anneau du souffle, 7 m : une couronne de pierre et de bronze qui tient les nuages à distance ; trois cercles y tournent."""
    lathe("anneau_pied", [(1.7, -.8), (1.6, .2), (1.0, .5), (.8, .9)], m["ardoise"], 24)
    n = 24 if F["plein"] else 14 if F["tour"] > .15 else 9
    for i in range(n):  # claveaux
        a = TAU * i / n
        if abs(math.sin(a) - 1) < .02:
            continue
        box(f"anneau_claveau_{i}", (3.1 * math.cos(a), 0, 4.1 + 3.1 * math.sin(a)), (TAU * 3.1 / n * .92, .75, .62), m["pierre" if i % 3 else "ardoise"], (0, -a + math.pi / 2, 0))
    for k, r in enumerate((2.6, 2.05, 1.4)):
        hub = vent.empty(f"tourne_cercle_{k}", (0, 0, 4.1), (math.pi / 2, 0, .4 * k))
        vent.ring(f"anneau_bronze_{k}", r, .07, m["laiton"], 48).parent = hub
        vent.ring(f"anneau_lueur_{k}", r - .12, .03, m["veine"], 48).parent = hub
    vent.crystal("anneau_coeur", Vector((0, 0, 4.1)), .2, .8, m["cristal"])


def arena(m, rng):
    """Aire de sable de la Cour d'armes, 13 m : ondes ratissées, bordure de pierres. Au ras du sol."""
    rows = 16 if F["plein"] else 8 if F["tour"] > .15 else 3
    lathe("arene_sable", [(6.4 * k / rows, .05 + (.035 if k % 2 else 0)) for k in range(rows + 1)], m["sable"], 48)
    n = 40 if F["plein"] else 22 if F["tour"] > .15 else 12
    for i in range(n):
        a = TAU * i / n
        box(f"arene_pierre_{i}", tuple(polar(a, 6.6, .06)), (TAU * 6.6 / n * .9, .45, .34), m["pierre"], (0, 0, a + math.pi / 2))


def post(m, rng):
    """Poteau d'exercice : un tronc cerclé de corde, quatre bras."""
    _limb("poteau_tronc", [(0, 0, -.5), (.02, 0, 1.0), (0, 0, 2.1)], .19, .16, m["bois"], 12)
    for z in (.7, 1.35, 1.85):
        lathe(f"poteau_corde_{z}", [(.2, z - .14), (.24, z), (.2, z + .14)], m["corde"], 16)
    for i, z in enumerate((1.05, 1.15, 1.6, 1.65)):
        a = TAU * i / 4 + .4
        tube(f"poteau_bras_{i}", [[polar(a, .1, z), polar(a, .75, z + .05)]], .055, m["bois"], res=1)


def summit_forge(m, rng):
    """Forge du sommet : une cheminée conique de terre et de pierre, la gueule rouge, deux soufflets."""
    lathe("forge_socle", [(3.0, -.6), (2.9, .5), (2.5, .62)], m["pierre"], 32)
    lathe("forge_cheminee", [(2.4, .5), (2.2, 1.4), (1.6, 3.4), (1.15, 5.2), (1.05, 6.6), (1.25, 6.9), (1.0, 6.95), (.85, 6.4)], m["terre"], 36)
    for z, r in ((2.2, 2.02), (4.2, 1.42), (6.1, 1.12)):
        vent.ring(f"forge_cercle_{z}", r, .08, m["fer"], 32).location = (0, 0, z)
    arch = [Vector((x, -2.42 + .12 * z, .6 + z)) for x, z in ((-.7, 0), (-.7, .8), (-.4, 1.25), (0, 1.42), (.4, 1.25), (.7, .8), (.7, 0))]
    mesh("forge_gueule", arch, [tuple(range(7))[::-1]], m["braise"], False)
    tube("forge_arc", [[p + Vector((0, -.05, 0)) for p in arch]], .15, m["pierre"], res=1)
    vent.crystal("forge_flamme", Vector((0, 0, 7.3)), .45, 1.6, m["braise"])
    for s in (-1, 1):
        loft(f"forge_soufflet_{s}", [(Vector((s * 2.6, -1.6, z)), r, r * .7) for z, r in ((.35, .5), (.7, .62), (1.05, .5))], m["toile"], 3, 16)
        tube(f"forge_buse_{s}", [[Vector((s * 2.3, -1.7, .55)), Vector((s * .9, -2.35, .75))]], .08, m["fer"], res=1)
    loft("forge_billot", [(Vector((0, -4.3, z)), .42, .42) for z in (-.2, .62)], m["bois"], 2, 14)
    loft("forge_enclume", [(Vector((0, -4.3, .62)), .26, .16), (Vector((0, -4.3, .8)), .2, .12), (Vector((0, -4.3, .9)), .52, .19), (Vector((0, -4.3, 1.05)), .56, .2)], m["fer"], 5, 16)


def coal(m, rng):
    """Tas de charbon et son sac."""
    _lump("charbon_tas", (0, 0, .1), (.85, .7, .4), m["charbon"], 7.7, .7, rings=(12, 6))
    _lump("charbon_sac", (.85, -.35, .32), (.34, .28, .4), m["toile"], 2.4, .2, rings=(9, 6))
    tube("charbon_lien", [[Vector((.74, -.35, .66)), Vector((.96, -.35, .68))]], .06, m["corde"], res=1)


def flag(m, rng):
    """Mât à rubans, 6 m : trois longs pans indigo et blanc que le vent couche."""
    _limb("mat_fut", [(0, 0, -.5), (.04, 0, 3), (0, 0, 6)], .1, .06, m["bois"], 10)
    _lump("mat_pied", (0, 0, 0), (.5, .5, .32), m["pierre"], 3.1, .4, rings=(9, 5))
    n = 9 if F["plein"] else 4
    for k, (z, long, mat) in enumerate(((5.8, 3.6, "indigo"), (5.2, 2.8, "blanc"), (4.7, 2.4, "indigo"))):
        a = .4 * k - .3
        verts = [polar(a + .3 * t, .06 + long * t, z - .8 * t * t - (.42 - .3 * t) * s + .12 * math.sin(t * 9 + k)) for t in [i / n for i in range(n + 1)] for s in (0, 1)]
        mesh(f"mat_ruban_{k}", verts, [(2 * i, 2 * i + 2, 2 * i + 3, 2 * i + 1) for i in range(n)], m[mat], False)


def lamp(m, rng):
    """Torchère de chemin : un pied de pierre, un panier de fer, une flamme."""
    loft("torche_pied", [(Vector((0, 0, z)), r, r) for z, r in ((-.3, .24), (.5, .17), (1.0, .15))], m["pierre"], 4, 12)
    lathe("torche_panier", [(.08, 1.0), (.2, 1.2), (.25, 1.42)], m["fer"], 12)
    vent.crystal("torche_flamme", Vector((0, 0, 1.6)), .13, .5, m["ambre"])


def _pads(prefix, m, spots, rng):
    """Plateaux d'aiguilles : des galettes plates, déchiquetées au bord."""
    for i, (p, r) in enumerate(spots):
        n = 18 if F["plein"] else 11 if F["tour"] > .15 else 7
        verts = [p + Vector((0, 0, r * .3))] + [p + polar(TAU * k / n, r * (1.12 if k % 2 else .78) * rng.uniform(.88, 1.12), rng.uniform(-.1, .04) * r) for k in range(n)] + [p + Vector((0, 0, -r * .1))]
        mesh(f"{prefix}_{i}", verts, [(0, k + 1, (k + 1) % n + 1) for k in range(n)] + [(n + 1, (k + 1) % n + 1, k + 1) for k in range(n)], m["aiguille_claire" if i % 3 == 0 else "aiguille"], False)


def twisted_pine(m, rng, lean=1.0, seed=0):
    """Pin tordu des falaises, 6 m : le tronc penche, les plateaux d'aiguilles s'étagent."""
    trunk = [(0, 0, -.6), (.35 * lean, .1, .9), (-.2 * lean, .25, 2.0), (.9 * lean, .1, 3.2), (.7 * lean, -.2, 4.4), (1.5 * lean, 0, 5.4)]
    _limb("pin_tronc", trunk, .34, .1, m["ecorce"], 22)
    arms = [((-.2 * lean, .25, 2.0), (-1.9 * lean, .8, 2.9)), ((.9 * lean, .1, 3.2), (2.7 * lean, .9, 3.6)), ((.7 * lean, -.2, 4.2), (-.8 * lean, -1.1, 4.7)), ((.8 * lean, -.1, 3.4), (2.0 * lean, -1.5, 3.9))]
    spots = [(Vector((1.5 * lean, 0, 5.6)), 1.25)]
    for i, (a, b) in enumerate(arms):
        a, b = Vector(a), Vector(b)
        _limb(f"pin_bras_{i}", [a, (a + b) / 2 + Vector((0, 0, -.15)), b], .13, .05, m["ecorce"], 10)
        spots += [(b + Vector((0, 0, .15)), 1.05), ((a + b) / 2 + Vector((.2, .3, .35)), .7)]
    _pads("pin_plateau", m, spots, rng)


def pine(m, rng):
    """Pin droit de la forêt des brumes, 12 m : un fût, des étages clairsemés."""
    _limb("grand_pin_tronc", [(0, 0, -.6), (.08, 0, 4), (-.05, .06, 8), (0, 0, 12)], .36, .06, m["ecorce"], 14)
    spots = []
    for i in range(11):
        t = i / 10
        a = i * 2.4
        reach = 2.3 * (1 - t * .75)
        spots.append((polar(a, reach * .62, 4.4 + 7.4 * t), 1.45 * (1 - .6 * t)))
        if F["plein"]:
            tube(f"grand_pin_branche_{i}", [[Vector((0, 0, 4.3 + 7.4 * t)), polar(a, reach * .9, 4.45 + 7.4 * t)]], .05, m["ecorce"], res=1)
    _pads("grand_pin_plateau", m, spots, rng)


def boulder(m, rng):
    """Rocher des Monts : trois blocs fendus, de la mousse au nord."""
    for i, (x, y, r, tall) in enumerate(((0, 0, 1.2, 1.7), (1.2, .5, .8, 1.0), (-.9, .8, .7, .8))):
        loft(f"rocher_{i}", [(Vector((x + .1 * z, y, z)), r * k, r * .8 * k) for z, k in ((-.6, 1.1), (tall * .4, 1.0), (tall * .85, .75), (tall, .3))], m["pierre"], 3, 14)
    _lump("rocher_mousse", (0, .2, 1.55), (.8, .7, .25), m["mousse"], 9.1, .5, rings=(9, 5))


def nest(m, rng):
    """Aire des grands aigles : un pilier de roche, neuf mètres, son nid de branches."""
    loft("nid_pilier", [(Vector((.2 * math.sin(z), .15 * math.cos(z * 1.3), z)), r, r * .85) for z, r in ((-2, 2.0), (2, 1.5), (5, 1.25), (7.6, 1.4), (8.4, 1.6))], m["pierre"], 3, 18)
    n = 26 if F["plein"] else 14 if F["tour"] > .15 else 8
    tube("nid_branches", [[polar(TAU * i / n + rng.uniform(0, .3), 1.5 + .25 * (i % 3), 8.35 + .16 * (i % 4)), polar(TAU * i / n + 1.1, 1.75 + .2 * (i % 2), 8.6 + .2 * (i % 3))] for i in range(n)], .06, m["brindille"], res=1)
    lathe("nid_fond", [(0, 8.5), (1.3, 8.55), (1.8, 9.0)], m["brindille"], 18)


def hunter_pole(m, rng):
    """Mât des chasseurs de Tchami : cornes, os, toile."""
    _limb("chasse_mat", [(0, 0, -.5), (.06, 0, 1.6), (0, 0, 3.3)], .12, .09, m["bois"], 10)
    for s in (-1, 1):
        _limb(f"chasse_corne_{s}", [(0, 0, 3.1), (s * .55, 0, 3.15), (s * .8, 0, 3.7), (s * .55, 0, 4.1)], .1, .02, m["corne"], 14)
        mesh(f"chasse_toile_{s}", [Vector((s * .1, -.05, 2.8)), Vector((s * .7, -.05, 2.6)), Vector((s * .5, -.08, 1.7)), Vector((s * .15, -.06, 1.9))], [(0, 1, 2, 3)], m["toile"], False)
    _lump("chasse_crane", (0, -.14, 2.95), (.17, .22, .2), m["corne"], 5.5, .15, rings=(8, 6))


def paving(m, rng, radius=12.6):
    """Dallage de la place de l'École : des dalles de tailles inégales en couronnes, l'herbe entre elles, un éclair au milieu."""
    verts, faces, dark, r = {"pierre": [], "ardoise": []}, {"pierre": [], "ardoise": []}, 0, 1.5
    while r < radius:
        wide = rng.uniform(1.0, 1.5) * (1 if F["plein"] else 1.35 if F["tour"] > .15 else 2.6)
        n = max(5, round(TAU * r / wide / 1.25))
        turn = rng.uniform(0, 1)
        for i in range(n):
            if r > radius * .82 and rng.random() < .3:
                continue
            a0, a1, gap = TAU * (i + turn) / n, TAU * (i + 1 + turn) / n, .05 / r
            z = .05 + rng.uniform(-.015, .02)
            mat = "ardoise" if rng.random() < .3 else "pierre"
            b = len(verts[mat])
            r1 = r + wide - .07 + rng.uniform(-.08, .04)
            verts[mat] += [polar(a0 + gap, r, z), polar(a1 - gap, r, z), polar(a1 - gap, r1, z), polar(a0 + gap, r1, z)]
            faces[mat].append((b, b + 1, b + 2, b + 3))
        r += wide
    for mat in verts:
        mesh("dallage_" + mat, verts[mat], faces[mat], m[mat], False)
    lathe("dallage_centre", [(0, .08), (1.35, .08), (1.42, .0)], m["laiton"], 32)
    tube("dallage_eclair", [[Vector((.25, 1.1, .1)), Vector((-.3, .15, .1)), Vector((.25, .05, .1)), Vector((-.25, -1.1, .1))]], .05, m["veine"], res=1)
