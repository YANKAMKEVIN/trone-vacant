#!/usr/bin/env python3
"""Peau nue d'un corps habillé par `tenue.py`, trouvée par sa place sur le modèle et par sa couleur.

Bug : les tenues reteignaient toute la texture hors du masque de peau, et ce masque oubliait des bras entiers
(corps d'Ahou) ou des bandes (corps de Modou : tempes, oreilles, épaule). Bras bleus de Néné, tempes blanches de
Tamo. Ici, une zone du corps (bras, cou, pieds) garde sa couleur d'origine dès qu'elle a la couleur de la peau.

Usage : python3 tools/assets/peau_nue.py [corps…]   complète <corps>_peau.png, ou écrit « sortie » (réglages : data/personnages/peau_nue.json)"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path[:0] = [str(HERE), str(HERE / "coiffure"), str(HERE / "visage")]
import coiffure_hd as hd  # noqa: E402
from corps_etonde import lire  # noqa: E402
from glb_alleger import read_glb  # noqa: E402
from raster import dilate, interpolate, rasterize  # noqa: E402

LUMA = np.array([0.2126, 0.7152, 0.0722])


def reglages() -> dict:
    return json.loads((ROOT / "data/personnages/peau_nue.json").read_text(encoding="utf-8"))["corps"]


def chromie(rgb: np.ndarray) -> np.ndarray:
    clarte = np.maximum(rgb @ LUMA, 0.03)[..., None]
    return (rgb - clarte) / clarte


def filtre(masque: np.ndarray, *filtres) -> np.ndarray:
    image = Image.fromarray((np.clip(masque, 0, 1) * 255).astype(np.uint8))
    for f in filtres:
        image = image.filter(f)
    return np.asarray(image, float) / 255


def nue(corps: str, rgb: np.ndarray, masque: bool = False, bord: int = 0) -> np.ndarray:
    """Part de peau nue de chaque texel, de 0 à 1 ; [masque] : seulement les zones qui complètent le masque ; [bord] :
    texels vides autour des morceaux d'atlas qui suivent le morceau voisin (sans eux, l'étoffe perce en petite taille)."""
    r = reglages().get(corps)
    h, w = rgb.shape[:2]
    if r is None:
        return np.zeros((h, w))
    gltf, blob = read_glb(str(ROOT / f"assets/personnages/{corps}/{corps}.glb"))
    c = lire(gltf, blob, gltf["nodes"][hd.body_index(gltf)])
    ids, bary, _ = rasterize((c["uv"] % 1.0)[c["tri"]] * [w, h], None, w, h)
    pos = np.nan_to_num(interpolate(c["pos"].astype(np.float32), c["tri"], ids, bary))
    x, y = np.abs(pos[..., 0]), pos[..., 1]
    teinte = np.array([int(r["teinte"][i : i + 2], 16) for i in (0, 2, 4)]) / 255
    lum = rgb @ LUMA
    ecart = np.linalg.norm(chromie(rgb) - chromie(teinte), axis=-1) / np.linalg.norm(chromie(teinte))
    peau = (ecart < r["ecart"]) & (lum > r["clarte"][0]) & (lum < r["clarte"][1])
    # Une ride ou un reflet isolé reste de la peau ; un fil isolé dans l'étoffe n'en est pas.
    trou = r.get("ferme", 5)
    peau = filtre(peau, ImageFilter.MaxFilter(trou), ImageFilter.MinFilter(trou)) > 0.5
    out = np.zeros((h, w))
    for z in r["zones"]:
        if masque and not z.get("masque"):
            continue
        bas, haut = z["y"]
        zone = (ids >= 0) & (y > bas) & (y < haut) & (x >= z["x"] + z["pente"] * (haut - y))
        zone &= (x <= z.get("x_max", np.inf)) & (pos[..., 2] >= z.get("devant", -np.inf))
        zone &= pos[..., 2] <= z.get("derriere", np.inf)
        # Le bord vide des morceaux d'atlas suit, sinon une couture claire ; jamais un morceau voisin.
        zone |= (ids < 0) & (filtre(zone, ImageFilter.MaxFilter(7)) > 0.5)
        out = np.maximum(out, zone if z.get("tout") and not masque else zone & peau)
    if bord:
        out = np.where(ids >= 0, out, dilate(out[..., None].astype(np.float32), ids >= 0, bord)[..., 0])
    return filtre(out, ImageFilter.GaussianBlur(0.8))


def main(noms: list[str]) -> int:
    for corps in noms or [c for c, r in reglages().items() if any(z.get("masque") for z in r["zones"])]:
        dossier = ROOT / "assets/personnages" / corps
        rgb = np.asarray(Image.open(dossier / f"{corps}_0.jpg").convert("RGB"), float) / 255
        ancien = Image.open(dossier / f"{corps}_peau.png").convert("RGB")
        plus = Image.fromarray((nue(corps, rgb, masque=True) * 255).astype(np.uint8)).resize(ancien.size, Image.BOX)
        m = np.asarray(ancien).copy()
        avant = (m[..., 0] > 128).mean()
        m[..., 0] = np.maximum(m[..., 0], np.where(m[..., 1] > 127, 0, np.asarray(plus)))
        Image.fromarray(m).save(ROOT / reglages()[corps].get("sortie", f"assets/personnages/{corps}/{corps}_peau.png"), optimize=True)
        print(corps, f"peau {avant:.1%} -> {(m[..., 0] > 128).mean():.1%}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
