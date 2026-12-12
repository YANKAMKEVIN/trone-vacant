"""Tests de l'allègement des cartes de lumière cuite (tools/lumiere/alleger.py)."""
import os
import struct
import sys
import tempfile
import unittest
import zlib

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import alleger  # noqa: E402


def lire_exr_zip(chemin: str) -> np.ndarray:
    """Relit un EXR écrit par alleger.ecrire_exr (demi-flottants B, G, R, ZIP)."""
    data = open(chemin, "rb").read()
    i = 8
    largeur = hauteur = 0
    while data[i] != 0:
        nom = data[i:data.index(0, i)].decode()
        i += len(nom) + 1
        i = data.index(0, i) + 1
        taille = struct.unpack("<i", data[i:i + 4])[0]
        i += 4
        if nom == "dataWindow":
            x0, y0, x1, y1 = struct.unpack("<4i", data[i:i + 16])
            largeur, hauteur = x1 - x0 + 1, y1 - y0 + 1
        if nom == "compression":
            assert data[i] == 3, "ZIP attendu"
        i += taille
    i += 1
    blocs = (hauteur + 15) // 16
    positions = struct.unpack("<%dQ" % blocs, data[i:i + 8 * blocs])
    lignes = []
    for p in positions:
        y, n = struct.unpack("<ii", data[p:p + 8])
        nb = min(16, hauteur - y)
        brut = data[p + 8:p + 8 + n]
        attendu = nb * largeur * 3 * 2
        if n < attendu:
            d = np.frombuffer(zlib.decompress(brut), dtype=np.uint8).astype(np.int32)
            t = np.empty_like(d)  # inverse du prédicteur, puis de l'entrelacement
            t[0] = d[0]
            for k in range(1, d.size):
                t[k] = (t[k - 1] + d[k] - 128) & 0xFF
            moitie = (t.size + 1) // 2
            b = np.empty_like(t)
            b[0::2] = t[:moitie]
            b[1::2] = t[moitie:]
            brut = b.astype(np.uint8).tobytes()
        plan = np.frombuffer(brut, dtype=np.float16).reshape(nb, 3, largeur)
        lignes.append(plan.transpose(0, 2, 1)[:, :, ::-1])
    return np.concatenate(lignes)


class TestAlleger(unittest.TestCase):
    def setUp(self):
        rng = np.random.default_rng(3)
        self.texels = rng.uniform(0.0, 2.0, (2 * 32, 32, 3)).astype(np.float16)
        # Un seul utilisateur, dans la première tranche, au quart haut gauche.
        self.users = [{"chemin": "Sol", "tranche": 0, "rect": [0.0, 0.0, 0.25, 0.25]}]

    def test_arrondi_ecart_inferieur_a_un_pour_cent(self):
        a = self.texels.astype(np.float32)
        b = alleger.arrondir(self.texels).astype(np.float32)
        masque = a > 0.01
        self.assertLess((np.abs(a - b)[masque] / a[masque]).max(), 0.01)

    def test_arrondi_sans_infini(self):
        grand = np.array([65504.0], dtype=np.float16)
        self.assertTrue(np.isfinite(alleger.arrondir(grand)).all())

    def test_texels_lus_gardes_et_autres_a_zero(self):
        sortie = alleger.alleger(self.texels, self.users, 2)
        # Tranche 1 inutilisée : ôtée.
        self.assertEqual(sortie.shape, (32, 32, 3))
        cote = 8 + alleger.MARGE
        np.testing.assert_array_equal(sortie[:cote, :cote],
            alleger.arrondir(self.texels[:cote, :cote].copy()))
        self.assertFalse(sortie[cote:, :].any())
        self.assertFalse(sortie[:, cote:].any())

    def test_une_tranche_gardee_au_moins(self):
        self.assertEqual(alleger.tranches_lues([]), 1)
        self.assertEqual(alleger.tranches_lues([{"tranche": 2}]), 3)

    def test_exr_relu_a_l_identique(self):
        sortie = alleger.alleger(self.texels, self.users, 2)
        with tempfile.TemporaryDirectory() as d:
            chemin = os.path.join(d, "c.exr")
            alleger.ecrire_exr(chemin, sortie)
            np.testing.assert_array_equal(lire_exr_zip(chemin).view(np.uint16),
                sortie.view(np.uint16))


if __name__ == "__main__":
    unittest.main()
