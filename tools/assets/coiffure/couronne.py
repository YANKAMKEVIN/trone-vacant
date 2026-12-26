#!/usr/bin/env python3
"""Crâne refermé et couronne de cheveux ras (Maître Sékou, docs/tech/coiffure.md), sans génération.

Le visage HD de Sékou s'arrêtait en dents de scie sous l'ancienne coiffure : crâne à facettes, fente
noire, boucles posées sur un autre arrondi que le crâne. Ici tout part d'un seul arrondi :
1. rayon du crâne par direction (visage, puis ancienne coiffure là où il manque), lissé sur une
   sphère géodésique, sauf au bord où il rejoint exactement le visage ;
2. pièce de crâne ajoutée au nœud « Visage » (même carte UV, donc même peinture au raccord) à la
   place des triangles grossiers qu'elle recouvre ;
3. couronne : une coque fermée à petites bosses, qui sort de la peau à la lisière et ne s'en décolle
   nulle part (nœud « Coiffure ») ;
4. peinture du visage : taches et morceaux ratés recouverts par la peau voisine (retouche_visage.py).

Usage : couronne.py <id> --source GLB   (GLB d'avant la couronne : git show REV:chemin > /tmp/x.glb)
Réglages : data/personnages/coiffures.json (style « couronne »)."""
from __future__ import annotations

import argparse
import io
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent), str(HERE.parent / "visage")]
import coiffure_hd as hd  # noqa: E402
import retouche_visage as retouche  # noqa: E402
import texture  # noqa: E402
from coiffure_a_part import write_glb  # noqa: E402
from glb_alleger import accessor_array, read_glb  # noqa: E402
from maillage import PART_HAUT, head_uv  # noqa: E402
from meches import unit  # noqa: E402
from raster import rasterize  # noqa: E402
from tete import nearest  # noqa: E402

CARTE = (512, 256)


def geodesique(n: int) -> tuple[np.ndarray, np.ndarray]:
    """Sphère géodésique : icosaèdre dont chaque arête est coupée en [n]. Rend (directions, triangles)."""
    g = (1 + 5 ** 0.5) / 2
    ico = unit(np.array([[-1, g, 0], [1, g, 0], [-1, -g, 0], [1, -g, 0], [0, -1, g], [0, 1, g],
                         [0, -1, -g], [0, 1, -g], [g, 0, -1], [g, 0, 1], [-g, 0, -1], [-g, 0, 1]], float))
    faces = [(0, 11, 5), (0, 5, 1), (0, 1, 7), (0, 7, 10), (0, 10, 11), (1, 5, 9), (5, 11, 4), (11, 10, 2),
             (10, 7, 6), (7, 1, 8), (3, 9, 4), (3, 4, 2), (3, 2, 6), (3, 6, 8), (3, 8, 9), (4, 9, 5),
             (2, 4, 11), (6, 2, 10), (8, 6, 7), (9, 8, 1)]
    pts, tri = [], []
    for a, b, c in faces:
        rang = {}
        for i in range(n + 1):
            for j in range(n + 1 - i):
                rang[i, j] = len(pts)
                pts.append((ico[a] * (n - i - j) + ico[b] * i + ico[c] * j) / n)
        for i in range(n):
            for j in range(n - i):
                tri.append((rang[i, j], rang[i + 1, j], rang[i, j + 1]))
                if i + j < n - 1:
                    tri.append((rang[i + 1, j], rang[i + 1, j + 1], rang[i, j + 1]))
    _, first, inv = np.unique(np.round(unit(np.array(pts)), 6), axis=0, return_index=True, return_inverse=True)
    return unit(np.array(pts)[first]), inv.reshape(-1)[np.array(tri)]


def angles(d: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """Longitude (0 = face) et élévation, en degrés."""
    return (np.degrees(np.arctan2(d[..., 0], d[..., 2])),
            np.degrees(np.arctan2(d[..., 1], np.hypot(d[..., 0], d[..., 2]))))


def carte_rayons(pos: np.ndarray, tri: np.ndarray, center: np.ndarray) -> np.ndarray:
    """Rayon de la surface extérieure (triangles tournés dehors) par longitude et élévation ; 0 si vide."""
    w, h = CARTE
    q = pos[tri] - center
    dehors = (np.cross(q[:, 1] - q[:, 0], q[:, 2] - q[:, 0]) * q.mean(1)).sum(1) > 0
    q = q[dehors]
    lon, elev = angles(q)
    lon = np.where((np.ptp(lon, 1) > 180)[:, None] & (lon < 0), lon + 360, lon)
    xy = np.stack([(lon / 360 + 0.5) * w, (0.5 - elev / 180) * h], -1)
    r = np.linalg.norm(q, axis=-1)
    ids, _, z = rasterize(np.concatenate([xy, xy - [w, 0]]), -np.concatenate([r, r]), w, h)
    return np.where(ids >= 0, -z, 0.0)


def lire(carte: np.ndarray, d: np.ndarray) -> np.ndarray:
    lon, elev = angles(d)
    x = ((lon / 360 + 0.5) * CARTE[0]).astype(int) % CARTE[0]
    y = np.clip(((0.5 - elev / 180) * CARTE[1]).astype(int), 0, CARTE[1] - 1)
    return carte[y, x]


def marge(d: np.ndarray, bord: list) -> np.ndarray:
    """Degrés au-dessus de la ligne [bord] (couples |longitude|, élévation) : positif dans la pièce."""
    lon, elev = angles(d)
    xs, ys = np.array(bord, float).T
    return elev - np.interp(np.abs(lon), xs, ys)


def doux(x: np.ndarray, a: float, b: float) -> np.ndarray:
    k = np.clip((x - a) / (b - a), 0, 1)
    return k * k * (3 - 2 * k)


def lisser(r: np.ndarray, tri: np.ndarray, poids: np.ndarray, passes: int) -> np.ndarray:
    """Moyenne des voisins, [passes] fois ; [poids] 0 garde la valeur, 1 la lisse. r = 0 : inconnu."""
    e = np.concatenate([tri[:, [0, 1]], tri[:, [1, 2]], tri[:, [2, 0]]])
    a, b = np.concatenate([e[:, 0], e[:, 1]]), np.concatenate([e[:, 1], e[:, 0]])
    r = r.copy()
    for _ in range(passes):
        connu = (r > 0).astype(float)
        total = np.bincount(a, weights=r[b], minlength=len(r))
        nb = np.bincount(a, weights=connu[b], minlength=len(r))
        moy = np.where(nb > 0, total / np.maximum(nb, 1), 0)
        r = np.where(r > 0, r + (moy - r) * poids, moy)
    return r


def normales(pos: np.ndarray, tri: np.ndarray) -> np.ndarray:
    q = pos[tri]
    f = np.cross(q[:, 1] - q[:, 0], q[:, 2] - q[:, 0])
    out = np.zeros_like(pos)
    for k in range(3):
        np.add.at(out, tri[:, k], f)
    return unit(out)


def bosses(p: np.ndarray, pas: float, rng: np.random.Generator) -> np.ndarray:
    """Relief de petites touffes (0 au creux, 1 au sommet) : distance au grain le plus proche."""
    lo, hi = p.min(0) - pas, p.max(0) + pas
    grille = np.stack(np.meshgrid(*[np.arange(a, b, pas) for a, b in zip(lo, hi)], indexing="ij"), -1).reshape(-1, 3)
    grains = grille + rng.uniform(-0.45, 0.45, grille.shape) * pas
    dist = np.linalg.norm(p - grains[nearest(p, grains)], axis=1)
    return np.clip(1 - (dist / (0.75 * pas)) ** 2, 0, 1)


def lisiere(d: np.ndarray, r: dict) -> np.ndarray:
    """Positif dans les cheveux : derrière le plan de calvitie, au-dessus de la ligne basse."""
    n = unit(np.array([0.0, *r["calvitie_normale"]]))
    onde = 0.02 * np.sin(23 * d[:, 0] + 9 * d[:, 1]) + 0.015 * np.sin(41 * d[:, 1] - 31 * d[:, 0])
    devant = (float(r["calvitie_cos"]) - d @ n + onde) * 57.3
    return np.minimum(devant, marge(d, r["bas_cheveux"]) + onde * 40)


def lisiere_uv(forme: tuple[int, int], bas: float, r: dict) -> np.ndarray:
    """[lisiere] pour chaque texel de la carte du visage (sous le centre, tête d'environ 8 cm de rayon)."""
    v, u = np.meshgrid((np.arange(forme[0]) + 0.5) / forme[0], (np.arange(forme[1]) + 0.5) / forme[1], indexing="ij")
    lon = (u - 0.5) * 2 * np.pi
    elev = np.where(v < PART_HAUT, (1 - v / PART_HAUT) * np.pi / 2,
                    -np.arctan((v - PART_HAUT) / (1 - PART_HAUT) * bas / 0.08))
    d = np.stack([np.sin(lon) * np.cos(elev), np.sin(elev), np.cos(lon) * np.cos(elev)], -1)
    dans = lisiere(d.reshape(-1, 3), r).reshape(forme)
    # Nuque : la peau pâle peinte sous l'ancienne coiffure est repeinte un peu plus bas que la lisière.
    nuque = (np.abs(lon) > np.radians(118)) & (dans > -float(r["nuque_deg"]))
    return np.where(nuque, np.maximum(dans, 0), dans)


def crane(visage: dict, cheveux: dict, center: np.ndarray, r: dict) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    """(directions, triangles, rayon) du crâne lissé sur la sphère géodésique du crâne."""
    d, tri = geodesique(int(r["crane_finesse"]))
    devant = lire(carte_rayons(visage["pos"], visage["tri"], center), d)
    dessous = lire(carte_rayons(cheveux["pos"], cheveux["tri"], center), d)
    brut = np.where(devant > 0, devant, np.maximum(dessous, 0))
    # Sous l'oreille (posée devant le crâne), le rayon vient des voisins : le crâne passe derrière elle.
    lon, elev = angles(d)
    a, b, bas, haut = r["oreille_deg"]
    brut = np.where((np.abs(lon) > a) & (np.abs(lon) < b) & (elev > bas) & (elev < haut), 0.0, brut)
    libre = doux(marge(d, r["bord_crane"]), 0.0, float(r["raccord_deg"]))
    lisse = lisser(brut, tri, libre * 0.9, int(r["lissage"]))
    return d, tri, lisse


def en_rayon(d: np.ndarray, base_d: np.ndarray, base_r: np.ndarray) -> np.ndarray:
    """Rayon du crâne dans d'autres directions (six voisins, poids gaussiens : sans marche)."""
    out = np.empty(len(d))
    for i in range(0, len(d), 1024):
        dot = d[i:i + 1024] @ base_d.T
        best = np.argpartition(-dot, 10, axis=1)[:, :10]
        ang = 1 - np.take_along_axis(dot, best, 1)
        w = np.exp(-ang / (np.mean(ang) + 1e-9) * 1.5)
        out[i:i + 1024] = (w * base_r[best]).sum(1) / w.sum(1)
    return out


def piece_de_crane(visage: dict, center: np.ndarray, d: np.ndarray, tri: np.ndarray, rayon: np.ndarray,
                   r: dict) -> dict:
    """Visage dont le dessus est remplacé par la pièce de crâne, avec ses normales et ses poids."""
    m = marge(d, r["bord_crane"])
    garde = (m[tri] > 0).any(1) & (rayon[tri] > 0).all(1)  # déborde un peu : aucune fente au raccord
    used, local = np.unique(tri[garde], return_inverse=True)
    local = local.reshape(-1, 3)
    pos = center + d[used] * (rayon[used] + 0.0003)[:, None]
    nrm = normales(pos, local)
    # Voisins tournés vers l'extérieur seulement : les coques intérieures ont des normales inversées.
    dehors = np.flatnonzero((visage["nrm"] * unit(visage["pos"] - center)).sum(1) > 0.5)
    proche = dehors[nearest(pos, visage["pos"][dehors])]
    fondu = doux(m[used], 0.0, float(r["raccord_deg"]))[:, None]
    # Front : les normales du visage rejoignent celles du crâne lissé, sinon le reflet s'arrête net.
    dir_v = unit(visage["pos"] - center)
    lon, elev = angles(dir_v)
    pres = doux(marge(dir_v, r["bord_crane"]), -float(r["front_deg"]), 0) * (np.abs(lon) < 75) \
        * doux(elev, 14, 24) * ((visage["nrm"] * dir_v).sum(1) > 0.5)
    champ = normales(d * np.maximum(rayon, 0.05)[:, None], tri)[nearest(dir_v, d)]
    nrm_v = unit(visage["nrm"] * (1 - pres[:, None]) + champ * pres[:, None])
    visage["nrm"] = nrm_v
    nrm = unit(nrm * fondu + nrm_v[proche] * (1 - fondu))
    # Les triangles du visage nettement à l'intérieur de la pièce (dents, coques) disparaissent.
    dedans = (marge(dir_v, r["bord_coupe"]) > float(r["raccord_deg"]) * 0.5)[visage["tri"]].all(1)
    # Éclats de l'ancienne coiffure restés accrochés derrière les oreilles.
    eclat = ((np.abs(lon) > 124) & (elev > 0))[visage["tri"]].any(1)
    reste = visage["tri"][~(dedans | eclat)]
    n0 = len(visage["pos"])
    uv, tri_uv, extra = head_uv(np.vstack([pos, [center - [0, visage["bas"], 0]]]), local, center)
    ordre = np.concatenate([np.arange(len(pos) + 1), extra]).astype(int)
    pp, nn = np.vstack([pos, [center]])[ordre], np.vstack([nrm, [[0, 1, 0]]])[ordre]
    ww = np.vstack([visage["w"][proche], visage["w"][:1]])[ordre]
    return {"pos": np.vstack([visage["pos"], pp]), "nrm": np.vstack([visage["nrm"], nn]),
            "uv": np.vstack([visage["uv"], uv]), "w": np.vstack([visage["w"], ww]),
            "tri": np.vstack([reste, tri_uv + n0])}


def couronne(center: np.ndarray, base: tuple, visage: dict, r: dict) -> tuple[dict, dict]:
    """(bord ras, masse) de la couronne : une seule coque, coupée en deux surfaces."""
    d, tri = geodesique(int(r["couronne_finesse"]))
    dans = lisiere(d, r)
    tri = tri[(dans[tri] > -4.0).any(1)]
    used, tri = np.unique(tri, return_inverse=True)
    tri, d, dans = tri.reshape(-1, 3), d[used], dans[used]
    peau = center + d * en_rayon(d, base[0], base[2])[:, None]
    rng = np.random.default_rng(int(r.get("graine", 1)))
    relief = bosses(peau, float(r["touffe_m"]), rng)
    monte = doux(dans, -1.5, float(r["fondu_deg"]))
    haut = -0.0015 + monte * (float(r["epaisseur_m"]) + 0.0015 + float(r["relief_m"]) * relief)
    pos = peau + d * haut[:, None]
    nrm = unit(normales(pos, tri))
    w = visage["w"][nearest(pos, visage["pos"])]
    lon, elev = angles(d)
    tuiles = float(r["dessous_tuiles"])
    parts = []
    bord = (dans[tri] < float(r["fondu_deg"]) * 0.6).any(1)
    for choix in (bord, ~bord):
        plat = tri[choix].reshape(-1)
        u = (lon[plat] / 360 + 0.5).reshape(-1, 3)
        u = np.where((np.ptp(u, 1) > 0.5)[:, None] & (u < 0.5), u + 1, u) * tuiles
        uv = np.stack([u.reshape(-1), (elev[plat] / 180 + 0.5) * tuiles * 0.5], 1)
        parts.append({"pos": pos[plat], "nrm": nrm[plat], "uv": uv, "w": w[plat],
                      "tri": np.arange(len(plat)).reshape(-1, 3)})
    return parts[0], parts[1]


def _piece(gltf: dict, blob: bytes, prim: dict, n: int) -> dict:
    a = prim["attributes"]
    lu = {k: accessor_array(gltf, blob, a[v]) for k, v in
          (("pos", "POSITION"), ("nrm", "NORMAL"), ("uv", "TEXCOORD_0"), ("j", "JOINTS_0"), ("wj", "WEIGHTS_0"))}
    return {"pos": lu["pos"].astype(float), "nrm": lu["nrm"].astype(float), "uv": lu["uv"].astype(float),
            "w": hd.dense(lu["j"], lu["wj"].astype(np.float32), n),
            "tri": accessor_array(gltf, blob, prim["indices"]).astype(np.int64).reshape(-1, 3)}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("id")
    parser.add_argument("--source", required=True)
    parser.add_argument("--sortie")
    args = parser.parse_args()
    r = hd.reglages()[args.id]
    dossier = hd.ROOT / "assets" / "personnages" / args.id
    gltf, blob = read_glb(args.source)
    noeud, tete = gltf["nodes"][hd.find(gltf, hd.NODE)], gltf["nodes"][hd.find(gltf, "Visage")]
    if noeud.get("extras", {}).get("coiffure_hd") == "couronne":
        raise SystemExit("ce GLB porte déjà sa couronne : repartir du GLB d'avant (--source)")
    n = len(gltf["skins"][tete["skin"]]["joints"])
    prim_v = gltf["meshes"][tete["mesh"]]["primitives"][0]
    visage = _piece(gltf, blob, prim_v, n)
    ancien = _piece(gltf, blob, gltf["meshes"][noeud["mesh"]]["primitives"][0], n)
    center, visage["bas"] = retouche.centre_uv(visage["pos"], visage["uv"], PART_HAUT)
    base = crane(visage, ancien, center, r)
    neuf = piece_de_crane(visage, center, *base, r)
    ras, masse = couronne(center, base, visage, r)
    index = gltf["textures"][gltf["materials"][prim_v["material"]]["pbrMetallicRoughness"]["baseColorTexture"]["index"]]["source"]
    vue = gltf["bufferViews"][gltf["images"][index]["bufferView"]]
    depart = vue.get("byteOffset", 0)
    peinture = np.asarray(Image.open(io.BytesIO(blob[depart:depart + vue["byteLength"]])).convert("RGB"), float) / 255
    peinture, masque = retouche.peindre(peinture, r["retouche"], lisiere_uv(peinture.shape[:2], visage["bas"], r))
    out = bytearray(blob)
    gltf["meshes"][tete["mesh"]]["primitives"] = [hd._primitive(gltf, out, neuf, prim_v["material"])]
    buf = io.BytesIO()
    Image.fromarray((np.clip(peinture, 0, 1) * 255).astype(np.uint8)).save(buf, "JPEG", quality=hd.JPEG_QUALITY)
    gltf["images"][index] = {"bufferView": hd._view(gltf, out, buf.getvalue()), "mimeType": "image/jpeg", "name": "visage"}
    base_mat = gltf["meshes"][noeud["mesh"]]["primitives"][0]["material"]
    m_ras = hd._material(gltf, out, texture.ras(r["dessous"], r["dessous_reflet"]), hd.IMAGES[1], base_mat)
    m_masse = hd._material(gltf, out, texture.ras(r["couleur"], r["reflet"]), hd.IMAGES[0], base_mat)
    gltf["meshes"][noeud["mesh"]] = {"name": hd.MESH, "primitives": [
        hd._primitive(gltf, out, ras, m_ras), hd._primitive(gltf, out, masse, m_masse)]}
    noeud["extras"] = {"coiffure_hd": "couronne"}
    gltf, propre = hd.compact(gltf, bytes(out))
    write_glb(str(args.sortie or dossier / f"{args.id}.glb"), gltf, propre)
    if not args.sortie:
        Image.fromarray((masque * 255).astype(np.uint8)).save(dossier / f"{args.id}_visage_peau.png", optimize=True)
    print(json.dumps({"id": args.id, "visage": len(neuf["tri"]), "couronne": len(ras["tri"]) + len(masse["tri"])}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
