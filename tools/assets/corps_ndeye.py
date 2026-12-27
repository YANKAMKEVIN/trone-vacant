#!/usr/bin/env python3
"""Peau, cheveux et visage de Ndèye repeints sans génération (docs/tech/peaux.md).

Son masque ne couvrait qu'un tiers de la peau : le reste gardait la photo d'origine, rose pâle, avec des coutures
et une nuque grise. Chaque texel connaît sa place en 3D : bras, mains, cou et visage reçoivent une seule peau
(teinte de sa cible), les cheveux ras leur brun, le bandeau fait le tour de la tête, les yeux et les sourcils,
qui étaient des taches, sont peints. La tunique, les cuirs et le maillage ne changent pas.

Usage : python3 tools/assets/corps_ndeye.py   (réglages : data/personnages/corps_ndeye.json)"""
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
from corps_aya import grain, modele, peau  # noqa: E402
from etoffe_ndeye import cuir_fourreau, etoffes, fourreau, modeler_bras  # noqa: E402
from glb_alleger import read_glb  # noqa: E402
from peau_corps import articulations, au_bracelet  # noqa: E402
from raster import dilate, interpolate, rasterize  # noqa: E402
from retouche_visage import LUMA, flou  # noqa: E402
from texture import hex_rgb  # noqa: E402

DOSSIER = ROOT / "assets/personnages/ndeye"
FICHIERS = ("ndeye", "ndeye_haut")


def reglages() -> dict:
    return json.loads((ROOT / "data/personnages/corps_ndeye.json").read_text(encoding="utf-8"))


def ecart_col(pos: np.ndarray, r: dict) -> np.ndarray:
    """Distance verticale au bord de l'encolure, positive sur la peau."""
    c = r["col"]
    x = np.abs(pos[..., 0])
    bas = np.where(pos[..., 2] > c["fond_z"], c["devant"], c["dos"])
    creux = np.where(pos[..., 2] > c["fond_z"], *c["creux"])
    return pos[..., 1] - bas - np.minimum(x / c["large"], 1.6) ** creux * (c["haut"] - bas)


def bandeau(pos: np.ndarray, r: dict) -> tuple[np.ndarray, np.ndarray]:
    """(bas, haut) du bandeau à l'angle de chaque texel autour de la tête."""
    angle = np.degrees(np.abs(np.arctan2(pos[..., 0], pos[..., 2] - r["tete"]["axe_z"])))
    a, bas, haut = np.array(r["bandeau"], float).T
    return np.interp(angle, a, bas), np.interp(angle, a, haut)


def bords(pos: np.ndarray, os_: dict, r: dict) -> dict[str, np.ndarray]:
    """Liserés repeints au ras de la peau : galon bleu du col et des emmanchures, rebord de cuir des bracelets.
    Ils couvrent l'ancienne peau pâle qui dépassait, avec un bord net."""
    n, b = r["bords"], r["bras"]
    x, y, d = np.abs(pos[..., 0]), pos[..., 1], ecart_col(pos, r)
    galon = (d <= 0) & (d > -n["col_m"]) & (x < r["col"]["large"]) & (y > 1.3)
    galon |= (x > b["debut_x"] - n["emmanchure_m"]) & (x <= b["debut_x"]) & (y < b["haut_y"]) & (y > b["bas_y"])
    debut, fin = b["bracelet_m"]
    cuir = au_bracelet(pos, os_, [debut, debut + n["cuir_m"]]) | au_bracelet(pos, os_, [fin - n["cuir_m"], fin])
    sac = ~au_bras(pos, os_, b["rayon"])
    return {"galon": galon & ~sac & (pos[..., 2] > -0.13) & ~courroie(pos, r), "cuir": cuir}


def courroie(pos: np.ndarray, r: dict) -> np.ndarray:
    k = r["courroie"]
    p, q = np.array(k["de"]), np.array(k["a"])
    axe = (q - p) / np.linalg.norm(q - p)
    d = np.abs((pos[..., 0] - p[0]) * axe[1] - (pos[..., 1] - p[1]) * axe[0])
    return (d < k["demi"]) & (pos[..., 2] < r["col"]["fond_z"]) & (pos[..., 1] < r["tete"]["bas_y"])


def au_bras(pos: np.ndarray, os_: dict, rayon: float) -> np.ndarray:
    """Près de l'os du bras : le sac et le rouleau, posés sur l'épaule, restent dehors."""
    out = np.ones(pos.shape[:-1], bool)
    for cote, signe in (("Left", 1), ("Right", -1)):
        a, b = os_[cote + "Arm"], os_[cote + "ForeArm"]
        axe = (b - a) / np.linalg.norm(b - a)
        t = (pos - a) @ axe
        loin = np.linalg.norm(pos - a - t[..., None] * axe, axis=-1) > rayon
        out &= ~(loin & (pos[..., 0] * signe > 0) & (t > -0.03) & (t < 0.12) & (pos[..., 1] > a[1]))
    return out


def zones(pos: np.ndarray, os_: dict, r: dict) -> dict[str, np.ndarray]:
    """Place de la peau, des cheveux et du bandeau, d'après la seule géométrie."""
    x, y = np.abs(pos[..., 0]), pos[..., 1]
    b, t = r["bras"], r["tete"]
    bras = (x > b["debut_x"]) & (y < b["haut_y"]) & (y > b["bas_y"]) & ~au_bracelet(pos, os_, b["bracelet_m"])
    bras &= au_bras(pos, os_, b["rayon"])
    # Derrière la nuque commence le sac, à la même hauteur.
    nuque = pos[..., 2] > t["nuque_z"] - 0.5 * np.maximum(1.47 - y, 0)
    tete = (x < t["large_x"]) & (y > t["bas_y"]) & (nuque | (y > 1.47))
    cou = (ecart_col(pos, r) > 0) & (x < r["col"]["large"]) & (y <= t["bas_y"] + 0.02)
    cou &= ~courroie(pos, r) & nuque
    bas, haut = bandeau(pos, r)
    return {"peau": bras | cou | (tete & (y < bas)), "tete": tete & (y < bas), "bras": bras,
            "cheveux": tete & (y > haut), "bandeau": tete & (y >= bas) & (y <= haut)}


def couche(dessous: np.ndarray, teinte: np.ndarray, part: np.ndarray) -> np.ndarray:
    k = np.clip(part, 0, 1)[..., None]
    return dessous * (1 - k) + teinte * k


def peindre_visage(out: np.ndarray, pos: np.ndarray, r: dict, px: float) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    """(visage peint, part des yeux, part des sourcils) ; [px] : taille d'un texel, pour des bords nets."""
    v, c = r["visage"], {k: hex_rgb(t) for k, t in r["teintes"].items()}
    x, y = pos[..., 0] - v["axe"], pos[..., 1]
    face = pos[..., 2] > v["devant_z"]
    ax = np.abs(x)
    ecart, oy, demi, sup, inf = v["yeux"]
    u = (ax - ecart) / demi
    dy = y - oy - 0.0012 * u  # coin externe un peu plus haut
    creux = np.clip(1 - np.abs(u), 0, 1)
    dessus, dessous = sup * creux ** 0.55, -inf * creux ** 0.7
    # Orbite : ombre douce autour de l'œil, plus forte vers le nez.
    ombre = np.exp(-((ax - ecart + 0.004) / 0.019) ** 2 - ((y - oy - 0.006) / 0.0105) ** 2)
    out = out * (1 - 0.3 * ombre * face)[..., None]
    pli = np.exp(-((dy - dessus - 0.0032) / 0.0009) ** 2) * (np.abs(u) < 1.05)
    out = out * (1 - 0.35 * pli * face)[..., None]
    oeil = np.clip(np.minimum(dessus - dy, dy - dessous) / px + 0.5, 0, 1) * (np.abs(u) < 1) * face
    blanc = c["blanc"] * (1 - 0.35 * np.clip((dy - dessus + 0.003) / 0.003, 0, 1) - 0.15 * np.abs(u))[..., None]
    rayon = np.hypot(ax - ecart, dy - 0.0008)
    blanc = couche(blanc, c["iris"], (v["iris"] - rayon) / px + 0.5)
    blanc = couche(blanc, c["trait"], (v["iris"] * 0.45 - rayon) / px + 0.5)
    blanc = couche(blanc, np.ones(3) * 0.9, (0.0011 - np.hypot(x - np.sign(x) * ecart + 0.0016, dy - 0.0028)) / px + 0.5)
    out = couche(out, blanc, oeil)
    cils = np.clip((0.0011 - np.abs(dy - dessus - 0.0004)) / px + 0.5, 0, 1) * (np.abs(u) < 1.06) * face
    out = couche(out, c["trait"], cils)
    a, b, sy, arche, epais = v["sourcils"]
    s = np.clip((ax - a) / (b - a), 0, 1)
    ligne = sy + arche * np.sin(np.pi * np.clip(s * 0.85 + 0.1, 0, 1)) - 0.004 * s ** 2
    demi_s = epais * (1 - 0.75 * s) * np.clip(s * 8 + 0.55, 0, 1)
    dans = (ax > a - 0.001) & (ax < b)
    sourcil = np.clip((demi_s - np.abs(y - ligne)) / (px * 1.6) + 0.5, 0, 1) * dans * face * 0.92
    out = couche(out, c["cheveux"], sourcil)
    my, mx, haute, basse = v["bouche"]
    m = np.clip(1 - (ax / mx) ** 2, 0, 1)
    arc = haute * m ** 0.8 * (1 - 0.22 * np.exp(-(ax / 0.004) ** 2))
    dm = y - my
    levres = np.clip(np.minimum(arc - dm, dm + basse * m ** 0.7) / (px * 2) + 0.5, 0, 1) * (ax < mx) * face
    rose = c["levre"] * (1.0 + 0.2 * np.exp(-((dm + 0.0045) / 0.0022) ** 2) * m - 0.18 * (dm > 0))[..., None]
    out = couche(out, rose, levres * 0.85)
    out = couche(out, c["trait"], np.exp(-(dm / 0.0009) ** 2) * (ax < mx) * m ** 0.5 * 0.75 * face)
    out = out * (1 - 0.2 * np.exp(-((dm + basse + 0.003) / 0.003) ** 2 - (ax / 0.014) ** 2) * face)[..., None]
    nx, ny = v["narines"]
    trou = np.exp(-((ax - nx) / 0.004) ** 2 - ((y - ny) / 0.0022) ** 2) * face
    out = out * (1 - 0.65 * trou)[..., None]
    return out, oeil, sourcil


def traiter(nom: str, r: dict) -> tuple[np.ndarray, np.ndarray]:
    """Repeint [nom].glb ; rend (peau, cheveux) en parts de masque."""
    chemin = DOSSIER / f"{nom}.glb"
    gltf, blob = read_glb(str(chemin))
    noeud = gltf["nodes"][hd.body_index(gltf)]
    corps = ce.lire(gltf, blob, noeud)
    index, image = ce.image_de(gltf, blob, gltf["meshes"][noeud["mesh"]]["primitives"][0])
    cote = image.shape[0]
    ids, bary, _ = rasterize((corps["uv"] * cote)[corps["tri"]], None, cote, cote)
    plein = ids >= 0
    pos = interpolate(corps["pos"].astype(np.float32), corps["tri"], ids, bary)
    relief = interpolate(modele(corps).astype(np.float32), corps["tri"], ids, bary)[..., 0]
    nrm = interpolate(corps["nrm"].astype(np.float32), corps["tri"], ids, bary)
    os_ = articulations(gltf, blob)
    z = zones(pos, os_, r)
    z |= bords(pos, os_, r)
    z["fourreau"] = fourreau(pos, r) & ~z["peau"] & ~z["galon"]
    ton, forme, k = hex_rgb(r["teintes"]["peau"]), (cote, cote), cote / 2048
    lum = image @ LUMA
    fin = np.clip(np.maximum(lum, 0.03) / np.maximum(flou(lum, max(2, round(9 * k))), 0.04), 0.8, 1.2)
    chair = peau(ton, relief, fin ** r["peau"]["detail"], forme, r["peau"])
    # Le relief d'un maillage allégé se lit plus plat, donc plus clair : la même peau dans les deux fichiers.
    chair = chair * (ton @ LUMA) / np.median(chair[z["peau"] & plein] @ LUMA)
    chair = modeler_bras(chair, pos, nrm, os_, z["bras"], r)
    # Ombre de la mâchoire sur le cou, et paumes un peu plus claires que le dos de la main.
    gorge = np.exp(-((pos[..., 1] - 1.425) / 0.022) ** 2) * (np.abs(pos[..., 0]) < 0.08) * (pos[..., 2] < 0.05)
    chair = chair * (1 - 0.22 * gorge)[..., None]
    chair, oeil, sourcil = peindre_visage(chair, pos, r, 0.0011 / k * 0.5)
    ras = hex_rgb(r["teintes"]["cheveux"]) * np.clip(1 + 0.22 * grain(forme, max(1, round(2 * k)), 8), 0.5, 1.6)[..., None]
    bas, haut = bandeau(pos, r)
    v = np.clip((pos[..., 1] - bas) / (haut - bas), 0, 1)
    plis = 0.55 + 0.45 * np.sin(np.pi * v) + 0.06 * np.sin(v * 19)
    tissu = couche(np.ones((*forme, 3)) * hex_rgb(r["teintes"]["bandeau_ombre"]), hex_rgb(r["teintes"]["bandeau"]), plis)
    pris = z["peau"] | z["galon"] | z["cuir"] | z["fourreau"] | z["cheveux"] | z["bandeau"]
    out = etoffes(image, pos, plein, r, pris)
    for nom_zone, matiere in (("peau", chair), ("cheveux", ras), ("bandeau", tissu),
                             ("galon", hex_rgb(r["teintes"]["galon"]) * fin[..., None]),
                             ("cuir", hex_rgb(r["teintes"]["cuir"]) * fin[..., None]),
                             ("fourreau", cuir_fourreau(pos, relief, r, k))):
        out = np.where((z[nom_zone] & plein)[..., None], matiere, out)
    peinte = dilate(np.where(plein[..., None], out, 0), plein, max(4, round(10 * k)))
    peinte = np.where(peinte.max(-1, keepdims=True) > 0, peinte, image)
    sortie = bytearray(blob)
    ce.remplacer(gltf, sortie, index, peinte, gltf["images"][index].get("name", "0"), 92)
    gltf, propre = hd.compact(gltf, bytes(sortie))
    write_glb(str(chemin), gltf, propre)
    chair_ = np.where(z["tete"], z["peau"] * (1 - np.maximum(oeil, sourcil)), z["peau"])
    poils = np.maximum(z["cheveux"], np.where(z["tete"], sourcil, 0))
    return tuple(dilate((c * plein)[..., None].astype(float), plein, 10)[..., 0] for c in (chair_, poils))


def separer(peau: np.ndarray, cheveux: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """Peau ou cheveu, jamais les deux : à la lisière, réduire l'image mêlait les canaux. Le plus fort l'emporte."""
    fort = peau >= cheveux
    return np.where(fort, peau, np.minimum(peau, 255 - cheveux)), np.where(fort, np.minimum(cheveux, 255 - peau), cheveux)


def main() -> int:
    r = reglages()
    masques = {nom: traiter(nom, r) for nom in FICHIERS}
    taille = (1024, 1024)
    canaux = [np.asarray(Image.fromarray((np.clip(c, 0, 1) * 255).astype(np.uint8)).resize(taille, Image.BOX))
              for c in masques["ndeye_haut"]]
    peau, cheveux = separer(*canaux)
    Image.fromarray(np.stack([peau, cheveux, peau * 0], -1)).save(DOSSIER / "ndeye_peau.png", optimize=True)
    print(json.dumps({"peau": round(float(masques["ndeye_haut"][0].mean()), 3)}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
