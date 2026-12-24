"""Forme des fromagers, sans Blender : la pièce ([foret.Fromager]) et les collisions de la région (tools/region/foret.py) lisent la même."""
import math
import random

TAU = math.tau
# Arbres du jeu : graine, rayon, hauteur, portée des contreforts, nombre, hauteur des contreforts.
ARBRES = {
    "fromager": (1, 1.5, 30.0, 3.6, 7, 6.0),
    "fromager_b": (2, 1.25, 27.0, 3.2, 6, 5.0),
    "fromager_c": (4, 1.9, 33.0, 4.4, 8, 7.0),
    "arbre_conseil": (9, 2.2, 30.0, 4.6, 8, 7.5),
    "vieux_fromager": (3, 4.6, 52.0, 9.0, 9, 15.0),
}


def lames(seed, fins):
    rng = random.Random(seed)
    return [(TAU * i / fins + rng.uniform(-.26, .26), rng.uniform(.62, 1.15), rng.uniform(-.25, .25), rng.uniform(.75, 1.25)) for i in range(fins)]


def boites(kind, k=1.0, turn=0.0, tall=3.0):
    """Collisions d'un arbre vu du sol : [(x, z, largeur, profondeur, lacet en degrés)], repère du jeu, arbre à l'origine.

    Une lame s'arrête où elle passe sous la taille d'un homme assis : on enjambe le bout des racines sans buter."""
    seed, r, _, reach, fins, rise = ARBRES[kind]
    out = [(0.0, 0.0, 1.7 * r * k, 1.7 * r * k, math.degrees(turn))]
    for at, size, _, high in lames(seed, fins):
        # Le glTF tourne le repère : l'axe y de Blender devient -z.
        long = r * .9 + reach * size * .80 * max(0, 1 - .7 / rise / high) ** 2.6
        a = -at - turn
        mid = (r * .5 + long) / 2 * k
        out.append((math.cos(a) * mid, math.sin(a) * mid, (long - r * .5) * k, .55 * k, math.degrees(-a)))
    return out
