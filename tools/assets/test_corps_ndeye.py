"""Ndèye : une seule peau, au ton de sa cible, et un masque qui la couvre toute (corps_ndeye.py)."""
from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np
import pytest

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE / "coiffure"), str(HERE / "visage")]
import coiffure_hd as hd  # noqa: E402
import corps_etonde as ce  # noqa: E402
import corps_ndeye as cn  # noqa: E402
import peau_corps as pc  # noqa: E402
from glb_alleger import read_glb  # noqa: E402
from retouche_visage import LUMA  # noqa: E402
from texture import hex_rgb  # noqa: E402


@pytest.fixture(scope="module", params=cn.FICHIERS)
def ndeye(request: pytest.FixtureRequest) -> dict:
    gltf, blob = read_glb(str(cn.DOSSIER / f"{request.param}.glb"))
    noeud = gltf["nodes"][hd.body_index(gltf)]
    pas = 2 if request.param == "ndeye_haut" else 1
    image = ce.image_de(gltf, blob, gltf["meshes"][noeud["mesh"]]["primitives"][0])[1][::pas, ::pas]
    pos, plein = pc.places(ce.lire(gltf, blob, noeud), *image.shape[:2])
    masque = pc.lire_masque(cn.DOSSIER / "ndeye_peau.png", image.shape[:2])
    z = cn.zones(pos, pc.articulations(gltf, blob), cn.reglages())
    return {"image": image, "pos": pos, "plein": plein, "masque": masque, "zones": z}


def test_le_masque_couvre_toute_la_peau(ndeye: dict) -> None:
    """Il n'en couvrait qu'un tiers : le reste gardait la photo d'origine, rose pâle."""
    x = np.abs(ndeye["pos"][..., 0])
    peau = ndeye["zones"]["peau"] & ndeye["plein"]
    for nom, ici in (("bras", (x > 0.2) & (x < 0.4)), ("main", x > 0.66), ("cou", (x < 0.05) & (ndeye["pos"][..., 1] < 1.43))):
        assert (peau & ici).sum() > 500, nom
        assert (ndeye["masque"][..., 0][peau & ici] > 0.5).mean() > 0.97, nom


def test_une_seule_peau_au_ton_de_la_cible(ndeye: dict) -> None:
    palette = json.loads((cn.ROOT / "data/personnages/peau.json").read_text(encoding="utf-8"))
    cible = hex_rgb(palette["teintes"][palette["personnages"]["ndeye"]["cible"]]) @ LUMA
    x, y = np.abs(ndeye["pos"][..., 0]), ndeye["pos"][..., 1]
    peau = ndeye["zones"]["peau"] & ndeye["plein"]
    for nom, ici in (("bras", (x > 0.2) & (x < 0.4)), ("main", x > 0.66), ("visage", (y > 1.5) & (x < 0.08)),
                     ("cou", (x < 0.05) & (y < 1.42))):
        ton = np.median(ndeye["image"][peau & ici], 0)
        assert 0.8 < (ton @ LUMA) / cible < 1.15, nom
        assert ton[2] < 0.62 * ton[0], nom + " : ni rose ni gris"


def test_les_vetements_restent_hors_du_masque(ndeye: dict) -> None:
    pos = ndeye["pos"]
    robe = ndeye["plein"] & (pos[..., 1] > 0.8) & (pos[..., 1] < 1.25) & (np.abs(pos[..., 0]) < 0.14)
    assert (ndeye["masque"][..., 0][robe] > 0.5).mean() < 0.01
    cheveux = ndeye["zones"]["cheveux"] & ndeye["plein"]
    assert (ndeye["masque"][..., 1][cheveux] > 0.5).mean() > 0.95
