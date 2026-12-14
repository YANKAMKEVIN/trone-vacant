#!/usr/bin/env python3
"""Vérifie sans Godot qu'une carte 2D laisse Kamé (corps de 20 px) atteindre ses déclencheurs, postes et acteurs.
Usage : verifie_acces.py data/deux_d/lieux/<lieu>.json   (miroir de tests/unit/deux_d/test_acces_2d.gd)"""
import json, sys
from collections import deque
from PIL import Image, ImageDraw, ImageFilter
d = json.load(open(sys.argv[1]))
W, H = d["taille"]; R = 20; S = 10
m = Image.new("L", (W, H), 0); dr = ImageDraw.Draw(m)
for w in d["murs"]: dr.polygon([tuple(p) for p in w], fill=255)
dr.rectangle([0, 0, W, 2], fill=255); dr.rectangle([0, H - 3, W, H], fill=255)
dr.rectangle([0, 0, 2, H], fill=255); dr.rectangle([W - 3, 0, W, H], fill=255)
bl = m.filter(ImageFilter.MaxFilter(2 * R + 1)).load()
free = lambda x, y: 0 <= x < W and 0 <= y < H and bl[x, y] == 0
sx, sy = d["depart"]["position"]
start = None
for dx in range(-30, 31, S):
    for dy in range(-30, 31, S):
        if free((sx + dx) // S * S, (sy + dy) // S * S): start = ((sx + dx) // S * S, (sy + dy) // S * S); break
    if start: break
seen = {start}; q = deque([start])
while q:
    x, y = q.popleft()
    for nx, ny in ((x + S, y), (x - S, y), (x, y + S), (x, y - S)):
        if (nx, ny) not in seen and free(nx, ny): seen.add((nx, ny)); q.append((nx, ny))
bad = 0
pts = {}
for sect in ("declencheurs", "acteurs"):
    for k, v in d.get(sect, {}).items():
        if "position" in v: pts[sect[:3] + ":" + k] = v["position"]
for k, v in d.get("postes", {}).items(): pts["poste:" + k] = v
for k, (x, y) in pts.items():
    ok = any((int(x) // S * S + dx, int(y) // S * S + dy) in seen for dx in range(-30, 31, S) for dy in range(-30, 31, S))
    if not ok: bad += 1; print("INATTEIGNABLE", k, (x, y))
for k, v in d.get("arrivees", {}).items():
    if not free(*v): print("arrivée dans un mur", k, v); bad += 1
print(d["id"], "OK" if not bad else "%d problèmes" % bad, "- cases libres atteintes :", len(seen))
sys.exit(1 if bad else 0)
