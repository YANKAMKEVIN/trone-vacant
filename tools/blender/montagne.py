"""Pièces des Monts, d'après CH2_PASSE_MATIN et CH1_COUR_ARMES_MATIN : palissade
de pieux, stèle à runes vertes, cercle d'entraînement ratissé, poteau de frappe
cordé ; pour la Gorge aux échos, bouche de grotte et guirlandes de lianes. Les hautes parois de la passe reprennent la paroi moussue (`source.py`), en plus grand.

Usage : blender -b -P tools/blender/montagne.py -- <dossier de sortie> [pièce…]
"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import atelier as a  # noqa: E402
from interieurs import bois, bois_clair, pierre, vannerie  # noqa: E402
from source import mousse, roche_moussue as roche  # noqa: E402


def cercle(rayon, z, n, phase=0.0):
    return [(rayon * math.cos(math.tau * i / n + phase), rayon * math.sin(math.tau * i / n + phase), z)
            for i in range(n + 1)]


def palissade():
    """Pieux aiguisés liés par deux traverses ; 3 m."""
    rng = random.Random(21)
    for i in range(11):
        x = -1.4 + 0.28 * i
        h = rng.uniform(1.15, 1.5)
        lean = rng.uniform(-0.06, 0.06)
        a.barre([(x, 0, -0.1), (x + lean, rng.uniform(-0.05, 0.05), h - 0.22), (x + lean * 1.3, 0, h)],
                [0.085, 0.075, 0.004], bois(), cotes=6, lisse=False)
    for z in (0.35, 0.85):
        a.barre([(-1.55, -0.1, z), (0.0, -0.11, z + 0.03), (1.55, -0.1, z)], 0.045, bois_clair(), cotes=5)


def stele():
    """Pierre levée gravée de runes qui luisent ; 2,2 m."""
    pierre_runes = a.matiere("stele", "7c8078", "3e423e", grain=(4.0, 4.0, 4.0), detail=8.0)
    contour = [(-0.42, 0.0), (0.42, 0.0), (0.36, 1.2), (0.3, 1.85), (0.08, 2.2), (-0.2, 2.08), (-0.38, 1.6)]
    n = len(contour)
    verts = [(x, -0.16, z) for x, z in contour] + [(x * 0.9, 0.16, z * 0.98) for x, z in contour]
    faces = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))]
    faces += [(i, i + n, (i + 1) % n + n, (i + 1) % n) for i in range(n)]
    a.objet("stele", verts, faces, pierre_runes)
    rune = a.lueur("rune", "5fe0b0", 1.6)
    y = -0.175
    ring = [(0.16 * math.cos(t), y, 1.5 + 0.16 * math.sin(t)) for t in (math.tau * i / 14 for i in range(15))]
    a.barre(ring, 0.017, rune, cotes=4)
    a.barre([(0, y, 1.4), (0, y, 1.62)], 0.017, rune, cotes=4)
    for k, z in enumerate((1.1, 0.82, 0.54)):
        a.barre([(-0.12, y, z), (0.02, y, z + 0.14), (0.12, y, z + (0.02 if k % 2 else 0.12))], 0.015, rune,
                cotes=4)
    for x, z in ((0.3, 0.04), (-0.34, 0.03), (0.05, 2.16)):
        a.tourne([(0.04, 0), (0.17, 0.04), (0.03, 0.11)], (x, -0.12, z),
                 a.matiere("mousse", "7f9a3a", "40581c", grain=(12.0, 12.0, 12.0)), cotes=7)


def cercle_entrainement():
    """Aire ronde ratissée en sillons concentriques, bordée de pierres ; 9 m."""
    sable = a.matiere("sable_ratisse", "d9bb8a", "b89568", grain=(6.0, 6.0, 6.0))
    creux = a.matiere("sillon", "a4825a", "7e6040", grain=(6.0, 6.0, 6.0))
    n = 64
    a.objet("aire", [(4.2 * math.cos(math.tau * i / n), 4.2 * math.sin(math.tau * i / n), 0.015) for i in range(n)],
            [tuple(range(n))], sable)
    for k in range(1, 12):
        r = 0.35 * k
        verts, faces = [], []
        for radius in (r - 0.045, r + 0.045):
            verts += [(radius * math.cos(math.tau * i / n), radius * math.sin(math.tau * i / n), 0.02)
                      for i in range(n)]
        for i in range(n):
            faces.append((i, (i + 1) % n, (i + 1) % n + n, i + n))
        a.objet("sillon", verts, faces, creux)
    rng = random.Random(33)
    for i in range(54):
        t = math.tau * i / 54
        a.bloc((0.42, 0.26 + rng.uniform(-0.04, 0.04), 0.1), (4.38 * math.cos(t), 4.38 * math.sin(t), 0.04),
               pierre(), 0.04, rot=(0, 0, t + math.pi / 2))


def poteau_corde():
    """Poteau de frappe : tronc, manchons de corde, bras de bois ; 1,8 m."""
    a.tourne([(0.2, 0), (0.17, 0.08), (0.14, 1.65), (0.15, 1.72), (0.11, 1.8)], (0, 0, 0), bois(), cotes=10)
    for base, turns in ((0.55, 7), (1.15, 8)):
        for k in range(turns):
            a.barre(cercle(0.168 - k * 0.001, base + 0.045 * k, 14), 0.025, vannerie(), cotes=4)
    for x, y, z in ((0.34, 0, 1.0), (-0.3, 0.1, 0.45), (0, -0.34, 1.48)):
        a.barre([(0, 0, z), (x, y, z + 0.03)], [0.05, 0.035], bois_clair(), cotes=6)


def arche_grotte():
    """Bouche de grotte : arche de roches autour d'un fond noir ; 6,4 × 5,6 m."""
    rng = random.Random(41)
    noir = a.matiere("antre", "14140f", "050504")
    contour = [(2.4 * math.cos(math.pi * i / 12), 4.4 * math.sin(math.pi * i / 12)) for i in range(13)]
    a.objet("antre", [(x, 0.5, z) for x, z in contour], [tuple(range(13))], noir)
    for i, (x, z) in enumerate(contour):
        for k in range(3):
            s = rng.uniform(0.55, 1.0)
            a.tourne([(0.2 * s, -0.8 * s), (0.95 * s, -0.3 * s), (0.85 * s, 0.35 * s), (0.2 * s, 0.75 * s)],
                     (x * 1.16 + rng.uniform(-0.35, 0.35), rng.uniform(-0.25, 0.3) + k * 0.25,
                      max(z * 1.07 + rng.uniform(-0.3, 0.4), 0.0)), roche() if (i + k) % 3 else mousse(), cotes=7)
    for _ in range(9):
        x = rng.uniform(-1.9, 1.9)
        top = 4.4 * math.sqrt(1.0 - (x / 2.4) ** 2)
        a.barre([(x, -0.3, top + 0.3), (x + 0.08, -0.45, top - rng.uniform(0.3, 0.9)),
                 (x, -0.35, top - rng.uniform(1.0, 2.1))], [0.05, 0.03, 0.004], mousse(), cotes=3, lisse=False)


def lianes():
    """Lianes en guirlande avec leurs feuilles, à tendre entre deux arbres ; 10 m."""
    rng = random.Random(43)
    for k, (depth, drop, lift) in enumerate(((0.0, 1.9, 0.0), (0.5, 1.1, 0.5), (-0.4, 2.6, 0.9))):
        points = []
        for i in range(17):
            t = i / 16.0
            x = -5.0 + 10.0 * t
            points.append((x, depth, lift - drop * 4.0 * t * (1.0 - t)))
        a.barre(points, [0.07] + [0.05] * 15 + [0.07], bois(), cotes=4)
        for x, y, z in points[1:-1:2]:
            length = rng.uniform(0.3, 1.5)
            a.barre([(x, y, z), (x + 0.06, y, z - length * 0.6), (x, y, z - length)], [0.03, 0.02, 0.003],
                    mousse(), cotes=3, lisse=False)
            a.tourne([(0.02, -0.06), (0.2, 0.0), (0.02, 0.07)], (x, y, z - 0.05), mousse(), cotes=5)


PIECES = {
    "palissade_pieux": (palissade, 512, 0.6),
    "stele_runes": (stele, 512, 0.5),
    "cercle_entrainement": (cercle_entrainement, 1024, 0.4),
    "poteau_frappe": (poteau_corde, 512, 0.6),
    "arche_grotte": (arche_grotte, 512, 0.6),
    "lianes": (lianes, 512, 0.3),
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
