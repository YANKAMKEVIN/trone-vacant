#!/usr/bin/env python3
"""Recale une tête repeinte sur la vue d'origine par ses traits (lot A14, docs/tech/visage.md).

`cadrer_repeint.py` aligne les boîtes des deux têtes ; quand la repeinture agrandit la tête ou
lui ajoute un cou, les boîtes ne se correspondent plus et les yeux tombent trop bas. Ici, on
cherche l'échelle et le décalage qui superposent le mieux les contours (yeux, nez, bouche,
racine des cheveux, oreilles) : contours flous des deux images, corrélation par FFT pour chaque
échelle, et l'on garde l'échelle dont la corrélation normalisée, dans la tête de la vue, est la
meilleure. Le recalage fin au pixel reste à `visage_hd.py --repeint`.
"""
from __future__ import annotations

import numpy as np
from PIL import Image, ImageFilter

# Côté de travail (px) : assez pour les traits, assez petit pour chercher vite [D].
COTE = 256
# Échelles essayées autour de l'alignement des boîtes [D].
ECHELLES = np.arange(0.70, 1.31, 0.025)
# Décalage maximal admis, en part du côté [D].
DECALAGE_MAX = 0.15
# Le recalage n'est gardé que si les traits se superposent nettement et mieux qu'avant [D] ;
# sinon (coiffure repeinte trop différente) l'alignement des boîtes reste.
NCC_MIN = 0.30
GAIN_MIN = 0.02


def contours(image: Image.Image) -> np.ndarray:
    gris = image.convert("L").filter(ImageFilter.GaussianBlur(1.2))
    a = np.asarray(gris, dtype=np.float64)
    gy, gx = np.gradient(a)
    bords = np.hypot(gx, gy)
    flou = Image.fromarray(np.clip(bords * 4, 0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(2.0))
    return np.asarray(flou, dtype=np.float64)


def _mise_a_echelle(image: Image.Image, echelle: float, centre: tuple[float, float], fond: tuple) -> Image.Image:
    cx, cy = centre
    # Transformation inverse : point de sortie (x, y) ← point source.
    a, e = 1.0 / echelle, 1.0 / echelle
    c, f = cx - cx * a, cy - cy * e
    return image.transform(image.size, Image.AFFINE, (a, 0, c, 0, e, f), Image.BILINEAR, fillcolor=fond)


def _correlation(fixe: np.ndarray, mobile: np.ndarray, masque: np.ndarray) -> tuple[float, int, int]:
    """Meilleur décalage (dy, dx) de `mobile` sur `fixe` et sa corrélation normalisée dans le masque."""
    f = (fixe - fixe[masque].mean()) * masque
    m = mobile - mobile.mean()
    spectre = np.fft.fft2(f) * np.conj(np.fft.fft2(m))
    carte = np.real(np.fft.ifft2(spectre))
    n = fixe.shape[0]
    lim = int(DECALAGE_MAX * n)
    carte = np.fft.fftshift(carte)
    c0 = n // 2
    fenetre = carte[c0 - lim:c0 + lim + 1, c0 - lim:c0 + lim + 1]
    dy, dx = np.unravel_index(np.argmax(fenetre), fenetre.shape)
    dy, dx = int(dy) - lim, int(dx) - lim
    decale = np.roll(np.roll(mobile, dy, axis=0), dx, axis=1)
    a, b = fixe[masque], decale[masque]
    a, b = a - a.mean(), b - b.mean()
    ncc = float((a * b).sum() / (np.sqrt((a * a).sum() * (b * b).sum()) + 1e-9))
    return ncc, dy, dx


def recaler(vue: Image.Image, cadre: Image.Image, masque_vue: np.ndarray, fond: tuple) -> tuple[Image.Image, dict]:
    """`cadre` : tête repeinte déjà posée dans le cadre de la vue (même taille). Rend la tête
    recalée et le détail (échelle, décalage, corrélation avant et après)."""
    w, h = vue.size
    petit = (COTE, COTE)
    fixe = contours(vue.resize(petit, Image.LANCZOS))
    masque = np.asarray(Image.fromarray(masque_vue.astype(np.uint8) * 255).resize(petit)) > 127
    ys, xs = np.where(masque_vue)
    centre = (float(xs.mean()), float(ys.mean()))
    base, _, _ = _correlation(fixe, contours(cadre.resize(petit, Image.LANCZOS)), masque)
    meilleur = (base, 1.0, 0, 0)
    for s in ECHELLES:
        essai = _mise_a_echelle(cadre, float(s), centre, fond)
        ncc, dy, dx = _correlation(fixe, contours(essai.resize(petit, Image.LANCZOS)), masque)
        if ncc > meilleur[0]:
            meilleur = (ncc, float(s), dy, dx)
    ncc, s, dy, dx = meilleur
    detail = {"echelle": round(s, 3), "decalage": [dx, dy], "avant": round(base, 3), "apres": round(ncc, 3)}
    if ncc < NCC_MIN or ncc - base < GAIN_MIN:
        detail["garde"] = False
        return cadre, detail
    detail["garde"] = True
    sortie = _mise_a_echelle(cadre, s, centre, fond)
    sortie = sortie.transform(sortie.size, Image.AFFINE, (1, 0, -dx * w / COTE, 0, 1, -dy * h / COTE),
                              Image.BILINEAR, fillcolor=fond)
    return sortie, detail
