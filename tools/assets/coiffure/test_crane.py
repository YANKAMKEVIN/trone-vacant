"""Tests du crâne refermé sous une coiffure d'un bloc (crane.py, docs/tech/coiffure.md).

Chaque test garde un défaut vu sur Kamé de dos (planche du 2026-12-12) : dents noires à la nuque,
couture de couleur entre deux îles d'UV, dents d'éclairage du dessous, taches claires entre les
locks, masque de cheveux sur la nuque."""
from __future__ import annotations

import sys
import unittest
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import crane  # noqa: E402

# Deux triangles qui couvrent tout le carré d'UV, à plat dans le plan z = 0, tournés vers +Z.
QUAD_POS = np.array([[0, 0, 0], [1, 0, 0], [1, 1, 0], [0, 1, 0]], dtype=np.float64)
QUAD_UV = np.array([[0, 0], [1, 0], [1, 1], [0, 1]], dtype=np.float64)
QUAD_TRI = np.array([[0, 1, 2], [0, 2, 3]])


class FaceTrianglesTest(unittest.TestCase):
    def test_front_is_protected_and_nape_never(self) -> None:
        front = crane.face_triangles(QUAD_POS, QUAD_TRI, np.zeros(2, bool), 0.5, -0.2)
        self.assertTrue(front.all())
        back = crane.face_triangles(QUAD_POS, QUAD_TRI[:, ::-1], np.ones(2, bool), 0.5, -0.2)
        self.assertFalse(back.any(), "la nuque (normale vers -Z) n'est jamais protégée")


class OffFaceDarkTest(unittest.TestCase):
    def test_dark_texels_outside_the_face_only(self) -> None:
        image = np.full((8, 8, 3), 0.45)
        image[1, 1] = 0.0
        none = np.zeros(2, bool)
        mask = crane.off_face_dark(image, QUAD_UV, QUAD_TRI, none, "714839", 0.8, 0)
        self.assertTrue(mask[1, 1])
        self.assertEqual(int(mask.sum()), 1)
        protected = crane.off_face_dark(image, QUAD_UV, QUAD_TRI, np.ones(2, bool), "714839", 0.8, 0)
        self.assertFalse(protected.any(), "le noir des yeux et des sourcils reste")


class InpaintTest(unittest.TestCase):
    def test_hole_takes_the_neighbour_colour(self) -> None:
        image = np.zeros((32, 32, 3))
        image[...] = [0.44, 0.28, 0.22]
        mask = np.zeros((32, 32), bool)
        mask[10:20, 5:25] = True
        image[mask] = 0.0
        out = crane.inpaint(image, mask)
        np.testing.assert_allclose(out[mask], [[0.44, 0.28, 0.22]] * int(mask.sum()), atol=1e-6)
        np.testing.assert_array_equal(out[~mask], image[~mask])

    def test_box_blur_keeps_the_sum(self) -> None:
        a = np.zeros((9, 9))
        a[4, 4] = 9.0
        self.assertAlmostEqual(float(crane._box_blur(a, 1).sum()), 9.0)


class SkinMaskTest(unittest.TestCase):
    def test_painted_hair_becomes_skin(self) -> None:
        mask = np.zeros((4, 4, 3))
        mask[0, 0] = [0, 1, 0]  # cheveux peints
        mask[1, 1] = [1, 0, 0]
        repainted = np.zeros((8, 8), bool)
        repainted[4:6, 4:6] = True
        out = crane.skin_mask(mask, repainted)
        self.assertEqual(out[..., 1].max(), 0.0)
        self.assertEqual(out[0, 0, 0], 1.0)
        self.assertEqual(out[2, 2, 0], 1.0)
        self.assertEqual(out[3, 0, 0], 0.0)


class RasterizeTest(unittest.TestCase):
    def test_values_are_interpolated(self) -> None:
        texels, vals = crane.rasterize(QUAD_UV, QUAD_TRI, QUAD_POS, (16, 16))
        self.assertGreater(len(texels), 200)
        expected = (texels[:, ::-1] + 0.5) / 16.0  # x = colonne, y = ligne
        np.testing.assert_allclose(vals[:, :2], expected, atol=0.08)


class BakeScalpTest(unittest.TestCase):
    def test_two_uv_islands_meet_without_seam(self) -> None:
        """Deux triangles voisins en 3D, sur deux îles d'UV peintes de tons différents : près de la
        coiffure, ils prennent la même peau lissée en 3D (plus de couture en dents de scie)."""
        pos = np.array([[0, 0, 0], [0.01, 0, 0], [0, 0.01, 0], [0.01, 0.01, 0],
                        [0, 0.05, 0], [0.01, 0.05, 0]], dtype=np.float64)
        uv = np.array([[0.05, 0.05], [0.45, 0.05], [0.05, 0.45], [0.95, 0.95], [0.25, 0.2], [0.3, 0.2]])
        tri = np.array([[0, 1, 2], [1, 3, 2]])
        image = np.zeros((64, 64, 3))
        image[:, :32] = [0.40, 0.25, 0.20]
        image[:, 32:] = [0.30, 0.18, 0.14]
        dist = np.array([0.0, 0.0, 0.0, 0.0, 0.05, 0.05])
        out = crane.bake_scalp(image, pos, uv, tri, dist, np.ones(2, bool), 0.02, 0.04, 0.01)
        a = out[int(0.1 * 64), int(0.1 * 64)]
        b = out[int(0.9 * 64), int(0.9 * 64)]
        np.testing.assert_allclose(a, b, atol=1e-6)


class CapTest(unittest.TestCase):
    def cap(self) -> dict:
        pos = np.array([[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 2, 0], [1, 2, 0], [0, 3, 0]], dtype=np.float64)
        return {"pos": pos, "nrm": np.tile([0.0, 1.0, 0.0], (6, 1)),
                "uv": np.zeros((6, 2), np.float32), "w": np.zeros((6, 4), np.float32),
                "tri": np.array([[0, 1, 2], [3, 4, 5]])}

    def test_normals_follow_the_face_near_it(self) -> None:
        cap = self.cap()
        out = crane.match_normals(cap, np.array([[0, 0, 0.0]]), np.array([[0, 0, 1.0]]), 0.5)
        np.testing.assert_allclose(out["nrm"][0], [0, 0, 1], atol=1e-9)
        np.testing.assert_allclose(out["nrm"][5], [0, 1, 0], atol=1e-9)

    def test_wide_uv_triangle_keeps_one_uv(self) -> None:
        cap = self.cap()
        face_pos = np.array([[0, 0, 0.0], [1, 0, 0], [0, 1, 0]])
        face_uv = np.array([[0.1, 0.1], [0.9, 0.9], [0.1, 0.12]])
        out = crane.borrow_uv(cap, face_pos, face_uv, 0.01, 0.05)
        first = out["uv"][:3]
        np.testing.assert_allclose(first, [[0.1, 0.1]] * 3, atol=1e-6)

    def test_split_top_by_height(self) -> None:
        low, top = crane.split_top(self.cap(), 1.5)
        self.assertEqual(len(low["tri"]), 1)
        self.assertEqual(len(top["tri"]), 1)
        self.assertGreater(top["pos"][:, 1].min(), 1.5)

    def test_dark_scalp_uv_is_on_solid_hair(self) -> None:
        tex = np.zeros((32, 32, 4))
        tex[..., :3] = 0.8
        tex[8:24, 8:24] = [0.05, 0.04, 0.03, 1.0]
        u, v = crane.opaque_dark_uv(tex)
        r, c = int(v * 32), int(u * 32)
        self.assertEqual(tex[r, c, 3], 1.0)
        self.assertTrue(11 <= r <= 20 and 11 <= c <= 20, "entouré d'opaque (pas un bord)")


class SmoothNormalsTest(unittest.TestCase):
    def test_selected_vertices_get_the_welded_average(self) -> None:
        """Normales de la nuque en facettes : deux sommets dédoublés au même endroit prennent la
        même normale lisse ; les autres gardent la leur."""
        pos = np.array([[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 0], [0, -1, 0], [1, 0, 0.0]])
        tri = np.array([[0, 1, 2], [3, 4, 5]])
        nrm = np.tile([1.0, 0.0, 0.0], (6, 1))
        sel = np.array([True, False, True, True, False, False])
        out = crane.smooth_normals(pos, nrm, tri, sel)
        np.testing.assert_allclose(out[0], out[3], atol=1e-9)
        np.testing.assert_allclose(out[0], [0, 0, 1], atol=1e-9)
        np.testing.assert_allclose(out[1], [1, 0, 0], atol=1e-9)


class BakeKeepTest(unittest.TestCase):
    def test_keep_preserves_the_painted_face(self) -> None:
        pos = np.array([[0, 0, 0], [0.01, 0, 0], [0, 0.01, 0], [0, 0.1, 0]], dtype=np.float64)
        uv = np.array([[0.0, 0.0], [1.0, 0.0], [0.0, 1.0], [0.9, 0.9]])
        tri = np.array([[0, 1, 2]])
        image = np.zeros((16, 16, 3))
        image[...] = 0.2
        image[14, 14] = 0.9  # peau de référence loin de la coiffure
        dist = np.array([0.0, 0.0, 0.0, 0.07])
        kept = crane.bake_scalp(image, pos, uv, tri, dist, np.ones(1, bool), 0.02, 0.05, 0.02, np.ones(4))
        np.testing.assert_array_equal(kept, image)
        baked = crane.bake_scalp(image, pos, uv, tri, dist, np.ones(1, bool), 0.02, 0.05, 0.02)
        self.assertGreater(float(baked[2, 2, 0]), 0.5)

    def test_no_reference_skin_leaves_the_image(self) -> None:
        image = np.full((8, 8, 3), 0.3)
        pos = np.array([[0, 0, 0], [0.01, 0, 0], [0, 0.01, 0.0]])
        out = crane.bake_scalp(image, pos, QUAD_UV[:3], np.array([[0, 1, 2]]), np.zeros(3),
                               np.ones(1, bool), 0.02, 0.05, 0.02)
        np.testing.assert_array_equal(out, image)


if __name__ == "__main__":
    unittest.main()
