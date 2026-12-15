"""Terrasses de la Source, d'après CH3_TERRASSES_JOUR : gradins de pierre claire plantés, ruches de
paille sur leurs bancs, et rizières en eau cernées de diguettes.

Usage : blender -b -P tools/blender/terrasses.py -- <dossier de sortie> [pièce…]
"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import atelier as a  # noqa: E402
from interieurs import bois, vannerie  # noqa: E402
from source import mousse, pierre_claire  # noqa: E402


def courbe(x):
    """Les murs s'incurvent vers l'arrière aux deux bouts."""
    return 0.055 * x * x


def buisson(rng, x, y, z, feuille, fleur):
    h = rng.uniform(0.3, 0.55)
    for _ in range(5):
        t, r = rng.uniform(0, math.tau), rng.uniform(0.1, 0.34)
        tip = (x + r * math.cos(t), y + r * math.sin(t), z + h * rng.uniform(0.45, 1.0))
        a.barre([(x, y, z), ((x + tip[0]) / 2, (y + tip[1]) / 2, tip[2] * 0.5 + z * 0.5 + h * 0.4), tip],
                [0.02, 0.1, 0.004], feuille, cotes=3, lisse=False)
    if fleur:
        for _ in range(3):
            a.tourne([(0.01, -0.012), (0.06, 0.01), (0.01, 0.025)],
                     (x + rng.uniform(-0.18, 0.18), y + rng.uniform(-0.18, 0.18), z + h * rng.uniform(0.8, 1.1)),
                     fleur, cotes=4)


def ruche(x, y, z):
    paille = a.matiere("paille", "d8a850", "96701e", grain=(3.0, 3.0, 14.0))
    for dx in (-0.25, 0.25):
        a.bloc((0.1, 0.46, 0.22), (x + dx, y, z + 0.11), bois(), 0.02)
    a.bloc((0.72, 0.56, 0.08), (x, y, z + 0.26), bois(), 0.02)
    a.tourne([(0.27, 0), (0.31, 0.12), (0.3, 0.26), (0.23, 0.42), (0.1, 0.52), (0.02, 0.55)], (x, y, z + 0.3),
             paille, cotes=12)
    for k, r in ((0.14, 0.315), (0.3, 0.29), (0.44, 0.21)):
        a.barre([(x + r * math.cos(math.tau * i / 14), y + r * math.sin(math.tau * i / 14), z + 0.3 + k)
                 for i in range(15)], 0.016, vannerie(), cotes=3)
    a.tourne([(0.01, -0.02), (0.07, 0), (0.01, 0.02)], (x, y - 0.31, z + 0.4),
             a.matiere("trou", "3a2814", "1e1408"), cotes=6)


def gradins():
    """Trois terrasses étagées : mur appareillé, plate-bande, buissons et ruches ; 8 × 4,6 m."""
    rng = random.Random(17)
    teintes = [pierre_claire(), pierre_claire("pierre_ocre", "d8c49c", "9a8260"),
               pierre_claire("pierre_grise", "cfc8b4", "938a74")]
    terre = a.matiere("terreau", "6a4628", "3a2414", grain=(9.0, 9.0, 9.0))
    soubassement = a.matiere("soubassement", "7c8a4a", "57563a", grain=(2.0, 2.0, 2.0), detail=8.0)
    feuilles = [a.matiere("feuille", "6f9a3c", "39601c", grain=(9.0, 9.0, 9.0)),
                a.matiere("feuille_pale", "8fae6a", "567a3a", grain=(9.0, 9.0, 9.0))]
    fleurs = [a.matiere(n, c, s) for n, c, s in (("bleue", "8aa6f0", "5a70c0"), ("blanche", "f4f0e4", "cfc8b0"),
                                                 ("rose", "e88aa8", "b85a78"))]
    for tier in range(3):
        front, base, half = -2.1 + 1.5 * tier, 0.75 * tier, 4.0 - 0.55 * tier
        rows = (0, 1, 2)
        for row in rows:
            x = -half
            while x < half - 0.05:
                w = min(rng.uniform(0.8, 1.3), half - x)
                c = x + w / 2
                a.bloc((w - 0.03, 0.42 + rng.uniform(-0.03, 0.04), 0.23), (c, front + courbe(c), base + 0.12 + row * 0.24),
                       rng.choice(teintes), 0.04, rot=(0, 0, math.atan(0.11 * c)))
                x += w
        x = -half
        while x < half - 0.05:
            w = min(rng.uniform(1.2, 1.7), half - x)
            c = x + w / 2
            a.bloc((w - 0.02, 0.56, 0.11), (c, front + courbe(c), base + 0.77), teintes[0], 0.03,
                   rot=(0, 0, math.atan(0.11 * c)))
            a.bloc((w, 1.2, 0.7), (c, front + courbe(c) + 0.8, base + 0.35), terre, 0.0,
                   rot=(0, 0, math.atan(0.11 * c)))
            x += w
        for side in (-half * 0.66, 0.0, half * 0.66):
            a.bloc((half * 0.7, 1.45, 2.1 + base), (side, front + courbe(side) + 0.85, (base - 2.1) / 2), soubassement, 0.0,
                   rot=(0, 0, math.atan(0.11 * side)))
        x = -half + 0.45
        k = tier * 3
        while x < half - 0.3:
            if not (tier == 1 and abs(abs(x) - 1.8) < 0.65):
                buisson(rng, x, front + courbe(x) + rng.uniform(0.55, 0.85), base + 0.68, feuilles[k % 2],
                        fleurs[k % 3] if k % 3 != 2 else None)
            x += rng.uniform(0.75, 0.95)
            k += 1
        for _ in range(3):
            mx = rng.uniform(-half, half)
            a.tourne([(0.03, 0), (rng.uniform(0.1, 0.2), 0.03), (0.02, 0.08)],
                     (mx, front + courbe(mx) - 0.2, base + rng.choice((0.0, 0.8))), mousse(), cotes=6)
    for x in (-1.8, 1.8):
        ruche(x, -2.1 + 1.5 + courbe(x) + 0.7, 0.75 + 0.7)


def riziere():
    """Quatre bassins de riz : diguettes de terre herbue, eau claire, jeunes pousses ; 8 × 8 m."""
    rng = random.Random(29)
    eau = a.matiere("eau_riziere", "b8d4d0", "8fb4b4", grain=(0.6, 0.6, 0.6))
    digue = a.matiere("diguette", "8f8a4c", "5a5a2a", grain=(7.0, 7.0, 7.0))
    pousse = a.matiere("riz", "a8c850", "6a8a28", grain=(9.0, 9.0, 9.0))
    a.objet("eau", [(-3.9, -3.9, 0.04), (3.9, -3.9, 0.04), (3.9, 3.9, 0.04), (-3.9, 3.9, 0.04)], [(0, 1, 2, 3)], eau)
    a.bloc((8.1, 8.1, 1.4), (0, 0, -0.71), digue, 0.25)
    for line in (-3.9, 0.15, 3.9):
        for along in (True, False):
            points = []
            for i in range(9):
                t = -3.9 + 7.8 * i / 8
                wobble = line + (rng.uniform(-0.18, 0.18) if 0 < i < 8 else 0.0)
                points.append((t, wobble, 0.06) if along else (wobble, t, 0.06))
            a.barre(points, 0.17, digue, cotes=6)
    for qx in (-2.0, 2.05):
        for qy in (-2.0, 2.05):
            if qx > 0 and qy < 0:
                continue
            for i in range(5):
                for j in range(5):
                    x = qx - 1.3 + 0.65 * i + rng.uniform(-0.07, 0.07)
                    y = qy - 1.3 + 0.65 * j + rng.uniform(-0.07, 0.07)
                    for s in (-1, 1):
                        a.barre([(x, y, 0.02), (x + s * 0.07, y + rng.uniform(-0.05, 0.05), rng.uniform(0.2, 0.32))],
                                [0.028, 0.003], pousse, cotes=3, lisse=False)


PIECES = {"gradins_ruches": (gradins, 1024, 0.6), "riziere_eau": (riziere, 512, 0.3)}


def main():
    rest = sys.argv[sys.argv.index("--") + 1:]
    folder, names = os.path.abspath(rest[0]), rest[1:] or list(PIECES)
    os.makedirs(folder, exist_ok=True)
    for name in names:
        build, size, occlusion = PIECES[name]
        a.vider()
        build()
        a.finir(name, os.path.join(folder, name + ".glb"), size, occlusion)


if __name__ == "__main__":
    main()
