"""Tests des coiffures HD (docs/tech/coiffure.md) : géométrie des mèches, texture, crâne, GLB."""
from __future__ import annotations

import sys
import unittest
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import cartes  # noqa: E402
import coiffure_hd  # noqa: E402
import meches  # noqa: E402
import styles  # noqa: E402
import texture  # noqa: E402
from tete import Tete  # noqa: E402


def _sphere(radius: float, center, n: int = 8000) -> np.ndarray:
    rng = np.random.default_rng(0)
    d = meches.unit(rng.normal(size=(n, 3)))
    return np.asarray(center) + d * radius


class TubeTest(unittest.TestCase):
    def setUp(self) -> None:
        self.pts = np.stack([np.zeros(6), np.linspace(0, 0.05, 6), np.zeros(6)], axis=1)
        self.tube = meches.tube(self.pts, np.full(6, 0.004), 16, torons=2, relief=0.2, v_par_metre=100)

    def test_faces_point_outward(self) -> None:
        # Bug du lot : les faces regardaient vers l'intérieur (toutes jetées par le moteur).
        p, t = self.tube["pos"], self.tube["tri"]
        normal = np.cross(p[t[:, 1]] - p[t[:, 0]], p[t[:, 2]] - p[t[:, 0]])
        centre = p[t].mean(axis=1)
        axis = centre.copy()
        axis[:, 1] = 0.0  # la ligne de la mèche est l'axe y
        side = (normal * axis).sum(axis=1) > 0
        tip = centre[:, 1] > 0.05
        self.assertTrue(side[~tip].all())
        self.assertTrue((normal[tip][:, 1] > 0).all(), "la pointe ferme le tube vers le haut")

    def test_ridges_follow_the_texture_helix(self) -> None:
        # Le sommet d'un toron (géométrie) tombe sur le sommet clair de la texture.
        tex = texture.meches("202020", "808080", 2, size=(256, 128))
        p, uv = self.tube["pos"], self.tube["uv"]
        r = np.linalg.norm(p[:, [0, 2]], axis=1)
        ring = self.tube["ring"]
        body = ring < len(self.pts) - 1
        h, w = tex.shape[:2]
        lum = tex[((uv[:, 1] % 1) * h).astype(int) % h, ((uv[:, 0] % 1) * w).astype(int) % w].mean(axis=1)
        high = body & (r > np.quantile(r[body], 0.8))
        low = body & (r < np.quantile(r[body], 0.2))
        self.assertGreater(lum[high].mean(), lum[low].mean() * 1.3)

    def test_texture_tiles(self) -> None:
        tex = texture.meches("202020", "808080", 3, size=(128, 64))
        self.assertLess(np.abs(tex[0] - tex[-1]).mean(), 0.08)
        self.assertLess(np.abs(tex[:, 0] - tex[:, -1]).mean(), 0.08)
        ras = texture.ras("202020", "808080", size=64, boucles=60)
        self.assertLess(np.abs(ras[0] - ras[-1]).mean(), 0.08)


class PoissonTest(unittest.TestCase):
    def test_spacing_is_kept(self) -> None:
        rng = np.random.default_rng(1)
        pts = rng.random((600, 3)) * 0.05
        kept = pts[meches.poisson(pts, 0.006, rng)]
        d = np.linalg.norm(kept[:, None] - kept[None], axis=2) + np.eye(len(kept))
        self.assertGreaterEqual(d.min(), 0.006)
        self.assertGreater(len(kept), 20)


class CapUvTest(unittest.TestCase):
    def test_back_seam_is_sewn(self) -> None:
        dirs = meches.unit(np.array([[0.01, 0.2, -1.0], [-0.01, 0.2, -1.0], [0.0, 0.25, -1.0]]))
        uv = coiffure_hd.cap_uvs(dirs, 10.0)
        self.assertLess(np.ptp(uv[:, 0]), 1.0)


class TeteTest(unittest.TestCase):
    def test_scalp_under_the_hair_and_strays_ignored(self) -> None:
        # Bug du lot (Tidiane) : des morceaux égarés de la coiffure Meshy, au niveau du ventre,
        # déplaçaient le crâne : la coiffure s'envolait au-dessus de la tête.
        def bare(p: np.ndarray) -> np.ndarray:  # visage et nuque basse : là où la coiffure n'est pas
            return ((p[:, 1] < 1.63) & (p[:, 2] > 0.02)) | (p[:, 1] < 1.55)
        face = _sphere(0.09, (0, 1.6, 0))
        face = face[bare(face)]
        hair = _sphere(0.095, (0, 1.6, 0))
        hair = hair[~bare(hair)]
        strays = np.array([[0.05, 0.4, 0.1], [0.0, 0.5, 0.1], [-0.05, 0.45, 0.1]] * 20)
        tete = Tete(face, np.vstack([hair, strays]))
        clean = Tete(face, hair)
        self.assertLess(np.linalg.norm(tete.center - clean.center), 0.005)
        self.assertLess(np.linalg.norm(tete.center - [0, 1.6, 0]), 0.06)
        up = np.array([[0.0, 1.0, 0.0]])
        self.assertLess(tete.scalp(up)[0], tete.hull(up)[0])
        self.assertGreater(tete.scalp(up)[0], 0.06)


def _grid_sphere(radius: float, center, n: int = 40) -> tuple[np.ndarray, np.ndarray]:
    """Sphère en grille (latitude, longitude) : sommets et triangles."""
    lat, lon = np.meshgrid(np.linspace(0.05, np.pi - 0.05, n), np.linspace(0, 2 * np.pi, 2 * n))
    pos = np.stack([np.sin(lat) * np.cos(lon), np.cos(lat), np.sin(lat) * np.sin(lon)], -1)
    pos = (pos.reshape(-1, 3) * radius + np.asarray(center))
    idx = np.arange(2 * n * n).reshape(2 * n, n)
    a, b, c, d = idx[:-1, :-1], idx[:-1, 1:], idx[1:, :-1], idx[1:, 1:]
    tri = np.concatenate([np.stack([a, b, c], -1).reshape(-1, 3), np.stack([b, d, c], -1).reshape(-1, 3)])
    return pos, tri


class VanillesTest(unittest.TestCase):
    def test_round_coils_do_not_hang(self) -> None:
        # Avis de Kevin sur la première coiffure de Kamé : boucles en tire-bouchons pointus qui
        # pendaient sur le front. Renflées au milieu, sans retombée, elles restent rondes et
        # aucune ne descend sous sa racine.
        face = _sphere(0.09, (0, 1.6, 0))
        face = face[(face[:, 1] < 1.63) & (face[:, 2] > 0.02) | (face[:, 1] < 1.55)]
        pos, tri = _grid_sphere(0.095, (0, 1.6, 0))
        keep = pos[tri].mean(axis=1)
        tri = tri[~(((keep[:, 1] < 1.63) & (keep[:, 2] > 0.02)) | (keep[:, 1] < 1.55))]
        used = np.unique(tri)
        tete = Tete(face, pos[used])
        reglage = {"ecart_m": 0.015, "rayon_m": 0.006, "segments": 4, "longueur_m": 0.012,
                   "dressage": 0.15, "desordre": 0.0, "ondulation": 0.0, "retombe": 0.0,
                   "renflement": 0.35, "effilage": 0.25, "zone_haut": 0.2, "zone_front": 2.0}
        strands = styles.vanilles(tete, pos, tri, reglage, np.random.default_rng(1))
        self.assertGreater(len(strands), 20)
        for pts, rad in strands:
            self.assertGreater(rad[1:-1].max(), rad[0] * 1.1)  # renflée au milieu
            self.assertGreaterEqual(pts[-1, 1], pts[0, 1] - 1e-4)  # ne pend pas

    def test_locks_follow_the_meshy_volume(self) -> None:
        # Locks (référence de Kevin) : seulement sur le dessus, où la coiffure Meshy est épaisse
        # (tempes rasées), puis elles retombent vers l'avant sans traverser le crâne.
        face = _sphere(0.09, (0, 1.6, 0))
        face = face[(face[:, 1] < 1.63) & (face[:, 2] > 0.02) | (face[:, 1] < 1.55)]
        pos, tri = _grid_sphere(0.092, (0, 1.6, 0))
        top = pos[:, 1] > 1.66
        pos[top] = (0, 1.6, 0) + (pos[top] - (0, 1.6, 0)) * (0.115 / 0.092)  # dessus épais
        cen = pos[tri].mean(axis=1)
        tri = tri[~(((cen[:, 1] < 1.63) & (cen[:, 2] > 0.02)) | (cen[:, 1] < 1.55))]
        tete = Tete(face, pos[np.unique(tri)])
        reglage = {"ecart_m": 0.015, "rayon_m": 0.004, "epaisseur_min_m": 0.008, "longueur_m": 0.08,
                   "dressage": 0.4, "raideur": 0.7, "avant": 1.0, "chute": 1.4, "desordre": 0.0}
        strands = styles.locks(tete, pos, tri, reglage, np.random.default_rng(1))
        self.assertGreater(len(strands), 10)
        roots = np.array([p[0] for p, _ in strands])
        self.assertGreater(roots[:, 1].min(), 1.63)  # aucune sur les tempes
        tips = np.array([p[-1] for p, _ in strands])
        self.assertGreater((tips[:, 2] - roots[:, 2]).mean(), 0.02)  # vers l'avant
        droop = np.mean([p[-1, 1] < p[:, 1].max() - 0.005 for p, _ in strands])
        self.assertGreater(droop, 0.7)  # elles retombent (celles de l'arrière passent sur le sommet)
        for pts, _ in strands:
            rel = pts[1:] - tete.center
            dist = np.linalg.norm(rel, axis=1)
            self.assertTrue((dist >= tete.scalp(rel / dist[:, None]) - 1e-6).all())  # jamais dans le crâne

class CartesTest(unittest.TestCase):
    def test_atlas_has_locks_and_gaps(self) -> None:
        tex = cartes.texture("0e0a08", "2e221a", variantes=4, size=256)
        self.assertEqual(tex.shape, (256, 256, 4))
        alpha = tex[..., 3]
        self.assertGreater((alpha > 0.9).mean(), 0.3)  # des locks pleines
        self.assertGreater((alpha < 0.1).mean(), 0.1)  # du vide entre elles
        self.assertLess(tex[..., :3][alpha > 0.9].mean(), 0.25)  # foncées

    def test_card_lies_on_the_head(self) -> None:
        center = np.array([0.0, 1.6, 0.0])
        pts = center + np.stack([np.zeros(8), np.full(8, 0.1), np.linspace(0, 0.08, 8)], axis=1)
        card = cartes.carte(pts, np.full(8, 0.02), center, 2, 8)
        side = card["pos"][1::2] - card["pos"][0::2]
        self.assertTrue(np.allclose(np.linalg.norm(side, axis=1), 0.02))
        radial = meches.unit(card["pos"] - center)
        self.assertTrue(((card["nrm"] * radial).sum(axis=1) > 0).all())  # face vers l'extérieur
        self.assertTrue(((card["uv"][:, 0] >= 0.25) & (card["uv"][:, 0] <= 0.375)).all())
        self.assertAlmostEqual(card["uv"][-1, 1], 1.0)
        self.assertEqual(len(card["tri"]), 14)


if __name__ == "__main__":
    unittest.main()
