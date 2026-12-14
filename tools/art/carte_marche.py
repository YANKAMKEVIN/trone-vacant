#!/usr/bin/env python3
"""Zone de marche d'une carte peinte 2D -> `murs` (rectangles) + aperçu.

Usage : carte_marche.py <fond.png|webp> <marche.json> [--grille] [--sortie murs.json] [--apercu apercu.jpg]
marche.json : {"facteur": 1 (coordonnées lues sur l'aperçu quadrillé = 2), "cellule": 24, "points": {nom: [x,y]}, "marche": [[[x,y],...], ...], "obstacles": [[[x,y],...], ...]}
Tout ce qui n'est pas dans une zone de marche (ou est dans un obstacle) devient mur ; les murs sont
rendus en rectangles fusionnés (robustes pour le moteur, pas de polygone creux).
--grille : écrit seulement l'image quadrillée pour lire les coordonnées en px de la peinture.
"""
import json, sys, argparse
from PIL import Image, ImageDraw

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("fond"); ap.add_argument("spec", nargs="?")
    ap.add_argument("--grille", action="store_true")
    ap.add_argument("--sortie"); ap.add_argument("--apercu")
    a = ap.parse_args()
    img = Image.open(a.fond).convert("RGB")
    W, H = img.size
    if a.grille:
        d = ImageDraw.Draw(img)
        for x in range(0, W, 100):
            d.line([(x, 0), (x, H)], fill=(255, 255, 0) if x % 500 == 0 else (255, 255, 255), width=1)
            if x % 200 == 0: d.text((x + 3, 3), str(x), fill=(255, 0, 0))
        for y in range(0, H, 100):
            d.line([(0, y), (W, y)], fill=(255, 255, 0) if y % 500 == 0 else (255, 255, 255), width=1)
            if y % 200 == 0: d.text((3, y + 3), str(y), fill=(255, 0, 0))
        img.resize((W // 2 * 1, H // 2 * 1)).save(a.sortie or "grille.jpg", quality=88)
        return
    spec = json.load(open(a.spec))
    cell = int(spec.get("cellule", 24))
    f = float(spec.get("facteur", 1))
    for key in ("marche", "obstacles"):
        spec[key] = [[[x * f, y * f] for x, y in poly] for poly in spec.get(key, [])]
    spec["points"] = {k: [v[0] * f, v[1] * f] for k, v in spec.get("points", {}).items()}
    mask = Image.new("L", (W, H), 0)
    md = ImageDraw.Draw(mask)
    for poly in spec["marche"]:
        md.polygon([tuple(p) for p in poly], fill=255)
    for poly in spec.get("obstacles", []):
        md.polygon([tuple(p) for p in poly], fill=0)
    cols, rows = (W + cell - 1) // cell, (H + cell - 1) // cell
    blocked = [[False] * cols for _ in range(rows)]
    px = mask.load()
    for r in range(rows):
        for c in range(cols):
            # une case est libre si son centre et ses quatre coins sont dans la zone de marche
            x0, y0 = c * cell, r * cell
            pts = [(x0 + cell // 2, y0 + cell // 2), (x0 + 2, y0 + 2), (min(W - 1, x0 + cell - 3), y0 + 2),
                   (x0 + 2, min(H - 1, y0 + cell - 3)), (min(W - 1, x0 + cell - 3), min(H - 1, y0 + cell - 3))]
            blocked[r][c] = any(px[min(W - 1, x), min(H - 1, y)] == 0 for x, y in pts)
    # fusion : runs horizontaux puis empilage vertical des runs identiques
    runs = []
    for r in range(rows):
        c = 0
        while c < cols:
            if blocked[r][c]:
                s = c
                while c < cols and blocked[r][c]: c += 1
                runs.append((r, s, c))
            else:
                c += 1
    rects = []
    open_ = {}
    byrow = {}
    for r, s, e in runs: byrow.setdefault(r, []).append((s, e))
    for r in range(rows):
        cur = set(byrow.get(r, []))
        for key in list(open_):
            if key not in cur:
                r0 = open_.pop(key); rects.append((key[0], r0, key[1], r))
        for key in cur:
            open_.setdefault(key, r)
    for key, r0 in open_.items(): rects.append((key[0], r0, key[1], rows))
    murs = []
    for s, r0, e, r1 in rects:
        x0, x1 = s * cell, min(W, e * cell); y0, y1 = r0 * cell, min(H, r1 * cell)
        murs.append([[x0, y0], [x1, y0], [x1, y1], [x0, y1]])
    if a.sortie: json.dump(murs, open(a.sortie, "w"))
    print(len(murs), "murs")
    if a.apercu:
        ov = img.copy(); od = ImageDraw.Draw(ov, "RGBA")
        for m in murs: od.polygon([tuple(p) for p in m], fill=(255, 0, 0, 90))
        for k, v in spec.get("points", {}).items():
            od.ellipse([v[0] - 14, v[1] - 14, v[0] + 14, v[1] + 14], outline=(0, 255, 255, 255), width=4)
            od.text((v[0] + 16, v[1] - 8), k, fill=(255, 255, 255, 255))
        ov.resize((W // 2, H // 2)).save(a.apercu, quality=88)
if __name__ == "__main__": main()
