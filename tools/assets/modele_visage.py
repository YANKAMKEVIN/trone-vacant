"""Retouches peintes d'un visage repris (reprise_personnage.py), sans génération : creux et reliefs lus sur le
maillage, yeux bruns, coutures et rivets d'un plastron. Chaque retouche est une option des réglages."""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE / "coiffure"), str(HERE / "visage")]
from couronne import carte_rayons, lire  # noqa: E402
from crane import inpaint  # noqa: E402
from maillage import PART_HAUT  # noqa: E402
from retouche_visage import champ, ellipse, flou  # noqa: E402
from texture import hex_rgb  # noqa: E402


def rayons_peints(piece: dict, forme: tuple[int, int], centre: np.ndarray, creux: float) -> np.ndarray:
    """Distance au centre de la tête de chaque texel (0 : vide), sur la surface du dehors : des faces cachées
    partagent la même place sur la carte. Sous le centre, la carte suit la hauteur, pas l'élévation."""
    h, w = forme
    carte = carte_rayons(piece["pos"], piece["tri"], centre)
    lon = ((np.arange(w) + 0.5) / w - 0.5) * 2 * np.pi
    v = (np.arange(h) + 0.5) / h
    elev = np.repeat(np.where(v < PART_HAUT, (1 - v / PART_HAUT) * np.pi / 2, 0)[:, None], w, 1)
    pas = -np.linspace(0, np.radians(80), 240)
    for k in range(w):
        r = lire(carte, np.stack([np.sin(lon[k]) * np.cos(pas), np.sin(pas), np.cos(lon[k]) * np.cos(pas)], 1))
        bas = np.maximum.accumulate(-r * np.sin(pas))
        elev[v >= PART_HAUT, k] = np.interp((v[v >= PART_HAUT] - PART_HAUT) / (1 - PART_HAUT) * creux, bas, pas)
    d = np.stack([np.sin(lon) * np.cos(elev), np.sin(elev), np.cos(lon) * np.cos(elev)], -1)
    return lire(carte, d.reshape(-1, 3)).reshape(h, w)


def modeler(image: np.ndarray, rayon: np.ndarray, r: dict) -> np.ndarray:
    """Creux assombris et arêtes éclaircies d'après le relief du maillage : orbites, ailes du nez, pli des
    lèvres, conque de l'oreille. [r] : echelles (px), profondeur_m, creux, arete (parts de clarté)."""
    plein = (rayon > 0).astype(float)
    total = np.zeros(rayon.shape)
    for px in r["echelles"]:
        bas = flou(rayon, px) / np.maximum(flou(plein, px), 0.05)
        total += np.where(plein > 0, (rayon - bas) / r["profondeur_m"], 0) / len(r["echelles"])
    total = flou(np.clip(total, -1, 1), 2)
    k = 1 + np.where(total < 0, total * r["creux"], total * r["arete"])
    for x, y, rx, ry, force in r.get("ombres", []):  # joues, tempes, menton : modelé large, des deux côtés
        for cx in (x, 2 * r["axe"] - x):
            k *= 1 + force * flou(ellipse(rayon.shape, cx, y, rx, ry).astype(float), int(min(rx, ry) * 0.6))
    return image * k[..., None]


def lisser_taches(image: np.ndarray, zones: list, axe: float) -> np.ndarray:
    for x, y, rx, ry in zones:
        for cx in (x, 2 * axe - x):
            k = flou(ellipse(image.shape[:2], cx, y, rx, ry).astype(float), 2)[..., None]
            image = image * (1 - k) + flou(inpaint(image, ellipse(image.shape[:2], cx, y, rx + 3, ry + 3)), 2) * k
    return image


def yeux_bruns(image: np.ndarray, r: dict, axe: float) -> np.ndarray:
    """Œil repeint dans son ouverture : blanc chaud ombré par la paupière, iris brun, pupille, reflet."""
    forme = image.shape[:2]
    yy, xx = np.mgrid[0:forme[0], 0:forme[1]].astype(float)
    for cote in (1, -1):
        contour = [[axe + cote * (x - axe), y] for x, y in r["ouverture"]]
        dans = champ(forme, [contour], 1)[..., None]
        cx, cy, rayon = axe + cote * (r["iris"][0] - axe), r["iris"][1], r["iris"][2]
        loin = np.hypot(xx - cx, yy - cy) / rayon
        haut = min(y for _, y in r["ouverture"])
        ombre = 0.55 + 0.45 * np.clip((yy - haut) / (rayon * 0.8), 0, 1)
        blanc = hex_rgb(r["blanc"]) * ombre[..., None]
        fibre = 0.9 + 0.12 * np.sin(np.arctan2(yy - cy, xx - cx) * 23) + 0.35 * np.clip((yy - cy) / rayon, 0, 1)
        iris = hex_rgb(r["couleur"]) * (fibre * (0.6 + 0.4 * ombre))[..., None]
        iris = iris * (1 - 0.65 * np.clip((loin - 0.78) / 0.2, 0, 1))[..., None]
        iris = np.where((loin < 0.42)[..., None], hex_rgb("0b0807"), iris)
        k = np.clip((1.04 - loin) / 0.08, 0, 1)[..., None]
        oeil = blanc * (1 - k) + iris * k
        reflet = np.clip(1.4 - np.hypot(xx - cx - rayon * 0.32, yy - cy + rayon * 0.34) / (rayon * 0.15), 0, 1)
        oeil = np.maximum(oeil, reflet[..., None] * 0.82)
        image = image * (1 - dans) + oeil * dans
    return image


def lisser_normales(piece: dict, zones: list, axe: float, forme: tuple[int, int], passes: int = 14) -> np.ndarray:
    """Normales adoucies dans les ellipses [zones] (pixels, des deux côtés de l'axe) : un pli du maillage
    y accrochait un trait de lumière, comme une larme."""
    _, point = np.unique(np.round(piece["pos"], 5), axis=0, return_inverse=True)
    point = point.reshape(-1)
    t = point[piece["tri"]]
    n = np.zeros((point.max() + 1, 3))
    np.add.at(n, point, piece["nrm"])
    n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
    for _ in range(passes):
        somme = n.copy()
        for a, b in ((0, 1), (1, 2), (2, 0)):
            np.add.at(somme, t[:, a], n[t[:, b]])
            np.add.at(somme, t[:, b], n[t[:, a]])
        n = somme / np.maximum(np.linalg.norm(somme, axis=1, keepdims=True), 1e-9)
    h, w = forme
    x, y = piece["uv"][:, 0] % 1 * w, piece["uv"][:, 1] * h
    k = np.zeros(len(x))
    for cx, cy, rx, ry in zones:
        for c in (cx, 2 * axe - cx):
            k = np.maximum(k, np.clip(1.6 * (1 - np.hypot((x - c) / rx, (y - cy) / ry)), 0, 1))
    out = piece["nrm"] * (1 - k[:, None]) + n[point] * k[:, None]
    return out / np.maximum(np.linalg.norm(out, axis=1, keepdims=True), 1e-9)


def sellerie(image: np.ndarray, pos: np.ndarray, ou: np.ndarray, r: dict) -> np.ndarray:
    """Plastron : sangles en relief (bord sombre, arête claire) et rivets de laiton, d'après la fiche."""
    x, y = pos[..., 0], pos[..., 1]
    for (x0, y0), (x1, y1), demi in r["sangles"]:
        long = np.hypot(x1 - x0, y1 - y0)
        t = ((x - x0) * (x1 - x0) + (y - y0) * (y1 - y0)) / long ** 2
        ecart = np.abs((x - x0) * (y1 - y0) - (y - y0) * (x1 - x0)) / long
        ici = ou & (t > 0) & (t < 1)
        dessus = ici & (ecart < demi)
        ombre = np.clip(1 - (ecart - demi) / (demi * 0.45), 0, 1) * (ecart >= demi)
        arete = np.clip(1 - np.abs(ecart - demi * 0.86) / (demi * 0.14), 0, 1)
        image = np.where(ici[..., None], image * (1 - 0.6 * ombre)[..., None], image)
        image = np.where(dessus[..., None], hex_rgb(r["sangle"]) * (1 + 0.35 * arete)[..., None], image)
    for rx, ry in r["rivets"]:
        loin = np.hypot(np.abs(x) - rx, y - ry) / r["rivet_m"]
        tete = np.clip(1.15 - loin, 0, 1)[..., None]
        image = np.where((ou & (loin < 1.7))[..., None], image * (1 - 0.45 * (loin >= 1))[..., None], image)
        image = np.where((ou & (loin < 1))[..., None], hex_rgb(r["laiton"]) * (0.55 + 0.7 * tete), image)
    return image
