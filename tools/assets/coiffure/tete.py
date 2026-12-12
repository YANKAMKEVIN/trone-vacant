"""Lecture de la tête d'un héros pour sa coiffure HD (docs/tech/coiffure.md).

Le crâne vient du visage HD (nœud « Visage », tools/assets/visage) ; le volume de la coiffure,
de la coiffure Meshy détachée par coiffure_a_part.py (nœud « Coiffure »). Tout se fait en
directions depuis le centre de la tête : rayon du crâne et rayon de la coiffure par direction.
"""
from __future__ import annotations

import numpy as np

from meches import unit

# Part du haut de la tête prise pour ajuster la sphère du crâne (m sous le sommet) [D].
CALOTTE = 0.09
# Cône (cosinus) dans lequel on cherche le bord extérieur de la coiffure d'une direction [D].
CONE = float(np.cos(np.radians(5.0)))


def fit_ellipsoid(points: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """Ellipsoïde aux axes du monde (centre, demi-axes) par moindres carrés."""
    x, y, z = points.T
    a = np.stack([x * x, y * y, z * z, x, y, z], axis=1)
    sol, *_ = np.linalg.lstsq(a, np.ones(len(points)), rcond=None)
    q, lin = sol[:3], sol[3:]
    center = -lin / (2.0 * q)
    g = 1.0 + (q * center * center).sum()
    return center, np.sqrt(np.maximum(g / q, 1e-8))


def fit_sphere(points: np.ndarray) -> tuple[np.ndarray, float]:
    """Sphère des moindres carrés (centre, rayon)."""
    a = np.hstack([2.0 * points, np.ones((len(points), 1))])
    b = (points ** 2).sum(axis=1)
    sol, *_ = np.linalg.lstsq(a, b, rcond=None)
    center = sol[:3]
    return center, float(np.sqrt(sol[3] + center @ center))


def head_center(face_pos: np.ndarray) -> np.ndarray:
    top = face_pos[:, 1].max()
    cap = face_pos[face_pos[:, 1] > top - CALOTTE]
    center, _ = fit_sphere(cap)
    return center


def nearest_distance(points: np.ndarray, ref: np.ndarray) -> np.ndarray:
    return np.linalg.norm(points - ref[nearest(points, ref)], axis=1)


def nearest(points: np.ndarray, ref: np.ndarray, chunk: int = 2048) -> np.ndarray:
    """Indice du point de [ref] le plus proche de chaque point (force brute par paquets)."""
    out = np.empty(len(points), dtype=np.int64)
    for i in range(0, len(points), chunk):
        p = points[i:i + chunk]
        d = (p * p).sum(1)[:, None] - 2.0 * p @ ref.T + (ref * ref).sum(1)[None, :]
        out[i:i + chunk] = np.argmin(d, axis=1)
    return out


# Au-delà de cet angle (cosinus) du sommet du visage le plus proche, le crâne est un trou (la
# coiffure Meshy y était la seule surface) : on prend l'ellipsoïde du crâne, jamais au-dessus de la coiffure Meshy [D].
TROU = float(np.cos(np.radians(4.0)))


class Tete:
    """Crâne (visage HD) et volume de la coiffure Meshy, vus depuis le centre de la tête."""

    def __init__(self, face_pos: np.ndarray, hair_pos: np.ndarray, top_gap: float = 0.02):
        # Crâne sous la coiffure : la coiffure Meshy y était la seule surface (trou du visage).
        # Ellipsoïde ajusté sur le bord du trou (visage à moins de 1 cm de la coiffure), le bas
        # de la coiffure (tempes et nuque, collés au crâne) et un sommet [top_gap] sous le haut.
        # Morceaux égarés de la coiffure Meshy (loin de la tête) écartés d'abord.
        rough = np.array([face_pos[:, 0].mean(), face_pos[:, 1].max() - 0.08, face_pos[:, 2].mean()])
        hair_pos = hair_pos[np.linalg.norm(hair_pos - rough, axis=1) < 0.2]
        ring = face_pos[nearest_distance(face_pos, hair_pos) < 0.01]
        if len(ring) < 8:
            ring = face_pos[face_pos[:, 1] > face_pos[:, 1].max() - CALOTTE]
        low = hair_pos[hair_pos[:, 1] < ring[:, 1].mean() + 0.02]
        top = np.array([ring[:, 0].mean(), hair_pos[:, 1].max() - top_gap, ring[:, 2].mean()])
        weighted = np.vstack([ring, low, np.repeat(top[None], max((len(ring) + len(low)) // 3, 4), axis=0)])
        self._ell_c, self._ell_a = fit_ellipsoid(weighted)
        self.center = self._ell_c.copy()
        rel = face_pos - self.center
        self._skull_dir = unit(rel)
        self._skull_r = np.linalg.norm(rel, axis=1)
        rel_h = hair_pos - self.center
        self._hair_dir = unit(rel_h)
        self._hair_r = np.linalg.norm(rel_h, axis=1)

    def scalp(self, dirs: np.ndarray) -> np.ndarray:
        """Rayon du crâne dans chaque direction (moyenne des trois sommets les plus alignés)."""
        out = np.empty(len(dirs))
        for i in range(0, len(dirs), 1024):
            dot = dirs[i:i + 1024] @ self._skull_dir.T
            best = np.argpartition(-dot, 3, axis=1)[:, :3]
            face = self._skull_r[best].mean(axis=1)
            align = np.take_along_axis(dot, best[:, :1], axis=1)[:, 0]
            # Fondu du visage vers l'ellipsoïde au bord du trou laissé par la coiffure Meshy.
            t = np.clip((align - TROU) / (1.0 - TROU) * 4.0, 0.0, 1.0)
            ell = self.ellipsoid(dirs[i:i + 1024])
            hull = self.hull(dirs[i:i + 1024])
            ell = np.where(hull > 0, np.minimum(ell, hull - 0.002), ell)
            out[i:i + 1024] = face * t + ell * (1.0 - t)
        return out

    def ellipsoid(self, dirs: np.ndarray) -> np.ndarray:
        """Rayon où chaque direction (depuis le centre) sort de l'ellipsoïde du crâne."""
        d = dirs / self._ell_a
        return 1.0 / np.sqrt(np.maximum((d * d).sum(axis=1), 1e-12))

    def hull(self, dirs: np.ndarray) -> np.ndarray:
        """Rayon extérieur de la coiffure Meshy dans chaque direction (0 si aucune)."""
        out = np.zeros(len(dirs))
        for i in range(0, len(dirs), 1024):
            dot = dirs[i:i + 1024] @ self._hair_dir.T
            inside = dot >= CONE
            r = np.where(inside, self._hair_r[None, :], 0.0)
            out[i:i + 1024] = r.max(axis=1)
        return out

    def on_scalp(self, dirs: np.ndarray, lift: float = 0.0) -> np.ndarray:
        return self.center + dirs * (self.scalp(dirs) + lift)[:, None]


def push_out(points: np.ndarray, ref_pos: np.ndarray, ref_nrm: np.ndarray, gap: float) -> np.ndarray:
    """Ressort de la surface (sommets [ref_pos] et normales) les points passés dessous."""
    idx = nearest(points, ref_pos)
    depth = ((points - ref_pos[idx]) * ref_nrm[idx]).sum(axis=1)
    lack = np.maximum(gap - depth, 0.0)
    return points + ref_nrm[idx] * lack[:, None]
