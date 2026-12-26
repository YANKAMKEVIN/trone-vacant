"""Retouche de la peinture d'un visage HD (docs/tech/visage.md), par le calcul, sans génération.

La repeinture d'un visage laisse parfois des morceaux ratés (triangles gardés de l'origine, taches de
cheveux peints). On les recouvre par de la peau saine du même visage, prise à côté ou en face
(miroir), et on accorde le ton au bord : aucun raccord visible. Les coordonnées sont en pixels de la
texture (2 048 × 1 024) ; réglages dans data/personnages/coiffures.json, champ « retouche »."""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, str(Path(__file__).resolve().parent))
from crane import _box_blur, inpaint  # noqa: E402
from texture import hex_rgb  # noqa: E402

LUMA = np.array([0.2126, 0.7152, 0.0722])


def centre_uv(pos: np.ndarray, uv: np.ndarray, part_haut: float) -> tuple[np.ndarray, float]:
    """Centre de la tête et hauteur du bas qui ont servi à la carte UV (maillage.head_uv), retrouvés
    par moindres carrés : une pièce ajoutée prend exactement la même carte."""
    lon = (uv[:, 0] - 0.5) * 2 * np.pi
    a = np.stack([np.cos(lon), -np.sin(lon)], 1)
    b = pos[:, 0] * np.cos(lon) - pos[:, 2] * np.sin(lon)
    (cx, cz), *_ = np.linalg.lstsq(a, b, rcond=None)
    bas = (uv[:, 1] > part_haut + 0.01) & (uv[:, 1] < 0.999)
    pente, zero = np.polyfit(uv[bas, 1] - part_haut, pos[bas, 1], 1)
    return np.array([cx, zero, cz]), float(-pente * (1 - part_haut))


def ellipse(forme: tuple[int, int], x: float, y: float, rx: float, ry: float) -> np.ndarray:
    yy, xx = np.mgrid[0:forme[0], 0:forme[1]]
    return ((xx - x) / rx) ** 2 + ((yy - y) / ry) ** 2 < 1


def flou(image: np.ndarray, rayon: int) -> np.ndarray:
    """Flou doux (deux moyennes glissantes)."""
    canaux = image if image.ndim == 3 else image[..., None]
    out = np.stack([_box_blur(_box_blur(canaux[..., c], rayon), rayon) for c in range(canaux.shape[2])], -1)
    return out if image.ndim == 3 else out[..., 0]


def recouvrir(image: np.ndarray, copie: dict, axe: float) -> np.ndarray:
    """Une [copie] : zone (x, y, rx, ry) recouverte par sa source (décalage « de », ou « miroir »).
    L'écart de ton, mesuré autour de la zone, est étalé dedans : le bord se fond."""
    x, y, rx, ry = copie["zone"]
    m = 40
    x0, x1 = max(int(x - rx - m), 0), min(int(x + rx + m), image.shape[1])
    y0, y1 = max(int(y - ry - m), 0), min(int(y + ry + m), image.shape[0])
    cible = image[y0:y1, x0:x1]
    if copie.get("miroir"):
        xs = (2 * axe - np.arange(x0, x1)).astype(int) % image.shape[1]
        ys = np.arange(y0, y1)
    else:
        dx, dy = copie["de"]
        xs, ys = (np.arange(x0, x1) + dx) % image.shape[1], np.clip(np.arange(y0, y1) + dy, 0, image.shape[0] - 1)
    source = image[ys][:, xs]
    zone = ellipse(cible.shape[:2], x - x0, y - y0, rx, ry)
    grossi = ellipse(cible.shape[:2], x - x0, y - y0, rx + 6, ry + 6)
    # Écart de ton lissé (sans les détails des bords), étalé dans la zone.
    ecart = flou(cible, 4) - flou(source, 4)
    ecart = flou(inpaint(ecart, grossi), 5)
    neuf = source + ecart
    poids = flou(zone.astype(float), 3)[..., None]
    out = image.copy()
    out[y0:y1, x0:x1] = cible * (1 - poids) + np.clip(neuf, 0, 1) * poids
    return out


def poils(image: np.ndarray, densite: np.ndarray, reglage: dict, axe: float, rng: np.random.Generator) -> np.ndarray:
    """Barbe courte : traits fins et clairs, plus serrés là où [densite] est forte, qui descendent en
    s'écartant du menton. Dessinés à double taille puis réduits : bords doux."""
    h, w = densite.shape
    calque = Image.new("RGBA", (w * 2, h * 2), (0, 0, 0, 0))
    d = ImageDraw.Draw(calque)
    tons = [hex_rgb(c) for c in reglage["couleurs"]]
    ys, xs = np.nonzero(densite > 0.03)
    choix = rng.integers(0, len(xs), int(reglage["nombre"]))
    for x, y in zip(xs[choix], ys[choix]):
        if rng.random() > densite[y, x]:
            continue
        long = rng.uniform(*reglage["longueur"]) * 2
        angle = np.clip((x - axe) / 700, -0.5, 0.5) + rng.normal(0, 0.35)
        ton = tons[rng.integers(len(tons))] * rng.uniform(0.8, 1.0)
        fin = (x * 2 + np.sin(angle) * long, y * 2 + np.cos(angle) * long)
        milieu = (x * 2 + np.sin(angle) * long * 0.5 + rng.normal(0, 1.5), y * 2 + np.cos(angle) * long * 0.5)
        d.line([(x * 2, y * 2), milieu, fin], fill=(*(int(v * 255) for v in ton), int(rng.uniform(110, 210))),
               width=2 if rng.random() < 0.75 else 3)
    petit = np.asarray(calque.resize((w, h), Image.LANCZOS), float) / 255
    alpha = petit[..., 3:]
    return image * (1 - alpha) + petit[..., :3] * alpha


def champ(forme: tuple[int, int], zones: list, bord: int) -> np.ndarray:
    """Champ doux (0 à 1) d'une liste de polygones."""
    im = Image.new("L", forme[::-1], 0)
    for z in zones:
        ImageDraw.Draw(im).polygon([tuple(p) for p in z], fill=255)
    return flou(np.asarray(im, float) / 255, bord)


def peindre(image: np.ndarray, r: dict, cheveux: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """(peinture retouchée, masque de peau 1 024 × 512). [cheveux] : degrés derrière la lisière."""
    rng = np.random.default_rng(int(r.get("graine", 3)))
    axe = float(r["axe"])
    forme = image.shape[:2]
    for copie in r["copies"]:
        image = recouvrir(image, copie, axe)
    # Bruit d'agrandissement des tempes et des joues : adouci hors du milieu du visage.
    xx = np.abs(np.arange(forme[1]) - axe)
    loin = np.clip((xx - r["net_px"]) / 90, 0, 1)[None, :, None]
    image = image * (1 - loin) + flou(image, int(r["flou_px"])) * loin
    # Crâne : peau étalée depuis le front, sous les cheveux et au sommet.
    vide = (cheveux > -float(r["peau_avant_deg"])) | (np.arange(forme[0])[:, None] < r["sommet_px"])
    vide |= image.max(-1) < 0.06
    vide = np.asarray(Image.fromarray((vide * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(9))) > 0
    peau = flou(inpaint(image, vide), 6)
    peau = peau * (1 + rng.normal(0, 0.035, forme))[..., None]
    fondu = flou(vide.astype(float), 8)[..., None]
    image = image * (1 - fondu) + peau * fondu
    # Joues et tempes peintes trop sombres : la clarté d'ensemble est rapprochée de celle du visage.
    clarte = np.maximum(flou(image @ LUMA, 45), 0.02)
    ref = np.median(clarte[int(forme[0] * 0.3):int(forme[0] * 0.6), int(axe) - 200:int(axe) + 200])
    image = image * (np.clip(ref / clarte, 0.8, 1.6) ** float(r["unir"]))[..., None]
    # Barbe : fond de peau lissé et éclairci, puis poils.
    barbe = champ(forme, r["barbe"]["zones"], int(r["barbe"]["bord_px"]))
    libre = 1 - champ(forme, r["barbe"]["sauf"], 6)
    barbe = barbe * libre
    fond = flou(image, 10) * 0.55 + hex_rgb(r["barbe"]["fond"]) * 0.45
    image = image * (1 - barbe[..., None] * 0.85) + fond * barbe[..., None] * 0.85
    image = poils(image, barbe, r["barbe"], axe, rng)
    # Masque : peau partout, sauf les yeux et la barbe blanche.
    clair = image.max(-1)
    terne = 1 - (clair - image.min(-1)) / np.maximum(clair, 1e-3)
    blanc = np.clip((terne - 0.62) / 0.12, 0, 1) * np.clip((clair - 0.42) / 0.12, 0, 1)
    bas = np.zeros(forme)
    bas[int(r["barbe_haut_px"]):] = 1
    masque = 1 - np.maximum(flou(blanc, 1) * bas, 0)
    for x, y, rx, ry in r["yeux"]:
        masque = np.minimum(masque, 1 - flou(ellipse(forme, x, y, rx, ry).astype(float), 3))
    petit = np.asarray(Image.fromarray((masque * 255).astype(np.uint8)).resize((forme[1] // 2, forme[0] // 2), Image.BOX), float) / 255
    return image, np.stack([petit, np.zeros_like(petit), np.zeros_like(petit)], -1)
