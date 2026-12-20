#!/usr/bin/env python3
"""Relève les yeux des planches de marche neuves (5 colonnes × 4 rangées, pose à l'arrêt = colonne 0) et les
ajoute à data/deux_d/yeux.json. Une estimation à la main par figure (`GUIDE` : hauteur de l'œil sous le haut de la tête,
demi-écartement, en px de la case) est affinée là où le contraste du visage est le plus fort.
Usage : releve_yeux.py [--apercu dossier] figure ... ; sans figure : toutes celles de GUIDE."""
import json, sys, os
import numpy as np
from PIL import Image, ImageDraw
# (y sous le haut de la tête, demi-écartement) : relevé à l'œil sur la planche, en px de la case
GUIDE = {"essomba": (31, 12), "awa": (46, 12), "koffi": (44, 12), "yao": (46, 12), "assiatou": (58, 12), "bile": (50, 12), "cheffe_kossa": (48, 12), "enfant_kelenga": (50, 13), "femme_puits": (51, 12), "kadi": (37, 12), "lamine": (44, 12), "massamba": (44, 12), "nene": (41, 12), "owona": (42, 12), "pelerin": (44, 12), "tiemoko": (37, 12), "veilleuse": (39, 12), "ebongue": (47, 12), "ngono": (65, 10), "abena": (49, 13), "akwa": (67, 17), "ancien": (46, 13), "coumba": (54, 13), "ekwalla": (39, 11), "enfant_ekok": (50, 17),
 "etonde": (66, 14), "gardien_racines": (44, 11), "guerisseuse": (55, 13), "jeune_rebelle": (52, 14), "kassoum": (42, 11),
 "ma_ekobo": (50, 14), "mere_akwa": (52, 12), "mere_ekok": (55, 13), "nafi": (47, 12), "ndeye": (57, 13), "ndjock": (40, 13),
 "pa_eboa": (47, 12), "pecheur": (40, 13), "piroguier": (38, 12), "sahko": (42, 13), "sika": (55, 13), "villageois": (41, 12),
 "yande": (52, 14), "zoa": (37, 12),
 "tamo": (34, 9), "ayissi": (36, 9), "mvondo": (36, 9), "bilong": (32, 9), "veuve": (40, 9), "frere_tamo": (32, 10),
 "collecteur_clan": (32, 10), "ngambi": (32, 9), "capitaine_essomba": (30, 10),
 "fille_sage_femme": (47, 12), "issa": (50, 12)}
DX = {"ndeye": -9}   # l'arc dépasse : décalage du centre du visage
PROFIL = {"zoa": 6, "ekwalla": 3}
PROFIL_Y = {"essomba": 11, "fille_sage_femme": -10, "issa": -5}   # œil de profil plus haut sous le haut de la tête   # œil plus loin du bord du nez
args = [a for a in sys.argv[1:] if not a.startswith("--")]
prev = None
if "--apercu" in sys.argv:
    prev = sys.argv[sys.argv.index("--apercu") + 1]; args = [a for a in args if a != prev]
args = args or list(GUIDE)
path = "data/deux_d/yeux.json"
data = json.load(open(path))
def lum(a): return 0.2126 * a[..., 0] + 0.7152 * a[..., 1] + 0.0722 * a[..., 2]
def best_box(L, cell, x0, y0, rx, ry, rw, rh):
    best = None
    for dy in range(-ry, ry + 1):
        for dx in range(-rx, rx + 1):
            x, y = int(x0 + dx), int(y0 + dy)
            box = L[y - int(rh):y + int(rh) + 1, x - int(rw):x + int(rw) + 1]
            if box.size == 0 or cell[y, x, 3] < 0.9: continue
            sc = box.max() - box.min() - 0.4 * max(0.0, L[y, x] - 0.3)
            if best is None or sc > best[0]: best = (sc, x, y)
    return best or (0.0, int(x0), int(y0))
tiles = []
for who in args:
    im = Image.open(f"assets/deux_d/figures/{who}.webp").convert("RGBA")
    a = np.asarray(im).astype(float) / 255.0
    cw, ch = im.width // 5, im.height // 4
    dy0, sp = GUIDE[who]
    out = {}
    for row, name in enumerate(["bas", "gauche", "droite"]):
        cell = a[row * ch:(row + 1) * ch, 0:cw]
        op = cell[..., 3] > 0.9
        ys = np.where(op.any(axis=1))[0]; top = int(ys[0])
        L = lum(cell)
        rw, rh = 4.0, 3.0
        ey = top + dy0
        if name == "bas":
            xs = np.where(op[top:top + 22].any(axis=0))[0]; cx = (xs[0] + xs[-1]) / 2 + DX.get(who, 0)
            res = [best_box(L, cell, cx - sp, ey, 4, 5, rw, rh), best_box(L, cell, cx + sp, ey, 4, 5, rw, rh)]
        else:
            sgn = -1 if name == "gauche" else 1
            xs = np.where(op[top + 8:top + 60].any(axis=0))[0]
            edge = xs[0] if sgn < 0 else xs[-1]   # le nez / le front du côté regardé
            res = [best_box(L, cell, edge - sgn * (14 + PROFIL.get(who, 0)), ey + PROFIL_Y.get(who, 0), 6, 5, rw, rh)]
        out[name] = [[float(r[1]), float(r[2]), rw, rh] for r in res]
        if min(r[0] for r in res) <= 0.16: print("faible contraste", who, name, [round(r[0], 2) for r in res])
    data["yeux"][who] = out
    if prev:
        d = ImageDraw.Draw(im)
        for name, row in (("bas", 0), ("gauche", 1), ("droite", 2)):
            for x, y, w, h in out[name]:
                d.rectangle([x - w, row * ch + y - h, x + w, row * ch + y + h], outline=(255, 0, 0, 255))
        os.makedirs(prev, exist_ok=True)
        bg = Image.new("RGBA", im.size, "white"); bg.alpha_composite(im)
        cx0 = int(np.mean([o[0] for o in out["bas"]]))
        t = Image.new("RGB", (300, 360), "white")
        for r in range(3):
            c = bg.crop((cx0 - 50, r * ch + 20, cx0 + 50, r * ch + 140)).resize((100, 120)).convert("RGB")
            t.paste(c.resize((100, 120)), (r * 100, 0))
        tiles.append((who, bg, out, cx0, ch))
json.dump(data, open("/tmp/yeux_new.json", "w"), ensure_ascii=False)
if prev:
    S = 5; W = 210; H = 300
    sheet = Image.new("RGB", (S * W, ((len(tiles) + S - 1) // S) * H), "white")
    for k, (who, bg, out, cx0, ch) in enumerate(tiles):
        t = Image.new("RGB", (W, H), "white")
        for r in range(2):
            c = bg.crop((cx0 - 52, r * ch + 20, cx0 + 53, r * ch + 140)).resize((W, 120 * 2 - 90)).convert("RGB")
            t.paste(c, (0, r * 150))
        sheet.paste(t, ((k % S) * W, (k // S) * H))
    os.makedirs(prev, exist_ok=True); sheet.save(f"{prev}/feuille.jpg", quality=85)
