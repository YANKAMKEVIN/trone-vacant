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
    """Chèche gris du percepteur, un pan sur la nuque."""
    _dome("cheche_fond", m, "bure", .11, .15, 1.1)
    _wound("cheche", m, "bure", 4, .10, .205, 1.08, 1.16, .034, .03)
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


PIECES = {"gele": gele, "cheche": cheche, "calotte": cap, "chapeau": straw_hat, "panier": head_basket, "jarre": head_jar, "chale": shawl, "calebasse": gourd}


def extra(m):
    m["soie"] = painted("soie", "2c2f78", "5157b4", .6, 9)
    m["laine"] = painted("laine", "553522", "86583a", .95, 12)
    m["paille"] = painted("paille", "a07a3e", "dcb96e", .9, 7)
    m["cuir"] = painted("cuir", "3a2418", "6a4329", .7, 8)
    return m


if __name__ == "__main__":
    jeu_savanes.OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/personnages/variantes")
    for name, build in PIECES.items():
        jeu_savanes.export("acc_" + name, lambda m, rng, b=build: b(extra(m), rng), 3, ("rien",), False, (("haut", ""),))
