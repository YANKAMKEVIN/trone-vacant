"""Tête dont les cheveux étaient sculptés d'un bloc (reprise_personnage.py) : crâne et oreilles repris d'un
autre personnage du jeu, puis torsades courtes plantées dessus. Calculés, sans génération."""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent), str(HERE.parent / "visage")]
from couture import couper, coudre, courbe, lire_courbe, polaire  # noqa: E402
from couronne import carte_rayons, doux, geodesique, lire, marge, normales  # noqa: E402
from maillage import PART_HAUT  # noqa: E402
from meches import poisson, tube, unit  # noqa: E402
from ras import poser  # noqa: E402
from tete import nearest  # noqa: E402


def visage(d: np.ndarray, r: dict) -> np.ndarray:
    """Degrés à l'intérieur du visage gardé (positif : dedans) : contour [élévation, |longitude|]."""
    lon = np.degrees(np.arctan2(d[..., 0], d[..., 2])) - r["axe_deg"]
    elev = np.degrees(np.arcsin(np.clip(d[..., 1], -1, 1)))
    ys, xs = np.array(sorted(r["visage"]), float).T
    return (np.interp(elev, ys, xs) - np.abs((lon + 180) % 360 - 180)) * np.cos(np.radians(elev))


def distance(d: np.ndarray, r: dict, finesse: int = 24) -> np.ndarray:
    """Vraie distance angulaire (degrés) au bord du visage gardé, positive à l'intérieur."""
    essai = geodesique(finesse)[0]
    dans, ici = visage(essai, r) > 0, visage(d, r) > 0
    loin = [np.degrees(np.arccos(np.clip((d @ essai[c].T).max(1), -1, 1))) for c in (~dans, dans)]
    return np.where(ici, loin[0], -loin[1])


def crane(piece: dict, modele: dict, centre_modele: np.ndarray, r: dict, centre: np.ndarray, creux: float) -> dict:
    """[piece] : son visage, et le crâne et les oreilles de [modele] tournés, mis à l'échelle et raccordés."""
    a = np.radians(r["tourne_deg"])
    tour = np.array([[np.cos(a), 0, np.sin(a)], [0, 1, 0], [-np.sin(a), 0, np.cos(a)]])
    pos = (modele["pos"] - centre_modele) @ tour.T
    tri = modele["tri"][:int(r["triangles"])]
    d = unit(pos)
    essai = geodesique(24)[0]
    dedans = visage(essai, r)
    essai, dedans = essai[dedans > 0], dedans[dedans > 0]
    ici = lire(carte_rayons(piece["pos"], piece["tri"], centre), essai)
    autre = lire(carte_rayons(pos, tri, np.zeros(3)), essai)
    la = (ici > 0) & (autre > 0)  # hors de l'ouverture du cou
    essai, dedans, ici, autre = essai[la], dedans[la], ici[la], autre[la]
    bord = dedans < r["bord_deg"]
    taille = np.median(ici[bord] / np.maximum(autre[bord], 1e-6))
    # Raccord : l'écart mesuré au bord du visage s'éteint en s'éloignant.
    ecart = ici - autre * taille
    poids = np.exp(-(np.arccos(np.clip(d @ essai.T, -1, 1)) / np.radians(5)) ** 2) + 1e-9
    ecart = (poids @ ecart) / poids.sum(1)
    dans = distance(d, r)
    rayon = np.linalg.norm(pos, axis=1) * taille + ecart * doux(dans, -r["fondu_deg"], 0) - 0.0006 * (dans > 0)
    if "oreilles" in r:  # moins décollées : ce qui dépasse de la ligne devant-derrière l'oreille est réduit
        o = r["oreilles"]
        lon = np.degrees(np.arctan2(d[:, 0], d[:, 2])) - r["axe_deg"]
        elev = np.arcsin(np.clip(d[:, 1], -1, 1))
        carte = carte_rayons(d * rayon[:, None], tri, np.zeros(3))
        bords = []
        for a in o["entre_deg"]:
            la = np.radians(np.sign(lon) * a + r["axe_deg"])
            bords.append(lire(carte, np.stack([np.sin(la) * np.cos(elev), np.sin(elev), np.cos(la) * np.cos(elev)], 1)))
        t = np.clip((np.abs(lon) - o["entre_deg"][0]) / (o["entre_deg"][1] - o["entre_deg"][0]), 0, 1)
        fond = bords[0] * (1 - t) + bords[1] * t
        sort = np.where((t > 0) & (t < 1) & (bords[0] > 0) & (bords[1] > 0), np.maximum(rayon - fond, 0), 0)
        rayon = rayon - sort * (1 - o["garde"])
    c = r["couture"]
    # Bas du crâne ramené vers le cou : la nuque du modèle débordait en marche au-dessus d'un cou plus fin.
    lon = np.abs((np.degrees(np.arctan2(d[:, 0], d[:, 2])) - r["axe_deg"] + 180) % 360 - 180)
    rentre = np.interp(lon, *np.array(c["rentre"], float).T) * doux(-np.degrees(np.arcsin(np.clip(d[:, 1], -1, 1))), *c["sous"])
    pos = centre + d * rayon[:, None] - unit(d * [1, 0, 1]) * rentre[:, None]
    d = unit(pos - centre)
    nrm = normales(pos, tri)
    proche = nearest(pos, piece["pos"])
    k = doux(dans, -6, 0)[:, None]
    nrm = unit(nrm * (1 - k) + piece["nrm"][proche] * k)
    pole = unit(np.array(c["pole"], float))
    bord = courbe(lambda e: visage(e, r), pole, float(c["lisse_deg"]))
    tour, ecart = polaire(unit(piece["pos"] - centre), pole)
    devant, coupe_v = couper(piece, ecart - lire_courbe(bord, tour))
    tour, ecart = polaire(d, pole)
    large = np.interp(np.abs(tour - 180), *np.array(c["large"], float).T)
    derriere, coupe_c = couper({"pos": pos, "nrm": nrm, "w": piece["w"][proche], "tri": tri},
                               lire_courbe(bord, tour) - large - ecart)
    tout = coudre(devant, coupe_v, derriere, coupe_c, centre, pole, c)
    utile, local = np.unique(tout["neufs"], return_inverse=True)
    neuf = poser(tout["pos"][utile], tout["nrm"][utile], local.reshape(-1, 3), tout["w"][utile], centre, creux)
    n = len(devant["pos"])
    return {k: np.vstack([devant[k], neuf[k]]) for k in ("pos", "nrm", "uv", "w")} | {
        "tri": np.vstack([tout["tri"], neuf["tri"] + n])}


def torsades(calotte: dict, r: dict, centre: np.ndarray) -> dict:
    """Torsades courtes qui retombent un peu ; chacune prend la couleur peinte à sa racine."""
    rng = np.random.default_rng(int(r["graine"]))
    p = calotte["pos"][calotte["tri"]]
    a = rng.random((len(p), 12, 2))
    a = np.where(a.sum(-1, keepdims=True) > 1, 1 - a, a)
    p = p[:, None, 0] + (p[:, None, 1] - p[:, None, 0]) * a[..., :1] + (p[:, None, 2] - p[:, None, 0]) * a[..., 1:]
    p = p.reshape(-1, 3)
    p = p[marge(unit(p - centre), r["zone"]) > 0]
    parts, n = [], 0
    k = np.linspace(0, 1, int(r["segments"]) + 1) ** 0.7
    bout = np.interp(k, [0, 0.5, 0.8, 1], [0.95, 1.05, 0.85, 0.3])  # bout rond, pas une pointe d'éclat
    for racine in p[poisson(p, float(r["ecart_m"]), rng)]:
        d = unit(racine - centre)
        # Au bord, les torsades sont plus courtes et ne retombent pas : pas de dents sur le front.
        plein = float(doux(marge(d[None], r["zone"]), 0, r["bord_deg"])[0])
        long = float(r["longueur_m"]) * rng.uniform(0.75, 1.2) * (0.45 + 0.55 * plein)
        part = unit(d + np.array([d[0], 0, d[2]]) * r["dehors"] + rng.normal(0, r["desordre"], 3))
        pts = racine - d * 0.002 + part * (long * k)[:, None]
        pts[:, 1] -= r["retombe"] * plein * long * k ** 2
        rayon = float(r["rayon_m"]) * bout * rng.uniform(0.9, 1.1) * (0.7 + 0.3 * plein)
        t = tube(pts, rayon, int(r["cotes"]), 0, 0.0, rng.uniform(0, 6))
        # Normales penchées vers le dehors de la tête : la masse prend la lumière, pas chaque pointe.
        nrm = unit(t["nrm"] + d * r["masse"])
        m = len(t["pos"])
        lon, elev = np.arctan2(d[0], d[2]), np.arcsin(d[1])
        elev = max(elev, np.radians(68))  # couleur prise au sommet, où les cheveux sont pleins
        uv = np.repeat([[0.5 + lon / (2 * np.pi), max(0.02, PART_HAUT * (1 - elev / (np.pi / 2)))]], m, 0)
        w = np.repeat(calotte["w"][nearest(racine[None], calotte["pos"])], m, 0)
        parts.append({"pos": t["pos"], "nrm": nrm, "uv": uv, "w": w, "tri": t["tri"] + n})
        n += m
    return {c: np.concatenate([q[c] for q in parts]) for c in parts[0]}
