#!/usr/bin/env python3
"""Murs d'une carte 2D à partir de ce qui est praticable.

Usage : python3 tools/art/carte_murs.py <lieu> [--ecrire] [--apercu chemin.png]

Lit tools/art/cartes/<lieu>.json :
  {"praticable": [[[x,y],...], ...],   zones où l'on marche (union), en px de la peinture
   "ellipses":   [[cx,cy,rx,ry], ...], "chemins": [{"points": [[x,y],...], "largeur": 120}, ...]   (idem)
   "obstacles":  [[[x,y],...], ...],   pieds de ce qui est solide dans ces zones (maison, stèle, rocher)
   "tolerance": 3}                     simplification des contours (px)
Calcule le solide = tout le reste, en polygones (un anneau extérieur ouvert, comme les cartes
du chapitre 1, plus un polygone par îlot), et l'écrit dans `murs` de data/deux_d/lieux/<lieu>.json.
`--apercu` : peinture + murs en rouge, pour relire à l'œil avant de fusionner.
"""
import json, sys, os
import numpy as np
import cv2
from shapely.geometry import Polygon, box
from shapely.ops import unary_union
from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def charger(lieu):
    with open(os.path.join(RACINE, "tools/art/cartes", lieu + ".json"), encoding="utf-8") as f:
        spec = json.load(f)
    with open(os.path.join(RACINE, "data/deux_d/lieux", lieu + ".json"), encoding="utf-8") as f:
        carte = json.load(f)
    return spec, carte


def masque_libre(spec, taille):
    w, h = taille
    libre = np.zeros((h, w), np.uint8)
    for poly in spec["praticable"]:
        cv2.fillPoly(libre, [np.array(poly, np.int32)], 255)
    for ell in spec.get("ellipses", []):
        cx, cy, rx, ry = ell
        cv2.ellipse(libre, (int(cx), int(cy)), (int(rx), int(ry)), 0, 0, 360, 255, -1)
    for chemin in spec.get("chemins", []):
        pts = np.array(chemin["points"], np.int32)
        r = int(chemin.get("largeur", 120) / 2)
        cv2.polylines(libre, [pts], False, 255, r * 2)
        for x, y in pts:
            cv2.circle(libre, (int(x), int(y)), r, 255, -1)
    for poly in spec.get("obstacles", []):
        cv2.fillPoly(libre, [np.array(poly, np.int32)], 0)
    return libre


def masque_solide(spec, taille):
    return 255 - masque_libre(spec, taille)


def _praticable(spec, taille):
    """Le praticable en géométrie (polygones à trous = obstacles), contours simplifiés."""
    libre = masque_libre(spec, taille)
    contours, hier = cv2.findContours(libre, cv2.RETR_CCOMP, cv2.CHAIN_APPROX_SIMPLE)
    tol = spec.get("tolerance", 3)
    coques = {}
    for i, c in enumerate(contours):
        if hier[0][i][3] == -1 and cv2.contourArea(c) > 0:
            coques[i] = [c[:, 0, :], []]
    for i, c in enumerate(contours):
        parent = hier[0][i][3]
        if parent != -1 and parent in coques and cv2.contourArea(c) > 0:
            coques[parent][1].append(c[:, 0, :])
    polys = []
    for outer, holes in coques.values():
        if len(outer) < 3:
            continue
        pg = Polygon(outer, [h for h in holes if len(h) >= 3])
        if not pg.is_valid:
            pg = pg.buffer(0)
        polys.append(pg.simplify(tol))
    return unary_union(polys)


def _sans_trous(solide, largeur=2.0):
    """Découpe le solide en polygones sans trou : chaque îlot praticable est relié au bord
    de la carte par une fente de 2 px (plus étroite que le corps : on n'y passe pas)."""
    for _ in range(200):
        pieces = [solide] if solide.geom_type == "Polygon" else list(solide.geoms)
        trou = next(((pg, r) for pg in pieces for r in pg.interiors), None)
        if trou is None:
            return pieces
        _, ring = trou
        pts = list(ring.coords)
        x, y = min(pts, key=lambda p: p[1])
        fente = box(x - largeur / 2, -10, x + largeur / 2, y + 0.5)
        solide = solide.difference(fente)
    raise RuntimeError("trous non résolus")


def murs(spec, taille):
    w, h = taille
    libre = _praticable(spec, taille)
    solide = box(0, 0, w, h).difference(libre)
    sortie = []
    for pg in _sans_trous(solide):
        if pg.area < spec.get("aire_min", 400):
            continue
        pts = list(pg.exterior.coords)[:-1]
        sortie.append([[int(round(x)), int(round(y))] for x, y in pts])
    return sortie


def main():
    lieu = sys.argv[1]
    spec, carte = charger(lieu)
    taille = tuple(carte["taille"])
    m = murs(spec, taille)
    print(lieu, len(m), "polygones,", sum(len(p) for p in m), "points")
    if "--apercu" in sys.argv:
        chemin = sys.argv[sys.argv.index("--apercu") + 1]
        fond = carte["couches"][0]["image"].replace("res://", RACINE + "/")
        im = np.array(Image.open(fond).convert("RGB").resize(taille))
        sol = masque_solide(spec, taille)
        rouge = im.copy()
        rouge[sol > 0] = (0.45 * rouge[sol > 0] + 0.55 * np.array([255, 0, 0])).astype(np.uint8)
        sortie = Image.fromarray(rouge)
        sortie.save(chemin)
    if "--ecrire" in sys.argv:
        carte["murs"] = m
        p = os.path.join(RACINE, "data/deux_d/lieux", lieu + ".json")
        with open(p, "w", encoding="utf-8") as f:
            json.dump(carte, f, ensure_ascii=False, indent=1)
            f.write("\n")
        print("écrit", p)


if __name__ == "__main__":
    main()
