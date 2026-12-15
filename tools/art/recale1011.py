#!/usr/bin/env python3
"""Recale dans le sol franc (corps de 20 px + marge) ce que la carte pose trop près d'un mur : déclencheurs, acteurs,
postes, trouvailles, récolte. À lancer après tools/art/nouveau_lieu.py (qui réécrit la carte). Valeurs [D].
Usage : recale1011.py <lieu> ..."""
import json, sys
from PIL import Image, ImageDraw, ImageFilter
R, MARGE, S = 20, 12, 6
for lieu in sys.argv[1:]:
    path = f"data/deux_d/lieux/{lieu}.json"
    d = json.load(open(path))
    W, H = d["taille"]
    m = Image.new("L", (W, H), 0); dr = ImageDraw.Draw(m)
    for w in d["murs"]: dr.polygon([tuple(p) for p in w], fill=255)
    dr.rectangle([0, 0, W, 2], fill=255); dr.rectangle([0, H - 3, W, H], fill=255); dr.rectangle([0, 0, 2, H], fill=255); dr.rectangle([W - 3, 0, W, H], fill=255)
    bl = m.filter(ImageFilter.MaxFilter(2 * (R + MARGE) + 1)).load()
    free = lambda x, y: 0 <= x < W and 0 <= y < H and bl[int(x), int(y)] == 0
    def snap(p):
        if free(*p): return None
        for r in range(S, 400, S):
            best = None
            for dx in range(-r, r + 1, S):
                for dy in range(-r, r + 1, S):
                    if max(abs(dx), abs(dy)) != r: continue
                    q = (p[0] + dx, p[1] + dy)
                    if free(*q):
                        dist = dx * dx + dy * dy
                        if best is None or dist < best[0]: best = (dist, q)
            if best: return [best[1][0], best[1][1]]
        return None
    moved = []
    for sect in ("declencheurs", "acteurs", "trouvailles", "recolte"):
        for k, v in d.get(sect, {}).items():
            if sect == "declencheurs" and v["position"] == d["depart"]["position"]: continue
            q = snap(v["position"])
            if q: moved.append((sect, k, v["position"], q)); v["position"] = q
    for k, v in d.get("postes", {}).items():
        q = snap(v)
        if q: moved.append(("poste", k, v, q)); d["postes"][k] = q
    json.dump(d, open(path, "w"), ensure_ascii=False, indent=1)
    print(lieu, "recalés :", [(a, b, c, e) for a, b, c, e in moved])
