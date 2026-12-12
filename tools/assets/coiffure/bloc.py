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
4. la peau du mannequin derrière et sur les côtés est gardée jusqu'à la nuque (elle couvre le
   trou de l'ancienne coiffure) ; la texture est recadrée sur les îles gardées, ramenée à
   [texture_px], et le gris du mannequin y devient la peau du héros [crane_peau], en fondu.
"""
from __future__ import annotations

import io
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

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


def lift(tete, pos: np.ndarray, gap: float, colle: float = 0.0) -> np.ndarray:
    """Ressort au-dessus du crâne du héros les sommets passés dessous (écart [gap]). Avec
    [colle] > 0, ce qui flotte à moins de [colle] du crâne y est rabattu en douceur (écart
    ramené à écart² / colle) : le dégradé épouse la tête au lieu de faire un casque."""
    rel = pos - tete.center
    r = np.linalg.norm(rel, axis=1)
    d = rel / np.maximum(r, 1e-9)[:, None]
    floor = tete.scalp(d) + gap
    excess = np.maximum(r - floor, 0.0)
    if colle > 0.0:
        excess = np.where(excess < colle, excess * excess / colle, excess)
    return tete.center + d * (floor + excess)[:, None]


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


def uv_mask(uv: np.ndarray, tri: np.ndarray, size: tuple[int, int]) -> np.ndarray:
    """Masque (h, w) des triangles [tri] tracés dans l'espace UV."""
    w, h = size
    img = Image.new("L", (w, h), 0)
    draw = ImageDraw.Draw(img)
    for t in uv[tri]:
        draw.polygon([(float(u * w), float(v * h)) for u, v in t], fill=255)
    return np.asarray(img) > 0


def skin_over_painted_hair(image: np.ndarray, mask: np.ndarray, skin: str, sombre: float) -> np.ndarray:
    """Dans [mask], les texels plus sombres que [sombre] × la peau (cheveux peints par Meshy au
    bord de l'ancienne coiffure) prennent la couleur de la peau [skin]."""
    color = np.array([int(skin[i:i + 2], 16) for i in (0, 2, 4)]) / 255.0
    dark = mask & ((image @ LUMA) < (color @ LUMA) * sombre)
    out = image.copy()
    out[dark] = color
    return out


def back_of_head(src: dict, hair: np.ndarray, part: float, face_cos: float, arriere: float) -> np.ndarray:
    """Triangles clairs du mannequin derrière et sur les côtés (normale pas tournée vers l'avant,
    +Z), au-dessus de [part] de la hauteur de la coiffure : la peau sous le dégradé, jusqu'à la
    nuque, qui couvre le trou laissé par l'ancienne coiffure."""
    pts = src["pos"][src["tri"]]
    y = src["pos"][np.unique(src["tri"][hair])][:, 1]
    line = y.min() + (y.max() - y.min()) * part
    n = unit(np.cross(pts[:, 1] - pts[:, 0], pts[:, 2] - pts[:, 0]))
    z = src["pos"][:, 2]
    behind = pts[..., 2].mean(axis=1) < z.min() + (z.max() - z.min()) * arriere  # pas le front
    return ~hair & (pts[..., 1].mean(axis=1) > line) & (n[:, 2] < face_cos) & behind


def fade_out(image: np.ndarray, bas: float, haut: float, grain: float, seed: int = 5,
             couleur: str | None = None) -> np.ndarray:
    """Transparence du bas du dégradé : opaque sous [bas] (cheveux), transparent au-dessus de
    [haut] (gris du mannequin), avec un grain de poils ras pour un bord irrégulier. RGBA. Avec
    [couleur], le gris clair devient cette couleur de cheveux (les poils ras restent sombres :
    sans elle, un texel à demi transparent montre le gris du mannequin, une bande claire)."""
    lum = image @ LUMA
    noise = np.random.default_rng(seed).random(lum.shape) - 0.5
    ramp = np.clip((lum - bas) / max(haut - bas, 1e-6), 0.0, 1.0)
    t = np.clip(ramp + noise * grain, 0.0, 1.0)
    rgb = image
    if couleur:
        dark = np.array([int(couleur[i:i + 2], 16) for i in (0, 2, 4)]) / 255.0
        rgb = image * (1.0 - ramp[..., None]) + dark * ramp[..., None]
    return np.concatenate([rgb, (1.0 - t)[..., None]], axis=-1)


def fade_to_skin(image: np.ndarray, skin: str, bas: float, haut: float) -> np.ndarray:
    """Le gris du mannequin (bas du dégradé) devient la peau du héros, en fondu."""
    t = np.clip((image @ LUMA - bas) / max(haut - bas, 1e-6), 0.0, 1.0)
    t = t * t * (3.0 - 2.0 * t)
    color = np.array([int(skin[i:i + 2], 16) for i in (0, 2, 4)]) / 255.0
    return image * (1.0 - t[..., None]) + color * t[..., None]


def build(tete, r: dict, root: Path) -> tuple[dict, np.ndarray]:
    """Maillage de la coiffure posée sur la tête du héros (pos, nrm, uv, tri) et sa texture."""
    src = read(root / r["maillage"])
    hair = split(src, float(r.get("seuil", 0.45)))
    skull = skull_of_mannequin(src, hair, float(r.get("part_crane", 0.2)))
    from tete import fit_ellipsoid
    man_c, man_a = fit_ellipsoid(skull)
    shell = hair
    if "nuque" in r:  # peau du mannequin gardée derrière (variante opaque, sans crâne refermé)
        shell = hair | back_of_head(src, hair, float(r["nuque"]), float(r.get("face_cos", 0.3)),
                                    float(r.get("arriere", 0.55)))
    tri = src["tri"][shell]
    used, inverse = np.unique(tri, return_inverse=True)
    pos, ratio = fit(src["pos"][used], tete.center, tete._ell_a, man_c, man_a,
                     float(r.get("ecart_echelle", 0.1)))
    grow = float(r.get("echelle", 1.0))  # agrandit autour du centre du crâne (couvre le trou du visage)
    pos = tete.center + (pos - tete.center) * grow + np.array(r.get("decalage_m", [0.0, 0.0, 0.0]))
    pos = lift(tete, pos, float(r.get("ecart_crane_m", 0.003)), float(r.get("colle_m", 0.0)))
    nrm = unit(src["nrm"][used] / ratio)
    image, uv = crop(src["image"], src["uv"][used], int(r.get("texture_px", 1024)))
    # Le dessus sombre (au-dessus de [opaque_au_dessus] de la hauteur, chez le mannequin) garde sa
    # couleur : les raies claires entre les locks ne sont pas du gris de mannequin.
    y = src["pos"][used][:, 1]
    line = y.min() + (y.max() - y.min()) * float(r.get("opaque_au_dessus", 0.55))
    tris = inverse.reshape(-1, 3)
    dark = luminance(src["image"], src["uv"][used][tris].mean(axis=1)) < float(r.get("seuil_opaque", 0.4))
    keep = uv_mask(uv, tris[(y[tris].mean(axis=1) > line) & dark], (image.shape[1], image.shape[0]))
    bas, haut = float(r.get("fondu_bas", 0.2)), float(r.get("fondu_haut", 0.5))
    if r.get("crane_peau") and "nuque" in r:  # variante opaque : le gris devient la peau
        image = np.where(keep[..., None], image, fade_to_skin(image, r["crane_peau"], bas, haut))
    else:  # le gris devient transparent : on voit le crâne refermé (crane.py)
        image = fade_out(image, bas, haut, float(r.get("fondu_grain", 0.6)), couleur=r.get("couleur"))
        image[keep, 3] = 1.0
    return {"pos": pos, "nrm": nrm, "uv": uv, "tri": tris}, image
