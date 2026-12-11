"""Tests de l'outil « Visage HD » (lot B3, docs/tech/visage.md).

python3 -m unittest discover tools/assets/visage -p "test_*.py"
"""
from __future__ import annotations

import sys
import unittest
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from cuisson import agreement, uv_raster  # noqa: E402
from maillage import boundary_vertices, head_uv, subdivide, weld  # noqa: E402
from raster import bilinear  # noqa: E402


def octahedron() -> tuple[np.ndarray, np.ndarray]:
    pos = np.array([[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]], float)
    tri = np.array([[0, 2, 4], [2, 1, 4], [1, 3, 4], [3, 0, 4],
                    [2, 0, 5], [1, 2, 5], [3, 1, 5], [0, 3, 5]])
    return pos, tri


class SubdivisionTest(unittest.TestCase):
    def test_four_triangles_per_triangle(self) -> None:
        pos, tri = octahedron()
        nrm = pos.copy()
        corners = np.zeros((len(tri), 3, 2), np.float32)
        out = subdivide(pos, nrm, {"w": np.ones((6, 1))}, tri, np.zeros(6, bool), corners)
        self.assertEqual(len(out[3]), 4 * len(tri))
        self.assertEqual(len(out[5]), 4 * len(tri))
        self.assertEqual(len(out[0]), 6 + 12)

    def test_boundary_stays_straight(self) -> None:
        """Le bord du visage ne bouge pas : sinon une fente s'ouvre avec le cou du corps."""
        pos, tri = octahedron()
        half = tri[:4]  # la moitié haute : un bord sur l'équateur
        locked = boundary_vertices(half, 6)
        self.assertTrue(locked[[0, 1, 2, 3]].all())
        self.assertFalse(locked[4])
        corners = np.zeros((4, 3, 2), np.float32)
        new_pos, _, _, new_tri, new_locked, _ = subdivide(pos, pos.copy(), {}, half, locked, corners)
        for v in np.flatnonzero(new_locked[6:]) + 6:
            self.assertAlmostEqual(abs(new_pos[v]).sum(), 1.0, places=6)  # sur le carré du bord
            self.assertAlmostEqual(new_pos[v, 2], 0.0, places=6)

    def test_inner_midpoints_bulge(self) -> None:
        """Tessellation de Phong : les milieux intérieurs sortent vers la sphère."""
        pos, tri = octahedron()
        corners = np.zeros((8, 3, 2), np.float32)
        new_pos = subdivide(pos, pos.copy(), {}, tri, np.zeros(6, bool), corners)[0]
        radius = np.linalg.norm(new_pos[6:], axis=1)
        self.assertTrue((radius > np.sqrt(0.5) + 0.05).all())


class UvTest(unittest.TestCase):
    def test_weld_merges_seam_duplicates(self) -> None:
        pos = np.array([[0, 0, 0], [1, 0, 0], [0, 1, 0], [1, 0, 0]], float)
        first, tri = weld(pos, np.array([[0, 1, 2], [3, 2, 0]]))
        self.assertEqual(len(first), 3)
        self.assertEqual(tri[0, 1], tri[1, 0])

    def test_seam_triangles_do_not_wrap(self) -> None:
        """Aucun triangle ne traverse la carte d'un bord à l'autre (traînées derrière la tête)."""
        pos, tri = octahedron()
        for _ in range(2):
            pos, _, _, tri, _, _ = subdivide(pos, pos.copy(), {}, tri, np.zeros(len(pos), bool),
                                             np.zeros((len(tri), 3, 2), np.float32))
            pos /= np.linalg.norm(pos, axis=1, keepdims=True)
        uv, new_tri, extra = head_uv(pos, tri, np.zeros(3))
        self.assertGreater(len(extra), 0)
        span = uv[new_tri, 0].max(axis=1) - uv[new_tri, 0].min(axis=1)
        all_pos = np.concatenate([pos, pos[extra]])
        off_pole = (np.hypot(all_pos[new_tri, 0], all_pos[new_tri, 2]) > 0.3).all(axis=1)
        self.assertLess(span[off_pole].max(), 0.5)
        self.assertTrue(((uv[:, 1] >= 0) & (uv[:, 1] <= 1)).all())

    def test_bilinear_repeats_past_one(self) -> None:
        image = np.zeros((4, 4, 3), np.float32)
        image[:, 0] = 1.0
        a = bilinear(image, np.array([[0.125, 0.5]]))
        b = bilinear(image, np.array([[1.125, 0.5]]))
        np.testing.assert_allclose(a, b)


class BakeTest(unittest.TestCase):
    def test_outer_shell_wins(self) -> None:
        """Bug de Sékou : une coque intérieure (bouche, doublure) écrasait la peau dans la carte."""
        uv = np.array([[0.1, 0.1], [0.9, 0.1], [0.5, 0.9]] * 2, np.float32)
        tri = np.array([[0, 1, 2], [3, 4, 5]])
        for outer in (0, 1):
            radius = np.full(6, 0.05)
            radius[tri[outer]] = 0.1
            tri_id, _ = uv_raster(uv, tri, 32, 32, radius)
            self.assertEqual(int(tri_id[12, 16]), outer)

    def test_paint_under_chin_keeps_collar(self) -> None:
        """Bug d'Alma et Ndoumbé : la repeinture mettait de la peau sur le col."""
        base = np.array([[0.8, 0.6, 0.1], [0.8, 0.6, 0.1]])
        skin = np.array([[0.45, 0.3, 0.2], [0.45, 0.3, 0.2]])
        w = agreement(skin, base, np.array([0.0, 1.0]))
        self.assertAlmostEqual(w[0], 1.0)  # au-dessus du menton : la repeinture gagne
        self.assertLess(w[1], 0.05)  # sous le menton : le col reste
        near = agreement(base + 0.02, base, np.array([1.0, 1.0]))
        self.assertGreater(near.min(), 0.9)


if __name__ == "__main__":
    unittest.main()
