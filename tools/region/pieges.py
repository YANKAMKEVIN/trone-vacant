"""Creux d'où l'on ne remonte pas : on y tombe depuis un chemin, et aucune pente ne ramène au chemin. Le jeu y ramène le héros
([RegionRescue]). Calcul sur la grille d'un mètre : on descend partout, on ne monte que les pentes tenables."""
import numpy as np

CLIMB = .6  # montée qu’un joueur trouve sans chercher (m par mètre) ; au-delà, le creux compte comme un piège
SIDES = [(0, 1), (0, -1), (1, 0), (-1, 0), (1, 1), (1, -1), (-1, 1), (-1, -1)]


def shifted(a, dj, di, empty):
    out = np.full(a.shape, empty, a.dtype)
    n, m = a.shape
    out[max(0, -dj):n - max(0, dj), max(0, -di):m - max(0, di)] = a[max(0, dj):n + min(0, dj), max(0, di):m + min(0, di)]
    return out


def spread(h, start, rise):
    """Cases atteintes depuis [param start] ; rise(a, b) dit si l'on passe d'une case de hauteur a à sa voisine b."""
    seen = start.copy()
    while True:
        grown = seen.copy()
        for dj, di in SIDES:
            pace = 1.414 if dj and di else 1.0
            grown |= shifted(seen, dj, di, False) & rise(shifted(h, dj, di, np.nan), h, pace)
        if (grown == seen).all():
            return seen
        seen = grown


def traps(h, path):
    """Masque des pièges : atteints depuis un chemin, sans retour à pied."""
    with np.errstate(invalid="ignore"):
        reached = spread(h, path, lambda a, b, p: b - a <= CLIMB * p)
        home = spread(h, path, lambda a, b, p: a - b <= CLIMB * p)  # à rebours : de b on monte vers a
    return reached & ~home
