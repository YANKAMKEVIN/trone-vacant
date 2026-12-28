#!/usr/bin/env python3
"""Kassoum, rebelle de la Forêt : son propre fichier, sans génération (docs/tech/visage.md).

Il portait la tête de frère Tamo, une peinture de quelques dizaines de pixels sans yeux et un maillage presque
plat : illisible en gros plan. Il garde son corps en tunique verte et reçoit la tête HD de Boué, vieillie
d'après sa figure 2D : cheveux ras et barbe courte grisonnants, joues creusées, peau plus sombre, cou neuf.

Usage : python3 tools/assets/greffe_kassoum.py   (réglages : data/personnages/greffe_kassoum.json)"""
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
import tenue  # noqa: E402
from coiffure_a_part import write_glb  # noqa: E402
from corps_etonde import image_de, lire, remplacer  # noqa: E402
from couronne import doux  # noqa: E402
from glb_alleger import read_glb  # noqa: E402
from greffe_tete import CLES, cou, joindre, rentrer  # noqa: E402
from meches import unit  # noqa: E402
from raster import interpolate, rasterize  # noqa: E402
from retouche_visage import LUMA, champ, ellipse, flou, poils  # noqa: E402
from texture import hex_rgb  # noqa: E402
from traits_kassoum import baudrier, creuser, paupieres, peindre_cuir, resserrer  # noqa: E402

DOSSIER = ROOT / "assets/personnages/kassoum"


def reglages() -> dict:
    return json.loads((ROOT / "data/personnages/greffe_kassoum.json").read_text(encoding="utf-8"))


def doubler(corps: dict, r: dict) -> dict:
    """Le col ouvert reçoit sa doublure : sans elle, on voit le décor au travers de l'étoffe."""
    milieu = corps["pos"][corps["tri"]].mean(1)
    zone = (milieu[:, 1] > r["bas"]) & (np.hypot(milieu[:, 0], milieu[:, 2] - r["z"]) < r["doublure"])
    vus, tri = np.unique(corps["tri"][zone], return_inverse=True)
    dos = {k: corps[k][vus].copy() for k in CLES if k != "tri"}
    dos["pos"] -= dos["nrm"] * 0.002
    dos["nrm"] *= -1
    dos["tri"] = tri.reshape(-1, 3)[:, ::-1]
    return joindre({k: corps[k] for k in CLES}, dos)


def lire_masque(chemin: Path, forme: tuple[int, int]) -> np.ndarray:
    return np.asarray(Image.open(chemin).convert("RGB").resize(forme[::-1], Image.BILINEAR), float) / 255


def peindre_corps(corps: dict, r: dict) -> tuple[np.ndarray, np.ndarray]:
    """(texture, masque) : étoffes vertes de sa tenue, peau ramenée au ton du visage, relief gardé.

    La cape n'a pas de peau : le masque de frère Tamo y prenait ses galons pour des bras."""
    image = np.asarray(tenue.dress({"corps": r["corps"], "tete": "garder", "etoffes": r["etoffes"]}), float) / 255
    masque = lire_masque(ROOT / f"assets/personnages/{r['corps']}/{r['corps']}_peau.png", image.shape[:2])[..., 0]
    h, w = image.shape[:2]
    ids, bary, _ = rasterize((corps["uv"] % 1.0)[corps["tri"]] * [w, h], None, w, h)
    pos = np.nan_to_num(interpolate(corps["pos"].astype(np.float32), corps["tri"], ids, bary)).astype(float)
    x, y, z = np.abs(pos[..., 0]), pos[..., 1], pos[..., 2]
    plein, c = ids >= 0, r["cuisses"]
    b = r["bras"]
    bras = (y < b["y"][1]) & (y > b["y"][0]) & (x > b["x"] + b["pente"] * (b["y"][1] - y)) & (z > b["z"])
    cuisse = plein & (y > c["y"][0]) & (y < c["y"][1]) & (x < c["x"]) & (z > c["z"])
    cape = plein & ~bras & ~cuisse & (y > b["y"][0])
    lum = image @ LUMA
    galon = (cape & (masque > 0.1)).astype(float)
    milieu = np.median(lum[galon > 0])
    galon = np.clip(flou(galon, 2) * 2, 0, 1)[..., None]
    image = image * (1 - galon) + hex_rgb(r["cape"]) * np.clip(lum / milieu, 0.5, 1.5)[..., None] ** 0.6 * galon
    vert = np.clip((image[..., 1] - image[..., [0, 2]].max(-1)) * 12, 0, 1)[..., None] * r["passe"]
    image = image * (1 - vert) + (image @ LUMA)[..., None] * hex_rgb(r["cape"]) / (hex_rgb(r["cape"]) @ LUMA) * vert
    # Galons pâles et taches grises de l'ancienne cape : passés au ton de l'étoffe, à peine plus clairs ; le vert vif s'éteint.
    etoffe = cape | (plein & ~cuisse & (y > r["bas_cape"]["y"]) & (z < r["bas_cape"]["z"]))
    pale = flou((etoffe & (image[..., 1] - image[..., [0, 2]].max(-1) < 0.02)).astype(float), 1)[..., None]
    lum_c = (image @ LUMA)[..., None]
    ton = hex_rgb(r["galon"]) * np.clip(lum_c / np.median(lum_c[pale > 0.9]), 0.6, 1.25) ** 0.6
    image = image * (1 - pale) + ton * pale
    sombre = np.where(plein & ~bras & ~cuisse, doux(y, 0.35, b["y"][0]), 0.0)[..., None]
    image = image * (1 - (1 - r["eteint"]) * sombre)
    peau = np.where(cape, 0.0, np.maximum(flou(masque, 1) * (y > b["y"][0]), cuisse | (bras & (x > b["nu"]))))
    peau = np.clip(np.where(plein, peau, flou(peau, 2)), 0, 1)
    creux = np.clip(lum / np.median(lum[peau > 0.8]), 0.5, 1.45)[..., None] ** 0.7
    creux = np.where(cuisse[..., None], np.clip(creux, 0.85, 1.1), creux)
    k = peau[..., None]
    return image * (1 - k) + hex_rgb(r["peau"]) * creux * k, peau


def peindre_tete(image: np.ndarray, masque: np.ndarray, r: dict) -> tuple[np.ndarray, np.ndarray]:
    """(texture, masque de peau) : l'homme de quarante ans, sec et fatigué, de sa figure 2D."""
    forme, rng = image.shape[:2], np.random.default_rng(int(r["graine"]))
    ref = np.median(image[(masque > 0.8)], 0)
    peau = masque[..., None]
    out = paupieres(image * (1 - peau) + image * (hex_rgb(r["peau"]) / ref) * peau, r["traits"])
    for x, y, rx, ry, force in r["rides"]:
        out = out * (1 - force * flou(ellipse(forme, x, y, rx, ry).astype(float), max(4, int(min(rx, ry) * 0.7))))[..., None]
    poil = np.zeros(forme)
    for z in r["poils"]:
        zone = champ(forme, z["zones"], z["bord_px"]) * (1 - champ(forme, z["sauf"], 6))
        a = (zone * z["couvre"])[..., None]
        out = poils(out * (1 - a) + hex_rgb(z["fond"]) * a, zone, z, float(r["axe"]), rng)
        poil = np.maximum(poil, zone)
    masque = masque * (1 - poil)
    for x, y, rx, ry in r["yeux"]:
        masque = np.minimum(masque, 1 - flou(ellipse(forme, x, y, rx, ry).astype(float), 3))
    return np.clip(out, 0, 1), masque


def main() -> int:
    r = reglages()
    gltf, blob = read_glb(str(ROOT / f"assets/personnages/{r['corps']}/{r['corps']}.glb"))
    noeud = gltf["nodes"][hd.body_index(gltf)]
    prim = gltf["meshes"][noeud["mesh"]]["primitives"][0]
    corps = lire(gltf, blob, noeud)
    noms = [gltf["nodes"][j]["name"].split(":")[-1] for j in gltf["skins"][noeud["skin"]]["joints"]]
    os_tete = next(i for i, n in enumerate(noms) if n.endswith("Head"))
    # L'ancienne tête, son cou et ses mèches : ce que mène l'os de la tête, sauf le col de la cape, qui l'entoure.
    lourd = corps["w"][:, os_tete] + sum(corps["w"][:, i] for i, n in enumerate(noms) if n.endswith("Neck"))
    milieu, c = corps["pos"][corps["tri"]].mean(1), r["col"]
    index, brute = image_de(gltf, blob, prim)
    uv, cote = corps["uv"][corps["tri"]] % 1.0, np.array(brute.shape[1::-1])
    vus = [((uv * np.array(k)[:, None]).sum(1) * cote).astype(int) % cote for k in ((1, 1, 1), (4, 1, 1), (1, 4, 1), (1, 1, 4))
           for k in [np.array(k) / sum(k)]]
    teinte = np.mean([brute[p[:, 1], p[:, 0]] for p in vus], 0)
    etoffe = (teinte[:, 0] > c["rouge"] * teinte[:, 1]) | (teinte @ LUMA > c["clair"])  # cape rouge et galons ivoire
    rayon = np.hypot(milieu[:, 0], milieu[:, 2] - c["z"])
    # Devant, le menton descend plus bas que le haut de la cape.
    devant = (milieu[:, 2] > c["devant"][0]) & (np.abs(milieu[:, 0]) < c["devant"][2])
    haut = np.where(devant, c["devant"][1], c["haut"])
    haut = np.where(rayon < c["pres"][0], np.minimum(haut, c["pres"][1]), haut)
    col = (etoffe | (rayon > c["large"])) & (milieu[:, 1] < haut) & (rayon > c["rayon"])
    ote = (lourd > r["poids_tete"])[corps["tri"]].any(1) & (milieu[:, 1] > r["cou"]["anneaux"][0][0]) & ~col
    corps["tri"] = corps["tri"][~ote]
    corps = doubler(corps, c)
    poids = np.eye(corps["w"].shape[1])[os_tete]
    dg, db = read_glb(str(ROOT / r["donneur"]))
    visage = dg["nodes"][hd.find(dg, "Visage")]
    tete = lire(dg, db, visage)
    _, peinture = image_de(dg, db, dg["meshes"][visage["mesh"]]["primitives"][0])
    tete["pos"] = tete["pos"] * r["echelle"] + r["decalage_m"]
    tete["nrm"] = unit(tete["nrm"] / np.array(r["echelle"]))
    tete["w"] = np.repeat(poids[None], len(tete["pos"]), 0)
    creuser(tete, r["traits"])
    y, bas = tete["pos"][:, 1], r["garde_y"]
    rentrer(tete["pos"], np.where(tete["pos"][:, 2] < -0.01, 1 - doux(y, bas, bas + 0.03), 1 - doux(y, bas - 0.03, bas - 0.01)), r["cou"])
    neuf_cou = cou(r["cou"], corps, poids)
    neuf_cou["uv"][:, 0] = r["cou"]["u_peau"]  # peau nue : ni barbe ni cheveux tirés sur le cou
    neuf_cou["uv"][:, 1] = np.linspace(*r["cou"]["v_peau"], len(neuf_cou["uv"]))
    tete = joindre({k: tete[k] for k in CLES}, neuf_cou)
    image, masque = peindre_corps(corps, r)
    resserrer(corps, r["traits"])
    corps = baudrier(corps, noms, r["traits"]["baudrier"])
    peindre_cuir(image, masque, r["traits"]["baudrier"])
    masque_v = lire_masque(ROOT / "assets/personnages/boue/boue_visage_peau.png", peinture.shape[:2])[..., 0]
    neuf, masque_v = peindre_tete(peinture, masque_v, r)
    out = bytearray(blob)
    remplacer(gltf, out, index, image, "0")
    materiau = hd._material(gltf, out, neuf, "visage", prim["material"])
    gltf["meshes"][noeud["mesh"]]["primitives"] = [hd._primitive(gltf, out, corps, prim["material"])]
    gltf["meshes"].append({"name": "visage", "primitives": [hd._primitive(gltf, out, tete, materiau)]})
    gltf["nodes"].append({"name": "Visage", "mesh": len(gltf["meshes"]) - 1, "skin": noeud["skin"], "extras": {"greffe": "boue"}})
    parent = next((n for n in gltf["nodes"] if hd.body_index(gltf) in n.get("children", [])), None)
    (parent["children"] if parent else gltf["scenes"][0]["nodes"]).append(len(gltf["nodes"]) - 1)
    gltf, propre = hd.compact(gltf, bytes(out))
    DOSSIER.mkdir(exist_ok=True)
    write_glb(str(DOSSIER / "kassoum.glb"), gltf, propre)
    for nom, m, taille in (("peau", masque, (512, 512)), ("visage_peau", masque_v, (1024, 512))):
        petit = np.asarray(Image.fromarray((np.clip(m, 0, 1) * 255).astype(np.uint8)).resize(taille, Image.BOX))
        Image.fromarray(np.stack([petit, petit * 0, petit * 0], -1)).save(DOSSIER / f"kassoum_{nom}.png", optimize=True)
    print(json.dumps({"corps": len(corps["tri"]), "visage": len(tete["tri"]), "haut": round(float(tete["pos"][:, 1].max()), 3)}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
