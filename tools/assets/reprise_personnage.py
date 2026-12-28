#!/usr/bin/env python3
"""Reprise d'un personnage nommé déjà en jeu (tête et tenue), par le calcul, sans génération
(docs/tech/visage.md) : Boué, Ramata, Tidiane adulte.

La repeinture de leur visage n'a pris que d'un côté : l'autre garde des éclats noirs ou dorés.
1. tête : la bonne moitié est reportée en miroir, les grandes taches de couleur sont ramenées au ton
   du visage, le cou et les tempes deviennent unis, la lisière des cheveux est redessinée ;
2. cheveux ras : une coque à petites touffes, sur la même carte UV, remplace le crâne à facettes ;
3. corps : fils sombres au bord des morceaux d'atlas effacés, peau unie, étoffes reteintes par zone.

Relancer : remettre d'abord la peinture d'avant des « variantes » (git), l'outil les réécrit.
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
from couture import raccorder_cou  # noqa: E402
from couronne import doux, marge  # noqa: E402
from crane import inpaint  # noqa: E402
from glb_alleger import read_glb  # noqa: E402
from maillage import PART_HAUT  # noqa: E402
from meches import unit  # noqa: E402
from modele_visage import lisser_normales, lisser_taches, modeler, rayons_peints, sellerie, yeux_bruns  # noqa: E402
from ras import cheveux, chignon, coiffe, coque, sommet  # noqa: E402
from torsades import crane, torsades  # noqa: E402
from raster import dilate, interpolate, rasterize  # noqa: E402
from retouche_visage import LUMA, centre_uv, champ, ellipse, flou, recouvrir  # noqa: E402
from texture import hex_rgb  # noqa: E402


def miroir(image: np.ndarray, axe: float, bon: str) -> np.ndarray:
    """La moitié [bon] (« gauche » ou « droite » de l'image) reportée sur l'autre, fondue sur l'axe."""
    w = image.shape[1]
    xs = np.arange(w)
    autre = image[:, np.round(2 * axe - xs).astype(int) % w]
    cote = (xs - axe) * (1 if bon == "droite" else -1)
    k = doux(cote, -6, 6)[None, :, None]
    return image * k + autre * (1 - k)


def sans_eclats(image: np.ndarray, ou: np.ndarray, seuil: float) -> np.ndarray:
    """Écailles jaunes ou claires de la repeinture, comblées par la peau qui les entoure."""
    jaune = np.minimum(image[..., 0], image[..., 1]) - 0.6 * image[..., 2]
    ecaille = ou & (jaune - flou(jaune, 14) > seuil)
    large = flou(ecaille.astype(float), 3) > 0.04
    k = flou(large.astype(float), 2)[..., None]
    return image * (1 - k) + flou(inpaint(image, large), 2) * k


def unir(image: np.ndarray, sain: np.ndarray, ton: np.ndarray, rayon: int, force: float) -> np.ndarray:
    """Grandes taches de couleur ramenées à [ton] : la moyenne d'alentour, prise dans la peau [sain] seule
    (sourcils, yeux et bouche ne comptent pas), est divisée ; les traits gardent leur contraste."""
    p = sain.astype(float)
    bas = flou(image * p[..., None], rayon) / np.maximum(flou(p, rayon), 0.02)[..., None]
    return image * np.clip(ton / np.maximum(bas, 0.02), 0.45, 2.2) ** force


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
    # Texels vides sous le menton : du cou, pas des cheveux (le noir débordait en pointillé sur la nuque).
    out[(v[:, None] >= PART_HAUT) & (ids < 0)] = [0, -1, 0]
    return unit(out)


def tete(image: np.ndarray, d: np.ndarray, r: dict, rayon: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """(peinture de la tête, masque de peau). Les cheveux ras restent hors du masque : le velours des
    chevelures y poserait un halo blond ; leur couleur neutre évite le reflet du cuir."""
    forme, axe = image.shape[:2], float(r["axe"])
    for copie in r.get("copies", []):
        image = recouvrir(image, copie, axe)
    if r.get("bon"):
        image = miroir(image, axe, r["bon"])
    image = lisser_taches(image, r.get("lisses", []), axe)
    traits = np.zeros(forme)
    for x, y, rx, ry in r["traits"]:
        for cx in (x, 2 * axe - x):
            traits = np.maximum(traits, ellipse(forme, cx, y, rx, ry))
    ovale = np.array(r["visage"], float)
    ovale = np.concatenate([ovale, np.stack([2 * axe - ovale[::-1, 0], ovale[::-1, 1]], 1)]).tolist()
    dedans = champ(forme, [ovale], 2) > 0.5
    if "eclats" in r:
        image = sans_eclats(image, dedans & (traits < 0.5), float(r["eclats"]))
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
    avant = image
    grain = 1 + 0.05 * flou(np.random.default_rng(4).normal(0, 1, forme), 1)[..., None]
    image = image * fondu + ton * grain * (1 - fondu)
    # Oreilles : creux seuls, au ton de la peau.
    for x, y, rx, ry in r.get("creux", []):
        for cx in (x, 2 * axe - x):
            k = flou(ellipse(forme, cx, y, rx, ry).astype(float), 5)[..., None]
            image = image * (1 - k * (1 - np.array(r["creux_ton"])))
    # Oreille peinte à côté de l'oreille modelée : ramenée dessus, au ton de la peau, des deux côtés.
    for o in r.get("oreilles", []):
        (x, y, rx, ry), (dx, dy) = o["zone"], o["de"]
        src = np.roll(avant, (-dy, -dx), (0, 1))
        for miroite in (False, True):
            zone = ellipse(forme, 2 * axe - x if miroite else x, y, rx, ry)
            pris = miroir(src, axe, "gauche") if miroite else src
            k = flou(zone.astype(float), 4)[..., None]
            image = image * (1 - k) + pris * ton / np.median(pris[zone], 0) * k
    if "modele" in r:
        image = modeler(image, rayon, r["modele"] | {"axe": axe})
    c = r["cheveux"]
    if "duvet" in c:  # côtés rasés : ombre de cheveux
        bas = marge(d, c["duvet"]["lisiere"]) + 3 * flou(np.random.default_rng(7).normal(0, 1, forme), 2)
        ombre_ = (doux(bas, -7, 14) * c["duvet"]["force"])[..., None]
        image = image * (1 - ombre_) + hex_rgb(c["couleur"]) * ombre_
    bord = cheveux(d, c) + 1.6 * flou(np.random.default_rng(5).normal(0, 1, forme), 1) * 3
    part = doux(bord, -c["fondu_deg"], c["fondu_deg"])
    if "fondu_haut_deg" in c:  # dégradé : la peau se devine sous les cheveux ras, de plus en plus denses
        part = c["ras"] * part + (c["couvre"] - c["ras"]) * doux(bord, 0, c["fondu_haut_deg"])
    part = part[..., None]
    touffe = coiffe(d, c, np.random.default_rng(6), flou)[..., None]
    image = image * (1 - part) + hex_rgb(c["couleur"]) * touffe * part
    if "neutre" in c:  # peau sous des cheveux ras : un brun sombre saturé luirait comme du cuir
        gris = (image @ LUMA)[..., None]
        image = gris + (image - gris) * (1 - 0.85 * doux(part, *c["neutre"]))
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
    if "oeil" in r:
        image = yeux_bruns(image, r["oeil"], axe)
    peau = np.where(part > 0.5, 0, 1 - part)
    if "masque_deg" in c:  # sans grain : un masque moucheté pose des points de cuir luisant sous les cheveux ras
        peau = 1 - doux(cheveux(d, c), *c["masque_deg"])[..., None]
    peau = peau * (1 - yeux)
    return image, np.concatenate([peau, peau * 0, peau * 0], -1)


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
    """Texels d'une boîte : |x| (ou X, signé), y, z entre les bornes données (mètres, pose de repos)."""
    out = np.ones(pos.shape[:2], bool)
    for axe, k in (("x", 0), ("X", 0), ("y", 1), ("z", 2)):
        if axe in b:
            v = np.abs(pos[..., 0]) if axe == "x" else pos[..., k]
            out &= (v >= b[axe][0]) & (v <= b[axe][1])
    if "bande" in b:  # sangle : [x, y] de ses deux bouts, demi-largeur
        (x0, y0), (x1, y1), demi = b["bande"]
        long = np.hypot(x1 - x0, y1 - y0)
        ecart = ((pos[..., 0] - x0) * (y1 - y0) - (pos[..., 1] - y0) * (x1 - x0)) / long
        out &= np.abs(ecart) < demi
    if "rond" in b:  # anneau, médaillon : [x, y, rayon]
        x0, y0, rayon = b["rond"]
        out &= np.hypot(pos[..., 0] - x0, pos[..., 1] - y0) < rayon
    return out


def plis(lum: np.ndarray, ici: np.ndarray, lab: np.ndarray, rayon: int, force: float,
         plancher: float = 0.45) -> np.ndarray:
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
        k = np.clip(lum[case] / np.maximum(bas, 0.03), plancher, 1.3) ** force
        out[case] = np.where(p > 0, k, out[case])
    return out


def combler(lum: np.ndarray, ici: np.ndarray, autre: np.ndarray) -> np.ndarray:
    """Clarté de l'étoffe [ici] sans ses accrocs : une [autre] couleur, ou une fente bien plus sombre que
    l'étoffe d'alentour ; elle y est prise autour."""
    p = ici.astype(float)
    bas = flou(lum * p, 14) / np.maximum(flou(p, 14), 0.02)
    large = flou((ici & (autre | (lum < 0.72 * bas))).astype(float), 2) > 0.08
    return np.where(large, flou(inpaint(np.repeat(lum[..., None], 3, -1), large | ~ici), 2)[..., 0], lum)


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
    avant = image
    image = dilate(image, coeur(lab, int(r["fil_px"])), int(r["fil_px"]) * 3)
    lum = image @ LUMA
    teinte = image / np.maximum(image.max(-1, keepdims=True), 0.03)
    peau = np.zeros(ids.shape, bool)
    for b in r["peau_zones"]:
        ici = boite(pos, b)
        if "teinte" in b:  # chair reconnue à sa couleur, entre deux étoffes
            vert = teinte[..., 1]
            ici &= flou(((vert > b["teinte"][0]) & (vert < b["teinte"][1])).astype(float), 3) > 0.5
        if "sature" in b:  # ni métal, ni cuir gris
            ici &= flou((1 - teinte.min(-1) > b["sature"]).astype(float), 2) > 0.5
        peau |= ici
    for z in r["zones"]:
        ici = boite(pos, z)
        if "rouge" in z:  # étoffe reconnue à sa couleur, taches comblées
            ici &= flou((teinte[..., 1] < z["rouge"]).astype(float), 3) > 0.45
        if "vert" in z:
            ici &= flou((teinte[..., 1] > z["vert"]).astype(float), 2) > 0.5
        if "sous" in z:
            ici &= encolure(pos, r["encolures"][z["sous"]]) <= 0
        if "sur" in z:
            ici &= encolure(pos, r["encolures"][z["sur"]]) > 0
        for b in z.get("sauf", []):
            ici &= ~boite(pos, b)
        if z.get("lisse"):
            ici = lisser_bord(ici.astype(float), corps, atlas, int(z["lisse"])) > 0.5
        peau &= ~ici
        clair = lum
        if "accroc" in z:  # fentes et éclats d'une autre couleur dans l'étoffe : comblés avant les plis
            clair = combler(lum, ici, teinte[..., 1] >= z["accroc"])
        neuf = plis(flou(clair, 1), ici, lab, 22, float(z["plis"]), float(z.get("plancher", 0.45)))[..., None]
        neuf = hex_rgb(z["couleur"]) * neuf * tisser(pos, float(z.get("tissu", 0)))[..., None]
        if "motif" in z:  # chevrons autour du cou
            m = z["motif"]
            loin = np.hypot(pos[..., 0], pos[..., 2] - m["z"])
            tour = np.arctan2(pos[..., 0], pos[..., 2] - m["z"]) * m["nombre"] / np.pi
            trait = np.abs((tour + np.abs((loin / m["large_m"]) % 1 - 0.5) * m["creux"]) % 1 - 0.5) < m["demi"]
            trait &= encolure(pos, r["encolures"][z["sur"]]) > m["marge"]  # trois couleurs par bloc : du gris
            neuf = np.where(trait[..., None], hex_rgb(m["couleur"]), neuf)
        image = np.where(ici[..., None], neuf, image)
    if "sellerie" in r:
        cuir = boite(pos, r["sellerie"]["ou"]) & ~peau & (teinte[..., 1] < 0.93)
        for b in r["sellerie"]["sauf"]:
            cuir &= ~boite(pos, b)
        image = sellerie(image, pos, cuir, r["sellerie"])
    if "garde" in r:  # étoffe et cuir d'origine ; seule la chair claire restée au bord passe à la peau
        clair = (avant @ LUMA > r["garde"]["clair"]) & (1 - teinte.min(-1) > r["garde"]["sature"])
        peau |= (flou(peau.astype(float), int(r["garde"]["bord_px"])) > 0.02) & clair & (teinte[..., 1] > 0.6)
        for b in r["garde"]["sauf"]:
            peau &= ~boite(pos, b)
        image = avant
    ton = np.clip(ombre(flou(lum, 2), 26, 0.35), *r.get("ton", [0.85, 1.1]))[..., None]
    image = np.where(peau[..., None], hex_rgb(r["peau"]) * ton, image)
    masque = (peau & plein).astype(float)
    return dilate(np.where(plein[..., None], image, 0), plein, 10), dilate(masque[..., None], plein, 10)[..., 0]


def ajouter(piece: dict, autre: dict) -> dict:
    n = len(piece["pos"])
    return {k: np.vstack([piece[k], autre[k] + (n if k == "tri" else 0)]) for k in CLES}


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
    c = r["tete"]["cheveux"]
    if "ote" in c:  # queue ou mèches sculptées d'un bloc
        dehors = np.zeros(len(piece["tri"]), bool)
        for b in c["ote"]:
            dehors |= boite(piece["pos"][piece["tri"]].mean(1)[None] - centre, b)[0]
        piece["tri"] = piece["tri"][~dehors]
    if "normales" in r["tete"]:
        piece["nrm"] = lisser_normales(piece, r["tete"]["normales"], float(r["tete"]["axe"]), peinte.shape[:2])
    if "crane" in c:
        autre, bloc = read_glb(str(ROOT / c["crane"]["modele"]))
        m = lire(autre, bloc, autre["nodes"][hd.find(autre, "Visage")])
        piece = crane(piece, m, centre_uv(m["pos"], m["uv"], PART_HAUT)[0], c["crane"], centre, creux)
    d = directions(peinte.shape[:2], piece["uv"], piece["tri"], piece["pos"] - centre)
    face, masque_v = tete(peinte, d, r["tete"], rayons_peints(piece, peinte.shape[:2], centre, creux))
    h, w = image.shape[:2]
    ids, bary, _ = rasterize((corps["uv"] % 1.0)[corps["tri"]] * [w, h], None, w, h)
    tenue, masque = corps_repeint(image, corps, (ids, bary), r["corps"])
    poils = [coque(piece, c, centre, creux)]
    if "sommet_deg" in c:
        poils[0] = sommet(poils[0], centre, float(c["sommet_deg"]))
    if "chignon" in c:
        poils.append(chignon(c["chignon"], centre, poils[0], creux))
    if "torsades" in c:
        poils.append(torsades(poils[0], c["torsades"], centre))
    if "enfonce_m" in c:  # crâne d'origine rentré sous la coque : ses facettes la perçaient en points noirs
        rayons = piece["pos"] - centre
        piece["pos"] = piece["pos"] - unit(rayons) * (doux(cheveux(unit(rayons), c), 7, 13) * c["enfonce_m"])[:, None]
    if "cache_deg" in c:  # crâne entièrement couvert par la coque : ses triangles vont aux torsades
        couvert = cheveux(unit(piece["pos"] - centre), c) > c["cache_deg"]
        piece["tri"] = piece["tri"][~couvert[piece["tri"]].all(1)]
    # La carte se répète : au bas du cou, le noir du sommet du crâne bavait en pointillé.
    piece["uv"][:, 1] = np.minimum(piece["uv"][:, 1], 0.985)
    if "cou" in r:
        piece = raccorder_cou(corps, piece, r["cou"])
    for p in poils:
        piece = ajouter(piece, p)
    out = bytearray(blob)
    for noeud, prim, m in zip(noeuds, prims, (corps, piece)):
        gltf["meshes"][noeud["mesh"]]["primitives"] = [hd._primitive(gltf, out, souder(m), prim["material"])]
    remplacer(gltf, out, i_corps, tenue, "0", 84, r["corps"].get("chroma", 2))
    remplacer(gltf, out, i_tete, face, "visage", 84, 2)
    gltf, propre = hd.compact(gltf, bytes(out))
    dossier = ROOT / "assets/personnages" / args.id
    write_glb(str(dossier / f"{args.id}.glb"), gltf, propre)
    # Autres personnages sur ce corps (autre tenue) : la peau de leur texture suit celle du corps.
    for nom in r.get("variantes", []):
        chemin = ROOT / "assets/personnages/variantes" / f"{nom}.jpg"
        autre = np.asarray(Image.open(chemin).convert("RGB").resize((w, h)), float) / 255
        k = np.clip(flou(masque, 1), 0, 1)[..., None]
        neuve = np.where(masque[..., None] > 0.5, tenue, autre * (1 - k) + tenue * k)
        Image.fromarray((np.clip(neuve, 0, 1) * 255).astype(np.uint8)).save(chemin, quality=88)
    masque = np.stack([masque, masque * 0, masque * 0], -1)
    for nom, m, taille in ((f"{args.id}_peau", masque, (512, 512)), (f"{args.id}_visage_peau", masque_v, (1024, 512))):
        petit = Image.fromarray((np.clip(m, 0, 1) * 255).astype(np.uint8)).resize(taille, Image.BOX)
        petit.save(dossier / f"{nom}.png", optimize=True)
    print(json.dumps({"id": args.id, "corps": len(corps["tri"]), "visage": len(piece["tri"])}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
