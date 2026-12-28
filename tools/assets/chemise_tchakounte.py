#!/usr/bin/env python3
"""Doyen Tchakounté : une chemise qui se lit comme une étoffe (réglages : data/personnages/chemise_tchakounte.json).

Ses manches orange passaient pour des bras nus, plus clairs que son visage, sous la lumière chaude de Sombé ; une
bande pâle séparait le revers de l'avant-bras, et le tablier changeait de teinte d'un trait à mi-hauteur.

Usage : python3 tools/assets/chemise_tchakounte.py"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path[:0] = [str(HERE), str(HERE / "coiffure"), str(HERE / "visage")]
import coiffure_hd as hd  # noqa: E402
import corps_etonde as ce  # noqa: E402
import peau_corps as pc  # noqa: E402
from coiffure_a_part import write_glb  # noqa: E402
from couronne import doux  # noqa: E402
from glb_alleger import read_glb  # noqa: E402
from raster import dilate  # noqa: E402
from retouche_visage import LUMA, flou  # noqa: E402
from texture import hex_rgb  # noqa: E402

DOSSIER = ROOT / "assets/personnages/tchakounte"
FICHIERS = ("tchakounte", "tchakounte_haut")


def reglages() -> dict:
    return json.loads((ROOT / "data/personnages/chemise_tchakounte.json").read_text(encoding="utf-8"))


def zones(image: np.ndarray, pos: np.ndarray, plein: np.ndarray, r: dict) -> dict[str, np.ndarray]:
    x, y = np.abs(pos[..., 0]), pos[..., 1]
    rouge = image[..., 0] > r["rouge"] * np.maximum(image[..., 1], 0.02)
    manche = plein & (x > r["manche_x"][0]) & (x < r["manche_x"][1]) & (y > r["chemise_y"][0])
    torse = plein & (x <= r["manche_x"][0]) & (y > r["chemise_y"][0]) & (y < r["chemise_y"][1])
    nuque = plein & (x < 0.09) & (y > r["nuque_y"]) & (np.abs(image - hex_rgb(r["peau"])).max(-1) < 0.09)
    return {"chemise": manche | (torse & (flou(rouge.astype(float), 2) > 0.5)),
            "bras": nuque | plein & (y > r["chemise_y"][0]) & (x >= r["manche_x"][1]) & (x < r["poignet_x"]),
            "tablier": plein & (x < r["tablier_x"]) & (y > r["tablier_y"][0]) & (y < r["tablier_y"][1])}


def relief(lum: np.ndarray, zone: np.ndarray, force: float, bornes: list[float]) -> np.ndarray:
    """Plis et ombres : la clarté rapportée au milieu de la [zone] ; rien de local, sinon une couture par morceau."""
    return np.clip((lum / np.median(lum[zone])) ** force, *bornes)[..., None]


def trame(pos: np.ndarray, force: float) -> np.ndarray:
    """Toile croisée, un fil tous les 6 mm : ce qui distingue une étoffe d'une peau de près."""
    pas = 2 * np.pi / 0.006
    fils = np.sin((pos[..., 0] + pos[..., 2]) * pas) * np.sin(pos[..., 1] * pas)
    return (1 + force * fils)[..., None]


def peindre(image: np.ndarray, pos: np.ndarray, plein: np.ndarray, r: dict) -> tuple[np.ndarray, np.ndarray]:
    """(texture, zone des bras nus)"""
    z, lum = zones(image, pos, plein, r), image @ LUMA
    out = image.copy()
    chemise = hex_rgb(r["chemise"]) * relief(lum, z["chemise"], 0.6, r["relief"]) * trame(pos, r["trame"])
    out = np.where(z["chemise"][..., None], chemise, out)
    out = np.where(z["bras"][..., None], hex_rgb(r["peau"]) * relief(lum, z["bras"], 0.3, [0.88, 1.08]), out)
    # Le haut du tablier a été reteint, pas le bas : la teinte se perd sur vingt centimètres au lieu d'un trait.
    bas, haut = r["tablier_y"]
    part = (doux(pos[..., 1], bas, haut) * z["tablier"])[..., None]
    out = out * (1 - part) + hex_rgb(r["tablier"]) * relief(lum, z["tablier"], 0.5, [0.6, 1.25]) * part
    out = dilate(np.where(plein[..., None], np.clip(out, 0, 1), 0), plein, 8)
    return out, z["bras"]


def main() -> int:
    r = reglages()
    for nom in FICHIERS:
        gltf, blob = read_glb(str(DOSSIER / f"{nom}.glb"))
        noeud = gltf["nodes"][hd.body_index(gltf)]
        index, image = ce.image_de(gltf, blob, gltf["meshes"][noeud["mesh"]]["primitives"][0])
        pos, plein = pc.places(ce.lire(gltf, blob, noeud), *image.shape[:2])
        neuve, bras = peindre(image, pos, plein, r)
        sortie = bytearray(blob)
        ce.remplacer(gltf, sortie, index, neuve, gltf["images"][index].get("name", "0"), 92)
        gltf, propre = hd.compact(gltf, bytes(sortie))
        write_glb(str(DOSSIER / f"{nom}.glb"), gltf, propre)
        if nom == "tchakounte":
            chemin = DOSSIER / "tchakounte_peau.png"
            masque = pc.lire_masque(chemin, image.shape[:2])
            peau = np.maximum(masque[..., 0], dilate(bras.astype(float)[..., None], plein, 8)[..., 0])
            chemise = zones(image, pos, plein, r)["chemise"]
            pc.ecrire_masque(chemin, np.where(chemise, 0, peau), masque[..., 1])
        print(nom, image.shape)
    return 0


if __name__ == "__main__":
    sys.exit(main())
