#!/usr/bin/env python3
"""Découpe les planches d'ornements « palais » (Kling, fond magenta) en pièces d'interface.

Usage : tools/art/decoupe_palais.py <dossier des planches> [dossier de sortie]
Planches attendues : planche_boutons.png, planche_fiches.png, planche_medaillons.png,
cadre_ecran.png (5440×3072). Sortie par défaut : assets/ui/palais/.

Le magenta est retiré par démélange (alpha tiré de l'écart au magenta, couleur dé-teintée),
chaque pièce est retrouvée comme une tache connexe, recadrée, puis mise à sa taille d'affichage
à la référence 1080 p (les marges « neuf parts » sont en pixels de texture, à 1:1).
"""
from __future__ import annotations

import os
import sys
from collections import deque

import numpy as np
from PIL import Image, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def unmix(path: str) -> np.ndarray:
    """RGBA flottant : alpha = 1 - « magentitude » / celle du fond, couleur dé-teintée."""
    rgb = np.asarray(Image.open(path).convert("RGB")).astype(np.float32)
    h, w, _ = rgb.shape
    border = np.concatenate([rgb[:8].reshape(-1, 3), rgb[-8:].reshape(-1, 3)])
    bg = np.median(border, axis=0)
    m_bg = (bg[0] + bg[2]) / 2 - bg[1]
    m = (rgb[..., 0] + rgb[..., 2]) / 2 - rgb[..., 1]
    a = np.clip(1.0 - m / m_bg, 0.0, 1.0)
    a = np.clip((a - 0.04) / 0.96, 0.0, 1.0)
    safe = np.maximum(a, 1e-3)[..., None]
    col = (rgb - (1.0 - a[..., None]) * bg) / safe
    col = np.clip(col, 0, 255)
    return np.dstack([col, a * 255.0])


def blobs(rgba: np.ndarray, step: int = 8, min_cells: int = 40) -> list[tuple[int, int, int, int]]:
    """Boîtes (x0, y0, x1, y1) des taches opaques, de gauche à droite puis de haut en bas."""
    mask = rgba[::step, ::step, 3] > 40
    h, w = mask.shape
    seen = np.zeros_like(mask)
    boxes = []
    for y in range(h):
        for x in range(w):
            if not mask[y, x] or seen[y, x]:
                continue
            q = deque([(y, x)])
            seen[y, x] = True
            ys, xs = [], []
            while q:
                cy, cx = q.popleft()
                ys.append(cy)
                xs.append(cx)
                for ny, nx in ((cy + 1, cx), (cy - 1, cx), (cy, cx + 1), (cy, cx - 1)):
                    if 0 <= ny < h and 0 <= nx < w and mask[ny, nx] and not seen[ny, nx]:
                        seen[ny, nx] = True
                        q.append((ny, nx))
            if len(ys) >= min_cells:
                boxes.append((min(xs) * step, min(ys) * step, (max(xs) + 1) * step,
                    (max(ys) + 1) * step))
    boxes.sort(key=lambda b: (round(b[1] / 600), b[0]))
    return boxes


def split(rgba: np.ndarray, box: tuple[int, int, int, int]) -> list[tuple[int, int, int, int]]:
    """Sépare deux pièces qui se touchent (halo) à la colonne la moins opaque du milieu."""
    x0, y0, x1, y1 = box
    cols = (rgba[y0:y1, x0:x1, 3] > 128).sum(axis=0)
    lo, hi = int((x1 - x0) * 0.3), int((x1 - x0) * 0.7)
    cut = x0 + lo + int(np.argmin(cols[lo:hi]))
    return [(x0, y0, cut, y1), (cut, y0, x1, y1)]


def crop(rgba: np.ndarray, box: tuple[int, int, int, int], pad: int = 6) -> Image.Image:
    x0, y0, x1, y1 = box
    h, w, _ = rgba.shape
    part = rgba[max(0, y0 - pad):min(h, y1 + pad), max(0, x0 - pad):min(w, x1 + pad)]
    img = Image.fromarray(part.astype(np.uint8), "RGBA")
    return img.crop(img.getbbox())


def to_height(img: Image.Image, h: int) -> Image.Image:
    return img.resize((max(1, round(img.width * h / img.height)), h), Image.LANCZOS)


def card(img: Image.Image, w: int, h: int) -> Image.Image:
    """Fiche en paysage tirée de la fiche en portrait : haut, bande des gemmes, bas, recousus
    à la hauteur [h] ; la largeur reste à étirer en neuf parts (bords de côté fixes)."""
    scale = h * 1.55 / img.height
    big = img.resize((round(img.width * scale), round(img.height * scale)), Image.LANCZOS)
    third = h // 3
    mid = big.height // 2
    out = Image.new("RGBA", (big.width, h))
    out.paste(big.crop((0, 0, big.width, third)), (0, 0))
    out.paste(big.crop((0, mid - (h - 2 * third) // 2, big.width, mid + (h - 2 * third + 1) // 2)),
        (0, third))
    out.paste(big.crop((0, big.height - third, big.width, big.height)), (0, h - third))
    return out


def plate(img: Image.Image, h: int = 130) -> Image.Image:
    """Plaque vide (panneaux) : la fiche sans ses gemmes, haut et bas recousus sur une bande
    lisse qui peut s'étirer en hauteur."""
    scale = 150 * 1.55 / img.height
    big = img.resize((round(img.width * scale), round(img.height * scale)), Image.LANCZOS)
    edge = 60
    out = Image.new("RGBA", (big.width, h))
    out.paste(big.crop((0, 0, big.width, edge)), (0, 0))
    plain = big.crop((0, edge + 4, big.width, edge + 14))
    for y in range(edge, h - edge, plain.height):
        out.paste(plain, (0, y))
    out.paste(big.crop((0, big.height - edge, big.width, big.height)), (0, h - edge))
    return out


def glow(img: Image.Image, pad: int = 16, colour: tuple = (63, 217, 200)) -> Image.Image:
    """Halo turquoise autour d'une pièce (état allumé) ; la pièce grandit de [pad] de chaque côté."""
    big = Image.new("RGBA", (img.width + 2 * pad, img.height + 2 * pad))
    big.paste(img, (pad, pad))
    alpha = big.getchannel("A").filter(ImageFilter.MaxFilter(5)).filter(
        ImageFilter.GaussianBlur(pad / 2.2))
    halo = Image.new("RGBA", big.size, colour + (0,))
    halo.putalpha(alpha.point(lambda v: min(255, int(v * 1.6))))
    halo.alpha_composite(big)
    return halo


def enemy(img: Image.Image) -> Image.Image:
    """Variante ennemie : laiton viré au cuivre rouge (BRAISE)."""
    a = np.asarray(img).astype(np.float32)
    lum = a[..., :3].mean(axis=2, keepdims=True)
    tint = np.array([1.55, 0.62, 0.45], dtype=np.float32)
    a[..., :3] = np.clip(lum * tint * 1.05, 0, 255)
    return Image.fromarray(a.astype(np.uint8), "RGBA")


def frame_pieces(rgba: np.ndarray, out: str) -> None:
    """Cadre d'écran : coins, ornement du milieu haut/bas et des côtés, tronçons d'arête."""
    img = Image.fromarray(rgba.astype(np.uint8), "RGBA").resize((1920, 1084), Image.LANCZOS)
    pieces = {
        "cadre_coin": (0, 0, 230, 230),
        "cadre_haut_milieu": (560, 0, 1360, 80),
        "cadre_haut": (300, 0, 500, 80),
        "cadre_cote_milieu": (0, 380, 80, 704),
        "cadre_cote": (0, 260, 80, 340),
    }
    for name, box in pieces.items():
        img.crop(box).save(os.path.join(out, name + ".png"), optimize=True)


def main(argv: list[str]) -> int:
    src = argv[1]
    out = argv[2] if len(argv) > 2 else os.path.join(ROOT, "assets", "ui", "palais")
    os.makedirs(out, exist_ok=True)
    saved: list[str] = []

    def save(img: Image.Image, name: str) -> None:
        img.save(os.path.join(out, name + ".png"), optimize=True)
        saved.append(f"{name} {img.width}×{img.height}")

    b = unmix(os.path.join(src, "planche_boutons.png"))
    boxes = blobs(b)
    # Ligne du haut : bouton, socle ; ligne du bas : bouton allumé, pastille.
    button, socket, lit, pill = (crop(b, bx) for bx in boxes[:4])
    hb = 128
    save(to_height(button, hb), "bouton")
    halo = (lit.height - button.height) / 2
    save(to_height(lit, round(hb * lit.height / button.height)), "bouton_choisi")
    print("halo du bouton allumé (px à 1:1) :", round(halo * hb / button.height))
    save(to_height(socket, 112), "socle")
    save(to_height(pill, 112), "pastille")

    f = unmix(os.path.join(src, "planche_fiches.png"))
    sheet, medal, banner = (crop(f, bx) for bx in blobs(f)[:3])
    fiche = card(sheet, 440, 150)
    save(fiche, "fiche")
    save(glow(fiche), "fiche_choisi")
    panneau = plate(sheet)
    save(panneau, "panneau")
    save(glow(panneau), "panneau_choisi")
    save(to_height(medal, 128), "medaillon_portrait")
    save(to_height(banner, 72), "bandeau")

    m = unmix(os.path.join(src, "planche_medaillons.png"))
    mb = blobs(m)
    if len(mb) == 3:
        mb = split(m, mb[0]) + mb[1:]
    lit_m, plain, small, rail = (crop(m, bx) for bx in mb[:4])
    ring = round(128 * lit_m.height / plain.height)
    save(to_height(lit_m, ring), "medaillon_actif")
    save(to_height(plain, 128), "medaillon")
    save(to_height(small, 96), "medaillon_petit")
    save(enemy(to_height(small, 96)), "medaillon_ennemi")
    save(to_height(rail, 40), "rail")

    frame_pieces(unmix(os.path.join(src, "cadre_ecran.png")), out)
    print("\n".join(saved))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
