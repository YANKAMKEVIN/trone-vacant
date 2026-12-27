#!/usr/bin/env python3
"""Porte du monastère (assets/decor/chapitre1/porte_monastere.glb) reprise par le calcul, sans génération :
la pièce derrière les battants était une boîte crème unie, et des éclats de crépi restaient peints sur les
battants et le montant de gauche. Murs du dedans lambrissés, sol dallé, éclats rendus au bois : tout est pris
dans l'atlas du modèle (aucune image, aucun appel de dessin de plus).

Usage : python3 tools/assets/porte_monastere.py [--source GLB_AVANT]   (mètres : porte posée à 4,4 m)"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE)]
from coiffure_a_part import write_glb  # noqa: E402
from glb_alleger import read_glb  # noqa: E402

PORTE = HERE.parent.parent / "assets/decor/chapitre1/porte_monastere.glb"
HAUTEUR = 4.4
TYPES = {5126: "<f4", 5123: "<u2", 5125: "<u4", 5122: "<i2", 5120: "i1"}
# Morceaux de l'atlas, [u0, v0, u1, v1] : planches sombres, dallage.
BOIS = (0.753, 0.505, 0.808, 0.645)
PLANCHES = (0.07, 0.148, 0.2, 0.188)  # couchées : la hauteur du mur suit u
DALLES = (0.07, 0.65, 0.27, 0.93)
# La pièce : demi-largeur, sol, plafond, fond, seuil.
MUR, SOL, PLAFOND, FOND, SEUIL = 1.0, 0.11, 2.645, -1.04, 1.56
CLAIR = 0.33


def lire(gltf: dict, blob: bytes, i: int) -> np.ndarray:
    a = gltf["accessors"][i]
    v = gltf["bufferViews"][a["bufferView"]]
    n = {"SCALAR": 1, "VEC2": 2, "VEC3": 3}[a["type"]]
    genre = np.dtype(TYPES[a["componentType"]])
    pas = v.get("byteStride", genre.itemsize * n)
    debut = v.get("byteOffset", 0) + a.get("byteOffset", 0)
    out = np.ndarray((a["count"], n), genre, blob, debut, (pas, genre.itemsize)).astype(float)
    if a.get("normalized"):
        out = np.maximum(out / np.iinfo(genre).max, -1)
    return out


def metres(pos: np.ndarray) -> np.ndarray:
    """Repère de l'objet posé : pied au centre, haut de [HAUTEUR]."""
    bas, haut = pos.min(0), pos.max(0)
    milieu = (bas + haut) / 2
    return (pos - [milieu[0], bas[1], milieu[2]]) * HAUTEUR / (haut[1] - bas[1])


def clarte(uv: np.ndarray, tri: np.ndarray, image: np.ndarray) -> np.ndarray:
    """Clarté moyenne peinte sur chaque triangle."""
    poids = np.array([(a, b, 6 - a - b) for a in range(7) for b in range(7 - a)], float) / 6
    p = np.einsum("kb,tbc->tkc", poids, uv[tri]) % 1
    h, w = image.shape[:2]
    lu = image[(p[..., 1] * (h - 1)).astype(int), (p[..., 0] * (w - 1)).astype(int)]
    return (lu @ [0.3, 0.59, 0.11]).mean(1)


def poser(case: tuple, x: np.ndarray, y: np.ndarray) -> np.ndarray:
    """(x, y) de 0 à 1 dans un morceau de l'atlas."""
    x, y = np.clip(x, 0, 1), np.clip(y, 0, 1)
    return np.stack([case[0] + x * (case[2] - case[0]), case[1] + y * (case[3] - case[1])], -1)


def tris(q: np.ndarray, t: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """(sommets, normale) de chaque triangle."""
    p = q[t]
    n = np.cross(p[:, 1] - p[:, 0], p[:, 2] - p[:, 0])
    return p, n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)


def dedans(p: np.ndarray, n: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """(murs, sol) de la pièce derrière les battants."""
    c = p.mean(1)
    ici = (np.abs(c[:, 0]) < 1.06) & (c[:, 1] > 0.05) & (c[:, 1] < 2.67) & (c[:, 2] > -1.12) & (c[:, 2] < 1.45)
    cote = (np.abs(n[:, 0]) > 0.95) & (np.abs(c[:, 0]) > 0.97) & (np.sign(n[:, 0]) != np.sign(c[:, 0]))
    fond = (n[:, 2] > 0.9) & (c[:, 2] < -0.98)
    sol = (n[:, 1] > 0.8) & (c[:, 1] < 0.16) & (np.abs(c[:, 0]) < 1.06) & (c[:, 2] > -1.12) & (c[:, 2] < 1.8)
    return ici & (cote | fond), sol


def eclats(p: np.ndarray, n: np.ndarray, clair: np.ndarray) -> np.ndarray:
    """Crépi peint sur le bois : battants, et montant de gauche (celui de droite est en bois)."""
    c = p.mean(1)
    battant = (np.abs(c[:, 0]) < 0.92) & (c[:, 1] > 0.1) & (c[:, 1] < 2.67) & (c[:, 2] > 1.4) & (c[:, 2] < 1.95)
    # Le montant seul, de face : l'ébrasement de crépi qui le borde reste clair, sans dents de scie.
    montant = (c[:, 0] > -1.09) & (c[:, 0] <= -0.84) & (c[:, 1] > 0.1) & (c[:, 1] < 2.75) & (c[:, 2] > 1.4) \
        & (c[:, 2] < 1.95) & ((n[:, 2] > 0.7) | (c[:, 2] < 1.7))
    return (battant | montant) & (clair > CLAIR)


def lambris() -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Murs de la pièce, en panneaux de planches, et couvre-joint : (sommets, normales, uv), quatre par panneau."""
    pos, nrm, uv = [], [], []
    murs = [((-MUR, SEUIL), (-MUR, FOND), (1, 0, 0)), ((-MUR, FOND), (MUR, FOND), (0, 0, 1)),
            ((MUR, FOND), (MUR, SEUIL), (-1, 0, 0))]
    for a, b, n in murs:
        a, b = np.array(a), np.array(b)
        for k in range(3):
            g, d = a + (b - a) * k / 3, a + (b - a) * (k + 1) / 3
            pos += [(g[0], SOL, g[1]), (d[0], SOL, d[1]), (d[0], PLAFOND, d[1]), (g[0], PLAFOND, g[1])]
            nrm += [n] * 4
            sens = (0, 1) if k % 2 == 0 else (1, 0)  # un panneau sur deux en miroir : pas de motif répété
            uv.append(poser(PLANCHES, np.array([1, 1, 0, 0]), np.array([sens[0], sens[1], sens[1], sens[0]])))
    # Couvre-joint, au dos du battant de gauche : la lumière ne passe plus entre les battants fermés.
    pos += [(-0.07, 0.13, 1.655), (0.03, 0.13, 1.655), (0.03, 2.6, 1.52), (-0.07, 2.6, 1.52)]
    nrm += [(0, 0, 1)] * 4
    uv.append(poser(BOIS, np.array([0.1, 0.2, 0.2, 0.1]), np.array([1, 1, 0, 0])))
    return np.array(pos, float), np.array(nrm, float), np.concatenate(uv)


def reprendre(pos: np.ndarray, nrm: np.ndarray, uv: np.ndarray, tri: np.ndarray, image: np.ndarray) -> tuple:
    """(positions, normales, uv, triangles) de la porte reprise."""
    q = metres(pos)
    p, n = tris(q, tri)
    murs, sol = dedans(p, n)
    bois = eclats(p, n, clarte(uv, tri, image)) & ~murs & ~sol
    garde = tri[~murs & ~sol & ~bois]
    pos_, nrm_, uv_, tri_ = [pos], [nrm], [uv], [garde]
    rang = len(pos)
    for lot, case in ((sol, DALLES), (bois, BOIS)):
        vus = tri[lot].reshape(-1)  # sommets propres à chaque triangle : la peinture n'est plus la même
        x, y, z = q[vus].T
        if case is DALLES:
            neuf = poser(case, (x + 1.06) / 2.12, (z + 1.12) / 2.92)
        else:
            de_cote = np.repeat(np.abs(n[lot][:, 0]) > 0.7, 3)
            neuf = poser(case, np.where(de_cote, (z - 1.4) / 0.9, np.abs(x) / 1.09), 1 - y / 2.75)
        pos_.append(pos[vus]), nrm_.append(nrm[vus]), uv_.append(neuf)
        tri_.append(np.arange(len(vus)).reshape(-1, 3) + rang)
        rang += len(vus)
    bas, haut = pos.min(0), pos.max(0)
    echelle = (haut[1] - bas[1]) / HAUTEUR
    a, b, c = lambris()
    pos_.append(a * echelle + [(bas[0] + haut[0]) / 2, bas[1], (bas[2] + haut[2]) / 2])
    nrm_.append(b), uv_.append(c)
    coins = np.arange(len(a)).reshape(-1, 4) + rang
    tri_.append(np.concatenate([coins[:, [0, 1, 2]], coins[:, [0, 2, 3]]]))
    tout = np.concatenate(tri_)
    utile, local = np.unique(tout, return_inverse=True)
    return (np.concatenate(pos_)[utile], np.concatenate(nrm_)[utile], np.concatenate(uv_)[utile], local.reshape(-1, 3))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--source", default=str(PORTE))
    gltf, blob = read_glb(parser.parse_args().source)
    prim = gltf["meshes"][0]["primitives"][0]
    a = prim["attributes"]
    image = np.asarray(Image.open(PORTE.with_name("porte_monastere_Image_0.jpg")).convert("RGB"), float) / 255
    pos, nrm, uv = (lire(gltf, blob, a[k]) for k in ("POSITION", "NORMAL", "TEXCOORD_0"))
    pos, nrm, uv, tri = reprendre(pos, nrm, uv, lire(gltf, blob, prim["indices"]).astype(int).reshape(-1, 3), image)
    out = bytearray()
    gltf["bufferViews"], gltf["accessors"] = [], []

    def ajoute(data: np.ndarray, composant: int, genre: str, cible: int, **plus: object) -> int:
        while len(out) % 4:
            out.append(0)
        brut = data.tobytes()
        gltf["bufferViews"].append({"buffer": 0, "byteOffset": len(out), "byteLength": len(brut), "target": cible})
        if data.ndim > 1:
            gltf["bufferViews"][-1]["byteStride"] = data.itemsize * data.shape[1]
        out.extend(brut)
        gltf["accessors"].append({"bufferView": len(gltf["bufferViews"]) - 1, "componentType": composant,
                                  "count": len(data), "type": genre, **plus})
        return len(gltf["accessors"]) - 1

    p = pos.astype("<f4")
    a["POSITION"] = ajoute(p, 5126, "VEC3", 34962, min=p.min(0).tolist(), max=p.max(0).tolist())
    courts = np.zeros((len(nrm), 4), "<i2")
    courts[:, :3] = np.round(nrm * 32767)
    a["NORMAL"] = ajoute(courts, 5122, "VEC3", 34962, normalized=True)
    a["TEXCOORD_0"] = ajoute(np.round(np.clip(uv, 0, 1) * 65535).astype("<u2"), 5123, "VEC2", 34962, normalized=True)
    prim["indices"] = ajoute(tri.reshape(-1).astype("<u2"), 5123, "SCALAR", 34963)
    gltf["buffers"] = [{"byteLength": len(out)}]
    write_glb(str(PORTE), gltf, bytes(out))
    print(f"{PORTE.name} : {len(tri)} triangles, {len(pos)} sommets")
    return 0


if __name__ == "__main__":
    sys.exit(main())
