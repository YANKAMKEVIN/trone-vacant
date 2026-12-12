"""Tests de la coiffure modélisée d'un bloc (bloc.py, style « maillage », docs/tech/coiffure.md)."""
from __future__ import annotations

import sys
import unittest
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import bloc  # noqa: E402
import meches  # noqa: E402
from tete import fit_ellipsoid  # noqa: E402

SOURCE = ROOT / "art" / "coiffures" / "kame_locks_meshy.glb"


class FakeTete:
    """Crâne sphérique de rayon [radius] (même interface que tete.Tete pour bloc.lift)."""

    def __init__(self, radius: float) -> None:
        self.center = np.zeros(3)
        self.radius = radius

    def scalp(self, dirs: np.ndarray) -> np.ndarray:
        return np.full(len(dirs), self.radius)


class SourceTest(unittest.TestCase):
    def setUp(self) -> None:
        self.src = bloc.read(SOURCE)

    def test_interleaved_vertices_are_read(self) -> None:
        # Bug du lot : la source allégée par gltf-transform a des sommets entrelacés ; lus sans le
        # pas, les UV sortaient entre -1 et 1 (texture brouillée, rendu figé dans le moteur).
        uv = self.src["uv"]
        self.assertGreaterEqual(uv.min(), 0.0)
        self.assertLessEqual(uv.max(), 1.0)
        self.assertLess(len(self.src["tri"]), 22000)  # budget de la classe « coiffure »

    def test_hair_is_sorted_from_the_mannequin(self) -> None:
        hair = bloc.split(self.src, 0.45)
        self.assertGreater(hair.mean(), 0.8)  # la coiffure fait presque tout le maillage
        y_hair = self.src["pos"][self.src["tri"][hair]][..., 1].mean()
        y_rest = self.src["pos"][self.src["tri"][~hair]][..., 1].mean()
        self.assertGreater(y_hair, y_rest)  # le mannequin (visage, cou) est dessous

    def test_mannequin_skull_is_a_head_not_a_slab(self) -> None:
        # Bug du lot : ajusté sur toute la calotte, l'ellipsoïde dégénérait (un axe à 0,0001).
        hair = bloc.split(self.src, 0.45)
        _, axes = fit_ellipsoid(bloc.skull_of_mannequin(self.src, hair, 0.2))
        self.assertLess(axes.max() / axes.min(), 1.5)


class FitTest(unittest.TestCase):
    def test_lift_puts_every_vertex_above_the_scalp(self) -> None:
        rng = np.random.default_rng(1)
        pts = meches.unit(rng.normal(size=(500, 3))) * rng.uniform(0.05, 0.12, (500, 1))
        out = bloc.lift(FakeTete(0.1), pts, 0.003)
        self.assertGreaterEqual(np.linalg.norm(out, axis=1).min(), 0.103 - 1e-9)
        outside = np.linalg.norm(pts, axis=1) > 0.103
        np.testing.assert_allclose(out[outside], pts[outside])  # ce qui dépasse ne bouge pas

    def test_scale_is_kept_close_to_uniform(self) -> None:
        pts = np.array([[1.0, 1.0, 1.0]])
        _, ratio = bloc.fit(pts, np.zeros(3), np.array([0.1, 0.2, 0.1]), np.zeros(3), np.ones(3), 0.1)
        self.assertLessEqual(ratio.max() / ratio.min(), 1.1 / 0.9 + 1e-9)


class TextureTest(unittest.TestCase):
    def test_mannequin_grey_becomes_transparent(self) -> None:
        img = np.zeros((4, 8, 3))
        img[:, 4:] = 0.8  # gris du mannequin à droite, cheveux sombres à gauche
        rgba = bloc.fade_out(img, 0.25, 0.55, 0.0)
        self.assertTrue((rgba[:, :4, 3] == 1.0).all())
        self.assertTrue((rgba[:, 4:, 3] == 0.0).all())

    def test_half_transparent_fade_stays_dark(self) -> None:
        """Bande grise claire au bas du dégradé (Kamé, 2026-12-12) : un texel à demi transparent
        gardait le gris du mannequin. Avec la couleur des cheveux, il devient sombre."""
        img = np.full((2, 2, 3), 0.4)  # entre fondu_bas et fondu_haut
        rgba = bloc.fade_out(img, 0.25, 0.55, 0.0, couleur="0e0a08")
        self.assertTrue((rgba[..., 3] > 0.0).all() and (rgba[..., 3] < 1.0).all())
        self.assertLess(float(rgba[..., :3].max()), 0.25)

    def test_crop_keeps_uvs_in_the_new_image(self) -> None:
        img = np.random.default_rng(2).random((64, 64, 3))
        uv = np.array([[0.25, 0.25], [0.5, 0.75], [0.3, 0.6]])
        part, new_uv = bloc.crop(img, uv, 32, marge=2)
        self.assertEqual(part.shape, (32, 32, 3))
        self.assertGreater(new_uv.min(), 0.0)
        self.assertLess(new_uv.max(), 1.0)


if __name__ == "__main__":
    unittest.main()
