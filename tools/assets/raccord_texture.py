#!/usr/bin/env python3
"""Refait le raccord d'une texture dont les bords ont été fondus l'un dans l'autre (pierres dédoublées, joints effacés).

Recoud des morceaux pris au centre, net, de l'image : chaque couture suit le chemin où les deux morceaux se
ressemblent le plus (« image quilting »), et la dernière rangée rejoint la première. Aucune génération.

    python3 tools/assets/raccord_texture.py <entrée> <sortie> [part du centre gardée, 0.66]
"""
import sys

import numpy as np
from PIL import Image

PAS, BANDE, CASES, ESSAIS = 256, 100, 4, 500


def couture(cout):
    """Chemin de moindre écart, de haut en bas : colonne de coupe de chaque ligne."""
    total = cout.copy()
    for y in range(1, len(total)):
        bords = np.pad(total[y - 1], 1, constant_values=np.inf)
        total[y] += np.minimum(np.minimum(bords[:-2], bords[1:-1]), bords[2:])
    chemin = [int(np.argmin(total[-1]))]
    for y in range(len(total) - 2, -1, -1):
        x = chemin[-1]
        gauche = max(x - 1, 0)
        chemin.append(gauche + int(np.argmin(total[y][gauche:x + 2])))
    return np.array(chemin[::-1])


def masque(cout):
    """1 du côté du nouveau morceau, 0 de l'ancien, adouci sur quelques pixels."""
    return np.clip((np.arange(cout.shape[1])[None, :] - couture(cout)[:, None]) / 4.0 + 0.5, 0, 1)


def raccorde(image, part, graine=5):
    haut, large = image.shape[:2]
    marge = int(min(haut, large) * (1 - part) / 2)
    centre = image[marge:haut - marge, marge:large - marge]
    sources = [centre, centre[:, ::-1], centre[::-1], centre[::-1, ::-1]]
    cote, tuile = PAS + BANDE, PAS * CASES
    hasard = np.random.default_rng(graine)
    toile, plein = np.zeros((tuile, tuile, 3)), np.zeros((tuile, tuile), bool)
    for j in range(CASES):
        for i in range(CASES):
            lignes, colonnes = np.arange(cote) + j * PAS, np.arange(cote) + i * PAS
            case = np.ix_(lignes % tuile, colonnes % tuile)
            ancien, pris = toile[case], plein[case]
            meilleur, moindre = None, np.inf
            for _ in range(ESSAIS):
                source = sources[hasard.integers(4)]
                y, x = hasard.integers(centre.shape[0] - cote + 1), hasard.integers(centre.shape[1] - cote + 1)
                essai = source[y:y + cote, x:x + cote]
                ecart = ((essai[::4, ::4] - ancien[::4, ::4]) ** 2).sum(2)[pris[::4, ::4]].sum()
                if ecart < moindre:
                    meilleur, moindre = essai, ecart
            cout = ((meilleur - ancien) ** 2).sum(2)
            poids = np.ones((cote, cote))
            bandes = [
                (pris[cote // 2, 5], lambda m: m[:, :BANDE]),
                (pris[5, cote // 2], lambda m: m.T[:, :BANDE]),
                (pris[cote // 2, -5], lambda m: m[:, ::-1][:, :BANDE]),
                (pris[-5, cote // 2], lambda m: m[::-1].T[:, :BANDE]),
            ]
            for occupe, vue in bandes:
                if occupe:
                    cible = vue(poids)
                    np.minimum(cible, masque(vue(cout)), out=cible)
            poids = np.where(pris, poids, 1.0)[..., None]
            toile[case] = meilleur * poids + ancien * (1 - poids)
            plein[case] = True
    return toile


def main():
    entree, sortie = sys.argv[1:3]
    part = float(sys.argv[3]) if len(sys.argv) > 3 else 0.66
    image = np.asarray(Image.open(entree).convert("RGB"), dtype=float)
    Image.fromarray(raccorde(image, part).clip(0, 255).astype("uint8")).save(sortie, quality=88)


if __name__ == "__main__":
    main()
