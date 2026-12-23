"""Coiffes et accessoires des habitants des Savanes : python coiffes.py (module bpy).

Origine : l'os qui porte la pièce (tête, haut du dos, hanches) ; le visage regarde -Y. Écrit
assets/personnages/variantes/acc_<nom>.glb, un seul maillage chacun (matière de [KitWind])."""
import math
import os

import bpy  # noqa: F401 (charge mathutils)
from mathutils import Vector

import jeu_savanes
from pieces import TAU, lathe, mesh, painted, polar, tube
from vent import band, crystal

SKULL = (.098, .118)


def _wound(prefix, m, key, turns, z0, z1, wide0, wide1, thick, tilt=.03, back=.02):
    """Étoffe enroulée : des boudins qui montent en spirale autour du crâne."""
    for k in range(turns):
        t = k / max(1, turns - 1)
        z, w = z0 + (z1 - z0) * t, wide0 + (wide1 - wide0) * t
        pts = []
        for i in range(28):
            a = TAU * i / 28
            pts.append(Vector((math.cos(a) * SKULL[0] * w, math.sin(a) * SKULL[1] * w + back * (1 + t),
                               z + math.sin(a + k * 1.9) * tilt + math.sin(a) * tilt * 1.2)))
        tube(f"{prefix}_{k}", [pts], thick * (1 - .12 * (k % 2)), m[key if k % 3 else key], closed=True, res=3)


def _dome(prefix, m, key, z, high, wide, back=.02):
    rings = 7
    verts = [Vector((math.cos(TAU * i / 20) * SKULL[0] * wide * math.cos(k / rings * math.pi / 2),
                     math.sin(TAU * i / 20) * SKULL[1] * wide * math.cos(k / rings * math.pi / 2) + back,
                     z + high * math.sin(k / rings * math.pi / 2))) for k in range(rings + 1) for i in range(20)]
    faces = [(k * 20 + i, k * 20 + (i + 1) % 20, (k + 1) * 20 + (i + 1) % 20, (k + 1) * 20 + i) for k in range(rings) for i in range(20)]
    return mesh(prefix, verts, faces, m[key])


def gele(m, rng):
    """Haut turban de cheffe : indigo et or, un nœud sur le front, un cristal."""
    _dome("gele_fond", m, "soie", .10, .25, 1.22, .035)
    _wound("gele", m, "soie", 6, .105, .335, 1.12, 1.42, .036, .022, .025)
    tube("gele_or", [[Vector((math.cos(a) * SKULL[0] * 1.45, math.sin(a) * SKULL[1] * 1.42 + .03, .185 + math.sin(a) * .05)) for a in [TAU * i / 28 for i in range(28)]]],
         .011, m["laiton"], closed=True)
    for s in (-1, 1):
        verts = [Vector((0, -.145, .19)), Vector((s * .085, -.15, .25)), Vector((s * .10, -.12, .33)), Vector((s * .03, -.125, .29))]
        mesh(f"gele_noeud_{s}", verts, [(0, 1, 2, 3)], m["safran"], False)
    crystal("gele_grain", Vector((0, -.165, .195)), .016, .06, m["cristal"])


def cheche(m, rng):
    """Chèche gris du percepteur : serré sur la coupole, un tour en travers du front, un pan sur la nuque."""
    _dome("cheche_fond", m, "bure", .09, .155, 1.04)
    for k in range(5):
        z = .10 + .029 * k
        w = 1.10 * math.sqrt(max(1 - ((z - .09) / .185) ** 2, .1))
        lean = .010 if k % 2 else -.007
        pts = [Vector((math.cos(a) * SKULL[0] * w, math.sin(a) * SKULL[1] * w + .02,
                       z + math.sin(a) * lean + math.cos(a) * lean * .8)) for a in [TAU * i / 30 for i in range(30)]]
        tube(f"cheche_{k}", [pts], .021 - .0012 * k, m["bure"], closed=True, res=4)
    # Le tour en travers : il part de la tempe et passe par-dessus les autres.
    pts = [Vector((math.cos(a) * SKULL[0] * 1.13, math.sin(a) * SKULL[1] * 1.13 + .02, .135 + math.cos(a) * .038 - math.sin(a) * .006))
           for a in [TAU * i / 30 for i in range(30)]]
    tube("cheche_travers", [pts], .017, m["bure"], closed=True, res=4)
    verts = []
    for k in range(6):
        for s in (-1, 1):
            verts.append(Vector((s * (.05 + .012 * k), .15 + .012 * k, .14 - .075 * k)))
    mesh("cheche_pan", verts, [(2 * k, 2 * k + 1, 2 * k + 3, 2 * k + 2) for k in range(5)], m["bure"])


def cap(m, rng):
    """Calotte brodée des Anciens."""
    _dome("calotte", m, "blanc", .165, .115, 1.06, .02)
    for z, r in ((.17, 1.07), (.20, 1.04)):
        tube("calotte_galon", [[Vector((math.cos(a) * SKULL[0] * r, math.sin(a) * SKULL[1] * r + .02, z)) for a in [TAU * i / 24 for i in range(24)]]], .006, m["laiton"], closed=True)


def straw_hat(m, rng):
    """Chapeau de paille conique, pointe de laiton."""
    ob = lathe("chapeau", [(.30, .15), (.29, .165), (.17, .225), (.085, .30), (.02, .385), (0, .39)], m["paille"], 48)
    ob.location = (0, .02, 0)
    ob = lathe("chapeau_dessous", [(.295, .148), (.10, .20)], m["paille"], 48)
    ob.location = (0, .02, 0)
    for r, z in ((.235, .197), (.13, .262)):
        band("chapeau_cercle", r, .016, .008, m["cuir"]).location = (0, .02, z)
    lathe("chapeau_pointe", [(.03, .355), (.018, .40), (0, .42)], m["laiton"], 16).location = (0, .02, 0)


def _ring_pad(m):
    tube("coussinet", [[polar(TAU * i / 20, .07, .262) + Vector((0, .02, 0)) for i in range(20)]], .022, m["toile"], closed=True)


def head_basket(m, rng):
    """Panier de mil porté sur la tête."""
    _ring_pad(m)
    at = Vector((0, .02, .275))
    lathe("panier", [(.13, 0), (.19, .07), (.215, .14), (.2, .14), (.18, .10)], m["corde"], 36).location = at
    lathe("panier_mil", [(.2, .115), (.12, .175), (0, .205)], m["mil"], 30).location = at
    band("panier_bord", .21, .022, .016, m["bois"]).location = at + Vector((0, 0, .14))


def head_jar(m, rng):
    """Jarre d'eau portée sur la tête, cerclée de laiton."""
    _ring_pad(m)
    at = Vector((0, .02, .275))
    lathe("jarre", [(.06, 0), (.13, .06), (.165, .15), (.14, .24), (.075, .285), (.09, .32), (.07, .32)], m["argile"], 36).location = at
    band("jarre_cercle", .16, .022, .01, m["laiton"]).location = at + Vector((0, 0, .15))
    lathe("jarre_eau", [(.072, .305), (0, .305)], m["eau"], 24).location = at


def shawl(m, rng):
    """Châle de laine brune, croisé sur la poitrine (os du haut du dos)."""
    rows, n, verts = 7, 30, []
    for k in range(rows + 1):
        t = k / rows
        for i in range(n):
            a = TAU * i / n
            rx, ry = .085 + .155 * t ** .7, .085 + .095 * t ** .8
            sag = .10 * max(0, -math.sin(a)) * t + .13 * max(0, math.sin(a)) * t
            verts.append(Vector((math.cos(a) * rx * (1 + .03 * math.sin(7 * a + 2 * k)), math.sin(a) * ry + .012, .20 - .17 * t - sag)))
    mesh("chale", verts, [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for k in range(rows) for i in range(n)], m["laine"])
    crystal("chale_broche", Vector((.0, -.175, .02)), .014, .045, m["cristal"])


def gourd(m, rng):
    """Calebasse pendue à la hanche."""
    lathe("calebasse", [(0, -.20), (.075, -.17), (.095, -.10), (.055, -.03), (.035, .02), (.04, .05), (0, .05)], m["ocre"], 28).location = (.2, -.02, .02)
    band("calebasse_lien", .05, .015, .01, m["cuir"]).location = (.2, -.02, 0)


def headband(m, rng):
    """Bandeau de guerre, deux pans noués sur la nuque."""
    pts = lambda r, z: [Vector((math.cos(TAU * i / 26) * SKULL[0] * r, math.sin(TAU * i / 26) * SKULL[1] * r + .02, z + .012 * math.sin(TAU * i / 26))) for i in range(26)]
    for k in range(3):
        tube(f"bandeau_{k}", [pts(1.12, .135 + .016 * k)], .012, m["garance"], closed=True)
    for s in (-1, 1):
        verts = [Vector((s * (.01 + .02 * k) + w * .022, .155 + .018 * k, .14 - .055 * k)) for k in range(4) for w in (-1, 1)]
        mesh(f"bandeau_pan_{s}", verts, [(2 * k, 2 * k + 1, 2 * k + 3, 2 * k + 2) for k in range(3)], m["garance"], False)


def helm(m, rng):
    """Casque de la Lance : cuir bouilli, nervures de laiton, courte crête rouge."""
    _dome("casque", m, "cuir", .12, .17, 1.2, .02)
    ring = [Vector((math.cos(TAU * i / 30) * SKULL[0] * 1.22, math.sin(TAU * i / 30) * SKULL[1] * 1.22 + .02, .125)) for i in range(30)]
    tube("casque_bord", [ring], .013, m["laiton"], closed=True)
    arc = lambda turn: [Vector((math.sin(turn) * math.cos(b) * SKULL[0] * 1.22, -math.cos(turn) * math.cos(b) * SKULL[1] * 1.22 + .02, .12 + .175 * math.sin(b))) for b in [math.pi * i / 16 for i in range(17)]]
    for turn in (0, math.pi / 3, -math.pi / 3):
        tube(f"casque_nervure_{turn:.1f}", [arc(turn)], .008, m["laiton"])
    back = arc(0)[4:15]
    verts = [p + Vector((0, 0, h)) for p in back for h in (0, .065)]
    mesh("casque_crete", verts, [(2 * k, 2 * k + 1, 2 * k + 3, 2 * k + 2) for k in range(len(back) - 1)], m["garance"], False)
    # Garde-nuque.
    neck = [Vector((math.cos(a) * SKULL[0] * r, math.sin(a) * SKULL[1] * r + .02, z)) for a in [math.pi * (.1 + .8 * i / 10) for i in range(11)] for r, z in ((1.2, .125), (1.34, .0))]
    mesh("casque_nuque", neck, [(2 * k, 2 * k + 1, 2 * k + 3, 2 * k + 2) for k in range(10)], m["cuir"], False)


def shield(m, rng):
    """Bouclier ovale de cuir tendu, porté à l'avant-bras gauche (bras le long du corps au repos)."""
    at = lambda u, v, lift: Vector((.055 + lift, v, -.10 + u))  # u : hauteur, v : largeur, lift : vers le dehors
    rings, n, verts = 5, 28, []
    for k in range(rings + 1):
        r = k / rings
        for i in range(n):
            a = TAU * i / n
            verts.append(at(math.cos(a) * .52 * r, math.sin(a) * .29 * r, .07 - .07 * r ** 2))
    mesh("bouclier", verts, [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for k in range(rings) for i in range(n)], m["garance"])
    edge = lambda r, z: [at(math.cos(TAU * i / 34) * .52 * r, math.sin(TAU * i / 34) * .29 * r, z) for i in range(34)]
    tube("bouclier_bord", [edge(1, .0)], .017, m["laiton"], closed=True)
    tube("bouclier_cercle", [edge(.55, .054)], .009, m["laiton"], closed=True)
    ob = lathe("bouclier_bosse", [(.075, 0), (.06, .035), (0, .06)], m["laiton"], 24)
    ob.location, ob.rotation_euler = at(0, 0, .065), (0, math.pi / 2, 0)
    for s in (-1, 1):
        verts = [at(s * .24, -.05, .066), at(s * .40, 0, .04), at(s * .24, .05, .066), at(s * .17, 0, .072)]
        mesh(f"bouclier_losange_{s}", [v + Vector((.008, 0, 0)) for v in verts], [(0, 1, 2, 3)], m["blanc"], False)


def war_drum(m, rng):
    """Tambour de guerre porté au ventre, sangle au cou (os des hanches)."""
    lathe("tambour", [(.10, -.16), (.17, -.05), (.21, .08), (.2, .2), (.185, .205), (0, .21)], m["bois"], 34).location = (0, -.33, 0)
    lathe("tambour_peau", [(.2, .19), (.19, .212), (0, .218)], m["toile"], 34).location = (0, -.33, 0)
    band("tambour_cercle", .207, .03, .012, m["laiton"]).location = (0, -.33, .17)
    cords = [[Vector((math.cos(TAU * i / 12) * .205, -.33 + math.sin(TAU * i / 12) * .205, .16)), Vector((math.cos(TAU * (i + .5) / 12) * .165, -.33 + math.sin(TAU * (i + .5) / 12) * .165, -.05))] for i in range(12)]
    tube("tambour_cordes", cords, .006, m["corde"])
    tube("tambour_sangle", [[Vector((s * .19, -.26, .18)), Vector((s * .17, -.16, .36)), Vector((s * .09, -.02, .52))] for s in (-1, 1)], .014, m["cuir"])


def pelt(m, rng):
    """Dépouille de hyène sur les épaules du chef des déserteurs (os du haut du dos)."""
    rows, n, verts = 6, 26, []
    for k in range(rows + 1):
        t = k / rows
        for i in range(n):
            a = math.pi * (-.12 + 1.24 * i / (n - 1))
            jag = .045 * (i % 3 == 0) * (k == rows)
            verts.append(Vector((math.cos(a) * (.10 + .19 * t ** .6), math.sin(a) * (.08 + .13 * t ** .7) + .02, .19 - .52 * t * max(.25, math.sin(max(0, a))) - jag)))
    mesh("depouille", verts, [(k * n + i, k * n + i + 1, (k + 1) * n + i + 1, (k + 1) * n + i) for k in range(rows) for i in range(n - 1)], m["fourrure"])
    for s in (-1, 1):
        ob = lathe(f"depouille_patte_{s}", [(.045, 0), (.05, -.1), (.03, -.2), (0, -.24)], m["fourrure"], 14)
        ob.location = (s * .15, -.12, .12)
        tube(f"depouille_griffes_{s}", [[Vector((s * .15 + d, -.12, -.1)), Vector((s * .15 + d * 1.3, -.14, -.15))] for d in (-.022, 0, .022)], .006, m["blanc"])


PIECES = {"bandeau": headband, "casque": helm, "bouclier": shield, "tambour": war_drum, "depouille": pelt, "gele": gele, "cheche": cheche, "calotte": cap, "chapeau": straw_hat, "panier": head_basket, "jarre": head_jar, "chale": shawl, "calebasse": gourd}


def extra(m):
    m["soie"] = painted("soie", "2c2f78", "5157b4", .6, 9)
    m["laine"] = painted("laine", "553522", "86583a", .95, 12)
    m["paille"] = painted("paille", "a07a3e", "dcb96e", .9, 7)
    m["garance"] = painted("garance", "6a1f1a", "a5392c", .85, 8)
    m["fourrure"] = painted("fourrure", "4a3a28", "9a7c54", .98, 16)
    m["cuir"] = painted("cuir", "3a2418", "6a4329", .7, 8)
    return m


if __name__ == "__main__":
    jeu_savanes.OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/personnages/variantes")
    import sys
    for name, build in ((n, PIECES[n]) for n in (sys.argv[1:] or PIECES)):
        jeu_savanes.export("acc_" + name, lambda m, rng, b=build: b(extra(m), rng), 3, ("rien",), False, (("haut", ""),))
