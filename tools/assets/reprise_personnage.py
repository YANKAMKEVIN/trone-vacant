#!/usr/bin/env python3
"""Reprise d'un personnage nommé déjà en jeu (tête et tenue), par le calcul, sans génération
(docs/tech/visage.md) : Boué, Ramata, Tidiane adulte.

La repeinture de leur visage n'a pris que d'un côté : l'autre garde des éclats noirs ou dorés.
1. tête : la bonne moitié est reportée en miroir, les grandes taches de couleur sont ramenées au ton
   du visage, le cou et les tempes deviennent unis, la lisière des cheveux est redessinée ;
2. cheveux ras : une coque à petites touffes, sur la même carte UV, remplace le crâne à facettes ;
3. corps : fils sombres au bord des morceaux d'atlas effacés, peau unie, étoffes reteintes par zone.

Usage : python3 tools/assets/reprise_personnage.py <id> --source GLB_AVANT
(réglages : data/personnages/reprises.json)"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path[:0] = [str(HERE), str(HERE / "coiffure"), str(HERE / "visage")]
import coiffure_hd as hd  # noqa: E402
from boucles import CLES, souder  # noqa: E402
from coiffure_a_part import write_glb  # noqa: E402
from corps_etonde import image_de, lire, lisser_bord, ombre, remplacer  # noqa: E402
from couronne import (bosses, carte_rayons, doux, geodesique, lisser, marge, normales)  # noqa: E402
from couronne import lire as lire_rayon  # noqa: E402
from glb_alleger import read_glb  # noqa: E402
from maillage import PART_HAUT, head_uv  # noqa: E402
from meches import unit  # noqa: E402
from raster import dilate, interpolate, rasterize  # noqa: E402
from retouche_visage import LUMA, centre_uv, champ, ellipse, flou, recouvrir  # noqa: E402
from tete import nearest  # noqa: E402
from texture import hex_rgb  # noqa: E402


def miroir(image: np.ndarray, axe: float, bon: str) -> np.ndarray:
    """La moitié [bon] (« gauche » ou « droite » de l'image) reportée sur l'autre, fondue sur l'axe."""
    w = image.shape[1]
    xs = np.arange(w)
    autre = image[:, np.round(2 * axe - xs).astype(int) % w]
    cote = (xs - axe) * (1 if bon == "droite" else -1)
    k = doux(cote, -6, 6)[None, :, None]
    return image * k + autre * (1 - k)


def unir(image: np.ndarray, sain: np.ndarray, ton: np.ndarray, rayon: int, force: float) -> np.ndarray:
    """Grandes taches de couleur ramenées à [ton] : la moyenne d'alentour, prise dans la peau [sain] seule
    (sourcils, yeux et bouche ne comptent pas), est divisée ; les traits gardent leur contraste."""
    p = sain.astype(float)
    bas = flou(image * p[..., None], rayon) / np.maximum(flou(p, rayon), 0.02)[..., None]
    return image * np.clip(ton / np.maximum(bas, 0.02), 0.45, 2.2) ** force


def cheveux(d: np.ndarray, r: dict) -> np.ndarray:
    """Degrés au-dessus de la lisière, à peine ondulée."""
    return marge(d, r["lisiere"]) + 0.8 * np.sin(29 * d[..., 0] + 9 * d[..., 1]) + 0.6 * np.sin(43 * d[..., 1])


def directions(forme: tuple[int, int], uv: np.ndarray, tri: np.ndarray, d: np.ndarray) -> np.ndarray:
    """Direction, vue du centre de la tête, de chaque texel de la carte (longitude × élévation)."""
    h, w = forme
    lon = ((np.arange(w) + 0.5) / w - 0.5) * 2 * np.pi
    v = (np.arange(h) + 0.5) / h
    pente = np.tan((1 - v / PART_HAUT) * np.pi / 2 * (v < PART_HAUT))
    # Sous le centre, la carte suit la hauteur : la direction y vient du maillage.
    ids, bary, _ = rasterize(np.concatenate([uv[tri], uv[tri] - [1, 0]]) * [w, h], None, w, h)
    ids = np.where(ids >= len(tri), ids - len(tri), ids)
    maille = interpolate(d.astype(np.float32), tri, ids, bary)
    out = np.stack(np.broadcast_arrays(np.sin(lon)[None], pente[:, None], np.cos(lon)[None]), -1).copy()
    bas = (v[:, None] >= PART_HAUT) & (ids >= 0)
    out[bas] = maille[bas]
    return unit(out)


def tete(image: np.ndarray, d: np.ndarray, r: dict) -> tuple[np.ndarray, np.ndarray]:
    """(peinture de la tête, masque de peau). Les cheveux ras restent hors du masque : le velours des
    chevelures y poserait un halo blond ; leur couleur neutre évite le reflet du cuir."""
    forme, axe = image.shape[:2], float(r["axe"])
    for copie in r.get("copies", []):
        image = recouvrir(image, copie, axe)
    if r.get("bon"):
        image = miroir(image, axe, r["bon"])
    traits = np.zeros(forme)
    for x, y, rx, ry in r["traits"]:
        for cx in (x, 2 * axe - x):
            traits = np.maximum(traits, ellipse(forme, cx, y, rx, ry))
    ovale = np.array(r["visage"], float)
    ovale = np.concatenate([ovale, np.stack([2 * axe - ovale[::-1, 0], ovale[::-1, 1]], 1)]).tolist()
    dedans = champ(forme, [ovale], 2) > 0.5
    lum = image @ LUMA
    sain = dedans & (traits < 0.5) & (lum > 0.4 * np.median(lum[dedans]))
    ton = hex_rgb(r["peau"])
    image = unir(image, sain, ton, int(r["rayon_px"]), float(r["unir"]))
    # Sourcils, lèvres et contour des yeux : le ton éclairci les avait délavés.
    creuse = np.clip(image @ LUMA / (ton @ LUMA), 0.2, 1)
    for x, y, rx, ry, force in r["contraste"]:
        for cx in (x, 2 * axe - x):
            k = flou(ellipse(forme, cx, y, rx, ry).astype(float), 6)
            image = image * (creuse ** (force * k))[..., None]
    fondu = np.clip(flou(dedans.astype(float), int(r["fondu_px"])) * 2 - 1, 0, 1)[..., None]
    grain = 1 + 0.05 * flou(np.random.default_rng(4).normal(0, 1, forme), 1)[..., None]
    image = image * fondu + ton * grain * (1 - fondu)
    # Oreilles : creux seuls, au ton de la peau.
    for x, y, rx, ry in r.get("creux", []):
        for cx in (x, 2 * axe - x):
            k = flou(ellipse(forme, cx, y, rx, ry).astype(float), 5)[..., None]
            image = image * (1 - k * (1 - np.array(r["creux_ton"])))
    c = r["cheveux"]
    bord = cheveux(d, c) + 1.6 * flou(np.random.default_rng(5).normal(0, 1, forme), 1) * 3
    part = doux(bord, -c["fondu_deg"], c["fondu_deg"])[..., None]
    touffe = 1 + 0.55 * flou(np.random.default_rng(6).normal(0, 1, forme), 1)[..., None]
    image = image * (1 - part) + hex_rgb(c["couleur"]) * np.clip(touffe, 0.5, 1.6) * part
    # Yeux hors de la peau, ternis : le matériau lirait de l'or dans un blanc de l'œil jaune.
    yeux = np.zeros(forme)
    for x, y, rx, ry in r["yeux"]:
        for cx in (x, 2 * axe - x):
            yeux = np.maximum(yeux, ellipse(forme, cx, y, rx, ry))
    yeux = flou(yeux, 3)[..., None]
    haut = image.max(-1, keepdims=True)
    sature = 1 - image.min(-1, keepdims=True) / np.maximum(haut, 1e-3)
    large = np.clip(flou(yeux[..., 0], 5) * 3, 0, 1)[..., None]
    image = haut - (haut - image) * (np.minimum(1, 0.38 / np.maximum(sature, 1e-3)) * large + 1 - large)
    peau = (1 - part) * (1 - yeux)
    return image, np.concatenate([np.where(part > 0.5, 0, peau), peau * 0, peau * 0], -1)


def coque(piece: dict, r: dict, centre: np.ndarray, creux: float) -> dict:
    """Cheveux ras : crâne lissé, relevé de petites touffes, sur la carte UV de la tête."""
    d, tri = geodesique(int(r["finesse"]))
    q = piece["pos"][piece["tri"]].reshape(-1, 3)
    rayon = lire_rayon(carte_rayons(q, np.arange(len(q)).reshape(-1, 3), centre), d)
    dans = cheveux(d, r)
    lisse = lisser(rayon, tri, doux(dans, -2, 6) * 0.9, int(r["passes"]))
    garde = (dans[tri] > -4).any(1) & (rayon[tri] > 0).all(1)
    utile, local = np.unique(tri[garde], return_inverse=True)
    local = local.reshape(-1, 3)
    base = centre + d[utile] * np.maximum(lisse, rayon)[utile][:, None]
    relief = bosses(base, float(r["touffe_m"]), np.random.default_rng(3))
    haut = -0.006 + doux(dans[utile], -3, 5) * (0.006 + r["epaisseur_m"] + r["relief_m"] * relief)
    pos = base + d[utile] * haut[:, None]
    nrm = unit(normales(pos, local) * r["normales"] + normales(base, local) * (1 - r["normales"]))
    # Un point posé à la hauteur du bas de la tête donne la même échelle à la carte.
    uv, tri_uv, extra = head_uv(np.vstack([pos, centre - [0, creux, 0]]), local, centre)
    src = np.concatenate([np.arange(len(pos) + 1), extra])
    src = np.minimum(src, len(pos) - 1)
    w = piece["w"][nearest(pos, piece["pos"])]
    return {"pos": pos[src], "nrm": nrm[src], "uv": uv.astype(float), "w": w[src], "tri": tri_uv}


def morceaux(tri: np.ndarray, uv: np.ndarray, ids: np.ndarray) -> np.ndarray:
    """Numéro du morceau d'atlas de chaque texel (-1 : vide)."""
    _, point = np.unique(np.round(uv, 5), axis=0, return_inverse=True)
    t = point.reshape(-1)[tri]
    groupe = np.arange(t.max() + 1)
    while True:
        bas = groupe[t].min(1)
        neuf = groupe.copy()
        for k in range(3):
            np.minimum.at(neuf, t[:, k], bas)
        if (neuf == groupe).all():
            break
        groupe = neuf
    return np.where(ids >= 0, groupe[t[ids, 0]], -1)


def coeur(lab: np.ndarray, marge_px: int) -> np.ndarray:
    """Texels à plus de [marge_px] du bord de leur morceau (les fils sombres sont au bord)."""
    bon = lab >= 0
    for dy in range(-marge_px, marge_px + 1):
        for dx in range(-marge_px, marge_px + 1):
            bon &= np.roll(lab, (dy, dx), (0, 1)) == lab
    return bon


def boite(pos: np.ndarray, b: dict) -> np.ndarray:
    """Texels d'une boîte : |x|, y, z entre les bornes données (mètres, pose de repos)."""
    out = np.ones(pos.shape[:2], bool)
    for axe, k in (("x", 0), ("y", 1), ("z", 2)):
        if axe in b:
            v = np.abs(pos[..., 0]) if k == 0 else pos[..., k]
            out &= (v >= b[axe][0]) & (v <= b[axe][1])
    return out


def plis(lum: np.ndarray, ici: np.ndarray, lab: np.ndarray, rayon: int, force: float) -> np.ndarray:
    """Plis d'une étoffe : clarté rapportée à celle d'alentour dans le même morceau d'atlas ; les morceaux
    peints plus clairs que leurs voisins ne se voient plus."""
    out = np.ones(lum.shape)
    for n, combien in zip(*np.unique(lab[ici & (lab >= 0)], return_counts=True)):
        if combien < 150:
            continue
        ys, xs = np.nonzero(ici & (lab == n))
        y0, x0 = max(ys.min() - rayon, 0), max(xs.min() - rayon, 0)
        case = slice(y0, ys.max() + rayon + 1), slice(x0, xs.max() + rayon + 1)
        p = (ici & (lab == n))[case].astype(float)
        bas = flou(lum[case] * p, rayon) / np.maximum(flou(p, rayon), 0.02)
        k = np.clip(lum[case] / np.maximum(bas, 0.03), 0.45, 1.3) ** force
        out[case] = np.where(p > 0, k, out[case])
    return out


def encolure(pos: np.ndarray, b: dict) -> np.ndarray:
    """Hauteur au-dessus du bord d'encolure (positif : côté cou) : creux devant et derrière, qui remonte
    jusqu'à [large] sur l'épaule."""
    x = np.abs(pos[..., 0])
    bas = np.where(pos[..., 2] > b["z"], b["devant"], b["dos"])
    return np.where(x < b["large"], pos[..., 1] - bas - (x / b["large"]) ** 2 * (b["haut"] - bas), -1)


def tisser(pos: np.ndarray, force: float) -> np.ndarray:
    """Tissu : traînées verticales irrégulières et trame, d'après la place du texel."""
    tour = np.arctan2(pos[..., 0], pos[..., 2]) * 0.15
    a = np.sin(tour * 310 + 2.5 * np.sin(pos[..., 1] * 23)) * np.sin(tour * 173 + pos[..., 1] * 9)
    b = np.sin(tour * 61 + 1.7 * np.sin(pos[..., 1] * 11)) * np.sin(pos[..., 1] * 17 + tour * 40)
    trame = np.random.default_rng(8).normal(0, 1, pos.shape[:2])
    return 1 + force * (0.5 * a + 0.8 * b + 0.35 * trame)


def corps_repeint(image: np.ndarray, corps: dict, atlas: tuple, r: dict) -> tuple[np.ndarray, np.ndarray]:
    ids, bary = atlas
    plein = ids >= 0
    pos = interpolate(corps["pos"].astype(np.float32), corps["tri"], ids, bary)
    lab = morceaux(corps["tri"], corps["uv"], ids)
    image = dilate(image, coeur(lab, int(r["fil_px"])), int(r["fil_px"]) * 3)
    lum = image @ LUMA
    teinte = image / np.maximum(image.max(-1, keepdims=True), 0.03)
    peau = np.zeros(ids.shape, bool)
    for b in r["peau_zones"]:
        peau |= boite(pos, b)
    for z in r["zones"]:
        ici = boite(pos, z)
        if "rouge" in z:  # étoffe reconnue à sa couleur, taches comblées
            ici &= flou((teinte[..., 1] < z["rouge"]).astype(float), 3) > 0.45
        if "sous" in z:
            ici &= encolure(pos, r["encolures"][z["sous"]]) <= 0
        if "sur" in z:
            ici &= encolure(pos, r["encolures"][z["sur"]]) > 0
        if z.get("lisse"):
            ici = lisser_bord(ici.astype(float), corps, atlas, int(z["lisse"])) > 0.5
        peau &= ~ici
        neuf = hex_rgb(z["couleur"]) * plis(flou(lum, 1), ici, lab, 22, float(z["plis"]))[..., None]
        neuf = neuf * tisser(pos, float(z.get("tissu", 0)))[..., None]
        if "motif" in z:  # chevrons autour du cou
            m = z["motif"]
            loin = np.hypot(pos[..., 0], pos[..., 2] - m["z"])
            tour = np.arctan2(pos[..., 0], pos[..., 2] - m["z"]) * m["nombre"] / np.pi
            trait = np.abs((tour + np.abs((loin / m["large_m"]) % 1 - 0.5) * m["creux"]) % 1 - 0.5) < m["demi"]
            neuf = np.where(trait[..., None], hex_rgb(m["couleur"]), neuf)
        image = np.where(ici[..., None], neuf, image)
    ton = np.clip(ombre(flou(lum, 2), 26, 0.35), 0.85, 1.1)[..., None]
    image = np.where(peau[..., None], hex_rgb(r["peau"]) * ton, image)
    masque = (peau & plein).astype(float)
    return dilate(np.where(plein[..., None], image, 0), plein, 10), dilate(masque[..., None], plein, 10)[..., 0]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("id")
    parser.add_argument("--source", required=True)
    args = parser.parse_args()
    r = json.loads((ROOT / "data/personnages/reprises.json").read_text(encoding="utf-8"))["personnages"][args.id]
    gltf, blob = read_glb(args.source)
    noeuds = gltf["nodes"][hd.body_index(gltf)], gltf["nodes"][hd.find(gltf, "Visage")]
    prims = [gltf["meshes"][n["mesh"]]["primitives"][0] for n in noeuds]
    corps, piece = (lire(gltf, blob, n) for n in noeuds)
    i_corps, image = image_de(gltf, blob, prims[0])
    i_tete, peinte = image_de(gltf, blob, prims[1])
    centre, creux = centre_uv(piece["pos"], piece["uv"], PART_HAUT)
    d = directions(peinte.shape[:2], piece["uv"], piece["tri"], piece["pos"] - centre)
    face, masque_v = tete(peinte, d, r["tete"])
    h, w = image.shape[:2]
    ids, bary, _ = rasterize((corps["uv"] % 1.0)[corps["tri"]] * [w, h], None, w, h)
    tenue, masque = corps_repeint(image, corps, (ids, bary), r["corps"])
    if "finesse" in r["tete"]["cheveux"]:
        poils = coque(piece, r["tete"]["cheveux"], centre, creux)
        n = len(piece["pos"])
        piece = {k: np.vstack([piece[k], poils[k] + (n if k == "tri" else 0)]) for k in CLES}
    out = bytearray(blob)
    for noeud, prim, m in zip(noeuds, prims, (corps, piece)):
        gltf["meshes"][noeud["mesh"]]["primitives"] = [hd._primitive(gltf, out, souder(m), prim["material"])]
    remplacer(gltf, out, i_corps, tenue, "0", 84, 2)
    remplacer(gltf, out, i_tete, face, "visage", 84, 2)
    gltf, propre = hd.compact(gltf, bytes(out))
    dossier = ROOT / "assets/personnages" / args.id
    write_glb(str(dossier / f"{args.id}.glb"), gltf, propre)
    masque = np.stack([masque, masque * 0, masque * 0], -1)
    for nom, m, taille in ((f"{args.id}_peau", masque, (512, 512)), (f"{args.id}_visage_peau", masque_v, (1024, 512))):
        petit = Image.fromarray((np.clip(m, 0, 1) * 255).astype(np.uint8)).resize(taille, Image.BOX)
        petit.save(dossier / f"{nom}.png", optimize=True)
    print(json.dumps({"id": args.id, "corps": len(corps["tri"]), "visage": len(piece["tri"])}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
