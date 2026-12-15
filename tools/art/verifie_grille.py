#!/usr/bin/env python3
"""Miroir de WalkGrid (cases de 24 px, corps de 20 px à cinq points) : liste ce que le bot ne peut pas rejoindre depuis le départ.
Usage : verifie_grille.py <lieu> ..."""
import json, sys
from collections import deque
from PIL import Image, ImageDraw
C = 24; R = 20
for lieu in sys.argv[1:]:
    d = json.load(open(f"data/deux_d/lieux/{lieu}.json")); W, H = d["taille"]
    m = Image.new("L", (W, H), 0); dr = ImageDraw.Draw(m)
    for w in d["murs"]: dr.polygon([tuple(p) for p in w], fill=255)
    px = m.load()
    blocked = lambda x, y: not (0 <= x < W and 0 <= y < H) or px[int(x), int(y)] > 0
    nx, ny = (W + C - 1) // C, (H + C - 1) // C
    free = {}
    for i in range(nx):
        for j in range(ny):
            cx, cy = i * C + C / 2, j * C + C / 2
            free[(i, j)] = not any(blocked(cx + a, cy + b) for a, b in ((0, 0), (R, 0), (-R, 0), (0, R), (0, -R)))
    def near(p):
        i0, j0 = min(max(int(p[0] / C), 0), nx - 1), min(max(int(p[1] / C), 0), ny - 1)
        for ring in range(12):
            best = None
            for dx in range(-ring, ring + 1):
                for dy in range(-ring, ring + 1):
                    if max(abs(dx), abs(dy)) != ring: continue
                    c = (i0 + dx, j0 + dy)
                    if free.get(c):
                        dist = (c[0] * C + C / 2 - p[0]) ** 2 + (c[1] * C + C / 2 - p[1]) ** 2
                        if best is None or dist < best[0]: best = (dist, c)
            if best: return best[1]
    start = near(d["depart"]["position"])
    seen = {start}; q = deque([start])
    while q:
        i, j = q.popleft()
        for di, dj in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (1, -1), (-1, 1), (-1, -1)):
            n = (i + di, j + dj)
            if not free.get(n) or n in seen: continue
            if di and dj and not (free.get((i + di, j)) and free.get((i, j + dj))): continue
            seen.add(n); q.append(n)
    pts = {}
    for sect in ("declencheurs", "acteurs", "recolte", "trouvailles"):
        for k, v in d.get(sect, {}).items():
            if "position" in v: pts[sect[:4] + ":" + k] = v["position"]
    for k, v in d.get("postes", {}).items(): pts["poste:" + k] = v
    bad = [k for k, p in pts.items() if near(p) not in seen]
    print(lieu, "OK" if not bad else "INJOIGNABLES " + str(bad))
