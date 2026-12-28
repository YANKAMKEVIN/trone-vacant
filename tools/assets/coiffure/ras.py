"""Cheveux portés sur la carte UV d'une tête (reprise_personnage.py) : coque de cheveux ras ou de tresses
collées qui rejoignent un chignon. Calculés, sans génération."""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent), str(HERE.parent / "visage")]
from couronne import bosses, carte_rayons, doux, geodesique, lire, lisser, marge, normales  # noqa: E402
from maillage import PART_HAUT, head_uv  # noqa: E402
from meches import unit  # noqa: E402
from tete import nearest  # noqa: E402


def cheveux(d: np.ndarray, r: dict) -> np.ndarray:
    """Degrés au-dessus de la lisière, à peine ondulée."""
    return marge(d, r["lisiere"]) + 0.8 * np.sin(29 * d[..., 0] + 9 * d[..., 1]) + 0.6 * np.sin(43 * d[..., 1])


def tresses(d: np.ndarray, r: dict) -> tuple[np.ndarray, np.ndarray]:
    """Tresses collées qui convergent vers [vers] : (relief 0 au sillon, 1 sur la tresse ; brins croisés)."""
    axe = unit(np.array(r["vers"], float))
    cote = unit(np.cross([0.0, 1.0, 0.0], axe) if abs(axe[1]) < 0.95 else np.array([1.0, 0.0, 0.0]))
    haut = np.cross(axe, cote)
    tour = np.arctan2(d @ cote, d @ haut)
    long = np.arccos(np.clip(d @ axe, -1, 1))
    k = tour * r["nombre"] / 2
    relief = np.abs(np.cos(k)) ** 0.6
    sens = np.sign(np.sin(2 * k))
    brins = 0.5 + 0.5 * np.sin(long * r["brins"] + sens * (1 - relief) * 4)
    return relief, brins


def coiffe(d: np.ndarray, r: dict, rng: np.random.Generator, flou) -> np.ndarray:
    """Éclat peint des cheveux (1 : la couleur) : grain, et sillons sombres entre les tresses."""
    grain = 1 + 0.55 * flou(rng.normal(0, 1, d.shape[:2]), 1)
    if "tresses" in r:
        relief, brins = tresses(d, r["tresses"])
        grain = grain * (0.45 + 0.75 * relief) * (0.72 + 0.5 * brins)
    return np.clip(grain, 0.3, 1.6)


def coque(piece: dict, r: dict, centre: np.ndarray, creux: float) -> dict:
    """Cheveux ras : crâne lissé, relevé de petites touffes, sur la carte UV de la tête."""
    d, tri = geodesique(int(r["finesse"]))
    q = piece["pos"][piece["tri"]].reshape(-1, 3)
    rayon = lire(carte_rayons(q, np.arange(len(q)).reshape(-1, 3), centre), d)
    dans = cheveux(d, r)
    lisse = lisser(rayon, tri, doux(dans, -2, 6) * 0.9, int(r["passes"]))
    garde = (dans[tri] > -4).any(1) & (lisse[tri] > 0).all(1)
    utile, local = np.unique(tri[garde], return_inverse=True)
    local = local.reshape(-1, 3)
    base = centre + d[utile] * np.maximum(lisse, np.where(dans > 6, 0, rayon))[utile][:, None]
    if "tresses" in r:
        relief, brins = tresses(d[utile], r["tresses"])
        relief = relief * (0.8 + 0.2 * brins)
    else:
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


def sommet(coque_: dict, centre: np.ndarray, deg: float) -> dict:
    """Sommet du crâne peint à plat, d'après l'arrière de la tête : au pôle, la carte s'étire tant que le
    moteur y lit la moyenne de toute la tête, une tache brune sur des cheveux noirs."""
    d = unit(coque_["pos"] - centre)
    haut = (d[:, 1] > np.sin(np.radians(deg)))[coque_["tri"]].all(1)
    vieux, local = np.unique(coque_["tri"][haut], return_inverse=True)
    bout = {k: coque_[k][vieux] for k in ("pos", "nrm", "uv", "w")}
    m = 1 / np.linalg.norm(bout["pos"] - centre, axis=1).mean()
    ecart = (bout["pos"] - centre)[:, [0, 2]] * m
    bout["uv"] = np.array([0.9, 0.2]) + ecart * [1 / (2 * np.pi), PART_HAUT / (np.pi / 2)]
    tri = np.vstack([coque_["tri"][~haut], local.reshape(-1, 3) + len(coque_["pos"])])
    return {k: np.vstack([coque_[k], bout[k]]) for k in bout} | {"tri": tri}


def chignon(r: dict, centre: np.ndarray, coque_: dict, creux: float) -> dict:
    """Chignon de tresses enroulées : boule aplatie, une tresse en spirale en relief."""
    d, tri = geodesique(int(r["finesse"]))
    axe = unit(np.array(r["axe"], float))
    long = np.arccos(np.clip(d @ axe, -1, 1))
    cote = unit(np.cross(axe, [1.0, 0.0, 0.0]))
    tour = np.arctan2(d @ np.cross(axe, cote), d @ cote)
    onde = np.abs(np.cos(long * r["tours"] + tour / 2)) ** 0.6
    ecrase = d - axe * (d @ axe)[:, None] * (1 - r["aplati"])
    milieu = centre + np.array(r["place"])
    pos = milieu + ecrase * float(r["rayon_m"]) * (0.86 + 0.14 * onde + 0.03 * np.sin(tour * 14))[:, None]
    w = np.repeat(coque_["w"][nearest(milieu[None], coque_["pos"])], len(pos), 0)
    return poser(pos, normales(pos, tri), tri, w, centre, creux)


def poser(pos: np.ndarray, nrm: np.ndarray, tri: np.ndarray, w: np.ndarray, centre: np.ndarray, creux: float) -> dict:
    """Pièce posée sur la carte UV de la tête (le point ajouté donne la même échelle en hauteur)."""
    uv, tri_uv, extra = head_uv(np.vstack([pos, centre - [0, creux, 0]]), tri, centre)
    src = np.minimum(np.concatenate([np.arange(len(pos) + 1), extra]), len(pos) - 1)
    return {"pos": pos[src], "nrm": nrm[src], "uv": uv.astype(float), "w": w[src], "tri": tri_uv}
