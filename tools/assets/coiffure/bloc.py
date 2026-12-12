"""Coiffure modélisée d'un bloc (style « maillage », docs/tech/coiffure.md).

Pour Kamé (12 décembre) : la coiffure choisie par Kevin (proposition 1, dégradé et locks sur le
front) a été peinte en quatre vues sur une tête de mannequin, puis modélisée par Meshy. Le GLB
source (`art/coiffures/`) contient le mannequin et la coiffure dans un seul maillage texturé.

Cet outil en garde la coiffure et la pose sur la tête du héros :
1. tri par la texture : un triangle sombre est de la coiffure (locks, dessus, haut du dégradé),
   un triangle clair est le mannequin ;
2. le crâne du mannequin (ses sommets au-dessus des oreilles) est ajusté en ellipsoïde, puis
   envoyé sur l'ellipsoïde du crâne du héros (tete.Tete), axe par axe ;
3. chaque sommet ressort au-dessus du crâne du héros (écart [ecart_crane_m]) ;
4. la texture est recadrée sur les îles de la coiffure, ramenée à [texture_px] ; le gris du
   mannequin, sous le dégradé, devient transparent (découpe au pixel, matériau des mèches plates).
"""
from __future__ import annotations

import io
from pathlib import Path

import numpy as np
from PIL import Image

from glb_alleger import accessor_array, read_glb
from meches import unit

# Poids de luminance (Rec. 601) pour trier la coiffure du mannequin.
LUMA = np.array([0.299, 0.587, 0.114])


def read(path: Path) -> dict:
    """Maillage (un seul) et image de base du GLB Meshy (sommets entrelacés compris)."""
    gltf, blob = read_glb(str(path))
    prim = gltf["meshes"][0]["primitives"][0]
    at = prim["attributes"]
    v = gltf["bufferViews"][gltf["images"][0]["bufferView"]]
    pixels = Image.open(io.BytesIO(blob[v.get("byteOffset", 0):v.get("byteOffset", 0) + v["byteLength"]]))
    m = np.array(gltf["nodes"][0].get("matrix", np.eye(4).reshape(-1).tolist())).reshape(4, 4).T
    pos = accessor_array(gltf, blob, at["POSITION"]).astype(np.float64) @ m[:3, :3].T + m[:3, 3]
    nrm = accessor_array(gltf, blob, at["NORMAL"]).astype(np.float64) @ m[:3, :3].T
    return {"pos": pos, "nrm": unit(nrm),
            "uv": accessor_array(gltf, blob, at["TEXCOORD_0"]).astype(np.float64),
            "tri": accessor_array(gltf, blob, prim["indices"]).astype(np.int64).reshape(-1, 3),
            "image": np.asarray(pixels.convert("RGB"), dtype=np.float64) / 255.0}


def luminance(image: np.ndarray, uv: np.ndarray) -> np.ndarray:
    h, w, _ = image.shape
    x = np.clip((uv[:, 0] % 1.0 * w).astype(int), 0, w - 1)
    y = np.clip((uv[:, 1] % 1.0 * h).astype(int), 0, h - 1)
    return image[y, x] @ LUMA


def split(src: dict, seuil: float) -> np.ndarray:
    """Triangles de la coiffure : texture sombre à l'un de ses coins ou en son centre (le bord du
    dégradé est ensuite découpé dans la texture, au pixel, pas au triangle)."""
    uv = src["uv"][src["tri"]]
    lum = np.stack([luminance(src["image"], uv[:, k]) for k in range(3)]
                   + [luminance(src["image"], uv.mean(axis=1))], axis=1)
    return lum.min(axis=1) < seuil


def skull_of_mannequin(src: dict, hair: np.ndarray, part: float, cone_deg: float = 8.0) -> np.ndarray:
    """Points du crâne du mannequin : dans chaque direction depuis un centre approché, le sommet
    le plus proche (les locks sont dehors, le crâne et le dessous de la coiffure dedans). Directions
    du haut de la tête, jusqu'à [part] × 90° sous l'horizontale. Centre approché : au milieu de la
    boîte en x et z, aux 4/10 de la hauteur de la coiffure."""
    pts = src["pos"]
    hy = pts[np.unique(src["tri"][hair])][:, 1]
    mid = (pts.min(axis=0) + pts.max(axis=0)) / 2.0
    center = np.array([mid[0], hy.min() + 0.4 * (hy.max() - hy.min()), mid[2]])
    dirs = unit(np.random.default_rng(3).normal(size=(1500, 3)))
    dirs = dirs[dirs[:, 1] > -np.sin(np.radians(90.0 * part))]
    rel = pts - center
    r = np.linalg.norm(rel, axis=1)
    d = rel / np.maximum(r, 1e-9)[:, None]
    rr = np.where(dirs @ d.T >= np.cos(np.radians(cone_deg)), r[None, :], np.inf)
    best = rr.argmin(axis=1)
    return pts[best[np.isfinite(rr[np.arange(len(best)), best])]]


def fit(points: np.ndarray, tete_center: np.ndarray, tete_axes: np.ndarray, man_c: np.ndarray,
        man_a: np.ndarray, ecart_max: float) -> tuple[np.ndarray, np.ndarray]:
    """Échelle axe par axe (ramenée à ±[ecart_max] de la moyenne) et translation."""
    ratio = tete_axes / man_a
    mean = ratio.mean()
    ratio = np.clip(ratio, mean * (1 - ecart_max), mean * (1 + ecart_max))
    return tete_center + (points - man_c) * ratio, ratio


def lift(tete, pos: np.ndarray, gap: float) -> np.ndarray:
    """Ressort au-dessus du crâne du héros les sommets passés dessous (écart [gap])."""
    rel = pos - tete.center
    r = np.linalg.norm(rel, axis=1)
    d = rel / np.maximum(r, 1e-9)[:, None]
    floor = tete.scalp(d) + gap
    return tete.center + d * np.maximum(r, floor)[:, None]


def crop(image: np.ndarray, uv: np.ndarray, px: int, marge: int = 8) -> tuple[np.ndarray, np.ndarray]:
    """Recadre l'image sur les UV utilisées (avec une marge) et la ramène à [px] de côté."""
    h, w, _ = image.shape
    x0 = max(int(uv[:, 0].min() * w) - marge, 0)
    x1 = min(int(np.ceil(uv[:, 0].max() * w)) + marge, w)
    y0 = max(int(uv[:, 1].min() * h) - marge, 0)
    y1 = min(int(np.ceil(uv[:, 1].max() * h)) + marge, h)
    part = Image.fromarray((image[y0:y1, x0:x1] * 255).astype(np.uint8)).resize((px, px), Image.LANCZOS)
    new_uv = np.stack([(uv[:, 0] * w - x0) / (x1 - x0), (uv[:, 1] * h - y0) / (y1 - y0)], axis=1)
    return np.asarray(part, dtype=np.float64) / 255.0, new_uv


def fade_out(image: np.ndarray, bas: float, haut: float, grain: float, seed: int = 5) -> np.ndarray:
    """Transparence du bas du dégradé : opaque sous [bas] (cheveux), transparent au-dessus de
    [haut] (gris du mannequin), avec un grain de poils ras pour un bord irrégulier. RGBA."""
    lum = image @ LUMA
    noise = np.random.default_rng(seed).random(lum.shape) - 0.5
    t = np.clip((lum - bas) / max(haut - bas, 1e-6) + noise * grain, 0.0, 1.0)
    return np.concatenate([image, (1.0 - t)[..., None]], axis=-1)


def build(tete, r: dict, root: Path) -> tuple[dict, np.ndarray]:
    """Maillage de la coiffure posée sur la tête du héros (pos, nrm, uv, tri) et sa texture."""
    src = read(root / r["maillage"])
    hair = split(src, float(r.get("seuil", 0.45)))
    skull = skull_of_mannequin(src, hair, float(r.get("part_crane", 0.2)))
    from tete import fit_ellipsoid
    man_c, man_a = fit_ellipsoid(skull)
    tri = src["tri"][hair]
    used, inverse = np.unique(tri, return_inverse=True)
    pos, ratio = fit(src["pos"][used], tete.center, tete._ell_a, man_c, man_a,
                     float(r.get("ecart_echelle", 0.1)))
    grow = float(r.get("echelle", 1.0))  # agrandit autour du centre du crâne (couvre le trou du visage)
    pos = tete.center + (pos - tete.center) * grow + np.array(r.get("decalage_m", [0.0, 0.0, 0.0]))
    pos = lift(tete, pos, float(r.get("ecart_crane_m", 0.003)))
    nrm = unit(src["nrm"][used] / ratio)
    image, uv = crop(src["image"], src["uv"][used], int(r.get("texture_px", 1024)))
    image = fade_out(image, float(r.get("fondu_bas", 0.2)), float(r.get("fondu_haut", 0.5)),
                     float(r.get("fondu_grain", 0.6)))
    return {"pos": pos, "nrm": nrm, "uv": uv, "tri": inverse.reshape(-1, 3)}, image
