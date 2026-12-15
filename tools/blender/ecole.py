"""École des Monts, d'après CH1_ECOLE_JOUR : la grande salle au toit de chaume sur sa terrasse
de pierre, escalier et bannières bleues, rosace pavée de la cour et pics rocheux au loin.

Usage : blender -b -P tools/blender/ecole.py -- <dossier de sortie> [pièce…]
"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import atelier as a  # noqa: E402
from interieurs import bois, pierre  # noqa: E402
from source import mousse, pierre_claire, roche_moussue  # noqa: E402


def chaume():
    return a.matiere("chaume", "cfa25c", "8a6228", grain=(2.0, 2.0, 16.0), detail=8.0)


def toit(cx, cy, z, largeur, profondeur, faite, hauteur):
    """Toit en croupe : avancée basse, faîte court, deux épaisseurs de chaume."""
    for dz, gonfle in ((0.0, 1.0), (0.22, 0.9)):
        w, d = largeur * gonfle / 2.0, profondeur * gonfle / 2.0
        verts = [(cx - w, cy - d, z + dz), (cx + w, cy - d, z + dz), (cx + w, cy + d, z + dz),
                 (cx - w, cy + d, z + dz), (cx - faite / 2, cy, z + hauteur + dz), (cx + faite / 2, cy, z + hauteur + dz)]
        a.objet("toit", verts, [(0, 1, 5, 4), (1, 2, 5), (2, 3, 4, 5), (3, 0, 4)], chaume(), lisse=False)
    a.barre([(cx - faite / 2 - 0.3, cy, z + hauteur + 0.3), (cx + faite / 2 + 0.3, cy, z + hauteur + 0.3)], 0.12,
            bois(), cotes=6)


def mur_pierre(rng, x0, x1, y, z0, z1, teintes):
    z = z0
    while z < z1 - 0.1:
        h = min(0.6, z1 - z)
        x = x0
        while x < x1 - 0.05:
            w = min(rng.uniform(1.1, 1.9), x1 - x)
            a.bloc((w - 0.05, 0.7, h - 0.04), (x + w / 2, y + rng.uniform(-0.05, 0.05), z + h / 2),
                   rng.choice(teintes), 0.06)
            x += w
        z += h


def banniere(x, y, z, hauteur, bleu, blanc):
    a.drap(0.8, hauteur, (x, y, z), bleu, plis=2)
    a.barre([(x - 0.5, y, z), (x + 0.5, y, z)], 0.05, bois(), cotes=5)
    m = z - hauteur * 0.45
    a.objet("embleme", [(x, y - 0.1, m + 0.4), (x + 0.22, y - 0.1, m), (x, y - 0.1, m - 0.4), (x - 0.22, y - 0.1, m)],
            [(0, 1, 2, 3)], blanc)


def grande_salle():
    """Salle haute sur terrasse : soubassement, escalier, murs ocre, toits de chaume ; 17 × 12 m."""
    rng = random.Random(51)
    teintes = [pierre_claire("pierre_ecole", "a8a296", "6a665c"), pierre_claire("pierre_ecole_2", "928c80", "55524a")]
    ocre = a.matiere("torchis_ocre", "d09a58", "a0702e", grain=(2.0, 2.0, 2.0), detail=6.0)
    noir = a.matiere("ouverture", "241a10", "100a06")
    bleu = a.matiere("bleu_ecole", "2e4a8c", "182a58")
    blanc = a.matiere("blanc_ecole", "e8e8ea", "b8bcc4")
    a.bloc((16.4, 4.6, 6.0), (0, 0.4, -0.6), teintes[1], 0.1)
    for x0, x1 in ((-8.3, -1.6), (1.6, 8.3)):
        mur_pierre(rng, x0, x1, -2.1, -3.6, 2.4, teintes)
    for i in range(12):
        a.bloc((3.1, 0.34, 0.2 * (i + 1) + 1.0), (0, -5.6 + 0.32 * i, 0.1 * (i + 1) - 0.5), teintes[0], 0.04)
    for side in (-1.75, 1.75):
        a.barre([(side, -5.8, 0.3), (side, -2.1, 2.75)], 0.22, teintes[1], cotes=6)
    a.bloc((10.0, 3.4, 3.0), (0, 0.5, 3.9), ocre, 0.08)
    a.bloc((1.8, 0.12, 2.2), (0, -1.24, 3.5), noir, 0.02)
    a.bloc((2.3, 0.3, 0.3), (0, -1.28, 4.75), bois(), 0.03)
    for x in (-4.95, -3.1, -1.05, 1.05, 3.1, 4.95):
        a.barre([(x, -1.3, 2.4), (x, -1.3, 5.4)], 0.11, bois(), cotes=6)
    for x in (-4.0, -2.1, 2.1, 4.0):
        a.bloc((0.9, 0.1, 0.8), (x, -1.22, 4.1), noir, 0.01)
        for dz in (-0.45, 0.0, 0.45):
            a.bloc((1.05, 0.16, 0.08), (x, -1.25, 4.1 + dz), bois(), 0.01)
    toit(0, 0.5, 5.35, 12.4, 5.6, 7.0, 2.0)
    for side in (-6.5, 6.5):
        a.bloc((3.0, 3.0, 2.0), (side, 0.6, 3.4), ocre, 0.08)
        a.bloc((0.9, 0.1, 1.4), (side, -0.93, 3.1), noir, 0.01)
        toit(side, 0.6, 4.35, 4.0, 4.2, 1.6, 1.2)
    for x in (-3.0, 3.0):
        banniere(x * 0.82, -1.45, 5.0, 2.0, bleu, blanc)
    for x in (-7.4, 7.4):
        a.barre([(x, -1.9, 2.4), (x, -1.9, 8.4)], 0.09, bois(), cotes=6)
        banniere(x, -2.05, 8.2, 2.6, bleu, blanc)
    for x in [-8.0 + 1.15 * i for i in range(6)] + [2.25 + 1.15 * i for i in range(6)]:
        a.bloc((0.22, 0.22, 0.75), (x, -2.1, 2.75), teintes[0], 0.03)


def rosace():
    """Rosace de la cour : pavés en anneaux ; 4,6 m."""
    rng = random.Random(53)
    teintes = [pierre_claire("pave_ecole", "b8b0a0", "7e786c"), pierre_claire("pave_sombre", "8e887c", "5a564e")]
    a.bloc((0.55, 0.55, 0.05), (0, 0, 0.025), teintes[1], 0.015)
    for k in range(1, 8):
        r, n = 0.3 * k + 0.1, 6 * k + 2
        for i in range(n):
            t = math.tau * (i + 0.5 * (k % 2)) / n
            a.bloc((math.tau * r / n - 0.04, 0.26, 0.045 + rng.uniform(0.0, 0.012)),
                   (r * math.cos(t), r * math.sin(t), 0.025), teintes[(k // 3) % 2], 0.0, rot=(0, 0, t + math.pi / 2))


def pics():
    """Groupe de pics rocheux à ressauts, coiffés de verdure ; 14 × 22 m."""
    rng = random.Random(57)
    for x, y, r, h in ((0.0, 0.0, 4.2, 22.0), (5.2, 1.0, 2.8, 15.0), (-4.6, -0.8, 3.0, 17.0), (2.0, -3.0, 2.0, 9.0)):
        profile = [(r * 1.25, -2.0)]
        for k in range(1, 9):
            t = k / 9.0
            w = r * (1.0 - t * 0.62) * rng.uniform(0.82, 1.15)
            profile += [(w, h * t), (w * 0.86, h * t + h * 0.04)]
        profile.append((r * 0.12, h))
        a.tourne(profile, (x, y, 0.0), roche_moussue(), cotes=11)
        for k in (3, 6, 8):
            w, z = profile[2 * k][0], profile[2 * k][1]
            for _ in range(3):
                t = rng.uniform(0, math.tau)
                s = rng.uniform(0.5, 1.1)
                a.tourne([(0.2 * s, -0.4 * s), (s, 0.0), (0.7 * s, 0.45 * s), (0.1 * s, 0.9 * s)],
                         (x + w * math.cos(t), y + w * math.sin(t), z), mousse(), cotes=6)


PIECES = {
    "grande_salle": (grande_salle, 1024, 0.6),
    "rosace_cour": (rosace, 512, 0.5),
    "pics_rocheux": (pics, 512, 0.5),
}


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
