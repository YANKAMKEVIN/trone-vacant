"""Pièces de Kossa et de la digue, d'après CH4_KOSSA_JOUR et CH4_DIGUE_PLUIE : case ronde sur
pilotis et sa terrasse, ponton de planches, séchoir à filets, banc, clayonnage de la digue,
arbre noueux chargé de mousse, touffe de roseaux dorés.

Usage : blender -b -P tools/blender/pilotis.py -- <dossier de sortie> [pièce…]
"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import atelier as a  # noqa: E402
from interieurs import bois, bois_clair, vannerie  # noqa: E402


def torchis():
    return a.matiere("torchis", "c9824a", "97572c", grain=(3.0, 3.0, 3.0))


def chaume(nom="chaume", clair="c9a65e", sombre="7a5c2c"):
    return a.matiere(nom, clair, sombre, grain=(18.0, 18.0, 2.0))


def bois_mouille():
    return a.matiere("bois_mouille", "7a5c40", "3c2a1a", grain=(14.0, 14.0, 2.0))


def cercle(rayon, z, n, phase=0.0):
    return [(rayon * math.cos(math.tau * i / n + phase), rayon * math.sin(math.tau * i / n + phase), z)
            for i in range(n + 1)]


def jupe(rayon_haut, z_haut, rayon_bas, z_bas, matiere, rng, n=44):
    """Un rang de chaume : cône à la frange irrégulière."""
    verts, faces = [], []
    for i in range(n):
        t = math.tau * i / n
        verts.append((rayon_haut * math.cos(t), rayon_haut * math.sin(t), z_haut))
        r = rayon_bas * rng.uniform(0.95, 1.05)
        z = z_bas + rng.uniform(-0.09, 0.05) - (0.07 if i % 2 else 0.0)
        verts.append((r * math.cos(t), r * math.sin(t), z))
    for i in range(n):
        a0, a1 = i * 2, (i * 2 + 2) % (n * 2)
        faces.append((a0, a0 + 1, a1 + 1, a1))
    a.objet("jupe", verts, faces, matiere)


def case():
    """Case ronde sur pilotis : terrasse, murs d'argile, porte, chaume à trois rangs ; 4,6 m."""
    rng = random.Random(5)
    for r, n in ((2.15, 12), (1.0, 6)):
        for i in range(n):
            t = math.tau * i / n
            a.barre([(r * math.cos(t), r * math.sin(t), -0.1), (r * math.cos(t), r * math.sin(t), 0.98)],
                    0.085, bois_mouille(), cotes=6)
    a.tourne([(2.35, 0.9), (2.35, 1.02)], (0, 0, 0), bois_mouille(), cotes=20)
    for k in range(-9, 10):
        y = k * 0.24
        half = math.sqrt(max(2.38 * 2.38 - y * y, 0.0))
        a.bloc((2 * half, 0.21, 0.06), (0, y, 1.05), bois_clair(), 0.01)
    a.tourne([(1.6, 1.08), (1.68, 1.7), (1.62, 2.5), (1.55, 2.75)], (0, 0, 0), torchis(), cotes=24)
    a.bloc((0.86, 0.16, 1.45), (0, -1.65, 1.8), a.matiere("noir", "241a12", "120c08"), 0.02)
    for x in (-0.5, 0.5):
        a.bloc((0.13, 0.2, 1.55), (x, -1.66, 1.85), bois(), 0.03)
    a.bloc((1.25, 0.24, 0.14), (0, -1.66, 2.62), bois(), 0.03)
    for t in (-0.62, 0.62):
        c, s = math.sin(math.pi + t), math.cos(math.pi + t)
        a.bloc((0.34, 0.1, 0.4), (1.66 * c, 1.66 * s, 2.1), a.matiere("noir", "241a12", "120c08"), 0.02,
               rot=(0, 0, -t))
    jupe(1.3, 3.35, 2.45, 2.5, chaume(), rng)
    jupe(0.75, 3.9, 1.75, 3.1, chaume("chaume_clair", "d8b872", "8a6a34"), rng)
    jupe(0.06, 4.55, 1.1, 3.65, chaume(), rng)
    a.tourne([(0.12, 4.42), (0.16, 4.55), (0.04, 4.75)], (0, 0, 0), bois(), cotes=8)
    for x in (-0.3, 0.3):
        a.barre([(x, -2.95, 0.0), (x, -2.32, 1.08)], 0.045, bois(), cotes=5)
    for k in range(5):
        u = (k + 0.5) / 5.0
        a.bloc((0.62, 0.12, 0.05), (0, -2.95 + 0.63 * u, 1.08 * u), bois_clair(), 0.01)


def ponton():
    """Ponton de planches sur pieux, avec ses piquets de garde ; 1,5 × 4 m."""
    rng = random.Random(9)
    y = -2.0
    while y < 1.95:
        w = rng.uniform(0.2, 0.27)
        a.bloc((1.5 + rng.uniform(-0.08, 0.08), w - 0.025, 0.06), (0, y + w / 2, 0.42), bois_clair(), 0.01,
               rot=(0, 0, rng.uniform(-0.03, 0.03)))
        y += w
    for x in (-0.66, 0.66):
        a.bloc((0.1, 4.0, 0.1), (x, 0, 0.34), bois_mouille(), 0.015)
        for py in (-1.8, 0.0, 1.8):
            a.barre([(x, py, -0.1), (x, py, 0.95)], [0.075, 0.06], bois_mouille(), cotes=6)
        a.barre([(x, -1.8, 0.82), (x, 0.0, 0.7), (x, 1.8, 0.82)], 0.016, vannerie(), cotes=4)


def filets():
    """Séchoir à filets : deux fourches, une perche, le filet et ses flotteurs ; 2,6 × 1,8 m."""
    for x in (-1.3, 1.3):
        a.barre([(x, 0.25, 0.0), (x * 0.99, 0, 1.75)], 0.05, bois_mouille(), cotes=6)
        a.barre([(x, -0.25, 0.0), (x * 0.99, 0, 1.75)], 0.045, bois_mouille(), cotes=6)
    a.barre([(-1.45, 0, 1.7), (1.45, 0, 1.7)], 0.04, bois(), cotes=6)
    maille = a.matiere("filet", "a89a78", "6e6248", grain=(30.0, 30.0, 30.0))
    sag = lambda x: 0.45 + 0.25 * (x / 1.2) ** 2
    for k in range(-20, 21):
        for sign in (-1, 1):
            pts = []
            for i in range(17):
                x = -1.2 + 2.4 * i / 16
                z = sign * (x - k * 0.14) * 1.1 + 1.1
                if sag(x) <= z <= 1.69:
                    pts.append((x, 0.02 * math.sin(3 * x), z))
            if len(pts) > 1:
                a.barre([pts[0], pts[-1]], 0.006, maille, cotes=3, lisse=False)
    a.barre([(x, 0.02 * math.sin(3 * x), sag(x)) for x in (-1.2 + 0.3 * i for i in range(9))], 0.016,
            vannerie(), cotes=4)
    for i in range(7):
        x = -1.05 + 0.35 * i
        a.tourne([(0.02, -0.06), (0.055, 0), (0.02, 0.06)], (x, 0.02 * math.sin(3 * x), sag(x) - 0.04),
                 a.matiere("flotteur", "b0602c", "6e3414"), cotes=6)


def banc():
    """Banc de bois à dossier, autour du fromager ; 1,6 m."""
    for x in (-0.68, 0.68):
        a.bloc((0.12, 0.46, 0.4), (x, 0, 0.2), bois_mouille(), 0.02)
        a.bloc((0.09, 0.09, 0.62), (x, 0.2, 0.62), bois(), 0.02)
    a.bloc((1.6, 0.46, 0.08), (0, 0, 0.44), bois_clair(), 0.02)
    a.bloc((1.6, 0.06, 0.2), (0, 0.22, 0.82), bois_clair(), 0.015)


def clayonnage():
    """Clayonnage de la digue : pieux tordus et branches tressées ; 3 m."""
    rng = random.Random(17)
    for i in range(6):
        x = -1.45 + 0.58 * i
        a.barre([(x, 0, -0.1), (x + rng.uniform(-0.08, 0.08), rng.uniform(-0.05, 0.05), 0.5),
                 (x + rng.uniform(-0.12, 0.12), 0, rng.uniform(0.8, 1.05))],
                [0.06, 0.05, 0.035], bois_mouille(), cotes=5)
    for j, z in enumerate((0.18, 0.36, 0.55, 0.72)):
        pts = []
        for i in range(21):
            x = -1.55 + 0.155 * i
            pts.append((x, 0.075 * math.sin((x + 1.45) / 0.58 * math.pi + j * math.pi), z + rng.uniform(-0.03, 0.03)))
        a.barre(pts, 0.026, bois() if j % 2 else vannerie(), cotes=4)


def arbre_mousse():
    """Arbre noueux des marais, racines apparentes et mousse pendante ; 5,5 m."""
    rng = random.Random(31)
    ecorce = a.matiere("ecorce", "6e5a44", "332619", grain=(9.0, 9.0, 2.5))
    mousse = a.matiere("mousse", "8a9a5a", "4a5830", grain=(30.0, 30.0, 6.0))
    trunk = [(0, 0, 0), (0.18, 0.04, 1.0), (-0.12, 0, 2.0), (0.25, -0.05, 3.0), (0.1, 0, 3.7)]
    a.barre(trunk, [0.42, 0.3, 0.25, 0.2, 0.15], ecorce, cotes=9)
    for i in range(6):
        t = math.tau * i / 6 + 0.3
        c, s = math.cos(t), math.sin(t)
        a.barre([(0.2 * c, 0.2 * s, 0.55), (0.55 * c, 0.55 * s, 0.14), (1.05 * c, 1.05 * s, -0.08)],
                [0.17, 0.11, 0.035], ecorce, cotes=6)
    for start, angle, long, rise in ((2.0, 0.2, 1.9, 1.3), (2.6, 2.9, 2.2, 1.0), (3.0, 4.4, 1.5, 1.5),
                                     (3.5, 1.5, 1.6, 1.1), (3.6, 3.6, 1.3, 1.7), (3.7, 5.6, 1.7, 1.2)):
        base = next(p for p in reversed(trunk) if p[2] <= start)
        c, s = math.cos(angle), math.sin(angle)
        mid = (base[0] + c * long * 0.55, base[1] + s * long * 0.55, start + rise * 0.35)
        tip = (base[0] + c * long, base[1] + s * long, start + rise * rng.uniform(0.7, 1.0))
        a.barre([(base[0], base[1], start), mid, tip], [0.13, 0.08, 0.025], ecorce, cotes=6)
        twig = (mid[0] - s * 0.6, mid[1] + c * 0.6, mid[2] + 0.55)
        a.barre([mid, twig], [0.05, 0.012], ecorce, cotes=4)
        for point in (mid, tip, twig):
            for _ in range(14):
                x = point[0] + rng.uniform(-0.38, 0.38)
                y = point[1] + rng.uniform(-0.38, 0.38)
                z = point[2] + rng.uniform(-0.1, 0.2)
                drop = rng.uniform(0.25, 0.8)
                a.barre([(x, y, z), (x + 0.02, y, z - drop * 0.5), (x, y, z - drop)],
                        [0.03, 0.022, 0.002], mousse, cotes=3, lisse=False)
            a.tourne([(0.05, -0.18), (0.42, -0.04), (0.34, 0.12), (0.06, 0.2)], point, mousse, cotes=8)


def roseaux():
    """Touffe de roseaux dorés ; 1,5 m."""
    rng = random.Random(41)
    teintes = [a.matiere("paille", "d6b562", "8f7330", grain=(8.0, 8.0, 3.0)),
               a.matiere("paille_verte", "a3a04e", "5c5c24", grain=(8.0, 8.0, 3.0))]
    for i in range(52):
        r, t = rng.uniform(0, 0.42), rng.uniform(0, math.tau)
        x, y = r * math.cos(t), r * math.sin(t)
        h = rng.uniform(0.8, 1.5)
        lean = (x * rng.uniform(0.5, 1.1), y * rng.uniform(0.5, 1.1))
        a.barre([(x, y, 0), (x + lean[0] * 0.4, y + lean[1] * 0.4, h * 0.65),
                 (x + lean[0], y + lean[1], h)], [0.014, 0.01, 0.002], teintes[i % 3 == 0], cotes=3,
                lisse=False)
        if i % 5 == 0:
            a.tourne([(0.008, 0), (0.028, 0.06), (0.006, 0.19)], (x + lean[0], y + lean[1], h - 0.05),
                     teintes[0], cotes=5)


PIECES = {
    "case_ronde_pilotis": (case, 1024, 0.6),
    "ponton_planches": (ponton, 512, 0.6),
    "sechoir_filets": (filets, 512, 0.5),
    "banc_bois": (banc, 512, 0.6),
    "clayonnage_digue": (clayonnage, 512, 0.6),
    "arbre_mousse": (arbre_mousse, 1024, 0.45),
    "roseaux_dores": (roseaux, 256, 0.3),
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
