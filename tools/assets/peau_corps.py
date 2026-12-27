#!/usr/bin/env python3
"""Peau du corps au ton du visage, sans génération (docs/tech/peaux.md).

Le visage HD et le corps viennent de deux peintures : les bras d'Essomba étaient une fois et demie plus clairs
que son visage, et ses bracelets de laiton comptaient comme de la peau. Pour chaque personnage :
1. masque : les fentes au bord des îles de la carte UV sont bouchées, les bracelets et la tenue en sortent ;
2. teinte : la clarté d'ensemble de la peau est ramenée au ton du visage, le grain et les ombres fines restent.

Usage : python3 tools/assets/peau_corps.py <id>   (réglages : data/personnages/peau_corps.json)"""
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
from coiffure_a_part import write_glb  # noqa: E402
from glb_alleger import accessor_array, read_glb  # noqa: E402
from raster import dilate, interpolate, rasterize  # noqa: E402
from retouche_visage import LUMA, flou  # noqa: E402
from texture import hex_rgb  # noqa: E402

COTES = {"Left": 1, "Right": -1}


def articulations(gltf: dict, blob: bytes) -> dict[str, np.ndarray]:
    """Place de repos de chaque os, dans le repère du maillage."""
    peau = gltf["skins"][0]
    inverses = accessor_array(gltf, blob, peau["inverseBindMatrices"]).reshape(-1, 4, 4).transpose(0, 2, 1)
    return {gltf["nodes"][j]["name"].replace(":", "_").removeprefix("mixamorig_"): np.linalg.inv(m)[:3, 3]
            for j, m in zip(peau["joints"], inverses)}


def le_long(pos: np.ndarray, os_: dict[str, np.ndarray], cote: str) -> np.ndarray:
    """Place (m) le long de l'avant-bras : 0 au poignet, négatif vers le coude."""
    axe = os_[cote + "Hand"] - os_[cote + "ForeArm"]
    return (pos - os_[cote + "Hand"]) @ (axe / np.linalg.norm(axe))


def places(corps: dict, cote: int) -> tuple[np.ndarray, np.ndarray]:
    """(place 3D de chaque texel, texels occupés) de la carte UV de [corps], en [cote] pixels."""
    ids, bary, _ = rasterize((corps["uv"] * cote)[corps["tri"]], None, cote, cote)
    return interpolate(corps["pos"].astype(np.float32), corps["tri"], ids, bary), ids >= 0


def au_bracelet(pos: np.ndarray, os_: dict[str, np.ndarray], bornes: list[float]) -> np.ndarray:
    out = np.zeros(pos.shape[:-1], bool)
    for cote, signe in COTES.items():
        t = le_long(pos, os_, cote)
        out |= (pos[..., 0] * signe > abs(os_[cote + "ForeArm"][0]) * 0.8) & (t > bornes[0]) & (t < bornes[1])
    return out


def boucher(masque: np.ndarray, plein: np.ndarray, bord: int) -> np.ndarray:
    """Masque relu à [bord] pixels du bord des îles : les fentes le long des coutures UV disparaissent."""
    dedans = plein & (flou(plein.astype(float), bord) > 0.98)
    sur = dilate(np.where(dedans, masque, 0)[..., None], dedans, bord * 3)[..., 0]
    return np.where(dedans, masque, np.maximum(sur, masque))


def unir(image: np.ndarray, masque: np.ndarray, ton: np.ndarray, r: dict) -> np.ndarray:
    """Peau de [image] ramenée à [ton] : la couleur d'ensemble est remplacée, le grain est gardé."""
    poids = np.where(masque > 0.5, masque, 0)[..., None]
    fond = flou(poids[..., 0], r["rayon_px"])[..., None]
    moyen = np.stack([flou(image[..., k] * poids[..., 0], r["rayon_px"]) for k in range(3)], -1)
    moyen = np.where(fond > 1e-4, moyen / np.maximum(fond, 1e-4), ton)
    grain = np.clip(image / np.maximum(moyen, 0.02), *r["detail"])
    neuve = ton * (moyen / ton) ** (1 - r["force"]) * grain
    part = np.clip(masque, 0, 1)[..., None]
    return image * (1 - part) + neuve * part


def ton_vise(r: dict, gltf: dict, blob: bytes, dossier: Path, nom: str) -> np.ndarray:
    if r["ton"] != "visage":
        return hex_rgb(r["ton"])
    prim = gltf["meshes"][gltf["nodes"][hd.find(gltf, "Visage")]["mesh"]]["primitives"][0]
    image = ce.image_de(gltf, blob, prim)[1]
    peau = lire_masque(dossier / f"{nom}_visage_peau.png", image.shape[:2])[..., 0]
    return np.median(image[peau > 0.8], 0)


def lire_masque(chemin: Path, forme: tuple[int, int]) -> np.ndarray:
    image = Image.open(chemin).convert("RGB").resize(forme[::-1], Image.BILINEAR)
    return np.asarray(image, float) / 255


def traiter(nom: str) -> dict:
    r = json.loads((ROOT / "data/personnages/peau_corps.json").read_text(encoding="utf-8"))["corps"][nom]
    dossier = ROOT / "assets/personnages" / nom
    chemin = dossier / f"{nom}.glb"
    gltf, blob = read_glb(str(chemin))
    os_ = articulations(gltf, blob)
    ton = ton_vise(r, gltf, blob, dossier, nom)
    sortie = bytearray(blob)
    for piece, fichier in r["pieces"].items():
        noeud = gltf["nodes"][hd.body_index(gltf) if piece == "corps" else hd.find(gltf, piece)]
        prim = gltf["meshes"][noeud["mesh"]]["primitives"][0]
        index, image = ce.image_de(gltf, blob, prim)
        masque = lire_masque(dossier / f"{fichier}.png", image.shape[:2])
        pos, plein = places(ce.lire(gltf, blob, noeud), image.shape[0]) if image.shape[0] == image.shape[1] \
            else (None, np.ones(image.shape[:2], bool))
        peau = masque[..., 0]
        if piece == "corps":
            peau = boucher(peau, plein, r["bord_px"])
            peau = np.where(au_bracelet(pos, os_, r["bracelet_m"]) | (np.abs(pos[..., 0]) < r["bras_x"]), 0, peau)
        neuve = unir(image, peau, ton, r)
        ce.remplacer(gltf, sortie, index, dilate(np.where(plein[..., None], neuve, 0), plein, 10),
                     gltf["images"][index].get("name", "0"), 92)
        ecrire_masque(dossier / f"{fichier}.png", dilate(peau[..., None], plein, 10)[..., 0], masque[..., 1])
    gltf, propre = hd.compact(gltf, bytes(sortie))
    write_glb(str(chemin), gltf, propre)
    return {"ton": "".join(f"{int(round(v * 255)):02x}" for v in ton)}


def ecrire_masque(chemin: Path, peau: np.ndarray, cheveux: np.ndarray) -> None:
    taille = Image.open(chemin).size
    canaux = [Image.fromarray((np.clip(c, 0, 1) * 255).astype(np.uint8)).resize(taille, Image.BOX)
              for c in (peau, cheveux * (1 - peau), peau * 0)]
    Image.merge("RGB", canaux).save(chemin, optimize=True)


if __name__ == "__main__":
    print(json.dumps(traiter(sys.argv[1])))
