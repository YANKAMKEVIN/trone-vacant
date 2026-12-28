"""Traits propres à Kassoum (greffe_kassoum.py) : ce qui le sépare de Boué, dont il a reçu la tête.

Joues creuses et mâchoire étroite (maillage), paupières tombantes (peinture), épaules resserrées et baudrier
de cuir tendu par-dessus la cape. Réglages : data/personnages/greffe_kassoum.json, section « traits »."""
from __future__ import annotations

import numpy as np

from couronne import doux
from greffe_tete import CLES, joindre
from meches import unit
from texture import hex_rgb


def normales(pos: np.ndarray, tri: np.ndarray, avant: np.ndarray, bouge: np.ndarray) -> np.ndarray:
    """Normales refaites là où la forme a changé ; les sommets dédoublés par la texture restent soudés."""
    _, lieu = np.unique(np.round(np.hstack([pos, avant]), 4), axis=0, return_inverse=True)
    lieu = lieu.ravel()
    face = np.cross(pos[tri[:, 1]] - pos[tri[:, 0]], pos[tri[:, 2]] - pos[tri[:, 0]])
    somme = np.zeros((lieu.max() + 1, 3))
    for k in range(3):
        np.add.at(somme, lieu[tri[:, k]], face)
    neuf = unit(somme[lieu] + 1e-12)
    neuf *= np.where((neuf * avant).sum(1) < 0, -1.0, 1.0)[:, None]
    a = np.clip(bouge, 0, 1)[:, None]
    return unit(avant * (1 - a) + neuf * a)


def creuser(tete: dict, t: dict) -> None:
    """Joues rentrées sous la pommette, bas du visage plus étroit."""
    pos, avant = tete["pos"], tete["pos"].copy()
    m = t["machoire"]
    pos[:, 0] *= 1 - m["serre"] * (1 - doux(pos[:, 1], *m["y"])) * doux(pos[:, 2], *m["z"]) * doux(pos[:, 1], *m["cou"])
    for signe in (-1, 1):
        for j in t["joues"]:
            ecart = (avant - np.array(j["centre"]) * [signe, 1, 1]) / j["rayon"]
            pos += np.exp(-(ecart**2).sum(1))[:, None] * np.array(j["vers"]) * [signe, 1, 1]
    tete["nrm"] = normales(pos, tete["tri"], tete["nrm"], np.linalg.norm(pos - avant, axis=1) / 0.0015)


def paupieres(image: np.ndarray, t: dict) -> np.ndarray:
    """La paupière du haut descend de [px] : la peau et son trait glissent, l'œil reste dessous."""
    out, h = image.copy(), np.arange(image.shape[0])
    for p in t["paupieres"]:
        ligne = np.array(p["ligne"], float)
        ligne = ligne[np.argsort(ligne[:, 0])]
        for x in range(int(ligne[0, 0]), int(ligne[-1, 0]) + 1):
            bord = np.interp(x, ligne[:, 0], ligne[:, 1])
            bouts = min(x - ligne[0, 0], ligne[-1, 0] - x)
            chute = p["px"] * min(1.0, bouts / 30)
            haut = bord - p["fondu"]
            ys = h[int(haut) : int(bord + p["trait"] + chute) + 1]
            source = haut + (ys - haut) * (bord + p["trait"] - haut) / (bord + p["trait"] + chute - haut)
            i, f = source.astype(int), (source % 1)[:, None]
            out[ys, x] = image[i, x] * (1 - f) + image[i + 1, x] * f
        x, y, rx, ry = p["blanc"]
        zone = out[y - ry : y + ry, x - rx : x + rx]
        clair = np.clip((zone.min(-1, keepdims=True) - 0.3) / 0.15, 0, 1)
        zone *= 1 - (1 - np.array(p["terni"])) * clair
    return out


def resserrer(corps: dict, t: dict) -> None:
    """Carrure de la cape réduite, sans toucher aux avant-bras ni aux mains (prise de l'arme)."""
    x, y, c = np.abs(corps["pos"][:, 0]), corps["pos"][:, 1], t["carrure"]
    corps["pos"][:, 0] *= 1 - c["serre"] * doux(y, *c["y"]) * doux(x, *c["col_x"])


def croix(a: np.ndarray, b: np.ndarray) -> np.ndarray:
    return a[..., 0] * b[..., 1] - a[..., 1] * b[..., 0]


def rayon(tour: np.ndarray, centre: np.ndarray, angle: float) -> float:
    """Distance de [centre] au bord de l'enveloppe [tour] dans la direction [angle]."""
    a, cote = tour - centre, np.roll(tour, -1, 0) - tour
    r = np.array([np.cos(angle), np.sin(angle)])
    det = croix(r, cote)
    det = np.where(np.abs(det) < 1e-12, 1e-12, det)
    loin, part = croix(a, cote) / det, croix(a, r) / det
    return float(loin[(part > -1e-6) & (part < 1 + 1e-6) & (loin > 0)].max())


def enveloppe(points: np.ndarray) -> np.ndarray:
    """Enveloppe convexe, dans le sens direct : le tracé d'une sangle tendue."""
    p = points[np.lexsort((points[:, 1], points[:, 0]))]

    def moitie(suite: np.ndarray) -> list:
        pile: list = []
        for q in suite:
            while len(pile) > 1 and croix(pile[-1] - pile[-2], q - pile[-2]) <= 0:
                pile.pop()
            pile.append(q)
        return pile[:-1]

    return np.array(moitie(p) + moitie(p[::-1]))


def baudrier(corps: dict, noms: list[str], b: dict) -> dict:
    """Sangle de cuir : le corps coupé par cinq plans voisins, la plus large tendue comme une corde."""
    haut, bas = np.array(b["epaule"]), np.array(b["hanche"])
    long = (bas - haut) / np.linalg.norm(bas - haut)
    perp = np.array([-long[1], long[0]])
    bras = sum(corps["w"][:, i] for i, n in enumerate(noms) if n.endswith(("Arm", "Hand")))
    tri = corps["tri"][~(bras[corps["tri"]] > b["bras"]).any(1)]
    plat = corps["pos"][:, :2] - haut
    s, d = plat @ long, plat @ perp
    n, plans = int(b["pas"]), np.array([-1.0, -0.8, 0.0, 0.8, 1.0])
    tours = []
    for k in plans:
        ecart = d - k * b["demi_largeur"]
        points = []
        for i, j in ((0, 1), (1, 2), (2, 0)):
            p, q = tri[:, i], tri[:, j]
            coupe = ecart[p] * ecart[q] < 0
            p, q = p[coupe], q[coupe]
            f = ecart[p] / (ecart[p] - ecart[q])
            points.append(np.stack([s[p] + (s[q] - s[p]) * f, corps["pos"][p, 2] * (1 - f) + corps["pos"][q, 2] * f], 1))
        points = np.concatenate(points)
        tours.append(enveloppe(points[points[:, 0] < b["longueur"]]))  # serré au flanc, sous le pan de la cape
    centre = tours[2].mean(0)
    angles = np.linspace(0, 2 * np.pi, n, endpoint=False)
    # Le plus large des plans pour toute la largeur : le cuir reste plat, aucun pli de la cape ne le perce.
    large = np.max([[rayon(tour, centre, a) for a in angles] for tour in tours], 0)
    sens = np.stack([np.cos(angles), np.sin(angles)], 1)
    rangs = []
    for k in (-1.0, -0.8, 0.8, 1.0):
        point = centre + (large + (0 if abs(k) == 1 else b["epaisseur"]))[:, None] * sens
        rangs.append(np.column_stack([haut + point[:, :1] * long + k * b["demi_largeur"] * perp, point[:, 1]]))
    grille = np.stack(rangs, 1)  # n × 4 × 3
    grille = np.concatenate([grille, grille[:1]])
    pos = grille.reshape(-1, 3)
    a = np.arange(n)[:, None] * 4 + np.arange(3)[None]
    a = a.ravel()
    tris = np.concatenate([np.stack([a, a + 4, a + 1], 1), np.stack([a + 1, a + 4, a + 5], 1)])
    milieu = np.array([*(haut + centre[0] * long), centre[1]])
    dehors = unit(pos - milieu)
    face = np.cross(pos[tris[:, 1]] - pos[tris[:, 0]], pos[tris[:, 2]] - pos[tris[:, 0]])
    if (face * dehors[tris[:, 0]]).sum() < 0:
        tris = tris[:, ::-1]
    libres = np.unique(tri)
    proche = libres[np.array([((corps["pos"][libres] - p) ** 2).sum(1).argmin() for p in pos])]
    u0, v0, u1, v1 = b["case"]
    tour_u = np.abs(((np.arange(n + 1) * b["repete"] / n) % 2) - 1)
    uv = np.stack([np.repeat(u0 + (u1 - u0) * tour_u, 4), np.tile(v0 + (v1 - v0) * np.array([0, 0.1, 0.9, 1]), n + 1)], 1)
    piece = {"pos": pos, "nrm": normales(pos, tris, dehors, np.ones(len(pos))), "uv": uv, "w": corps["w"][proche], "tri": tris}
    return joindre({k: corps[k] for k in CLES}, piece)


def peindre_cuir(image: np.ndarray, masque: np.ndarray, b: dict) -> None:
    """Cuir brun, bords foncés et couture claire, dans une case libre de la texture du corps."""
    h, w = image.shape[:2]
    x0, y0, x1, y1 = (np.array(b["case"]) * [w, h, w, h]).round().astype(int)
    x0, y0, x1, y1 = x0 - 2, y0 - 2, x1 + 2, y1 + 2
    v = np.abs(np.linspace(-1, 1, y1 - y0))[:, None, None]
    grain = np.random.default_rng(7).normal(1, 0.07, (y1 - y0, x1 - x0, 1))
    cuir = hex_rgb(b["cuir"]) * grain * (1 - 0.5 * doux(v, 0.72, 0.95))
    points = (np.abs(v - 0.62) < 0.09) & (np.arange(x1 - x0)[None, :, None] % 8 < 5)
    image[y0:y1, x0:x1] = np.where(points, hex_rgb(b["couture"]), cuir)
    masque[y0:y1, x0:x1] = 0
