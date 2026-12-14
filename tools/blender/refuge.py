"""Pièces du Refuge des Maîtres, d'après CH1_REFUGE_NUIT : charpente rayonnante autour du trou de
fumée, trépied et marmite du foyer, coussins de cuir sur nattes de corde, porte ouverte sur la
nuit des Monts, grande jarre gravée, boucliers au mur.

Usage : blender -b -P tools/blender/refuge.py -- <dossier de sortie> [pièce…]
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import atelier as a  # noqa: E402
from interieurs import bois, bois_clair, pierre, toile, vannerie  # noqa: E402


def fer():
    return a.matiere("fer", "4a4644", "1e1c1c", grain=(12.0, 12.0, 12.0))


def cuir():
    return a.matiere("cuir", "5e3522", "341a0e", grain=(18.0, 18.0, 18.0))


def cercle(rayon, z, n, phase=0.0):
    return [(rayon * math.cos(math.tau * i / n + phase), rayon * math.sin(math.tau * i / n + phase), z)
            for i in range(n + 1)]


def charpente():
    """Charpente sous le plafond : anneau du trou de fumée, sablière octogonale, chevrons ; 9,6 m."""
    a.barre(cercle(1.15, 0.45, 8, math.pi / 8), 0.14, bois(), cotes=4, lisse=False)
    a.barre(cercle(3.3, 0.14, 8, math.pi / 8), 0.17, bois(), cotes=4, lisse=False)
    for i in range(16):
        t = math.tau * i / 16 + math.pi / 16
        c, s = math.cos(t), math.sin(t)
        reach = min(4.8 / max(abs(c), abs(s)), 6.2)
        a.barre([(1.15 * c, 1.15 * s, 0.47), (3.3 * c, 3.3 * s, 0.24), (reach * c, reach * s, 0.06)],
                0.085, bois(), cotes=4, lisse=False)
    for r, z in ((2.2, 0.39), (4.2, 0.18)):
        a.barre(cercle(r, z, 16, math.pi / 16), 0.04, bois_clair(), cotes=4, lisse=False)
    for i in range(8):
        t = math.tau * i / 8 + math.pi / 8
        a.bloc((0.18, 0.18, 0.3), (3.3 * math.cos(t), 3.3 * math.sin(t), 0.05), bois_clair(), 0.03)


def trepied():
    """Trépied de fer et marmite au-dessus des braises ; 1,7 m."""
    for i in range(3):
        t = math.tau * i / 3 + 0.5
        a.barre([(0.72 * math.cos(t), 0.72 * math.sin(t), 0.0), (0.05 * math.cos(t), 0.05 * math.sin(t), 1.7)],
                0.028, fer(), cotes=6)
    for k in range(7):
        a.barre(cercle(0.028, 1.62 - 0.07 * k, 6), 0.008, fer(), cotes=4)
    a.tourne([(0.1, 0.78), (0.24, 0.84), (0.29, 0.98), (0.25, 1.1), (0.2, 1.13), (0.23, 1.17)],
             (0, 0, 0), fer(), cotes=14)
    a.barre([(-0.23, 0, 1.14), (-0.14, 0, 1.3), (0, 0, 1.36), (0.14, 0, 1.3), (0.23, 0, 1.14)],
            0.014, fer(), cotes=5)


def coussin():
    """Natte ronde de corde tressée et coussin de cuir bombé ; 1,3 m."""
    corde = toile("corde", "b9975e", "836538")
    for k in range(9):
        a.barre(cercle(0.08 + 0.068 * k, 0.03, 24), 0.034, corde, cotes=5)
    n = 8
    verts, faces = [], []
    for side in (1, -1):
        base = len(verts)
        for j in range(n + 1):
            for i in range(n + 1):
                u, v = i / n * 2 - 1, j / n * 2 - 1
                puff = max((1 - u ** 4) * (1 - v ** 4), 0.0)
                pinch = 1.0 - 0.07 * (1 - abs(u)) * abs(v) ** 6 - 0.07 * (1 - abs(v)) * abs(u) ** 6
                verts.append((u * 0.34 * pinch, v * 0.34 * pinch, 0.13 + side * (0.012 + 0.085 * puff ** 0.6)))
        for j in range(n):
            for i in range(n):
                p = base + j * (n + 1) + i
                faces.append((p, p + 1, p + n + 2, p + n + 1))
    a.objet("coussin", verts, faces, cuir(), lisse=True)
    a.barre([(-0.34, -0.34, 0.13), (0.34, -0.34, 0.13), (0.34, 0.34, 0.13), (-0.34, 0.34, 0.13),
             (-0.34, -0.34, 0.13)], 0.018, cuir(), cotes=4)


def porte_nuit():
    """Porte ouverte : montants sculptés, linteau, et au-delà la nuit bleue des Monts ; 1,9 × 2,7 m."""
    for x in (-0.86, 0.86):
        a.bloc((0.24, 0.3, 2.5), (x, 0, 1.25), bois(), 0.035)
        for z in (0.35, 1.25, 2.15):
            a.bloc((0.29, 0.35, 0.09), (x, 0, z), bois_clair(), 0.02)
    a.bloc((2.2, 0.34, 0.26), (0, 0, 2.6), bois(), 0.04)
    a.bloc((1.95, 0.4, 0.08), (0, 0, 0.04), pierre(), 0.02)
    ciel = a.lueur("ciel_nuit", "31477e", 1.0)
    a.objet("ciel", [(-0.76, 0.1, 0.08), (0.76, 0.1, 0.08), (0.76, 0.1, 2.48), (-0.76, 0.1, 2.48)],
            [(0, 1, 2, 3)], ciel)
    for name, couleur, y, ridge in (
            ("monts_loin", "223562", 0.08, [1.05, 1.42, 1.18, 1.6, 1.22, 1.3, 1.02]),
            ("monts_pres", "111c38", 0.06, [0.86, 0.72, 1.0, 0.8, 0.92, 0.68, 0.84])):
        pts = [(-0.76 + 1.52 * i / (len(ridge) - 1), y, z) for i, z in enumerate(ridge)]
        verts = [(-0.76, y, 0.08)] + pts + [(0.76, y, 0.08)]
        a.objet(name, verts, [tuple(range(len(verts)))], a.lueur(name, couleur, 1.0))
    lune = [(0.34 + 0.09 * math.cos(math.tau * i / 16), 0.09, 2.05 + 0.09 * math.sin(math.tau * i / 16))
            for i in range(16)]
    a.objet("lune", lune, [tuple(range(16))], a.lueur("lune", "d8e4ff", 1.6))


def grande_jarre():
    """Grande jarre à col, frise gravée ; 1,25 m."""
    terre = a.matiere("jarre_rouge", "9a5230", "5c2c16", grain=(6.0, 6.0, 6.0))
    a.tourne([(0.17, 0), (0.34, 0.14), (0.45, 0.45), (0.43, 0.72), (0.3, 0.95), (0.17, 1.05),
              (0.19, 1.16), (0.25, 1.22), (0.2, 1.25)], (0, 0, 0), terre, cotes=18)
    trait = a.matiere("frise", "d9a760", "a8742f", grain=(10.0, 10.0, 10.0))
    for z, r in ((0.56, 0.458), (0.74, 0.437)):
        a.barre(cercle(r, z, 18), 0.014, trait, cotes=4)
    zig = [((0.452 if i % 2 == 0 else 0.446) * math.cos(math.tau * i / 36),
            (0.452 if i % 2 == 0 else 0.446) * math.sin(math.tau * i / 36),
            0.595 if i % 2 == 0 else 0.705) for i in range(37)]
    a.barre(zig, 0.011, trait, cotes=4)


def bouclier():
    """Bouclier rond de cuir et deux lances croisées, à pendre au mur ; 1,3 × 2,2 m."""
    for x in (-1, 1):
        a.barre([(-0.55 * x, 0.02, -0.05), (0.5 * x, 0.02, 1.95)], 0.022, bois_clair(), cotes=6)
        a.barre([(0.5 * x, 0.02, 1.95), (0.54 * x, 0.02, 2.03), (0.6 * x, 0.02, 2.14)],
                [0.02, 0.055, 0.003], fer(), cotes=4, lisse=False)
    disque = a.tourne([(0.46, 0.0), (0.43, 0.05), (0.3, 0.09), (0.12, 0.11)], (0, 0, 0.95), cuir(), cotes=24)
    disque.rotation_euler = (math.pi / 2, 0, 0)
    bord = [(x, -0.01, 0.95 + y) for x, y, _ in cercle(0.45, 0, 24)]
    a.barre(bord, 0.028, fer(), cotes=5)
    a.barre([(x, -0.09, 0.95 + y) for x, y, _ in cercle(0.26, 0, 20)], 0.016, vannerie(), cotes=4)
    umbo = a.tourne([(0.12, 0.0), (0.09, 0.05), (0.02, 0.085)], (0, -0.1, 0.95), fer(), cotes=12)
    umbo.rotation_euler = (math.pi / 2, 0, 0)


PIECES = {
    "charpente_ronde": (charpente, 1024),
    "trepied_marmite": (trepied, 512),
    "coussin_natte": (coussin, 512),
    "porte_nuit": (porte_nuit, 512),
    "grande_jarre": (grande_jarre, 512),
    "bouclier_lances": (bouclier, 512),
}


def main():
    rest = sys.argv[sys.argv.index("--") + 1:]
    folder, names = os.path.abspath(rest[0]), rest[1:] or list(PIECES)
    os.makedirs(folder, exist_ok=True)
    for name in names:
        build, size = PIECES[name]
        a.vider()
        build()
        a.finir(name, os.path.join(folder, name + ".glb"), size)


if __name__ == "__main__":
    main()
