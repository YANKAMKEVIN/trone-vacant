#!/usr/bin/env python3
"""Corps de Mère Aya d'après sa figure 2D, sans génération : le corps d'Ahou n'y garde que ses mains, son
buste, son squelette et ses animations. Robe à manches longues et galons indigo, châle bleu pâle sur
l'épaule gauche, pieds en sandales : bâtis par le calcul (habit.py, pied_sandale.py), peints dans un atlas neuf
de 1 024 px. La peau du corps reprend le ton mesuré au milieu du visage, avec un modelé peint.
La tête vient de corps_etonde.tete (visage retouché, foulard ivoire).

Usage : python3 tools/assets/corps_aya.py   (réglages : data/personnages/corps_mere_aya.json)"""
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
import habit  # noqa: E402
from coiffure_a_part import write_glb  # noqa: E402
from couronne import doux  # noqa: E402
from glb_alleger import read_glb  # noqa: E402
from pied_sandale import pied  # noqa: E402
from raster import bilinear, dilate, interpolate, rasterize  # noqa: E402
from retouche_visage import LUMA, flou  # noqa: E402
from texture import hex_rgb  # noqa: E402

COTE = habit.COTE
DOSSIER = ROOT / "assets/personnages/mere_aya"


def decouper(corps: dict, choix: np.ndarray, rect: list, cadre: list, axes: tuple[int, int]) -> dict:
    """Triangles [choix] de [corps] avec une carte neuve : projection sur [axes], [cadre] en mètres."""
    tri = corps["tri"][choix]
    vus, neuf = np.unique(tri, return_inverse=True)
    p = corps["pos"][vus]
    u = (p[:, axes[0]] - cadre[0]) / (cadre[1] - cadre[0])
    v = (cadre[3] - p[:, axes[1]]) / (cadre[3] - cadre[2])
    return {"pos": p, "nrm": corps["nrm"][vus], "uv": habit.case(rect, u, v), "w": corps["w"][vus],
            "tri": neuf.reshape(-1, 3), "avant": corps["uv"][vus]}


def frise(d: np.ndarray, s: np.ndarray, large: float, pas: float, px: float) -> np.ndarray:
    """Encre (0 à 1) d'un galon de la figure 2D : deux filets, un zigzag, un point dans chaque creux.
    [d] : distance au bord (m) ; [s] : le long du galon ; [px] : taille d'un pixel, pour des bords nets."""
    def trait(ecart: np.ndarray, demi: float) -> np.ndarray:
        return np.clip((demi - np.abs(ecart)) / px + 0.5, 0, 1)
    t = s / pas - np.floor(s / pas)
    dent = np.abs(2 * t - 1)
    bas, haut = 0.3 * large, 0.76 * large
    pente = np.hypot(1, 2 * (haut - bas) / pas)
    encre = trait((d - bas - (haut - bas) * dent) / pente, 0.052 * large)
    encre = np.maximum(encre, trait(d - 0.12 * large, 0.045 * large))
    encre = np.maximum(encre, trait(d - 0.94 * large, 0.045 * large))
    for ou, h in ((0.5, 0.68), (0.0, 0.38), (1.0, 0.38)):
        encre = np.maximum(encre, trait(np.hypot((t - ou) * pas, d - h * large), 0.062 * large))
    return encre * (d > 0) * (d < large)


def encolure(x: np.ndarray, devant: np.ndarray, r: dict) -> np.ndarray:
    """Hauteur du bord de la robe : en rond, fendue d'un petit V devant, plus haute dans le dos."""
    k = np.minimum(np.abs(x) / r["large"], 1.4)
    avant = r["devant"] + k ** r["creux"] * (r["epaule"] - r["devant"])
    avant = avant - r["fente_m"] * np.clip(1 - np.abs(x) / r["fente_x"], 0, 1)
    dos = r["dos"] + k ** 3 * (r["epaule"] - r["dos"])
    return np.where(devant, avant, dos)


def au_col(pos: np.ndarray, devant: np.ndarray, r: dict) -> tuple[np.ndarray, np.ndarray]:
    """(distance signée au bord de l'encolure, positive sur l'étoffe ; place le long du bord), en mètres."""
    d, s = np.zeros(pos.shape[:-1]), np.zeros(pos.shape[:-1])
    xs = np.linspace(-0.125, 0.125, 301)
    for cote in (True, False):
        ligne = np.stack([xs, encolure(xs, np.full(301, cote), r)], 1)
        long = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(ligne, axis=0), axis=1))])
        ici = np.nonzero(devant == cote)
        p = pos[ici][:, :2]
        for i in range(0, len(p), 4096):
            e = np.linalg.norm(p[i:i + 4096, None] - ligne[None], axis=2)
            j = e.argmin(1)
            tranche = tuple(a[i:i + 4096] for a in ici)
            d[tranche], s[tranche] = e.min(1), long[j] - long[150]
    dedans = pos[..., 1] < encolure(pos[..., 0], devant, r)
    return np.where(dedans, d, -d), s


def etoffe(ombre: np.ndarray, r: dict) -> np.ndarray:
    """Ivoire peint : de l'ombre chaude ([ombre] = 0) à la lumière (1)."""
    k = np.clip(ombre, 0, 1)[..., None]
    return hex_rgb(r["ombre"]) * (1 - k) + hex_rgb(r["etoffe"]) * k


def grain(forme: tuple[int, int], rayon: int, graine: int) -> np.ndarray:
    g = flou(np.random.default_rng(graine).normal(0, 1, forme), rayon)
    return g / g.std()


def grille(rect: list) -> tuple[np.ndarray, np.ndarray, tuple]:
    x, y, w, h = rect
    v, u = np.meshgrid((np.arange(h) - 0.5) / (h - 2), (np.arange(w) - 0.5) / (w - 2), indexing="ij")
    return u, v, (slice(y, y + h), slice(x, x + w))


def peindre_jupe(atlas: np.ndarray, r: dict, c: dict) -> None:
    u, v, ou = grille(c["jupe"])
    j = r["jupe"]
    tour = (u - 0.5) * 2 * np.pi
    s = tour * j["rayon_m"]
    haut = v * (j["profil"][0][0] - j["profil"][-1][0])
    reste = haut[-1, 0] - haut
    pli = habit.plis(tour)
    fronce = np.sin(41 * tour + 2 * np.sin(5 * tour)) * np.exp(-haut / 0.12)
    clair = 0.72 + 0.26 * pli * np.clip(0.35 + v, 0, 1) + 0.16 * fronce - 0.35 * np.exp(-haut / 0.02)
    clair = clair + 0.05 * grain(u.shape, 5, 1)
    px = 2 * np.pi * j["rayon_m"] / c["jupe"][2]
    g = r["galon"]
    pas = 2 * np.pi * j["rayon_m"] / g["dents_jupe"]
    encre = frise(reste - 0.006, s, g["large_m"], pas, px)
    encre = encre * (np.abs(s) > g["milieu_m"])
    a = np.abs(s) - g["milieu_m"]
    montant = frise(g["montant_m"] - a, haut, g["montant_m"], 0.036, px)
    encre = np.where((a > 0) & (a < g["montant_m"]) & (reste > g["large_m"] * 0.9), montant, encre)
    clair = clair - 0.3 * np.exp(-(s / 0.007) ** 2)  # le pli creux du milieu
    atlas[ou] = etoffe(clair, r) * (1 - encre[..., None]) + hex_rgb(r["motif"]) * encre[..., None]


def peindre_manche(atlas: np.ndarray, r: dict, c: dict) -> None:
    u, v, ou = grille(c["manche"])
    long = r["manche"]["profil"][-1][0] - r["manche"]["profil"][0][0]
    reste = (1 - v) * long
    a = u * 2 * np.pi
    coude = np.exp(-((v - 0.55) / 0.16) ** 2) * np.sin(v * 70 + 1.2 * np.sin(a))
    clair = 0.76 + 0.14 * v * np.sin(5 * a + 0.8) + 0.14 * coude + 0.05 * grain(u.shape, 5, 2)
    clair = clair - 0.18 * (1 - doux(v, 0.0, 0.12))
    tour = 2 * np.pi * r["manche"]["profil"][-1][3]
    encre = frise(reste - 0.004, u * tour, r["galon"]["manche_m"], tour / r["galon"]["dents_manche"], 0.0018)[..., None]
    atlas[ou] = etoffe(clair, r) * (1 - encre) + hex_rgb(r["motif"]) * encre


def peindre_chale(atlas: np.ndarray, r: dict, c: dict) -> None:
    u, v, ou = grille(c["chale"])
    q = r["chale"]
    k = 0.5 + 0.5 * np.cos(v * np.pi * 2 * q["plis"])
    k = np.clip(k + 0.12 * grain(u.shape, 7, 3), 0, 1)[..., None]
    out = hex_rgb(q["ombre"]) * (1 - k) + hex_rgb(q["teinte"]) * k
    bout = np.minimum(u, 1 - u) * q["long_m"]
    encre = frise(bout - 0.004, v * 0.14, 0.034, 0.14 / 5, 0.0022)[..., None]
    atlas[ou] = out * (1 - encre) + hex_rgb(q["motif"]) * encre


def modele(corps: dict) -> np.ndarray:
    """Creux et bosses par sommet, de -1 (creux) à 1 : écart à la moyenne des voisins, le long de la normale."""
    _, soude = np.unique(np.round(corps["pos"], 4), axis=0, return_inverse=True)
    soude = soude.reshape(-1)
    tri, n = soude[corps["tri"]], soude.max() + 1
    p, nrm = np.zeros((n, 3)), np.zeros((n, 3))
    p[soude], nrm[soude] = corps["pos"], corps["nrm"]
    ar = np.concatenate([tri[:, [0, 1]], tri[:, [1, 2]], tri[:, [2, 0]]])
    ar = np.concatenate([ar, ar[:, ::-1]])
    nb = np.maximum(np.bincount(ar[:, 0], minlength=n), 1)[:, None]
    def moyenne(x: np.ndarray) -> np.ndarray:
        out = np.zeros_like(x)
        np.add.at(out, ar[:, 0], x[ar[:, 1]])
        return out / nb
    k = ((p - moyenne(p)) * nrm).sum(1, keepdims=True)
    k = (k + moyenne(k)) / 2
    return np.clip(k / 0.0022, -1, 1)[soude]


def peau(ton: np.ndarray, relief: np.ndarray, detail: np.ndarray, forme: tuple, r: dict) -> np.ndarray:
    """Peau peinte comme celle du visage : creux plus sombres et plus rouges, bosses plus claires et plus
    douces, marbrure large ; la clarté moyenne reste celle de [ton]."""
    k = r["creux"] * relief + r["marbre"] * grain(forme, 9, 4) + 0.012 * grain(forme, 1, 5)
    clair = np.clip(1 + k, 0.55, 1.4) * detail
    chaud = np.clip(-k, -0.4, 0.4)[..., None] * np.array([-0.12, -0.3, -0.36])
    return ton * clair[..., None] * (1 + chaud)


def ton_du_visage(face: np.ndarray, zones: list) -> np.ndarray:
    return np.median(np.concatenate([face[b[0]:b[1], a[0]:a[1]].reshape(-1, 3) for b, a in zones]), 0)


def main() -> int:
    r = ce.reglages("mere_aya")
    h, c = r["habit"], r["habit"]["cases"]
    gltf, blob = read_glb(str(ROOT / r["source"]))
    noeud = gltf["nodes"][hd.body_index(gltf)]
    prim = gltf["meshes"][noeud["mesh"]]["primitives"][0]
    noeud_v = gltf["nodes"][hd.find(gltf, "Visage")]
    visage = gltf["meshes"][noeud_v["mesh"]]["primitives"][0]
    corps, tete3d = ce.lire(gltf, blob, noeud), ce.lire(gltf, blob, noeud_v)
    i_corps, ancienne = ce.image_de(gltf, blob, prim)
    i_tete, peinte = ce.image_de(gltf, blob, visage)
    face, masque_v = ce.tete(peinte, r["visage"])
    ton = ton_du_visage(face, h["ton_zones"]) * h["peau"]["clarte"]
    points = {k: [(x + 0.5) / COTE, (y + 0.5) / COTE] for k, (x, y) in c["points"].items()}

    # Ce qui reste d'Ahou : le buste sous la robe, le cou, les mains.
    m = corps["pos"][corps["tri"]].mean(1)
    n = np.cross(*(corps["pos"][corps["tri"][:, k]] - corps["pos"][corps["tri"][:, 0]] for k in (1, 2)))
    buste = (np.abs(m[:, 0]) < h["buste_x"]) & (m[:, 1] > h["buste_y"])
    # Le nœud de l'ancienne ceinture dépasse du haut de la jupe : retiré avec elle.
    _, lx, lf, lb = h["jupe"]["profil"][0]
    rayon = np.hypot(m[:, 0] / lx, m[:, 2] / np.where(m[:, 2] > 0, lf, lb))
    buste &= (m[:, 1] > h["noeud_y"]) | (rayon < 1.0) | (m[:, 2] < 0)
    main_ = (np.abs(m[:, 0]) > h["main_x"]) & (m[:, 1] > 1.1)
    gardes = []
    for nom, choix in (("devant", buste & (n[:, 2] >= 0)), ("dos", buste & (n[:, 2] < 0))):
        gardes.append(decouper(corps, choix, c[nom], h["cadre_buste"], (0, 1)))
    for cote, nom in ((1, "gauche"), (-1, "droite")):
        for sens, face_ in ((1, "dessus"), (-1, "paume")):
            cadre = h["cadre_main"] if cote > 0 else [-h["cadre_main"][1], -h["cadre_main"][0], *h["cadre_main"][2:]]
            choix = main_ & (m[:, 0] * cote > 0) & (n[:, 1] * sens >= 0)
            gardes.append(decouper(corps, choix, c[f"{face_}_{nom}"], cadre, (0, 2)))
    peaux = habit.assembler(gardes)
    peaux["avant"] = np.concatenate([g["avant"] for g in gardes])

    h["jupe"]["doublure_uv"] = points["doublure"]
    dehors, dedans = habit.jupe(corps, h["jupe"], c["jupe"])
    manches = [p for cote in (1, -1) for p in habit.manche(corps, h["manche"], c["manche"], cote, points["doublure"])]
    taille = habit.ceinture(dehors, h["ceinture"], h["jupe"]["colonnes"], points["ceinture"])
    perles = ce.colliers(corps, r["colliers"], {"corail": points["perle"], "cauri": points["cauri"]})
    habille = habit.assembler([peaux, dehors, manches[0], taille, perles])
    drape = habit.chale(habille, h["chale"], c["chale"])
    pieds = [p for cote in (1, -1) for p in pied(corps, cote, {**c, **points})]
    pieces = {"garde": [peaux], "jupe": [dehors, dedans], "manches": manches, "ceinture": [taille],
              "perles": [perles], "chale": [drape], "pieds": pieds}
    tout = habit.assembler([p for v in pieces.values() for p in v])

    # Peinture.
    atlas = np.ones((COTE, COTE, 3)) * hex_rgb(h["etoffe"])
    masque = np.zeros((COTE, COTE))
    ids, bary, _ = rasterize((peaux["uv"] * COTE)[peaux["tri"]], None, COTE, COTE)
    plein = ids >= 0
    pos = interpolate(peaux["pos"].astype(np.float32), peaux["tri"], ids, bary)
    relief = interpolate(modele(corps_vu(peaux)).astype(np.float32), peaux["tri"], ids, bary)[..., 0]
    lum = bilinear(ancienne, interpolate(peaux["avant"].astype(np.float32), peaux["tri"], ids, bary)) @ LUMA
    lum = np.where(plein, lum, 0.2)
    detail = np.clip(np.maximum(lum, 0.03) / np.maximum(flou(lum, 7), 0.04), 0.72, 1.22) ** h["peau"]["detail"]
    cou = np.abs(pos[..., 0]) < 0.3
    detail = np.where(cou, detail ** h["peau"]["cou"], detail)
    chair = peau(ton, np.where(cou, relief * h["peau"]["cou"], relief), detail, (COTE, COTE), h["peau"])
    devant = np.zeros((COTE, COTE), bool)
    _, _, ou = grille(c["devant"])
    devant[ou] = True
    d, s = au_col(pos, devant, h["encolure"])
    buste_ = plein & (np.abs(pos[..., 0]) < 0.3)
    tissu = np.where(buste_, np.clip(d / 0.0014 + 0.5, 0, 1), 0)
    clair = 0.8 + 0.16 * relief - 0.3 * np.exp(-np.maximum(pos[..., 1] - h["buste_y"], 0) / 0.05)
    clair = clair + 0.12 * np.exp(-np.maximum(pos[..., 1] - h["buste_y"], 0) / 0.09) * np.sin(pos[..., 0] * 190)
    clair = clair + 0.04 * grain((COTE, COTE), 6, 6)
    encre = frise(d - 0.001, s, h["galon"]["col_m"], h["galon"]["pas_col_m"], 0.0013)[..., None]
    robe = etoffe(clair, h) * (1 - encre) + hex_rgb(h["motif"]) * encre
    # Ombre portée de la robe et de la mâchoire sur le cou.
    chair = chair * (1 - 0.3 * np.exp(np.minimum(d, 0) / 0.008) * buste_)[..., None]
    out = np.where(buste_[..., None], chair * (1 - tissu[..., None]) + robe * tissu[..., None], chair)
    atlas = np.where(plein[..., None], out, atlas)
    masque = np.where(plein, 1 - tissu, masque)
    atlas = dilate(atlas, plein, 8)
    masque = dilate(masque[..., None], plein, 8)[..., 0]
    peindre_jupe(atlas, h, c)
    peindre_manche(atlas, h, c)
    peindre_chale(atlas, h, c)
    peindre_pied(atlas, masque, ton, h, c)
    for nom, (x, y) in c["points"].items():
        zone = (slice(y - 7, y + 8), slice(x - 7, x + 8))
        atlas[zone] = hex_rgb(h["points"][nom])
        masque[zone] = 0

    sortie = bytearray(blob)
    gltf["meshes"][noeud["mesh"]]["primitives"] = [hd._primitive(gltf, sortie, tout, prim["material"])]
    tete3d = ce.pan(tete3d, r["visage"]["pan_z"], r["visage"]["pan_monte"])
    gltf["meshes"][noeud_v["mesh"]]["primitives"] = [hd._primitive(gltf, sortie, tete3d, visage["material"])]
    ce.remplacer(gltf, sortie, i_corps, atlas, "0", 92)
    ce.remplacer(gltf, sortie, i_tete, face, "visage")
    gltf, propre = hd.compact(gltf, bytes(sortie))
    DOSSIER.mkdir(parents=True, exist_ok=True)
    write_glb(str(DOSSIER / "mere_aya.glb"), gltf, propre)
    for nom, image, taille_ in (("mere_aya_peau", masque, (512, 512)), ("mere_aya_visage_peau", masque_v, (1024, 512))):
        petit = np.asarray(Image.fromarray((np.clip(image, 0, 1) * 255).astype(np.uint8)).resize(taille_, Image.BOX))
        Image.fromarray(np.stack([petit, petit * 0, petit * 0], -1)).save(DOSSIER / f"{nom}.png", optimize=True)
    print(json.dumps({"triangles": len(tout["tri"]), "ton": "".join(f"{int(round(v * 255)):02x}" for v in ton),
                      **{k: sum(len(p["tri"]) for p in v) for k, v in pieces.items()}}))
    return 0


def corps_vu(piece: dict) -> dict:
    return {"pos": piece["pos"], "nrm": piece["nrm"], "tri": piece["tri"]}


def peindre_pied(atlas: np.ndarray, masque: np.ndarray, ton: np.ndarray, r: dict, c: dict) -> None:
    """Pied, jambe et orteil : ombre dessous et entre les tendons, chevilles, ongles."""
    for nom in ("pied", "jambe", "orteil"):
        u, v, ou = grille(c[nom])
        a = u * 2 * np.pi
        if nom == "pied":  # dessus clair, bas sombre ; quatre tendons vers les orteils
            tendon = np.cos((u - 0.25) * 2 * np.pi * 9) * doux(v, 0.45, 0.75) * (np.sin(a) > 0.2)
            relief = 0.55 * np.sin(a) + 0.3 * tendon - 0.5 * doux(v, 0.93, 1.0)
        elif nom == "jambe":
            cheville = np.exp(-((v - 0.82) / 0.07) ** 2) * (np.exp(-((np.cos(a) - 1) / 0.25) ** 2) + np.exp(-((np.cos(a) + 1) / 0.25) ** 2))
            relief = 0.7 * cheville - 0.5 * (1 - doux(v, 0.0, 0.35)) + (0.15 + 0.35 * doux(v, 0.8, 1.0)) * np.sin(a)
        else:
            relief = 0.6 * np.sin(a) - 0.7 * (1 - doux(v, 0.0, 0.25)) - 0.3 * np.exp(-((v - 0.5) / 0.05) ** 2)
        out = peau(ton, relief, np.ones(u.shape), u.shape, {**r["peau"], "marbre": 0.015})
        if nom == "orteil":
            ongle = np.hypot((u - 0.25) / 0.13, (v - 0.8) / 0.13)
            k = np.clip((1 - ongle) * 6, 0, 1)[..., None]
            bord = np.exp(-((ongle - 1.05) / 0.12) ** 2)[..., None]
            out = out * (1 - 0.35 * bord) * (1 - k) + ton * np.array([1.45, 1.5, 1.5]) * k
        atlas[ou] = out
        masque[ou] = 1


if __name__ == "__main__":
    sys.exit(main())
