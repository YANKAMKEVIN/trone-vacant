"""Charpente et mobilier des intérieurs (chapitres 1 à 4), d'après les images cibles
CH3_SOINS_NUIT, CH1_REFUGE_NUIT et CH4_CHAMBRE_NUIT.

Usage : blender -b -P tools/blender/interieurs.py -- <dossier de sortie> [pièce…]
Calcul local et graine fixe : la même commande redonne les mêmes pièces.
"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import atelier as a  # noqa: E402


def bois():
    return a.matiere("bois", "8a5a36", "46291a", grain=(14.0, 14.0, 1.6))


def bois_clair():
    return a.matiere("bois_clair", "a8743f", "6b4526", grain=(2.0, 14.0, 14.0))


def pierre():
    return a.matiere("pierre", "8d8378", "57504a", grain=(9.0, 9.0, 9.0))


def argile():
    return a.matiere("argile", "a9603a", "6e3720", grain=(7.0, 7.0, 7.0))


def argile_brune():
    return a.matiere("argile_brune", "6d4128", "38200f", grain=(7.0, 7.0, 7.0))


def calebasse():
    return a.matiere("calebasse", "d29a48", "9a6426", grain=(5.0, 5.0, 9.0))


def herbe(nom="herbe", clair="8c8a45", sombre="4a4a22"):
    return a.matiere(nom, clair, sombre, grain=(40.0, 40.0, 8.0))


def vannerie():
    return a.matiere("vannerie", "b98a4c", "6a4a26", grain=(6.0, 6.0, 45.0), detail=2.0)


def toile(nom, clair, sombre):
    return a.matiere(nom, clair, sombre, grain=(30.0, 30.0, 30.0), detail=2.0)


def enduit():
    return a.matiere("enduit", "d9c7a6", "b39c78", grain=(4.0, 4.0, 4.0))


def ferme():
    """Ferme de charpente : deux poteaux sur dés de pierre, arbalétrier cintré, liens ; 9 m."""
    for side in (-1, 1):
        x = side * 3.15
        a.bloc((0.46, 0.46, 0.24), (x, 0, 0.12), pierre(), 0.05)
        a.bloc((0.3, 0.3, 2.9), (x, 0, 1.66), bois(), 0.035)
        a.bloc((0.4, 0.4, 0.1), (x, 0, 3.02), bois_clair(), 0.02)
        a.bloc((0.4, 0.4, 0.07), (x, 0, 0.62), bois_clair(), 0.015)
        # Lien courbe vers la poutre, côté nef.
        a.barre([(x, 0, 2.35), (x - side * 0.22, 0, 2.86), (x - side * 0.62, 0, 3.2),
                 (x - side * 1.15, 0, 3.42)], 0.085, bois(), cotes=4, lisse=False)
        # Entretoise vers le mur.
        a.bloc((1.35, 0.2, 0.2), (side * 3.85, 0, 3.18), bois(), 0.025)
        a.barre([(x, 0, 2.55), (side * 3.75, 0, 2.95), (side * 4.3, 0, 3.1)], 0.07, bois(),
                cotes=4, lisse=False)
    arch = []
    for i in range(13):
        u = i / 12.0
        arch.append((-3.35 + 6.7 * u, 0, 3.24 + 0.36 * math.sin(u * math.pi)))
    a.barre(arch, 0.17, bois(), cotes=4, lisse=False)
    for x in (-1.6, 0.0, 1.6):
        a.bloc((0.09, 0.36, 0.05), (x, 0, 3.24 + 0.36 * math.sin((x + 3.35) / 6.7 * math.pi) - 0.14),
               bois_clair(), 0.012)


def jarre(x, y, z, echelle, matiere):
    s = echelle
    a.tourne([(0.07 * s, 0), (0.14 * s, 0.07 * s), (0.15 * s, 0.17 * s), (0.11 * s, 0.26 * s),
              (0.055 * s, 0.3 * s), (0.075 * s, 0.34 * s)], (x, y, z), matiere, cotes=10)


def gourde(x, y, z, s):
    a.tourne([(0.05 * s, 0), (0.13 * s, 0.07 * s), (0.11 * s, 0.17 * s), (0.045 * s, 0.22 * s),
              (0.07 * s, 0.29 * s), (0.02 * s, 0.37 * s)], (x, y, z), calebasse(), cotes=10)


def etagere():
    """Étagère de remèdes contre un mur : trois planches, jarres, calebasses, linge ; 2,2 m."""
    rng = random.Random(11)
    for x in (-1.04, 1.04):
        a.bloc((0.09, 0.42, 1.75), (x, 0, 0.875), bois(), 0.015)
    for z in (0.42, 1.02, 1.62):
        a.bloc((2.22, 0.46, 0.055), (0, 0, z), bois_clair(), 0.012)
        x = -0.88
        while x < 0.9:
            kind = rng.random()
            s = rng.uniform(0.75, 1.15)
            y = rng.uniform(-0.05, 0.08)
            if kind < 0.4:
                jarre(x, y, z + 0.027, s, argile() if rng.random() < 0.6 else argile_brune())
            elif kind < 0.65:
                gourde(x, y, z + 0.027, s)
            elif kind < 0.82:
                a.tourne([(0.06, 0), (0.12, 0.05), (0.13, 0.09)], (x, y, z + 0.027), bois(), cotes=10)
            else:
                for k in range(3):
                    a.bloc((0.2, 0.24, 0.045), (x, y, z + 0.05 + 0.047 * k),
                           toile("lin", "cbbd9c", "a2926f"), 0.018)
            x += rng.uniform(0.27, 0.36)
    jarre(-0.55, -0.02, 0.0, 1.5, argile_brune())
    jarre(0.45, 0.02, 0.0, 1.25, argile())
    a.drap(0.72, 0.5, (0.1, -0.25, 1.05), toile("vert", "6d7a3e", "454f26"))


def panier(x, z, s):
    a.tourne([(0.09 * s, 0), (0.17 * s, 0.09 * s), (0.19 * s, 0.24 * s), (0.2 * s, 0.27 * s),
              (0.17 * s, 0.25 * s)], (x, 0, z), vannerie(), cotes=12)
    anse = [(x + 0.19 * s * math.cos(t), 0, z + 0.26 * s + 0.2 * s * math.sin(t))
            for t in (math.pi * i / 8 for i in range(9))]
    a.barre(anse, 0.014, vannerie(), cotes=5)


def botte(x, z_haut, rng, matiere):
    """Botte d'herbes pendue tête en bas depuis `z_haut`."""
    cord = rng.uniform(0.08, 0.3)
    z = z_haut - cord
    a.barre([(x, 0, z_haut), (x, 0, z)], 0.008, vannerie(), cotes=4)
    for _ in range(16):
        angle = rng.uniform(0, math.tau)
        spread = rng.uniform(0.04, 0.15)
        length = rng.uniform(0.32, 0.55)
        tip = (x + spread * math.cos(angle), spread * math.sin(angle) * 0.7, z - length)
        mid = (x + spread * 0.55 * math.cos(angle), spread * 0.4 * math.sin(angle), z - length * 0.5)
        a.barre([(x, 0, z), mid, tip], [0.012, 0.028, 0.004], matiere, cotes=4)
    a.tourne([(0.035, -0.03), (0.035, 0.03)], (x, 0, z - 0.04), toile("lien", "8f3f2a", "5d2417"), cotes=8)


def herbes():
    """Grappe suspendue : une perche, des bottes d'herbes et deux paniers ; 1,8 m."""
    rng = random.Random(23)
    a.barre([(-0.92, 0, 1.2), (0.92, 0, 1.2)], 0.035, bois(), cotes=6)
    greens = [herbe(), herbe("herbe_seche", "a58b4a", "6b5526"), herbe("herbe_sombre", "5d6b3a", "303a1c")]
    for i, x in enumerate((-0.74, -0.42, -0.12, 0.2)):
        botte(x, 1.18, rng, greens[i % 3])
    a.barre([(0.52, 0, 1.2), (0.52, 0, 0.72)], 0.008, vannerie(), cotes=4)
    panier(0.52, 0.2, 1.0)
    a.barre([(0.82, 0, 1.2), (0.82, 0, 0.92)], 0.008, vannerie(), cotes=4)
    panier(0.82, 0.48, 0.75)
    for x in (-0.84, 0.84):
        a.barre([(x, 0, 1.2), (x, 0, 1.55)], 0.012, vannerie(), cotes=4)


def arc(largeur, naissance, pas=12):
    r = largeur / 2.0
    points = [(-r, 0, 0.0), (-r, 0, naissance)]
    points += [(-r * math.cos(t), 0, naissance + r * math.sin(t))
               for t in (math.pi * i / pas for i in range(1, pas))]
    points += [(r, 0, naissance), (r, 0, 0.0)]
    return points


def claustra(ciel="ffd9a0"):
    """Fenêtre cintrée à treillis de bois sur un ciel de nuit (`ciel`) ; 1,3 × 1,6 m."""
    outline = arc(1.2, 0.9)
    a.barre(outline + [outline[0]], 0.085, enduit(), cotes=6)
    verts = [(x, 0.05, z) for x, _, z in outline]
    a.objet("fond", verts, [tuple(range(len(verts)))], a.lueur("clair", ciel, 1.6))
    r = 0.6
    top = lambda x: 0.9 + math.sqrt(max(r * r - x * x, 0.0))
    for k in range(-4, 5):
        for sign in (-1, 1):
            pts = []
            for i in range(25):
                x = -r + 2 * r * i / 24
                z = sign * x + k * 0.3 + 0.75
                if 0.0 <= z <= top(x):
                    pts.append((x, 0.0, z))
            if len(pts) > 1:
                a.barre([pts[0], pts[-1]], 0.022, bois(), cotes=4, lisse=False)
    a.bloc((1.5, 0.2, 0.09), (0, -0.04, -0.04), bois(), 0.02)


def claustra_lune():
    claustra("6f86d8")


def niche():
    """Niche cintrée : encadrement d'enduit en saillie, tablette et jarres ; 1,7 × 2,3 m."""
    outline = arc(1.5, 1.5)
    a.barre(outline, 0.13, enduit(), cotes=8)
    verts = [(x, 0.08, z) for x, _, z in outline]
    a.objet("fond", verts, [tuple(range(len(verts)))],
            a.matiere("fond_niche", "8a7458", "6a553d", grain=(4.0, 4.0, 4.0)))
    a.bloc((1.45, 0.34, 0.08), (0, -0.05, 0.72), bois_clair(), 0.015)
    jarre(-0.42, -0.05, 0.76, 1.25, argile())
    gourde(0.0, -0.05, 0.76, 1.1)
    jarre(0.4, -0.05, 0.76, 0.95, argile_brune())
    jarre(-0.28, -0.02, 0.0, 1.9, argile_brune())
    jarre(0.34, -0.04, 0.0, 1.55, argile())


def table():
    """Table basse de veille : lampe à huile allumée, bol et calebasse ; 0,75 m."""
    a.bloc((0.78, 0.46, 0.07), (0, 0, 0.3), bois_clair(), 0.02)
    for x in (-0.31, 0.31):
        for y in (-0.16, 0.16):
            a.bloc((0.08, 0.08, 0.27), (x, y, 0.135), bois(), 0.02)
    a.tourne([(0.05, 0), (0.1, 0.035), (0.095, 0.07), (0.045, 0.085)], (-0.16, 0, 0.335), argile(), cotes=12)
    a.tourne([(0.012, 0), (0.028, 0.035), (0.018, 0.075), (0.002, 0.12)], (-0.16, 0, 0.42),
             a.lueur("flamme", "ffb14a", 6.0), cotes=8)
    a.tourne([(0.04, 0), (0.09, 0.05), (0.095, 0.065)], (0.14, -0.06, 0.335), bois(), cotes=12)
    gourde(0.24, 0.08, 0.335, 0.6)


def natte():
    """Natte tissée de couchage, bordure et appui-tête roulé ; 1,25 × 2,1 m."""
    a.bloc((1.25, 2.1, 0.028), (0, 0, 0.014), toile("natte", "d2b47e", "a98656"), 0.008)
    border = toile("bord", "a4552f", "73351c")
    for x in (-0.55, 0.55):
        a.bloc((0.09, 2.06, 0.008), (x, 0, 0.032), border, 0.0)
    for y in (-0.96, -0.82, 0.82, 0.96):
        a.bloc((1.01, 0.07 if abs(y) > 0.9 else 0.035, 0.008), (0, y, 0.032), border, 0.0)
    for i in range(21):
        x = -0.6 + 0.06 * i
        for y in (-1.11, 1.11):
            a.bloc((0.018, 0.12, 0.008), (x, y, 0.008), toile("frange", "c2a878", "94794e"), 0.0)
    a.barre([(-0.5, 0.72, 0.13), (0.5, 0.72, 0.13)], 0.11, toile("appui", "b9a780", "8c7a55"), cotes=12)


PIECES = {
    "ferme_bois": (ferme, 1024),
    "etagere_murale": (etagere, 1024),
    "herbes_suspendues": (herbes, 512),
    "claustra_cintre": (claustra, 512),
    "claustra_lune": (claustra_lune, 512),
    "niche_cintree": (niche, 512),
    "table_veille": (table, 512),
    "natte_tissee": (natte, 512),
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
