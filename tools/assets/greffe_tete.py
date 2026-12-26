#!/usr/bin/env python3
"""Greffe d'une tête HD sur un corps dont la tête est illisible, sans génération (docs/tech/visage.md).

Doyen Tchakounté (chapitre 7) sortait d'un seul tenant : un millier de triangles et une peinture brûlée
pour le visage, fentes noires au menton. On retire cette tête et on pose le « Visage » HD d'un donneur du
même âge, mis à ses proportions, puis on le rend différent : teinte du corps, barbe blanche pleine modelée,
sourcils blancs, toque brune brodée, cou neuf. Au passage la peau des bras est unie et le cuir du tablier
ne vire plus à l'or. Les deux versions du fichier (allégée et `_haut`) reçoivent la même tête.

Usage : python3 tools/assets/greffe_tete.py tchakounte --sources DOSSIER_DES_GLB_AVANT
(réglages : data/personnages/greffes_tete.json)"""
from __future__ import annotations

import argparse
import io
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path[:0] = [str(HERE), str(HERE / "coiffure"), str(HERE / "visage")]
import coiffure_hd as hd  # noqa: E402
from coiffure_a_part import write_glb  # noqa: E402
from corps_etonde import image_de, lire, ombre, remplacer  # noqa: E402
from couronne import doux, normales  # noqa: E402
from crane import inpaint  # noqa: E402
from glb_alleger import read_glb  # noqa: E402
from meches import unit  # noqa: E402
from raster import dilate, interpolate, rasterize  # noqa: E402
from reprise_personnage import morceaux, plis  # noqa: E402
from retouche_visage import LUMA, champ, ellipse, flou, poils  # noqa: E402
from tete import nearest  # noqa: E402
from texture import hex_rgb  # noqa: E402

CLES = ("pos", "nrm", "uv", "w", "tri")


def joindre(*pieces: dict) -> dict:
    out, n = {k: [] for k in CLES}, 0
    for p in pieces:
        for k in CLES:
            out[k].append(p[k] + (n if k == "tri" else 0))
        n += len(p["pos"])
    return {k: np.concatenate(v) for k, v in out.items()}


def grille(pos: np.ndarray, uv: np.ndarray, poids: np.ndarray) -> dict:
    """Surface fermée en longitude : [pos] rangées × colonnes × 3, dernière colonne = première."""
    lignes, cols = pos.shape[:2]
    k = (np.arange(lignes - 1)[:, None] * cols + np.arange(cols - 1)).reshape(-1)
    tri = np.concatenate([np.stack([k, k + 1, k + cols + 1], 1), np.stack([k, k + cols + 1, k + cols], 1)])
    du = np.gradient(pos, axis=1)
    du[:, [0, -1]] = (pos[:, 1] - pos[:, -2])[:, None]
    nrm = np.cross(du, np.gradient(pos, axis=0)).reshape(-1, 3)
    return {"pos": pos.reshape(-1, 3), "nrm": unit(nrm + 1e-12), "uv": uv.reshape(-1, 2), "w": poids, "tri": tri}


def gonfler(v: dict, r: dict, axe: float) -> None:
    """Barbe et cheveux ras en relief : les sommets de la peau sortent de l'épaisseur peinte ici."""
    forme = (1024, 2048)
    champs = [(champ(forme, z["zones"], z["bord_px"] + 8) * (1 - champ(forme, z["sauf"], 16)), z) for z in r["poils"]]
    dehors = unit(v["pos"] - np.array(r["centre_barbe"]))
    vers = (v["nrm"] * dehors).sum(1) > 0.1
    y, x = np.clip((v["uv"][:, 1] * 1024).astype(int), 0, 1023), (v["uv"][:, 0] * 2048).astype(int) % 2048
    avant = v["pos"].copy()
    for zone, z in champs:
        menton = np.exp(-((x - axe) / z["menton_px"]) ** 2)
        sort = zone[y, x] * vers * (z["epaisseur_m"] + z["menton_m"] * menton)
        v["pos"] = v["pos"] + dehors * sort[:, None]
        v["pos"][:, 1] -= sort * z["tombe"]
    bouge = np.linalg.norm(v["pos"] - avant, axis=1) > 1e-4
    neuf = normales(v["pos"], v["tri"])
    v["nrm"] = np.where((bouge & ((neuf * v["nrm"]).sum(1) > 0))[:, None], unit(neuf), v["nrm"])


def toque(tete: np.ndarray, r: dict, poids: np.ndarray) -> dict:
    """Toque : mur presque droit puis dessus arrondi, autour du crâne mesuré sous [tete] (points)."""
    a = np.linspace(-np.pi, np.pi, int(r["colonnes"]) + 1)
    cx, cz = 0.0, float(r["axe_z"])
    bas = r["bas_y"] + r["penche"] * (np.cos(a) - 1) / 2
    haut = tete[tete[:, 1] > r["bas_y"] - 0.035]
    lon = np.arctan2(haut[:, 0] - cx, haut[:, 2] - cz)
    ray = np.hypot(haut[:, 0] - cx, haut[:, 2] - cz)
    ecart = np.abs((a[:, None] - lon + np.pi) % (2 * np.pi) - np.pi)
    tour = np.where(ecart < 0.12, ray, 0).max(1)
    for _ in range(6):
        tour[1:-1] = tour[1:-1] * 0.5 + (tour[2:] + tour[:-2]) * 0.25
        tour[[0, -1]] = tour[0] * 0.5 + (tour[1] + tour[-2]) * 0.25
    tour += r["jeu_m"]
    t = np.concatenate([[0.0, 0.0], np.linspace(0.04, 1, int(r["rangees"])) ** 0.8])
    plein = np.maximum(1 - t ** r["bombe"], 0) ** (1 / r["bombe"])
    plein[0] = 0.93  # ourlet rentré : la toque a une épaisseur
    sommet = float(r["haut_y"])
    plein = plein * (1 - float(r.get("fuseau", 0)) * t)
    pos = np.stack([cx + np.sin(a) * tour * plein[:, None], bas + (sommet - bas) * t[:, None],
                    cz + np.cos(a) * tour * plein[:, None]], -1)
    v = np.concatenate([[0.98], np.linspace(0.96, 0.02, len(t) - 1)])[:, None] * r["uv_v"] * np.ones(len(a))
    return grille(pos, np.stack([np.broadcast_to(a / (2 * np.pi) + 0.5, v.shape), v], -1),
                  np.repeat(poids[None], pos.shape[0] * pos.shape[1], 0))


def rentrer(pos: np.ndarray, part: np.ndarray, r: dict) -> None:
    """Ramène dans le cou les points qui en dépassent (une [part] de 0 à 1 du chemin)."""
    n = np.array(r["anneaux"])
    rx, rz, z0 = (np.interp(pos[:, 1], n[:, 0], n[:, k]) for k in (1, 2, 3))
    x, z = pos[:, 0], pos[:, 2] - z0
    trop = np.maximum(np.hypot(x / (rx * 0.94), z / (rz * 0.94)), 1)
    pos[:, 0] = x * (1 - part) + x / trop * part
    pos[:, 2] = z0 + z * (1 - part) + z / trop * part


def cou(r: dict, corps: dict, poids: np.ndarray) -> dict:
    """Cou : anneaux elliptiques du col à la mâchoire ; en bas les poids du corps, en haut ceux de la tête."""
    a = np.linspace(-np.pi, np.pi, 49)
    anneaux = np.array(r["anneaux"])  # y, demi-largeur, demi-profondeur, z
    y = np.linspace(anneaux[0, 0], anneaux[-1, 0], 14)
    rx, rz, z0 = (np.interp(y, anneaux[:, 0], anneaux[:, k])[:, None] for k in (1, 2, 3))
    pos = np.stack([np.sin(a) * rx, np.broadcast_to(y[:, None], (14, 49)), np.cos(a) * rz + z0], -1)
    v = np.linspace(0.985, 0.93, 14)[:, None] * np.ones(49)
    out = grille(pos, np.stack([np.broadcast_to(a / (2 * np.pi) + 0.5, v.shape), v], -1), np.zeros((14 * 49, 1)))
    monte = doux(out["pos"][:, 1], y[2], y[-3])[:, None]
    proche = nearest(out["pos"], corps["pos"])
    out["w"] = corps["w"][proche] * (1 - monte) + poids * monte
    # Au ras du torse, les normales du torse : aucune arête au raccord.
    fond = (1 - doux(out["pos"][:, 1], y[1], y[7]))[:, None] * ((corps["nrm"][proche] * out["nrm"]).sum(1) > 0.2)[:, None]
    out["nrm"] = unit(out["nrm"] * (1 - fond) + corps["nrm"][proche] * fond)
    return out


def peindre_tete(image: np.ndarray, r: dict) -> tuple[np.ndarray, np.ndarray]:
    """(texture, masque de peau) : peau à la teinte du corps, poils blancs, bande de la toque."""
    forme = image.shape[:2]
    rng = np.random.default_rng(int(r["graine"]))
    axe = float(r["axe"])
    vieille = champ(forme, r["ancienne_barbe"], 3) > 0.02
    peau = inpaint(image, vieille)
    ref = np.median(image[250:600, 800:1250].reshape(-1, 3), 0)
    # Loin du visage, peau unie : l'habit et les taches de la carte du donneur disparaissent.
    joues = champ(forme, r["joues"], 18)[..., None] * 0.8
    peau = peau * (1 - joues) + flou(peau, 26) * joues
    v = np.arange(forme[0])[:, None] / forme[0]
    lon = np.abs(np.arange(forme[1]) - axe)[None]
    loin = np.maximum(doux(v, 0.80, 0.87), doux(lon * 1.0, 640, 760) * np.ones_like(v))
    loin = np.maximum(loin, 1 - doux(v, 0.20, 0.27))[..., None]
    peau = peau * (1 - loin) + ref * loin
    peau = peau * hex_rgb(r["peau"]) / ref
    # Cou : tendons de part et d'autre, creux au milieu, ombre sous la mâchoire.
    angle = np.degrees((np.arange(forme[1]) / forme[1] - 0.5) * 2 * np.pi)[None]
    relief = 0.22 * np.exp(-((np.abs(angle) - 34 - (v - 0.95) * -300) / 7) ** 2) \
        - 0.15 * np.exp(-((np.abs(angle) - 50 - (v - 0.95) * -300) / 9) ** 2) + 0.20 * np.exp(-(angle / 11) ** 2)
    peau = peau * (1 - (relief + 0.30 * (1 - doux(v, 0.925, 0.955))) * doux(v, 0.90, 0.925))[..., None]
    poil = np.zeros(forme)
    for z in r["poils"]:
        zone = champ(forme, z["zones"], z["bord_px"]) * (1 - champ(forme, z["sauf"], 5))
        fond = hex_rgb(z["fond"]) * (0.92 + 0.08 * np.clip(flou(rng.normal(0, 1, forme), 3) * 8, -1, 1))[..., None]
        a = (zone * z["couvre"])[..., None]
        peau = poils(peau * (1 - a) + fond * a, zone, z, axe, rng)
        poil = np.maximum(poil, zone)
    masque = 1 - poil
    for x, y, rx, ry in r["yeux"]:
        masque = np.minimum(masque, 1 - flou(ellipse(forme, x, y, rx, ry).astype(float), 3))
    # Toque : trame, bande brodée de chevrons près du bord.
    t = r["toque"]
    h = int(round((t["uv_v"] + 0.01) * forme[0]))
    yy, xx = np.mgrid[0:h, 0:forme[1]]
    bande = yy / (t["uv_v"] * forme[0])
    trame = 0.93 + 0.07 * np.sin(xx * 1.05) * np.sin(yy * 1.05)
    trame = trame * (1 - float(t.get("cotes", 0)) * (0.5 + 0.5 * np.cos(xx * 2 * np.pi * 64 / forme[1])) ** 3 * (bande < 0.62))
    out = hex_rgb(t["etoffe"]) * trame[..., None]
    chevron = np.abs(((xx / 32 + 0.0) % 1) - 0.5) * 2
    motif = (np.abs(bande - 0.72 - 0.10 * chevron) < 0.025) | (np.abs(bande - 0.66) < 0.012) | (np.abs(bande - 0.90) < 0.015)
    out[motif] = hex_rgb(t["broderie"])
    peau[:h] = out
    masque[:h] = 0
    return np.clip(peau, 0, 1), masque


def peindre_corps(image: np.ndarray, pos: np.ndarray, plein: np.ndarray, r: dict) -> tuple[np.ndarray, np.ndarray]:
    """Bras et mains de la même peau que le visage ; cuir et étoffe sous le seuil de l'or."""
    x, y = np.abs(pos[..., 0]), pos[..., 1]
    bras = plein & (y > 1.15) & (x > r["manche_x"]) & ~((x > r["bracelet_x"][0]) & (x < r["bracelet_x"][1]))
    haut = image.max(-1)
    sature = 1 - image.min(-1) / np.maximum(haut, 1e-3)
    jaune = (image[..., 0] >= image[..., 1]) & (image[..., 1] > image[..., 2] + 0.35 * (haut - image.min(-1)))
    vise = np.where(jaune, np.minimum(sature, r["saturation_max"]), sature)
    part = (vise / np.maximum(sature, 1e-3))[..., None]
    out = haut[..., None] - (haut[..., None] - image) * part
    ton = np.clip(ombre(flou(image @ LUMA, 1), 12, 0.35), 0.82, 1.15)
    fonce = flou((doux(sature, 0.3, 0.6) * jaune).astype(float), 10)
    out = out * (1 - (1 - r["cuir_clarte"]) * fonce)[..., None]
    nuque = plein & (np.abs(pos[..., 0]) < r["col_x"]) & (y > np.where(pos[..., 2] < -0.06, *r["col_y"]))
    bras |= nuque
    ton = np.where(nuque, 1.0, ton)
    out = np.where(bras[..., None], hex_rgb(r["peau"]) * ton[..., None], out)
    out = dilate(np.where(plein[..., None], out, 0), plein, 8)
    return out, dilate(bras.astype(float)[..., None], plein, 8)[..., 0]


def tablier(image: np.ndarray, pos: np.ndarray, plein: np.ndarray, lab: np.ndarray, r: dict) -> np.ndarray:
    """Cuir du tablier et des bretelles repeint uni, ses plis gardés : la peinture d'origine y laissait des
    pavés roses et gris. Trous noirs comblés ; boutons et tache de teinture gardés."""
    x, y = np.abs(pos[..., 0]), pos[..., 1]
    ech = image.shape[0] / 1024
    lum = image @ LUMA
    torse = plein & (y > 0.9) & (x < 0.2)
    image = dilate(np.where((torse & (lum < 0.05))[..., None], 0, image), plein & ~(torse & (lum < 0.05)), int(24 * ech))
    vert = image[..., 1] / np.maximum(image.max(-1), 0.03)
    cuir = torse & (flou((vert > r["vert"]).astype(float), int(4 * ech)) > 0.5)
    b = r["bretelles"]
    cuir |= torse & (y > b["y"]) & (x > b["x"][0]) & (x < b["x"][1])
    cuir |= torse & (y > 1.1) & (y < b["bavette_y"]) & (x < b["x"][1])
    cuir &= ~(torse & (y > b["bavette_y"]) & (x < b["x"][0]))
    boutons = np.zeros(plein.shape, bool)
    for bx, by, rayon in r["boutons"]:
        boutons |= np.hypot(x - bx, y - by) < rayon
    tx, ty, tr = r["tache"]
    bleu = np.exp(-(np.hypot(pos[..., 0] - tx, y - ty) / tr) ** 2 * (1 + 0.5 * np.sin(pos[..., 0] * 190) * np.sin(y * 230)))
    bleu = (bleu * 0.55 * (pos[..., 2] > 0))[..., None]
    teinte = hex_rgb(r["couleur"]) * (1 - bleu) + hex_rgb(r["teinture"]) * bleu
    neuf = teinte * plis(flou(lum, int(3 * ech)), cuir & ~boutons, lab, int(26 * ech), 0.7)[..., None]
    neuf = neuf * (1 + 0.03 * flou(np.random.default_rng(3).normal(0, 1, plein.shape), 1) * 2)[..., None]
    k = np.where(plein, flou((cuir & ~boutons).astype(float), 1), 0)[..., None]
    return image * (1 - k) + neuf * k


def tete_du_donneur(r: dict, poids: np.ndarray) -> tuple[dict, np.ndarray]:
    gltf, blob = read_glb(str(ROOT / r["donneur"]))
    noeud = gltf["nodes"][hd.find(gltf, "Visage")]
    v = lire(gltf, blob, noeud)
    _, image = image_de(gltf, blob, gltf["meshes"][noeud["mesh"]]["primitives"][0])
    echelle = np.array(r["echelle"])
    v["pos"] = v["pos"] * echelle + np.array(r["decalage_m"])
    v["nrm"] = unit(v["nrm"] / echelle)
    v["w"] = np.repeat(poids[None], len(v["pos"]), 0)
    gonfler(v, r, float(r["axe"]))
    chapeau = toque(v["pos"], r["toque"], poids)
    # Le crâne caché sous la toque part ; il en reste une marge sous le bord.
    a = np.arctan2(v["pos"][:, 0], v["pos"][:, 2] - r["toque"]["axe_z"])
    bord = r["toque"]["bas_y"] + r["toque"]["penche"] * (np.cos(a) - 1) / 2
    v["tri"] = v["tri"][~(v["pos"][:, 1] > bord + 0.012)[v["tri"]].all(1)]
    # Lambeaux du col du donneur : rentrés dans le cou neuf.
    y, z = v["pos"][:, 1], v["pos"][:, 2]
    bas = r["cou"]["garde_y"]
    rentrer(v["pos"], np.where(z < 0, 1 - doux(y, bas, bas + 0.03), 1 - doux(y, bas - 0.06, bas - 0.045)), r["cou"])
    return joindre({k: v[k] for k in CLES}, chapeau), image


def greffer(source: Path, sortie: Path, r: dict) -> dict:
    gltf, blob = read_glb(str(source))
    if any(n.get("name") == "Visage" for n in gltf["nodes"]):
        raise SystemExit("ce GLB porte déjà un visage : repartir du GLB d'avant (--sources)")
    noeud = gltf["nodes"][hd.body_index(gltf)]
    prim = gltf["meshes"][noeud["mesh"]]["primitives"][0]
    corps = lire(gltf, blob, noeud)
    os_tete = [gltf["nodes"][j]["name"] for j in gltf["skins"][noeud["skin"]]["joints"]].index("mixamorig_Head")
    poids = np.eye(corps["w"].shape[1])[os_tete]
    index, image = image_de(gltf, blob, prim)
    h, w = image.shape[:2]
    ids, bary, _ = rasterize((corps["uv"] % 1.0)[corps["tri"]] * [w, h], None, w, h)
    pos = interpolate(corps["pos"].astype(np.float32), corps["tri"], ids, bary)
    peinture, masque = peindre_corps(image, pos, ids >= 0, r["corps"])
    if "tablier" in r["corps"]:
        lab = morceaux(corps["tri"], corps["uv"], ids)
        cuir = tablier(image, pos, ids >= 0, lab, r["corps"]["tablier"])
        torse = ((ids >= 0) & (pos[..., 1] > 0.9) & (np.abs(pos[..., 0]) < 0.2))[..., None]
        peinture = dilate(np.where(torse & (masque[..., None] < 0.5), cuir, peinture), ids >= 0, 8)
    c = corps["pos"][corps["tri"]]
    ote = (c[..., 1].mean(1) > r["coupe_y"]) & (np.abs(c[..., 0]).max(1) < 0.13)
    ote |= (c[..., 1].mean(1) > r["coupe_menton_y"]) & (c[..., 2].mean(1) > 0) & (np.abs(c[..., 0]).max(1) < 0.09)
    ote |= (c[..., 1].mean(1) > r["coupe_cou_y"]) & (np.hypot(c[..., 0], c[..., 2] - r["cou"]["anneaux"][0][3]).max(1) < r["coupe_cou_m"])
    corps["tri"] = corps["tri"][~ote]
    # Pointes laissées par la découpe (entre les bretelles) : rentrées dans le cou.
    p = corps["pos"]
    rentrer(p, ((np.abs(p[:, 0]) < r["col_pointes"][0]) & (p[:, 1] > r["col_pointes"][1])).astype(float), r["cou"])
    tete, donneur = tete_du_donneur(r, poids)
    tete = joindre(tete, cou(r["cou"], corps, poids))
    visage, masque_v = peindre_tete(donneur, r)
    out = bytearray(blob)
    remplacer(gltf, out, index, peinture, "0")
    materiau = hd._material(gltf, out, visage, "visage", prim["material"])
    gltf["meshes"][noeud["mesh"]]["primitives"] = [hd._primitive(gltf, out, corps, prim["material"])]
    gltf["meshes"].append({"name": "visage", "primitives": [hd._primitive(gltf, out, tete, materiau)]})
    gltf["nodes"].append({"name": "Visage", "mesh": len(gltf["meshes"]) - 1, "skin": noeud["skin"],
                          "extras": {"greffe": Path(r["donneur"]).stem}})
    parent = next((n for n in gltf["nodes"] if hd.body_index(gltf) in n.get("children", [])), None)
    (parent["children"] if parent else gltf["scenes"][0]["nodes"]).append(len(gltf["nodes"]) - 1)
    gltf, propre = hd.compact(gltf, bytes(out))
    write_glb(str(sortie), gltf, propre)
    return {"corps": len(corps["tri"]), "visage": len(tete["tri"]), "masques": (masque, masque_v)}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("id")
    parser.add_argument("--sources", required=True, type=Path)
    args = parser.parse_args()
    r = json.loads((ROOT / "data/personnages/greffes_tete.json").read_text(encoding="utf-8"))["tetes"][args.id]
    dossier = ROOT / "assets/personnages" / args.id
    for nom in (args.id, args.id + "_haut"):
        bilan = greffer(args.sources / f"{nom}.glb", dossier / f"{nom}.glb", r)
        if nom == args.id:
            for suffixe, m, taille in zip(("peau", "visage_peau"), bilan["masques"], ((512, 512), (1024, 512))):
                petit = np.asarray(Image.fromarray((np.clip(m, 0, 1) * 255).astype(np.uint8)).resize(taille, Image.BOX))
                Image.fromarray(np.stack([petit, petit * 0, petit * 0], -1)).save(dossier / f"{args.id}_{suffixe}.png", optimize=True)
        print(json.dumps({"id": nom, "corps": bilan["corps"], "visage": bilan["visage"]}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
