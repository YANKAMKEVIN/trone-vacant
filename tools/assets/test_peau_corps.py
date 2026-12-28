"""Peau du corps au ton du visage, bracelets hors du masque, doigts pesés (peau_corps.py, main_prise.py)."""
from __future__ import annotations

import json
import sys
import unittest
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE / "coiffure"), str(HERE / "visage")]
import coiffure_hd as hd  # noqa: E402
import corps_etonde as ce  # noqa: E402
import main_prise as mp  # noqa: E402
import peau_corps as pc  # noqa: E402
from glb_alleger import read_glb  # noqa: E402
from retouche_visage import LUMA  # noqa: E402

ROOT = HERE.parent.parent
REGLAGES = json.loads((ROOT / "data/personnages/peau_corps.json").read_text(encoding="utf-8"))["corps"]
MAINS = json.loads((ROOT / "data/personnages/mains.json").read_text(encoding="utf-8"))["mains"]


def lineaire(c: np.ndarray) -> np.ndarray:
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def ouvrir_essomba() -> dict:
    dossier = ROOT / "assets/personnages/essomba"
    gltf, blob = read_glb(str(dossier / "essomba.glb"))
    noeud = gltf["nodes"][hd.body_index(gltf)]
    corps = ce.lire(gltf, blob, noeud)
    image = ce.image_de(gltf, blob, gltf["meshes"][noeud["mesh"]]["primitives"][0])[1][::2, ::2]
    pos, plein = pc.places(corps, *image.shape[:2])
    return {"gltf": gltf, "blob": blob, "corps": corps, "image": image, "pos": pos, "plein": plein,
            "peau": pc.lire_masque(dossier / "essomba_peau.png", image.shape[:2])[..., 0], "dossier": dossier}


class PeauCorpsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.essomba = ouvrir_essomba()

    def test_bras_au_ton_du_visage(self) -> None:
        """Les bras étaient jusqu'à une fois et demie plus clairs que le visage : rosés au sol, dans le film de fin."""
        essomba = self.essomba
        ton = pc.ton_vise(REGLAGES["essomba"], essomba["gltf"], essomba["blob"], essomba["dossier"], "essomba")
        visage = lineaire(ton) @ LUMA
        os_ = pc.articulations(essomba["gltf"], essomba["blob"])
        peau = essomba["plein"] & (essomba["peau"] > 0.8)
        for cote, signe in pc.COTES.items():
            t = pc.le_long(essomba["pos"], os_, cote)
            for bas, haut in ((-0.6, -0.45), (-0.45, -0.3), (-0.11, 0.0), (0.0, 0.1)):
                ici = peau & (essomba["pos"][..., 0] * signe > 0.2) & (t > bas) & (t < haut)
                self.assertGreater(ici.sum(), 300)
                clarte = np.median(lineaire(essomba["image"][ici]) @ LUMA)
                self.assertGreater(clarte / visage, 0.85, (cote, bas))
                self.assertLess(clarte / visage, 1.15, (cote, bas))

    def test_visage_sans_masque_pale(self) -> None:
        """Front et joues, peints éclairés, restaient deux fois plus clairs que les bras : ivoire au sol."""
        essomba = self.essomba
        gltf, blob = essomba["gltf"], essomba["blob"]
        noeud = gltf["nodes"][hd.find(gltf, "Visage")]
        image = ce.image_de(gltf, blob, gltf["meshes"][noeud["mesh"]]["primitives"][0])[1]
        pos, plein = pc.places(ce.lire(gltf, blob, noeud), *image.shape[:2])
        peau = pc.lire_masque(essomba["dossier"] / "essomba_visage_peau.png", image.shape[:2])[..., 0]
        ton = lineaire(pc.ton_vise(REGLAGES["essomba"], gltf, blob, essomba["dossier"], "essomba")) @ LUMA
        for bas, haut, devant in ((1.75, 1.8, True), (1.66, 1.71, True), (1.72, 1.8, False)):
            ici = plein & (pos[..., 1] > bas) & (pos[..., 1] < haut) & ((pos[..., 2] > 0.06) == devant) & (peau > 0.8)
            self.assertGreater(ici.sum(), 2000)
            self.assertGreater(np.median(lineaire(image[ici]) @ LUMA) / ton, 0.75, (bas, devant))
            self.assertLess(np.median(lineaire(image[ici]) @ LUMA) / ton, 1.25, (bas, devant))
        self.assertLess((image.max(-1) < 0.02).mean(), 0.118, "vides noirs ajoutés (11,4 % d'origine) : éclats à l'arrière du crâne")
        crane = plein & (pos[..., 1] > 1.76)
        self.assertLess((peau[crane] < 0.5).mean(), 0.01, "fentes du masque sur le crâne")

    def test_bracelets_hors_du_masque(self) -> None:
        """Le laiton comptait comme de la peau : teinte de chair, aucun reflet de métal."""
        essomba = self.essomba
        os_ = pc.articulations(essomba["gltf"], essomba["blob"])
        ici = pc.au_bracelet(essomba["pos"], os_, [-0.28, -0.13]) & essomba["plein"]
        self.assertGreater(ici.sum(), 2000)
        self.assertLess((essomba["peau"][ici] > 0.5).mean(), 0.01)

    def test_doigts_peses_sur_leurs_phalanges(self) -> None:
        for nom in sorted(MAINS):
            with self.subTest(nom=nom):
                gltf, blob = read_glb(str(ROOT / f"assets/personnages/{nom}/{nom}.glb"))
                corps = ce.lire(gltf, blob, gltf["nodes"][hd.body_index(gltf)])
                inverses, os_ = mp.matrices(gltf, blob), mp.os_de(gltf)
                place = MAINS[nom]["modele"]["phalanges"]
                pos = np.concatenate([corps["pos"], np.ones((len(corps["pos"]), 1))], 1)
                for cote in ("Left", "Right"):
                    rangs = [os_[cote + n][0] for n in ("Hand", *mp.DOIGTS)]
                    y = (pos @ inverses[rangs[0]].T)[:, 1]
                    main = corps["w"][:, rangs].sum(1) > 0.5
                    for k, debut in enumerate(place):
                        fin = (place + [1.0])[k + 1]
                        ici = main & (y > debut + 0.01) & (y < fin - 0.008)
                        self.assertGreater(ici.sum(), 5, (cote, k))
                        self.assertGreater(corps["w"][ici, rangs[k + 1]].min(), 0.9, (cote, k))

    def test_poids_partages(self) -> None:
        p = mp.poids(np.linspace(-0.1, 0.1, 60), MAINS["essomba"]["modele"])
        self.assertTrue(np.allclose(p.sum(1), 1))
        self.assertGreaterEqual(p.min(), 0)
        self.assertEqual(p[0, 0], 1)
        self.assertEqual(p[-1, 4], 1)


if __name__ == "__main__":
    unittest.main()
