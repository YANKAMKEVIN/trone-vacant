#!/usr/bin/env python3
"""Reprise du visage d'un personnage qui partage le corps d'un autre et n'a que sa texture de tenue
(Ngando, sur le corps de Koffi), par le calcul, sans génération (docs/tech/visage.md).

Yeux de dessin animé remplacés par des yeux d'adulte, fissures de peinture lissées, boucles sombres.
Le personnage reçoit aussi son propre masque : ses cheveux n'y sont pas, donc plus de velours doré.
Seuls sa texture et son masque changent, jamais le corps partagé.

Usage : python3 tools/assets/reprise_tenue.py <id> --source TENUE_AVANT
(réglages : data/personnages/reprises_tenue.json)"""
from __future__ import annotations

import argparse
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
from couronne import doux  # noqa: E402
from crane import inpaint  # noqa: E402
from glb_alleger import read_glb  # noqa: E402
from raster import bilinear, dilate, interpolate, rasterize  # noqa: E402
from retouche_visage import LUMA, ellipse, flou  # noqa: E402
from texture import hex_rgb  # noqa: E402

PX = 5000  # pixels par mètre de la vue de face


def oeil(face: np.ndarray, gx: np.ndarray, gy: np.ndarray, o: dict) -> np.ndarray:
    """Un œil d'adulte à la place de l'œil peint : paupière en amande, iris couvert en haut, cils ;
    [gx], [gy] en mètres. La peau d'alentour comble d'abord l'ancien."""
    cx, cy = o["centre"]
    rx, ry = o["efface"]
    vide = ((gx - cx) / rx) ** 2 + ((gy - cy) / ry) ** 2 < 1
    k = flou(vide.astype(float), 6)[..., None]
    face = face * (1 - k) + flou(inpaint(face, flou(vide.astype(float), 6) > 0.02), 8) * k
    dx = np.clip((gx - cx) / o["demi_m"], -1, 1)
    arc = (1 - dx ** 2) ** 0.8
    penche = cy + 0.0012 * dx * np.sign(cx)
    haut, bas = penche + o["haut_m"] * arc, penche - o["bas_m"] * arc
    fin = 0.0006
    ouvert = doux(haut - gy, 0, fin) * doux(gy - bas, 0, fin) * (np.abs(gx - cx) < o["demi_m"])
    rayon = np.hypot(gx - cx, gy - cy - 0.0006)
    blanc = hex_rgb(o["blanc"]) * (0.7 + 0.3 * doux(haut - gy, 0, 0.004))[..., None]
    iris = hex_rgb(o["iris"]) * (0.45 + 0.55 * doux(rayon, 0.0015, 0.0032))[..., None]
    k = 1 - doux(rayon, o["iris_m"] - fin, o["iris_m"])[..., None]
    k = np.concatenate([blanc * (1 - k) + iris * k, ouvert[..., None]], -1)
    face = face * (1 - k[..., 3:]) + k[..., :3] * k[..., 3:]
    cils = (1 - doux(np.abs(gy - haut - 0.0004), 0.0006, 0.0014)) * (np.abs(gx - cx) < o["demi_m"] * 0.97)
    pli = 0.45 * (1 - doux(np.abs(gy - haut - 0.0038), 0.0004, 0.0016)) * (arc > 0.35)
    pli = np.maximum(pli, 0.4 * (1 - doux(np.abs(gy - bas + 0.0003), 0.0004, 0.0012)) * (np.abs(gx - cx) < o["demi_m"]))
    k = np.maximum(cils, pli)[..., None]
    return face * (1 - k) + hex_rgb(o["cils"]) * k


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("id")
    parser.add_argument("--source", required=True)
    args = parser.parse_args()
    r = json.loads((ROOT / "data/personnages/reprises_tenue.json").read_text(encoding="utf-8"))["personnages"][args.id]
    dossier = ROOT / "assets/personnages"
    gltf, blob = read_glb(str(dossier / r["corps"] / f"{r['corps']}.glb"))
    corps = lire(gltf, blob, gltf["nodes"][hd.body_index(gltf)])
    image = np.asarray(Image.open(args.source).convert("RGB"), float) / 255
    masque = np.asarray(Image.open(dossier / r["corps"] / f"{r['corps']}_peau.png").convert("RGB"), float) / 255
    h, w = image.shape[:2]
    # Vue de face du visage, puis retouches, puis retour dans l'atlas.
    x0, x1, y0, y1 = r["cadre"]
    vw, vh = int((x1 - x0) * PX), int((y1 - y0) * PX)
    xy = np.stack([(corps["pos"][:, 0] - x0) * PX, (y1 - corps["pos"][:, 1]) * PX], 1)
    z = -corps["pos"][:, 2]
    ids, bary, prof = rasterize(xy[corps["tri"]], z[corps["tri"]], vw, vh)
    face = bilinear(image, interpolate(corps["uv"].astype(np.float32), corps["tri"], ids, bary))
    gx, gy = np.meshgrid(np.arange(vw) / PX + x0, y1 - np.arange(vh) / PX)
    # Fissures et grain : médiane, sauf sur les traits.
    lisse = np.asarray(Image.fromarray((face * 255).astype(np.uint8)).filter(ImageFilter.MedianFilter(r["mediane_px"])), float)
    traits = np.zeros((vh, vw))
    for x, y, rx, ry in r["traits"]:
        traits = np.maximum(traits, ellipse((vh, vw), (x - x0) * PX, (y1 - y) * PX, rx * PX, ry * PX))
    k = flou(traits, 12)[..., None]
    face = face * k + flou(lisse / 255, 4) * (1 - k)
    for o in r["yeux"]:
        face = oeil(face, gx, gy, o)
    # Atlas : chaque texel de face relit la vue retouchée.
    ids, bary, _ = rasterize((corps["uv"] % 1.0)[corps["tri"]] * [w, h], None, w, h)
    pos = interpolate(corps["pos"].astype(np.float32), corps["tri"], ids, bary)
    nz = interpolate(corps["nrm"].astype(np.float32), corps["tri"], ids, bary)[..., 2]
    lu = np.stack([(pos[..., 0] - x0) / (x1 - x0), (y1 - pos[..., 1]) / (y1 - y0)], -1)
    dedans = (ids >= 0) & ((lu > 0.01) & (lu < 0.99)).all(-1)
    vu = bilinear(np.where(np.isfinite(prof), prof, 9.0)[..., None], np.clip(lu, 0, 0.999))[..., 0]
    dedans &= np.abs(vu + pos[..., 2]) < 0.006
    bord = np.minimum(lu, 1 - lu).min(-1)
    part = (doux(nz, 0.25, 0.5) * doux(bord, 0.01, 0.08) * dedans)[..., None]
    neuf = image * (1 - part) + bilinear(face, np.clip(lu, 0, 0.999)) * part
    # Cheveux : sombres et neutres, creux gardés ; ils quittent le masque.
    grand = np.asarray(Image.fromarray((masque * 255).astype(np.uint8)).resize((w, h), Image.BILINEAR), float) / 255
    c = r["cheveux"]
    haut = pos[..., 1] > np.interp(np.abs(pos[..., 0]), *np.array(c["lisiere"], float).T)
    poil = np.maximum(grand[..., 1], (haut | (pos[..., 2] < c["derriere_z"])) * (pos[..., 1] > c["nuque_y"])) * (ids >= 0)
    poil = np.clip(flou(poil, 2) * 2, 0, 1)[..., None]
    lum = neuf @ LUMA
    creux = np.clip(lum / np.maximum(flou(lum, 10), 0.03), 0.6, 1.3)[..., None]
    neuf = neuf * (1 - poil) + hex_rgb(c["couleur"]) * creux * poil
    # Cou et gorge, oubliés par le masque : même peau que le visage.
    g = r["gorge"]
    rapport = image / np.maximum(image.max(-1, keepdims=True), 0.03)
    chair = (np.abs(pos[..., 0]) < g["x"]) & (pos[..., 1] > g["y"][0]) & (pos[..., 1] < g["y"][1]) & (ids >= 0)
    chair &= flou((rapport[..., 2] < g["bleu"]).astype(float), 2) > 0.5
    chair = np.clip(flou((chair & (poil[..., 0] < 0.1)).astype(float), 1), 0, 1)
    ton = hex_rgb(g["peau"]) * np.clip(creux, 0.85, 1.1)
    neuf = neuf * (1 - chair[..., None]) + ton * chair[..., None]
    neuf = dilate(np.where((ids >= 0)[..., None], neuf, 0), ids >= 0, 10)
    Image.fromarray((np.clip(neuf, 0, 1) * 255).astype(np.uint8)).save(dossier / f"variantes/{args.id}.jpg", quality=88)
    n = masque.shape[0]
    petit = np.asarray(Image.fromarray((poil[..., 0] * 255).astype(np.uint8)).resize((n, n), Image.BOX), float) / 255
    cou = np.asarray(Image.fromarray((chair * 255).astype(np.uint8)).resize((n, n), Image.BOX), float) / 255
    peau = np.maximum(masque[..., 0], cou) * (1 - petit)
    Image.fromarray((np.stack([peau, peau * 0, peau * 0], -1) * 255).astype(np.uint8)).save(
        dossier / f"variantes/{args.id}_peau.png", optimize=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
