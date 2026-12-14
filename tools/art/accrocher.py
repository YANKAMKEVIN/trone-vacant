#!/usr/bin/env python3
"""Pose des points sur le sol atteignable d'une carte 2D : accrocher.py <lieu.json> x,y [x,y ...] -> le point libre le plus proche (corps de 20 px)."""
import json, sys
from collections import deque
from PIL import Image, ImageDraw, ImageFilter
d = json.load(open(sys.argv[1])); W, H = d["taille"]; S = 10
m = Image.new("L", (W, H), 0); dr = ImageDraw.Draw(m)
for w in d["murs"]: dr.polygon([tuple(p) for p in w], fill=255)
bl = m.filter(ImageFilter.MaxFilter(41)).load()
free = lambda x, y: 0 <= x < W and 0 <= y < H and bl[x, y] == 0
sx, sy = d["depart"]["position"]; st = None
for dx in range(-40, 41, S):
    for dy in range(-40, 41, S):
        c = ((sx + dx) // S * S, (sy + dy) // S * S)
        if free(*c): st = c; break
    if st: break
seen = {st}; q = deque([st])
while q:
    x, y = q.popleft()
    for n in ((x + S, y), (x - S, y), (x, y + S), (x, y - S)):
        if n not in seen and free(*n): seen.add(n); q.append(n)
for arg in sys.argv[2:]:
    x, y = map(float, arg.split(","))
    b = min(seen, key=lambda c: (c[0] - x) ** 2 + (c[1] - y) ** 2)
    print(arg, "->", list(b))
