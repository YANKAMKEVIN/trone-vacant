"""Pièces du Gué des Deux Rives et du camp de l'Aube (chapitres 11 et 12) : les deux moitiés d'un anneau royal brisé, une sur chaque rive,
et un camp de toile crème et d'or. La science de l'aube : la pierre retient la lumière, la laiton la conduit, deux moitiés la referment."""
import math

from mathutils import Vector

import vent
from ardoise import course
from brousse import _lump
from lieux_vent import box, loft
from nature_savanes import _limb
from pieces import F, TAU, glow, lathe, mesh, painted, polar, tube


def colors(m):
    m.update({
        "pierre": painted("pierre", "4e5460", "a8aeb4", .95, 2.2, .7, 14),
        "dalle": painted("dalle", "6a7078", "b8bcbc", .95, 2.2, .6, 16),
        "ivoire": painted("ivoire", "a89c84", "ece2cc", .92, 1.6, .4, 30),
        "toile": painted("toile", "c4b494", "f4ead2", .95, 3, .35, 24, stretch=(1, 1, .3)),
        "toile_or": painted("toile_or", "a06a24", "e0a84a", .9, 3, .35, 24),
        "indigo": painted("indigo", "18284e", "3a5a96", .85, 2.4, .3, 40),
        "bois": painted("bois", "3a2a1e", "7c5c40", .85, 3, .5, 20, stretch=(1, 1, .12)),
        "bois_noir": painted("bois_noir", "1c1a1a", "5a504a", .95, 3, .9, 16, stretch=(1, 1, .3)),
        "terre": painted("terre", "6e4a30", "b08a60", .95, 1.7, .5, 28),
        "chaume": painted("chaume", "5c4628", "b08c54", 1.0, 5, .9, 46, stretch=(1, 1, .16)),
        "laiton": painted("laiton", "8a6430", "e0b866", .4, 5, .12, 60, metal=.9),
        "mousse": painted("mousse", "3a4c28", "7c9448", 1.0, 3, .8, 30),
        "parchemin": painted("parchemin", "b89c68", "ecd8a8", .95, 4, .4),
        "ambre": glow("ambre", "ffb058", 1.7),
        "aube": glow("aube", "ffd890", 1.5),
    })
    return m


def half_ring(m, rng, r=8.0):
    """Demi-anneau royal, seize mètres de haut : l'arc monte du sol et se brise au sommet. Ouvert vers -x."""
    box("demi_socle", (r, 0, .2), (4.2, 4.2, 1.6), m["dalle"])
    box("demi_socle_haut", (r, 0, 1.15), (3.4, 3.4, .4), m["pierre"])
    count = 15 if F["tour"] > .15 else 8
    for i in range(count):
        a0, a1 = [math.radians(-4 + 88 * (i + d) / count) for d in (.02, .98)]
        verts = []
        for a in (a0, a1):
            for d, w in ((-.95, .8), (.95, .8), (.95, -.8), (-.95, -.8)):
                k = 1.0 - .22 * i / count
                verts.append(Vector(((r + d * k) * math.cos(a), w * k, 1.3 + (r * 1.62 + d * k) * math.sin(max(a, 0)) + min(a, 0) * r)))
        mesh(f"demi_voussoir_{i}", verts, [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)], m["ivoire" if i % 5 else "laiton"], False)
    for s in (-1, 1):
        k = 22 if F["plein"] else 12
        tube(f"demi_veine_{s}", [[Vector((r * math.cos(a), s * .84 * (1 - .2 * q / k), 1.3 + r * 1.62 * math.sin(a))) for q in range(k) for a in [math.radians(2 + 78 * q / (k - 1))]]], .1, m["veine"], res=1)
    a = math.radians(86)
    vent.crystal("demi_pointe", Vector((r * math.cos(a) - .3, 0, 1.3 + r * 1.62)), .3, .9, m["cristal"])
    for i in range(3):
        _lump(f"demi_mousse_{i}", (r + rng.uniform(-1.6, 1.6), rng.uniform(-1.6, 1.6), 1.0), (.9, .8, .25), m["mousse"], i * 3.7, .5, rings=(8, 4))


def dawn_arc(m, rng):
    """Arc de lumière : ce qui referme l'anneau quand la clé est entière. Une veine d'or, des éclats qui dérivent."""
    k = 26 if F["plein"] else 14
    for j, (w, z) in enumerate(((.0, 0), (.5, .25), (-.5, -.2))):
        tube(f"arc_{j}", [[Vector((-26 + 52 * q / k, w + .3 * math.sin(q * .8 + j), 3.2 * math.sin(math.pi * q / k) + z)) for q in range(k + 1)]], .16 if j == 0 else .06, m["aube" if j == 0 else "veine"], res=1)
    for i in range(3):
        hub = vent.empty(f"tourne_arc_{i}", (-13 + 13 * i, 0, 3.0))
        for n in range(4):
            c = vent.crystal(f"arc_eclat_{i}_{n}", polar(TAU * n / 4, .9 + .2 * n, .3 * n - .4), .1, .34, m["cristal"])
            if c is not None:
                c.parent = hub


def relay(m, rng):
    """Relais de chasse du roi : murs de pierre, chaume bas rapiécé de toile, galerie de poteaux."""
    long, deep = 5.6, 3.0
    for s in (-1, 1):
        course(f"relais_mur_{s}", lambda u, v, o, s=s: Vector(((u - long) * -s, s * (deep + o * .4), v)), long * 2, 7, "pierre", m, rng, .4, .85)
        course(f"relais_pignon_{s}", lambda u, v, o, s=s: Vector((s * (long + o * .4), (u - deep) * s, v)), deep * 2, 7, "pierre", m, rng, .4, .85)
    box("relais_noyau", (0, 0, 1.3), (long * 2 - .3, deep * 2 - .3, 2.8), m["terre"])
    ridge, eave = 5.6, 2.55
    for s in (-1, 1):
        rows, cols = 5, 9 if F["tour"] > .15 else 5
        verts = [Vector((-long - .9 + (2 * long + 1.8) * i / (cols - 1), s * (deep + 1.5) * (1 - j / (rows - 1)), eave + (ridge - eave) * j / (rows - 1) + .07 * math.sin(i * 1.9 + j * 2.7))) for j in range(rows) for i in range(cols)]
        faces = [(j * cols + i, j * cols + i + 1, (j + 1) * cols + i + 1, (j + 1) * cols + i)[::s] for j in range(rows - 1) for i in range(cols - 1)]
        mesh(f"relais_chaume_{s}", verts, faces, m["chaume"])
        mesh(f"relais_chaume_dessous_{s}", [v - Vector((0, 0, .22)) for v in verts], [f[::-1] for f in faces], m["bois"])
        mesh(f"relais_pan_{s}", [Vector((s * long, -deep, 2.7)), Vector((s * long, deep, 2.7)), Vector((s * long, 0, ridge - .1))], [(0, 1, 2)[::s]], m["terre"], False)
    tube("relais_faitage", [[Vector((-long - 1, 0, ridge + .05)), Vector((0, 0, ridge + .12)), Vector((long + 1, 0, ridge + .05))]], .16, m["bois"], res=1)
    mesh("relais_rapiece", [Vector((x, y, z)) for x, y, z in ((1.2, -3.9, 3.14), (4.4, -3.8, 3.2), (4.1, -1.5, 4.72), (1.5, -1.6, 4.66))], [(0, 1, 2, 3)], m["toile"], False)
    for x in (-5.2, -2.6, 2.6, 5.2):
        _limb(f"relais_poteau_{x}", [(x, -deep - 1.3, -.3), (x, -deep - 1.3, 2.7)], .15, .13, m["bois"], 10)
    mesh("relais_porte", [Vector((x, -deep - .16, z)) for x, z in ((-.8, 0), (.8, 0), (.8, 2.2), (-.8, 2.2))], [(0, 1, 2, 3)], m["foyer"], False)
    tube("relais_cadre", [[Vector((x, -deep - .2, z)) for x, z in ((-.85, 0), (-.85, 2.25), (.85, 2.25), (.85, 0))]], .12, m["bois"], res=1)
    for x in (-3.6, 3.6):
        mesh(f"relais_fenetre_{x}", [Vector((x + a, -deep - .15, z)) for a, z in ((-.4, 1.1), (.4, 1.1), (.4, 1.9), (-.4, 1.9))], [(0, 1, 2, 3)], m["foyer"], False)


def canopy(name, m, half, deep, high, low, sag=.35, mat="toile"):
    """Toile tendue : une nappe creusée entre le faîte et les bords, un galon d'or."""
    n = 10 if F["plein"] else 7 if F["tour"] > .15 else 4
    verts = []
    for j in range(n + 1):
        for i in range(n + 1):
            u, v = 2 * i / n - 1, 2 * j / n - 1
            z = low + (high - low) * (1 - abs(v)) - sag * math.sin(math.pi * abs(v)) * .7 - .22 * (1 - u * u) * (1 - abs(v))
            verts.append(Vector((half * u, deep * v, z)))
    faces = [(j * (n + 1) + i, j * (n + 1) + i + 1, (j + 1) * (n + 1) + i + 1, (j + 1) * (n + 1) + i) for j in range(n) for i in range(n)]
    mesh(name, verts, faces, m[mat])
    mesh(name + "_dessous", [v - Vector((0, 0, .05)) for v in verts], [f[::-1] for f in faces], m[mat])
    for s in (0, n):
        tube(f"{name}_galon_{s}", [[verts[s * (n + 1) + i] for i in range(n + 1)]], .06, m["toile_or"], res=1)


def dawn_tent(m, rng):
    """Toile du camp de l'Aube, quatre mètres : deux mâts, un fond, une natte, une veilleuse."""
    canopy("toile_haut", m, 2.1, 2.0, 2.9, 1.0)
    for x in (-2.0, 2.0):
        _limb(f"toile_mat_{x}", [(x, 0, -.4), (x, 0, 3.1)], .09, .07, m["bois"], 8)
        for y in (-2.0, 2.0):
            tube(f"toile_hauban_{x}_{y}", [[Vector((x, y, 1.0)), Vector((x * 1.25, y * 1.45, 0))]], .025, m["corde"], res=1)
    mesh("toile_fond", [Vector((x, 1.96, z)) for x, z in ((-2.05, 0), (2.05, 0), (2.05, 1.0), (-2.05, 1.0))], [(0, 1, 2, 3), (3, 2, 1, 0)], m["toile"], False)
    box("toile_natte", (0, .4, .06), (2.6, 1.7, .1), m["indigo"])
    vent.crystal("toile_veilleuse", Vector((1.4, -.6, .5)), .08, .26, m["ambre"])


def council(m, rng):
    """Grande tente du conseil, neuf mètres : un faîte haut, deux ailes, la frise indigo et or."""
    canopy("conseil_haut", m, 4.4, 3.8, 5.2, 2.1, .7)
    for x in (-4.2, 0, 4.2):
        _limb(f"conseil_mat_{x}", [(x, 0, -.5), (x, 0, 5.4)], .14, .11, m["bois"], 10)
        lathe(f"conseil_pomme_{x}", [(0, 5.35), (.2, 5.5), (0, 5.9)], m["laiton"], 12).location = (x, 0, 0)
        for y in (-3.8, 3.8):
            _limb(f"conseil_pied_{x}_{y}", [(x, y, -.4), (x, y, 2.15)], .09, .08, m["bois"], 8)
            tube(f"conseil_hauban_{x}_{y}", [[Vector((x, y, 2.1)), Vector((x, y * 1.5, 0))]], .03, m["corde"], res=1)
    mesh("conseil_fond", [Vector((x, 3.75, z)) for x, z in ((-4.3, 0), (4.3, 0), (4.3, 2.1), (-4.3, 2.1))], [(0, 1, 2, 3), (3, 2, 1, 0)], m["toile"], False)
    mesh("conseil_frise", [Vector((x, 3.7, z)) for x, z in ((-4.3, .3), (4.3, .3), (4.3, .8), (-4.3, .8))], [(0, 1, 2, 3)], m["indigo"], False)
    box("conseil_natte", (0, .4, .05), (6.4, 4.6, .1), m["indigo"])


def map_table(m, rng):
    """Table de la carte : un plateau épais, la carte du royaume, le fleuve en laiton, une demi-lueur."""
    box("table_plateau", (0, 0, .86), (2.6, 1.5, .14), m["bois"])
    for x in (-1.05, 1.05):
        for y in (-.55, .55):
            _limb(f"table_pied_{x}_{y}", [(x, y, -.2), (x * .96, y * .96, .82)], .1, .08, m["bois"], 8)
    box("table_carte", (0, 0, .945), (2.2, 1.2, .03), m["parchemin"], (0, 0, .03))
    tube("table_fleuve", [[Vector((-1.0, .3, .975)), Vector((-.4, .05, .98)), Vector((.2, .15, .98)), Vector((.9, -.35, .975))]], .025, m["veine"], res=1)
    for i, (x, y) in enumerate(((-.6, -.3), (.1, .35), (.65, .2), (.4, -.25))):
        lathe(f"table_pion_{i}", [(.07, .96), (.05, 1.02), (.02, 1.12), (.045, 1.16), (0, 1.2)], m["laiton"], 8).location = (x, y, 0)
    vent.crystal("table_veilleuse", Vector((-1.1, -.5, 1.12)), .06, .22, m["ambre"])


def struck_tree(m, rng):
    """Arbre foudroyé, six mètres : fendu en deux, le cœur encore clair."""
    _limb("foudre_pied", [(0, 0, -.8), (.1, 0, .8), (-.05, .05, 2.0)], .62, .5, m["bois_noir"], 16)
    for i, (a, up, lean) in enumerate(((.3, 6.4, 1.6), (3.5, 5.0, 2.2))):
        top = polar(a, lean, up)
        _limb(f"foudre_moitie_{i}", [(0, 0, 1.6), polar(a, .5, 3.2), top], .4, .1, m["bois_noir"], 12)
        for j in range(3):
            base = polar(a, .5 + .35 * j, 3.2 + .9 * j)
            _limb(f"foudre_branche_{i}_{j}", [base, base + polar(a + (-1) ** j * 1.1, .9, .5), base + polar(a + (-1) ** j * 1.3, 1.7, 1.2 - .2 * j)], .13, .03, m["bois_noir"], 7)
        tube(f"foudre_coeur_{i}", [[Vector((.02, -.4, 1.4)), polar(a, .45, 3.0) + Vector((0, -.3, 0)), polar(a, .9, 4.2) + Vector((0, -.16, 0))]], .05, m["veine"], res=1)


def ford_post(m, rng):
    """Borne du gué, deux mètres : la pierre des crues, trois traits d'eau, une goutte de lumière."""
    loft("borne_fut", [(Vector((.03 * z, 0, z)), r, r) for z, r in ((-1.2, .34), (.2, .32), (1.7, .24), (2.0, .16))], m["pierre"], 4, 16)
    for z in (.55, .95, 1.35):
        lathe(f"borne_trait_{z}", [(.33 - .04 * z, z - .03), (.36 - .04 * z, z), (.33 - .04 * z, z + .03)], m["veine"], 16)
    vent.crystal("borne_goutte", Vector((.06, 0, 2.3)), .09, .32, m["ambre"])


def cart(m, rng):
    """Charrette du camp, chargée de sacs et d'une bannière roulée."""
    box("charrette_plateau", (0, 0, .85), (2.6, 1.4, .1), m["bois"])
    for s in (-1, 1):
        box(f"charrette_ridelle_{s}", (0, s * .7, 1.08), (2.6, .07, .38), m["bois"])
        ring = [Vector((.55 * math.cos(TAU * i / 16), s * .85, .55 + .55 * math.sin(TAU * i / 16))) for i in range(17)]
        tube(f"charrette_roue_{s}", [ring] + [[Vector((0, s * .85, .55)), ring[k]] for k in (0, 3, 5, 8, 11, 13)], .055, m["bois"], res=1)
    tube("charrette_brancards", [[Vector((1.2, s * .5, .85)), Vector((2.9, s * .4, .35))] for s in (-1, 1)], .06, m["bois"], res=1)
    for i, (x, y) in enumerate(((-.8, -.3), (-.75, .35), (.05, -.05), (.75, .3))):
        _lump(f"charrette_sac_{i}", (x, y, 1.15), (.42, .34, .3), m["toile" if i % 2 else "terre"], i * 2.7, .2, rings=(9, 6))
    tube("charrette_banniere", [[Vector((-1.2, .1, 1.5)), Vector((.2, .05, 1.52)), Vector((1.5, 0, 1.5))]], .1, m["toile_or"], res=1)


def ford_slabs(m, rng, long=8.0):
    """Dalles du gué, huit mètres, au ras de l'eau."""
    n = 7 if F["tour"] > .15 else 4
    for i in range(n):
        for j in range(2):
            loft(f"gue_dalle_{i}_{j}", [(Vector((-long / 2 + long * (i + .5) / n + rng.uniform(-.1, .1), -.75 + 1.5 * j + rng.uniform(-.15, .15), z)), long / n * .44 * k, .62 * k) for z, k in ((-.4, 1.0), (-.03, 1.0), (.02, .92))], m["dalle"], 5, 12)
