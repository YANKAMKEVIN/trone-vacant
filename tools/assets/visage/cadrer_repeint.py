#!/usr/bin/env python3
"""Recadre une vue repeinte sur la vue d'origine (lot A14, docs/tech/visage.md).

La génération illimitée du site Higgsfield ne reçoit la vue qu'au travers d'une capture d'écran :
la tête n'y a ni la taille ni la place de la vue rendue par `visage_hd.py --vues`, et l'image
repeinte revient dans un autre cadre. Ce script retrouve la tête sur fond uni dans les deux
images (écart au gris des coins), met la boîte de la tête repeinte à l'échelle de celle de la
vue, et la pose au même endroit sur le fond de la vue. `visage_hd.py --repeint` finit le recalage
au pixel (corrélation de phase).

Usage : cadrer_repeint.py VUE.png PEINT.png SORTIE.png
        cadrer_repeint.py --triptyque DOSSIER_VUES PEINT.png DOSSIER_SORTIE
Avec --triptyque, l'image repeinte porte les trois vues côte à côte (−40°, face, +40°, dans
l'ordre de `visage_hd.py --vues`) : chaque tiers est recadré sur sa vue, sous le même nom.
Après l'alignement des boîtes, `recaler_reperes.py` (repères du visage) ou, à défaut,
`recaler_traits.py` (contours) cale la tête sur les traits du visage.
"""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import recaler_reperes  # noqa: E402
from recaler_traits import recaler  # noqa: E402

# Écart au fond (0-255, somme des trois canaux) au-delà duquel un pixel est la tête [D].
ECART_FOND = 36.0
# Part des lignes ou colonnes de tête en deçà de laquelle on les ignore (bruit, filigrane) [D].
BRUIT = 0.004
# Élargissement brusque d'une ligne (en part de la plus large au-dessus) : les épaules [D].
EPAULES = 1.25


def fond(pixels: np.ndarray) -> np.ndarray:
    """Couleur du fond : médiane des deux coins du haut (carrés de 4 % du côté) ; le bas d'une
    repeinture porte souvent des épaules ou un dégradé."""
    h, w = pixels.shape[:2]
    k = max(2, int(0.04 * min(h, w)))
    coins = [pixels[:k, :k], pixels[:k, -k:]]
    return np.median(np.concatenate([c.reshape(-1, 3) for c in coins]), axis=0)


def boite(pixels: np.ndarray) -> tuple[int, int, int, int]:
    """Boîte (x0, y0, x1, y1) des pixels qui s'écartent du fond."""
    tete = np.abs(pixels - fond(pixels)).sum(axis=-1) > ECART_FOND
    lignes = np.where(tete.mean(axis=1) > BRUIT)[0]
    colonnes = np.where(tete.mean(axis=0) > BRUIT)[0]
    if len(lignes) == 0 or len(colonnes) == 0:
        raise ValueError("aucune tête trouvée sur le fond")
    return int(colonnes[0]), int(lignes[0]), int(colonnes[-1]) + 1, int(lignes[-1]) + 1


def _plage_reliee(ligne: np.ndarray, suivi: tuple[int, int] | None) -> tuple[int, int] | None:
    """Plage de la ligne reliée à celle de la ligne du dessus (la plus longue au départ) : un fond
    assombri sur les bords ou un corps flou plus bas ne s'ajoutent pas à la tête."""
    bords = np.diff(np.concatenate([[0], ligne.astype(np.int8), [0]]))
    plages = list(zip(np.where(bords == 1)[0], np.where(bords == -1)[0]))
    if not plages:
        return None
    if suivi is None:
        a, b = max(plages, key=lambda r: r[1] - r[0])
        return int(a), int(b)
    reliees = [r for r in plages if r[0] < suivi[1] and r[1] > suivi[0]]
    if not reliees:
        return None
    return int(min(r[0] for r in reliees)), int(max(r[1] for r in reliees))


def boite_tete(pixels: np.ndarray, rapport: float) -> tuple[int, int, int, int]:
    """Boîte de la tête seule quand la repeinture a ajouté des épaules : on descend depuis le
    haut du crâne et l'on s'arrête à la ligne qui s'élargit d'un coup (ÉPAULES) ; la hauteur
    suit le rapport hauteur/largeur de la tête de la vue."""
    tete = np.abs(pixels - fond(pixels)).sum(axis=-1) > ECART_FOND
    lignes = np.where(tete.mean(axis=1) > BRUIT)[0]
    if len(lignes) == 0:
        raise ValueError("aucune tête trouvée sur le fond")
    haut = int(lignes[0])
    x0, x1, large = tete.shape[1], 0, 0
    suivi: tuple[int, int] | None = None
    for y in range(haut, tete.shape[0]):
        run = _plage_reliee(tete[y], suivi)
        if run is None:
            if suivi is not None:
                break  # la tête est finie : ce qui suit plus bas n'y est pas relié
            continue
        suivi = run
        w = run[1] - run[0]
        if large and y - haut > 0.8 * large and w > EPAULES * large:
            break
        if w > large:
            x0, x1, large = run[0], run[1], w
    return x0, haut, x1, min(tete.shape[0], haut + int(round(rapport * (x1 - x0))))


def cadrer(vue: Image.Image, peint: Image.Image, traits: bool = True) -> Image.Image:
    """Tête repeinte posée dans le cadre de la vue : boîtes alignées, puis (traits) recalage
    sur les repères du visage (`recaler_reperes.py`, MediaPipe), ou à défaut sur les contours
    (`recaler_traits.py`)."""
    v = np.asarray(vue.convert("RGB"), dtype=np.float64)
    p = np.asarray(peint.convert("RGB"), dtype=np.float64)
    vx0, vy0, vx1, vy1 = boite(v)
    px0, py0, px1, _ = boite_tete(p, (vy1 - vy0) / (vx1 - vx0))
    # La boîte fixe l'échelle ; on garde tout le bas de la repeinture (menton, cou) sous la boîte :
    # une tête plus large que haute (nattes vues de profil) coupait sinon le visage à la bouche.
    echelle = (vx1 - vx0) / (px1 - px0)
    bas = p.shape[0]
    taille = (vx1 - vx0, max(1, int(round((bas - py0) * echelle))))
    morceau = p[py0:bas, px0:px1].copy()
    morceau[np.abs(morceau - fond(p)).sum(axis=-1) <= ECART_FOND] = fond(v)  # fond de la vue
    tete = Image.fromarray(morceau.astype(np.uint8)).resize(taille, Image.LANCZOS)
    sortie = Image.new("RGB", vue.size, tuple(int(c) for c in fond(v)))
    sortie.paste(tete, (vx0, vy0))
    if not traits:
        return sortie
    couleur = tuple(int(c) for c in fond(v))
    par_reperes = recaler_reperes.recaler(vue.convert("RGB"), sortie, couleur)
    if par_reperes is not None:
        detail = dict(par_reperes[1])
        transfo = detail.pop("transfo", None)
        print(detail)
        if transfo is None:
            return combler(vue, par_reperes[0])
        # Les deux étapes en une seule transformation, appliquée à la repeinture entière : le cadre
        # de la vue ne rogne plus le bas d'une tête que les repères rétrécissent ensuite (Tchami).
        s, r, t = transfo
        t_total = s * r @ np.array([vx0, vy0], dtype=np.float64) + t
        source = Image.fromarray(morceau.astype(np.uint8))
        porte = recaler_reperes.appliquer(source, s * echelle, r, t_total, couleur, vue.size)
        return combler(vue, porte)
    masque = np.abs(v - fond(v)).sum(axis=-1) > ECART_FOND
    recale, detail = recaler(vue.convert("RGB"), sortie, masque, tuple(int(c) for c in fond(v)))
    print(detail)
    return combler(vue, recale)


def combler(vue: Image.Image, peint: Image.Image) -> Image.Image:
    """Là où la tête de la vue dépasse la tête repeinte recalée (bas du cou, bord d'une natte),
    le rendu d'origine reste : le fond gris n'est pas recollé sur la tête, où il virait au verdâtre."""
    v = np.asarray(vue.convert("RGB"), dtype=np.float64)
    p = np.asarray(peint.convert("RGB"), dtype=np.float64)
    couleur = fond(v)
    trou = (np.abs(v - couleur).sum(axis=-1) > ECART_FOND) & (np.abs(p - couleur).sum(axis=-1) <= ECART_FOND)
    p[trou] = v[trou]
    return Image.fromarray(p.astype(np.uint8))


VUES_TRIPTYQUE = ("vue_-40.png", "vue_+0.png", "vue_+40.png")


def couper_triptyque(peint: Image.Image) -> list[Image.Image]:
    """Les trois tiers d'une image repeinte, de gauche à droite."""
    w, h = peint.size
    return [peint.crop((i * w // 3, 0, (i + 1) * w // 3, h)) for i in range(3)]


def main() -> int:
    if len(sys.argv) == 5 and sys.argv[1] == "--triptyque":
        vues, peint, sortie = Path(sys.argv[2]), Path(sys.argv[3]), Path(sys.argv[4])
        sortie.mkdir(parents=True, exist_ok=True)
        for nom, tiers in zip(VUES_TRIPTYQUE, couper_triptyque(Image.open(peint))):
            cadrer(Image.open(vues / nom), tiers).save(sortie / nom)
            print(sortie / nom)
        return 0
    if len(sys.argv) != 4:
        print(__doc__)
        return 2
    vue, peint, sortie = (Path(a) for a in sys.argv[1:])
    cadrer(Image.open(vue), Image.open(peint)).save(sortie)
    print(sortie)
    return 0


if __name__ == "__main__":
    sys.exit(main())
