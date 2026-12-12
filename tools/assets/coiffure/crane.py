"""Crâne refermé sous une coiffure d'un bloc (docs/tech/coiffure.md).

Le visage HD (nœud « Visage ») a un trou sur le dessus de la tête : la coiffure Meshy y était la
seule surface. Le bord du trou suit ses gros triangles (dentelé) et la texture du visage y est
noire (fond de l'atlas) ou peinte de cheveux, jusqu'à la nuque et derrière les oreilles. Une
coiffure d'un bloc dont le bas devient transparent (dégradé) laisserait voir ces dents.

On referme : le dessous (triangles de l'ancienne coiffure rabattus sur le crâne) prend une seule
UV de peau du visage (skin_uv), et les texels noirs du visage hors de la face (ni les yeux, ni
les sourcils, ni la barbe) sont repeints par la peau voisine (off_face_dark, inpaint).
"""
from __future__ import annotations

import numpy as np
from PIL import Image, ImageFilter


def skin_uv(cap_pos: np.ndarray, face_pos: np.ndarray, face_uv: np.ndarray, hair_pos: np.ndarray,
            skin_gap: float) -> np.ndarray:
    """UV de peau pour le dessous (triangles de l'ancienne coiffure rabattus sur le crâne) : une
    seule UV pour tout le dessous (une peau unie, sans facettes), celle du point du visage le plus
    proche du bas de la nuque, à plus de [skin_gap] de l'ancienne coiffure (peau, pas cheveux peints)."""
    from tete import nearest_distance
    ref = np.flatnonzero(nearest_distance(face_pos, hair_pos) > skin_gap)
    nape = cap_pos[np.argmin(cap_pos[:, 1] + cap_pos[:, 2])]  # bas et derrière
    pick = ref[np.argmin(np.linalg.norm(face_pos[ref] - nape, axis=1))]
    return np.repeat(face_uv[pick][None], len(cap_pos), axis=0).astype(np.float32)


def face_triangles(pos: np.ndarray, tri: np.ndarray, far: np.ndarray, front_cos: float,
                   back_cos: float) -> np.ndarray:
    """Triangles dont le noir est voulu (yeux, sourcils, barbe) : tournés vers l'avant (normale
    +Z > [front_cos]), ou loin de la coiffure ([far]) sans être tournés vers l'arrière (barbe
    des joues et du menton). La nuque (normale +Z < [back_cos]) n'est jamais protégée."""
    p = pos[tri]
    n = np.cross(p[:, 1] - p[:, 0], p[:, 2] - p[:, 0])
    n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
    return (n[:, 2] > front_cos) | (far & (n[:, 2] > back_cos))


def off_face_dark(image: np.ndarray, uv: np.ndarray, tri: np.ndarray, face: np.ndarray, skin: str,
                  sombre: float, marge_px: int) -> np.ndarray:
    """Texels à repeindre : plus sombres que [sombre] × la peau [skin] (fond noir de l'atlas,
    cheveux peints) hors des triangles de la face, élargis de [marge_px] (liseré de compression)."""
    from bloc import LUMA, uv_mask
    size = (image.shape[1], image.shape[0])
    protect = uv_mask(uv, tri[face], size)
    color = np.array([int(skin[i:i + 2], 16) for i in (0, 2, 4)]) / 255.0
    dark = (image @ LUMA) < (color @ LUMA) * sombre
    if marge_px > 0:
        grown = Image.fromarray((dark * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(2 * marge_px + 1))
        dark = np.asarray(grown) > 127
    return dark & ~protect


def _box_blur(a: np.ndarray, radius: int) -> np.ndarray:
    """Moyenne sur un carré de côté 2 × [radius] + 1 (image intégrale, bords répétés)."""
    pad = np.pad(a.astype(np.float64), radius + 1, mode="edge")
    s = pad.cumsum(axis=0).cumsum(axis=1)
    k = 2 * radius + 1
    h, w = a.shape
    total = s[k:k + h, k:k + w] - s[:h, k:k + w] - s[k:k + h, :w] + s[:h, :w]
    return total / (k * k)


def inpaint(image: np.ndarray, mask: np.ndarray, passes: int = 10) -> np.ndarray:
    """Remplit [mask] par la couleur des texels voisins connus (convolution normalisée à plusieurs
    échelles : les petits trous prennent la peau toute proche, les grands la peau plus lointaine)."""
    known = (~mask).astype(np.float64)
    fill = np.zeros_like(image)
    filled = np.zeros(mask.shape, dtype=bool)
    for k in range(passes):
        radius = 2 ** k
        weight = _box_blur(known, radius)
        ok = (weight > 1e-3) & ~filled & mask
        if ok.any():
            for c in range(image.shape[2]):
                fill[..., c][ok] = _box_blur(image[..., c] * known, radius)[ok] / weight[ok]
            filled |= ok
        if filled[mask].all():
            break
    out = image.copy()
    out[mask & filled] = fill[mask & filled]
    return out


def skin_mask(mask: np.ndarray, repainted: np.ndarray) -> np.ndarray:
    """Masque du visage (rouge la peau, vert les cheveux) sous un crâne refermé : les cheveux
    peints et les texels repeints ([repainted], à la taille de la texture) deviennent de la peau.
    Sans cela, le shader des peaux rend les dents de l'ancienne coiffure à la nuque."""
    h, w = mask.shape[:2]
    small = Image.fromarray((repainted * 255).astype(np.uint8)).resize((w, h), Image.Resampling.BOX)
    out = mask.copy()
    out[..., 0] = np.maximum.reduce([mask[..., 0], mask[..., 1], np.asarray(small, dtype=np.float64) / 255.0])
    out[..., 1] = 0.0
    return out


def rasterize(uv: np.ndarray, tri: np.ndarray, values: np.ndarray, size: tuple[int, int]) -> tuple[np.ndarray, np.ndarray]:
    """Valeurs par sommet ([values], (n, k)) interpolées dans les texels des triangles [tri] tracés
    en UV : (texels (m, 2) en ligne, colonne ; valeurs (m, k)). Un texel couvert deux fois garde
    le dernier triangle."""
    w, h = size
    rows, cols, vals = [], [], []
    for t in tri:
        q = uv[t] * [w, h] - 0.5
        x0, y0 = np.floor(q.min(axis=0)).astype(int)
        x1, y1 = np.ceil(q.max(axis=0)).astype(int)
        xs, ys = np.meshgrid(np.arange(max(x0, 0), min(x1, w - 1) + 1), np.arange(max(y0, 0), min(y1, h - 1) + 1))
        p = np.stack([xs.ravel(), ys.ravel()], axis=1).astype(np.float64)
        a, b, c = q
        den = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
        if abs(den) < 1e-12:
            continue
        l0 = ((b[1] - c[1]) * (p[:, 0] - c[0]) + (c[0] - b[0]) * (p[:, 1] - c[1])) / den
        l1 = ((c[1] - a[1]) * (p[:, 0] - c[0]) + (a[0] - c[0]) * (p[:, 1] - c[1])) / den
        lam = np.stack([l0, l1, 1.0 - l0 - l1], axis=1)
        inside = (lam >= -0.02).all(axis=1)
        rows.append(p[inside, 1].astype(int))
        cols.append(p[inside, 0].astype(int))
        vals.append(lam[inside] @ values[t])
    if not rows:
        return np.zeros((0, 2), dtype=int), np.zeros((0, values.shape[1]))
    return np.stack([np.concatenate(rows), np.concatenate(cols)], axis=1), np.concatenate(vals)


def smooth_skin(points: np.ndarray, ref_pos: np.ndarray, ref_col: np.ndarray, radius: float) -> np.ndarray:
    """Couleur de peau en chaque point 3D : moyenne des couleurs de référence voisines pondérée
    en gaussienne de rayon [radius]. Continue dans l'espace : aucune couture entre îles d'UV."""
    out = np.empty((len(points), ref_col.shape[1]))
    for s in range(0, len(points), 4096):
        d2 = ((points[s:s + 4096, None, :] - ref_pos[None]) ** 2).sum(axis=2)
        w = np.exp(-(d2 - d2.min(axis=1, keepdims=True)) / (2.0 * radius * radius))  # jamais tout à 0
        out[s:s + 4096] = (w @ ref_col) / w.sum(axis=1, keepdims=True)
    return out


def bake_scalp(image: np.ndarray, pos: np.ndarray, uv: np.ndarray, tri: np.ndarray, dist: np.ndarray,
               region: np.ndarray, near: float, far: float, radius: float,
               keep: np.ndarray | None = None) -> np.ndarray:
    """Peau lisse autour de l'ancienne coiffure, sans couture : dans les triangles [region], les
    texels à moins de [near] de la coiffure ([dist] par sommet) prennent la peau lissée en 3D des
    sommets entre [far] et [far] + 2 × [radius] (peau peinte saine) ; fondu jusqu'à [far]. [keep]
    (0 à 1 par sommet, interpolé comme la distance) garde la peinture d'origine (la face) : un
    fondu continu, jamais une marche au bord d'un triangle (facettes de dos)."""
    h, w = image.shape[:2]
    ref = np.flatnonzero((dist > far) & (dist < far + 2.0 * radius))
    ref_col = image[np.clip((uv[ref, 1] * h).astype(int), 0, h - 1), np.clip((uv[ref, 0] * w).astype(int), 0, w - 1)]
    keep = np.zeros(len(pos)) if keep is None else keep
    texels, vals = rasterize(uv, tri[region], np.column_stack([pos, dist, keep]), (w, h))
    if not len(texels) or not len(ref):  # sans peau saine de référence, rien à lisser
        return image
    t = np.clip((vals[:, 3] - near) / max(far - near, 1e-6), 0.0, 1.0)
    t = np.maximum(t * t * (3.0 - 2.0 * t), np.clip(vals[:, 4], 0.0, 1.0))[:, None]
    skin = smooth_skin(vals[:, :3], pos[ref], ref_col, radius)
    out = image.copy()
    r, c = texels[:, 0], texels[:, 1]
    out[r, c] = skin * (1.0 - t) + image[r, c] * t
    return out


def match_normals(cap: dict, face_pos: np.ndarray, face_nrm: np.ndarray, reach: float) -> dict:
    """Le dessous bouche aussi les trous en dents de scie du visage à la nuque ; sa normale propre
    (radiale) l'éclairait autrement que la peau autour : des dents claires. Ses sommets prennent la
    normale du sommet du visage le plus proche, fondue vers la sienne au-delà de [reach]."""
    from tete import nearest, nearest_distance
    d = nearest_distance(cap["pos"], face_pos)
    t = np.clip(d / max(reach, 1e-6), 0.0, 1.0)[:, None]
    n = face_nrm[nearest(cap["pos"], face_pos)] * (1.0 - t) + cap["nrm"] * t
    return {**cap, "nrm": n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)}


def borrow_uv(cap: dict, face_pos: np.ndarray, face_uv: np.ndarray, reach: float, jump: float) -> dict:
    """Près du visage (moins de [reach]), le dessous prend l'UV du sommet du visage le plus proche :
    même peau (lissée par bake_scalp) des deux côtés du raccord. Un triangle dont les UV
    s'écartent de plus de [jump] (deux îles d'UV, ou un coin loin du visage) garde une seule UV,
    celle de son premier coin, pour ne pas étirer la texture d'une île à l'autre."""
    from tete import nearest, nearest_distance
    uv = cap["uv"].astype(np.float64).copy()
    near = nearest_distance(cap["pos"], face_pos) < reach
    uv[near] = face_uv[nearest(cap["pos"][near], face_pos)]
    tri_uv = uv[cap["tri"]]
    wide = np.abs(tri_uv - tri_uv[:, :1]).max(axis=(1, 2)) > jump
    tri_uv[wide] = tri_uv[wide][:, :1]
    flat = cap["tri"].reshape(-1)
    out = {k: v[flat] for k, v in cap.items() if k != "tri"}
    out["uv"] = tri_uv.reshape(-1, 2).astype(np.float32)
    out["tri"] = np.arange(len(flat)).reshape(-1, 3)
    return out


def split_top(cap: dict, line: float) -> tuple[dict, dict]:
    """Le dessous coupé à la hauteur [line] : en dessous la peau (le dégradé laisse voir le crâne),
    au-dessus un cuir chevelu sombre (entre les locks, on voit des cheveux, pas de la peau)."""
    top = cap["pos"][cap["tri"]][..., 1].mean(axis=1) > line
    parts = []
    for keep in (~top, top):
        used = np.unique(cap["tri"][keep])
        remap = np.full(len(cap["pos"]), -1, dtype=np.int64)
        remap[used] = np.arange(len(used))
        part = {k: v[used] for k, v in cap.items() if k != "tri"}
        part["tri"] = remap[cap["tri"][keep]].reshape(-1, 3)
        parts.append(part)
    return parts[0], parts[1]


def opaque_dark_uv(texture: np.ndarray, percentile: float = 30.0, around: int = 3) -> np.ndarray:
    """UV d'un texel opaque de la texture des cheveux (RGBA), entouré d'opaque sur [around] texels,
    à la luminance du [percentile] des texels opaques : la couleur du cuir chevelu sous les locks."""
    from bloc import LUMA
    alpha = texture[..., 3] > 0.99
    solid = np.asarray(Image.fromarray((~alpha * 255).astype(np.uint8))
                       .filter(ImageFilter.MaxFilter(2 * around + 1))) < 128
    if not solid.any():
        solid = alpha
    lum = texture[..., :3] @ LUMA
    target = np.percentile(lum[solid], percentile)
    rows, cols = np.nonzero(solid)
    k = np.argmin(np.abs(lum[rows, cols] - target))
    h, w = alpha.shape
    return np.array([(cols[k] + 0.5) / w, (rows[k] + 0.5) / h], dtype=np.float32)



def smooth_normals(pos: np.ndarray, nrm: np.ndarray, tri: np.ndarray, select: np.ndarray) -> np.ndarray:
    """Normales lisses (moyenne des faces pondérée par l'aire, sommets soudés par position) pour
    les sommets [select] ; les autres gardent les leurs. Les normales du visage HD à la nuque
    faisaient des facettes sous la lumière."""
    key = np.round(pos / 1e-5).astype(np.int64)
    _, weld = np.unique(key, axis=0, return_inverse=True)
    weld = weld.reshape(-1)
    p = pos[tri]
    face = np.cross(p[:, 1] - p[:, 0], p[:, 2] - p[:, 0])
    acc = np.zeros((weld.max() + 1, 3))
    for k in range(3):
        np.add.at(acc, weld[tri[:, k]], face)
    smooth = acc[weld]
    smooth /= np.maximum(np.linalg.norm(smooth, axis=1, keepdims=True), 1e-12)
    out = nrm.copy()
    out[select] = smooth[select]
    return out
