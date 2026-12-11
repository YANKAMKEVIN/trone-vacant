"""Tests de projection.py (python3 -m unittest discover tools/image3d)."""
import unittest

import projection as p


class TestProjection(unittest.TestCase):
	def test_bords_par_ligne(self):
		m = [[False] * 4, [False, True, True, False], [True, True, True, True]]
		self.assertEqual(p.bords_par_ligne(m), {1: (0.25, 0.75), 2: (0.0, 1.0)})

	def test_masque_vide_refuse(self):
		with self.assertRaises(ValueError):
			p.bords_par_ligne([[False, False]])

	def test_forme_plate_refusee(self):
		with self.assertRaises(ValueError):
			p.largeurs_par_tranche([(0, 1), (1, 1)])

	def test_tranches_vides_comblees(self):
		z0, z1, ext = p.largeurs_par_tranche([(-1, 0), (1, 0), (-2, 10), (2, 10)], tranches=4)
		self.assertEqual((z0, z1), (0, 10))
		self.assertEqual(ext[0], (-1, 1))
		self.assertEqual(ext[3], (-2, 2))
		self.assertIsNotNone(ext[1])

	def test_bord_de_forme_sur_bord_d_image(self):
		bords = {r: (0.2, 0.8) for r in range(10)}
		z0, z1, ext = p.largeurs_par_tranche([(-1, 0), (1, 0), (-1, 1), (1, 1)], tranches=2)
		u, _ = p.uv(-1, 0.25, z0, z1, ext, bords, 10)
		self.assertAlmostEqual(u, 0.2)
		u, _ = p.uv(1, 0.25, z0, z1, ext, bords, 10)
		self.assertAlmostEqual(u, 0.8)
		u, _ = p.uv(1, 0.25, z0, z1, ext, bords, 10, inverser=True)
		self.assertAlmostEqual(u, 0.2)

	def test_hauteur_suit_l_image(self):
		bords = {r: (0.0, 1.0) for r in range(2, 8)}
		z0, z1, ext = p.largeurs_par_tranche([(0, 0), (1, 0), (0, 2), (1, 2)], tranches=2)
		self.assertAlmostEqual(p.uv(0, 0, z0, z1, ext, bords, 10)[1], 0.2)
		self.assertAlmostEqual(p.uv(0, 2, z0, z1, ext, bords, 10)[1], 0.8)

	def test_ligne_hors_masque_prend_la_plus_proche(self):
		bords = {2: (0.1, 0.3), 5: (0.5, 0.9)}
		z0, z1, ext = p.largeurs_par_tranche([(0, 0), (1, 0), (0, 1), (1, 1)], tranches=1)
		u, _ = p.uv(0, 0.8, z0, z1, ext, bords, 10)
		self.assertAlmostEqual(u, 0.5)


if __name__ == "__main__":
	unittest.main()
