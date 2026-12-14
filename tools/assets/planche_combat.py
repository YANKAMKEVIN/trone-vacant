#!/usr/bin/env python3
"""Planche de gestes de combat 2D à partir d'une bande peinte (une rangée de N personnages de
profil tournés vers la droite, fond gris clair uni) :

- détourage selon l'écart au gris du fond (comme `profil_marche.py`) ;
- les « fantômes » flous que le générateur laisse parfois au-dessus des têtes sont retirés : on
  garde les taches nettes d'un seul tenant qui descendent jusqu'aux pieds ;
- chaque geste va dans sa case, pieds en bas, tronc au centre (l'arme dépasse où elle veut) ;
- rangée 0 = droite, rangée 1 = gauche (miroir) ; `part_corps` (hauteur du corps debout du dernier
  geste / hauteur de case) est écrit sur la sortie standard, pour `data/deux_d/figures.json`.

Usage : tools/assets/planche_combat.py BANDE.png SORTIE.webp --gestes=6 [--hauteur=420]
        [--fantomes] (fantômes flous soudés au-dessus des têtes)
        [--lignes=2] (gestes de chaque côté sur deux lignes, « lignes » de figures.json : armes longues)
        [--pointe=I] (I : geste dont l'arme dressée a perdu sa pointe dans le flou : on y recolle
        celle du geste 0, tournée vers le haut)
"""
from __future__ import annotations

import sys

import numpy as np
from PIL import Image
from scipy import ndimage

# Seuils [D] : détourage (écart au fond), netteté (gradient moyen d'une tache), marges.
CUT, FADE = 28, 40
SHARP = 6.0
# Fond « uni » : écart-type local du gris sous ce seuil [D] (comme profil_marche.py).
FLAT = 3.0
# Taille minimale (px de la bande) d'un jour fermé entre un bras et le corps [D].
HOLE_MIN = 400
FOOT_MARGIN = 3
SIDE_MARGIN = 8
# Masse franche du corps (écart au fond, somme RVB) pour --fantomes [D].
GHOST_CORE = 330


def bg_dist(rgb: np.ndarray) -> np.ndarray:
    corners = np.concatenate([rgb[:20, :20].reshape(-1, 3), rgb[:20, -20:].reshape(-1, 3),
                              rgb[-20:, :20].reshape(-1, 3), rgb[-20:, -20:].reshape(-1, 3)])
    bg = np.median(corners, axis=0)
    return np.abs(rgb.astype(int) - bg.astype(int)).sum(axis=2)


def without_ghosts(cut: np.ndarray, dist: np.ndarray) -> np.ndarray:
    """Fantôme flou soudé au-dessus de la tête (peint pâle, mêlé au fond) : au-dessus du haut de
    la tête (masse franche, écart au fond > GHOST_CORE), seules les parties fines (l'arme) qui
    tiennent au corps restent."""
    m = cut[:, :, 3] > 128
    core = ndimage.binary_opening(dist > GHOST_CORE, structure=np.ones((15, 15)))
    rows = np.where(core.any(axis=1))[0]
    if not len(rows):
        return cut
    top = max(0, rows[0] - 4)
    thick = ndimage.binary_opening(m, structure=np.ones((25, 25)))
    keep = m.copy()
    keep[:top] &= ~thick[:top]
    labels, n = ndimage.label(keep)
    if n == 0:
        return cut
    body = np.bincount(labels[-max(1, m.shape[0] // 5):].ravel(), minlength=n + 1)
    body[0] = 0
    kept = labels == int(np.argmax(body))
    out = cut.copy()
    out[:, :, 3] = np.where(ndimage.binary_dilation(kept, iterations=2), out[:, :, 3], 0)
    return out


def alpha_of(rgb: np.ndarray) -> np.ndarray:
    h, w, _ = rgb.shape
    corners = np.concatenate([rgb[:20, :20].reshape(-1, 3), rgb[:20, -20:].reshape(-1, 3),
                              rgb[-20:, :20].reshape(-1, 3), rgb[-20:, -20:].reshape(-1, 3)])
    bg = np.median(corners, axis=0)
    dist = np.abs(rgb.astype(int) - bg.astype(int)).sum(axis=2)
    alpha = np.clip((dist - CUT) * 255 // FADE, 0, 255).astype(np.uint8)
    # Une lame d'acier ou des lèvres pâles sont proches du gris du fond : seul le fond gris, uni et
    # relié au bord devient transparent ; le reste du corps reste plein (la lame et les lèvres de
    # Fatou étaient percées, contrôle du Mac).
    grey = rgb.astype(float).mean(axis=2)
    local = np.sqrt(np.maximum(ndimage.uniform_filter(grey ** 2, 5) - ndimage.uniform_filter(grey, 5) ** 2, 0))
    labels, _ = ndimage.label((dist < CUT + FADE) & (local < FLAT))
    border = np.unique(np.concatenate([labels[0], labels[-1], labels[:, 0], labels[:, -1]]))
    outside = np.isin(labels, border[border > 0])
    # Jour entre le bras et le corps : grande poche de vrai gris (écart < CUT), unie et fermée.
    holes, n = ndimage.label((dist < CUT) & (local < FLAT) & ~outside)
    sizes = ndimage.sum(np.ones_like(dist), holes, range(n + 1))
    outside |= (sizes[holes] >= HOLE_MIN) & (holes > 0)
    return np.where(ndimage.binary_dilation(outside, iterations=2), alpha, 255).astype(np.uint8)


def figures(rgb: np.ndarray, alpha: np.ndarray, count: int, sharp: float = SHARP) -> list[tuple[slice, slice, np.ndarray]]:
    """Les [param count] taches nettes les plus grandes qui touchent la bande des pieds."""
    solid = alpha > 128
    labels, n = ndimage.label(solid)
    grey = rgb.mean(axis=2)
    grad = np.hypot(*np.gradient(grey))
    feet = np.where(solid.any(axis=1))[0][-1]
    kept = []
    for i, sl in enumerate(ndimage.find_objects(labels), start=1):
        mask = labels[sl] == i
        area = int(mask.sum())
        if area < 2000 or sl[0].stop < feet - (feet // 6):
            continue
        if float(grad[sl][mask].mean()) < sharp:
            continue
        kept.append((area, sl, labels[sl] == i))
    kept.sort(key=lambda k: -k[0])
    kept = sorted(kept[:count], key=lambda k: k[1][1].start)
    if len(kept) != count:
        raise SystemExit(f"{len(kept)} gestes trouvés au lieu de {count}")
    return [(sl[0], sl[1], m) for _, sl, m in kept]


def trunk(mask: np.ndarray) -> tuple[int, int]:
    """Abscisse du tronc (l'arme, fine, est effacée par une ouverture) et hauteur du corps."""
    k = max(9, mask.shape[0] // 18)
    body = ndimage.binary_opening(mask, structure=np.ones((k, k)))
    rows = np.where(body.any(axis=1))[0]
    top = rows[0] if len(rows) else 0
    h = mask.shape[0] - top
    band = body[top + h // 6: top + h // 2]
    xs = np.where(band.any(axis=0))[0]
    cx = int((xs[0] + xs[-1]) // 2) if len(xs) else mask.shape[1] // 2
    return cx, h


def add_tip(cut: np.ndarray, donor: np.ndarray) -> np.ndarray:
    """Recolle sur l'arme dressée de [param cut] la pointe de [param donor] (tournée à droite)."""
    a = donor[:, :, 3] > 128
    cols = np.where(a.any(axis=0))[0]
    tip_w = max(20, (cols[-1] - cols[0]) // 7)
    x1 = cols[-1] + 1
    rows = np.where(a[:, x1 - tip_w:x1].any(axis=1))[0]
    tip = donor[rows[0]:rows[-1] + 1, x1 - tip_w:x1]
    up = np.rot90(tip, 1)
    ca = cut[:, :, 3] > 128
    k = max(9, ca.shape[0] // 18)
    body = ndimage.binary_dilation(ndimage.binary_opening(ca, structure=np.ones((k, k))), iterations=4)
    thin = ca & ~body
    labels, n = ndimage.label(thin)
    sizes = ndimage.sum(thin, labels, range(1, n + 1))
    shaft = labels == (int(np.argmax(sizes)) + 1)
    top_row = int(np.where(shaft.any(axis=1))[0][0])
    sx = int(np.where(shaft[top_row])[0].mean())
    # remonte la hampe tant qu'elle reste opaque (à 4 px près)
    while top_row > 0 and ca[top_row - 1, max(0, sx - 4):sx + 5].any():
        top_row -= 1
        sx = max(0, sx - 4) + int(np.where(ca[top_row, max(0, sx - 4):sx + 5])[0].mean())
    # le bout flou au-dessus de la hampe s'efface sous la pointe
    cut = cut.copy()
    th, tw = up.shape[:2]
    pad = th
    out = np.zeros((cut.shape[0] + pad, cut.shape[1], 4), np.uint8)
    out[pad:] = cut
    y0 = pad + top_row - th + 2
    x0 = max(0, sx - tw // 2)
    region = out[y0:y0 + th, x0:x0 + tw]
    w = up[:, : region.shape[1], 3:4].astype(np.float32) / 255.0
    region[:] = (up[:, : region.shape[1]] * w + region * (1 - w)).astype(np.uint8)
    rows = np.where(out[:, :, 3].any(axis=1))[0]
    return out[rows[0]:]


def build(strip: str, out: str, count: int, height: int, tip: int | None,
          ghosts: bool = False, lines: int = 1) -> float:
    painted = Image.open(strip)
    rgb = np.asarray(painted.convert("RGB"))
    # Une bande déjà détourée (bande_gestes.py) garde sa transparence.
    clean = painted.mode == "RGBA"
    alpha = np.asarray(painted)[:, :, 3] if clean else alpha_of(rgb)
    dist = bg_dist(rgb)
    rgba = np.dstack([rgb, alpha])
    cuts, centers, bodies = [], [], []
    for ys, xs, mask in figures(rgb, alpha, count, 0.0 if clean else SHARP):
        cut = rgba[ys, xs].copy()
        grown = ndimage.binary_dilation(mask, iterations=3)
        cut[:, :, 3] = np.where(grown, cut[:, :, 3], 0)
        if ghosts:
            cut = without_ghosts(cut, dist[ys, xs])
            mask = cut[:, :, 3] > 128
        cx, bh = trunk(mask)
        cuts.append(cut)
        centers.append(cx)
        bodies.append(bh)
    if tip is not None:
        cuts[tip] = add_tip(cuts[tip], cuts[0])
    tallest = max(c.shape[0] for c in cuts)
    reach = max(max(cx, c.shape[1] - cx) for c, cx in zip(cuts, centers))
    scale = (height - FOOT_MARGIN - SIDE_MARGIN) / tallest
    cw = int(np.ceil(2 * (reach * scale + SIDE_MARGIN)))
    cols = -(-count // lines)
    sheet = Image.new("RGBA", (cw * cols, height * lines * 2), (0, 0, 0, 0))
    for i, (cut, cx) in enumerate(zip(cuts, centers)):
        img = Image.fromarray(cut, "RGBA")
        img = img.resize((max(1, round(img.width * scale)), max(1, round(img.height * scale))),
                         Image.LANCZOS)
        left, down = (i % cols) * cw + cw // 2, (i // cols) * height
        x = left - round(cx * scale)
        y = down + height - FOOT_MARGIN - img.height
        sheet.alpha_composite(img, (x, y))
        mirror = img.transpose(Image.FLIP_LEFT_RIGHT)
        xm = left - (img.width - round(cx * scale))
        sheet.alpha_composite(mirror, (xm, height * lines + y))
    if max(sheet.size) > 2048:
        raise SystemExit(f"planche {sheet.size} au-delà de 2048 px : baisser --hauteur")
    sheet.save(out, "WEBP", quality=90, method=6)
    return bodies[-1] * scale / height


def main(argv: list[str]) -> int:
    opts = {a.split("=")[0]: a.split("=")[1] for a in argv if a.startswith("--") and "=" in a}
    paths = [a for a in argv if not a.startswith("--")]
    if len(paths) != 2:
        print(__doc__)
        return 1
    tip = int(opts["--pointe"]) if "--pointe" in opts else None
    part = build(paths[0], paths[1], int(opts.get("--gestes", "6")), int(opts.get("--hauteur", "420")), tip,
                 "--fantomes" in argv, int(opts.get("--lignes", "1")))
    print(f"part_corps={part:.3f}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
