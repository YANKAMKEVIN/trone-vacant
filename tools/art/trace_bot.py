#!/usr/bin/env python3
"""Trace un passage écrit du bot 2D (data/deux_d/bot/*.json, `lieux.<id>.points`) sans Godot.
Le bot marche en ligne droite entre deux points : on calcule donc un chemin sur la grille de la carte
(corps de 24 px), on le simplifie en segments dégagés et on l'écrit en mètres du récit.
Usage : trace_bot.py <lieu.json> <depart_x,y> <cible_x,y>[:attendre] ... (px de la carte)"""
import json, sys, heapq
from PIL import Image, ImageDraw, ImageFilter
d = json.load(open(sys.argv[1]))
W, H = d["taille"]; R = int(__import__("os").environ.get("R", 24)); S = 10
m = Image.new("L", (W, H), 0); dr = ImageDraw.Draw(m)
for w in d["murs"]: dr.polygon([tuple(p) for p in w], fill=255)
dr.rectangle([0, 0, W, 2], fill=255); dr.rectangle([0, H - 3, W, H], fill=255)
dr.rectangle([0, 0, 2, H], fill=255); dr.rectangle([W - 3, 0, W, H], fill=255)
bl = m.filter(ImageFilter.MaxFilter(2 * R + 1)).load()
free = lambda x, y: 0 <= x < W and 0 <= y < H and bl[int(x), int(y)] == 0
ox, oy = d["plan"]["origine"]; ex, ey = d["plan"]["echelle"]
def snap(p):
    x, y = int(p[0]) // S * S, int(p[1]) // S * S
    for r in range(0, 12):
        for dx in range(-r, r + 1):
            for dy in range(-r, r + 1):
                if free(x + dx * S, y + dy * S): return (x + dx * S, y + dy * S)
    raise SystemExit("pas de case libre près de %s" % (p,))
def astar(a, b):
    q = [(0, a)]; came = {a: None}; g = {a: 0}
    while q:
        _, c = heapq.heappop(q)
        if c == b: break
        for n in ((c[0] + S, c[1]), (c[0] - S, c[1]), (c[0], c[1] + S), (c[0], c[1] - S)):
            if free(*n) and n not in g:
                g[n] = g[c] + 1; came[n] = c
                heapq.heappush(q, (g[n] + (abs(n[0] - b[0]) + abs(n[1] - b[1])) / S, n))
    if b not in came: raise SystemExit("aucun chemin %s -> %s" % (a, b))
    out = []; c = b
    while c: out.append(c); c = came[c]
    return out[::-1]
def clear(a, b):
    n = max(1, int(max(abs(a[0] - b[0]), abs(a[1] - b[1])) / 4))
    return all(free(a[0] + (b[0] - a[0]) * i / n, a[1] + (b[1] - a[1]) * i / n) for i in range(n + 1))
def simplify(path):
    out = [path[0]]; i = 0
    while i < len(path) - 1:
        j = len(path) - 1
        while j > i + 1 and not clear(path[i], path[j]): j -= 1
        out.append(path[j]); i = j
    return out
cur = snap([float(v) for v in sys.argv[2].split(",")])
pts = []
for arg in sys.argv[3:]:
    wait = 0.0
    if ":" in arg: arg, w = arg.split(":"); wait = float(w)
    tgt = snap([float(v) for v in arg.split(",")])
    seg = simplify(astar(cur, tgt))
    for k, p in enumerate(seg[1:]):
        e = {"position": [round((p[0] - ox) / ex, 2), round((p[1] - oy) / ey, 2)]}
        if k == len(seg) - 2 and wait: e["attendre"] = wait
        pts.append(e)
    cur = tgt
print(json.dumps(pts))
