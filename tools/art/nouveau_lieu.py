#!/usr/bin/env python3
"""Fabrique la carte 2D d'un lieu peint (chapitres 8 et 9) à partir de sa peinture brute.

Usage : nouveau_lieu.py <lieu> [--apercu apercu.jpg]
Lit tools/art/lieux89/<lieu>.json (réglages ; tout est facultatif) et la peinture
brut/ch89 (hors dépôt, à poser à la racine du dépôt)/<lieu>.png, puis écrit :
  - assets/deux_d/lieux/<lieu>/fond.webp (2048 px au plus, ≤ 400 Ko) ;
  - data/deux_d/lieux/<lieu>.json : murs (zone de marche reconnue à la couleur du sol, plus
    `ajouts` / `retraits` à la main), plan, départ, arrivées, déclencheurs, acteurs, postes,
    trouvailles et récoltes du lieu du récit, tous ramenés sur le sol marchable le plus proche.
Réglages (spec) : tint {h:[min,max] degrés, s:min, v:[min,max]}, ouvre (rayon d'ouverture px),
aire (surface minimale d'une zone), ajouts / retraits (polygones en px du fond), echelle [x,y],
zoom, eclairage, ferme (rayon de fermeture), sol_min (marge au mur en px, 26 par défaut).
Le dessin du plan : echelle.x ≈ 43 px/m et zoom 2 [D] (Kamé ≈ 150 px à l'écran), echelle.y = 0,62 × x ;
l'origine est le centre de la peinture."""
import json, os, sys, glob
import numpy as np
import cv2
from PIL import Image
from scipy import ndimage as ndi

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
CELL = 24
LOT = os.environ.get("LOT", "89")  # 89 = chapitres 8-9 ; 1011 = chapitres 10-11


def load(p):
    return json.load(open(os.path.join(ROOT, p)))


def fond_size(src):
    w, h = src
    if w >= h:  # 4:3
        return 2048, round(2048 * h / w)
    return 1143, 2048


def build_mask(img, spec):
    k = float(spec.get("k", 1.0))
    sc = lambda polys: [[[x * k, y * k] for x, y in poly] for poly in polys]
    spec = dict(spec, ajouts=sc(spec.get("ajouts", [])), retraits=sc(spec.get("retraits", [])))
    if spec.get("manuel"):
        m = np.zeros((img.height, img.width), np.uint8)
        for poly in spec.get("ajouts", []):
            cv2.fillPoly(m, [np.array(poly, np.int32)], 1)
        for poly in spec.get("retraits", []):
            cv2.fillPoly(m, [np.array(poly, np.int32)], 0)
        return m.astype(bool)
    t = spec.get("tint", {})
    hsv = np.array(img.convert("HSV")).astype(float)
    hh = hsv[..., 0] * 360 / 255; ss = hsv[..., 1] / 255; vv = hsv[..., 2] / 255
    h0, h1 = t.get("h", [8, 45]); v0, v1 = t.get("v", [0.28, 1.0])
    m = (hh >= h0) & (hh <= h1) & (ss >= t.get("s", 0.28)) & (vv >= v0) & (vv <= v1)
    m = m.astype(np.uint8)
    r = int(spec.get("ouvre", 9))
    if r > 0:
        k = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * r + 1, 2 * r + 1))
        m = cv2.morphologyEx(m, cv2.MORPH_OPEN, k)
    r = int(spec.get("ferme", 6))
    if r > 0:
        k = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * r + 1, 2 * r + 1))
        m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, k)
    for poly in spec.get("ajouts", []):
        cv2.fillPoly(m, [np.array(poly, np.int32)], 1)
    for poly in spec.get("retraits", []):
        cv2.fillPoly(m, [np.array(poly, np.int32)], 0)
    lab, n = ndi.label(m)
    if n:
        sizes = ndi.sum(m, lab, range(1, n + 1))
        keep = [i + 1 for i, s in enumerate(sizes) if s >= spec.get("aire", 6000)]
        m = np.isin(lab, keep).astype(np.uint8)
    # trous (objets posés sur le sol) comblés quand ils sont petits
    inv = 1 - m
    lab, n = ndi.label(inv)
    if n:
        sizes = ndi.sum(inv, lab, range(1, n + 1))
        small = [i + 1 for i, s in enumerate(sizes) if s < spec.get("trou", 2500)]
        m[np.isin(lab, small)] = 1
    return m.astype(bool)


def murs_from_mask(m):
    H, W = m.shape
    cols, rows = (W + CELL - 1) // CELL, (H + CELL - 1) // CELL
    blocked = [[False] * cols for _ in range(rows)]
    for r in range(rows):
        for c in range(cols):
            x0, y0 = c * CELL, r * CELL
            pts = [(x0 + CELL // 2, y0 + CELL // 2), (x0 + 2, y0 + 2), (min(W - 1, x0 + CELL - 3), y0 + 2),
                   (x0 + 2, min(H - 1, y0 + CELL - 3)), (min(W - 1, x0 + CELL - 3), min(H - 1, y0 + CELL - 3))]
            blocked[r][c] = any(not m[min(H - 1, y), min(W - 1, x)] for x, y in pts)
    byrow = {}
    for r in range(rows):
        c = 0
        while c < cols:
            if blocked[r][c]:
                s = c
                while c < cols and blocked[r][c]:
                    c += 1
                byrow.setdefault(r, []).append((s, c))
            else:
                c += 1
    rects, open_ = [], {}
    for r in range(rows):
        cur = set(byrow.get(r, []))
        for key in list(open_):
            if key not in cur:
                r0 = open_.pop(key); rects.append((key[0], r0, key[1], r))
        for key in cur:
            open_.setdefault(key, r)
    for key, r0 in open_.items():
        rects.append((key[0], r0, key[1], rows))
    murs = []
    for s, r0, e, r1 in rects:
        x0, x1 = s * CELL, min(W, e * CELL); y0, y1 = r0 * CELL, min(H, r1 * CELL)
        murs.append([[x0, y0], [x1, y0], [x1, y1], [x0, y1]])
    return murs


def walls_mask(murs, W, H):
    out = np.zeros((H, W), np.uint8)
    for w in murs:
        cv2.fillPoly(out, [np.array(w, np.int32)], 1)
    return out.astype(bool)


def grille(lieu):
    from PIL import ImageDraw
    src = Image.open(os.path.join(ROOT, f"brut/ch{LOT}/{lieu}.png")).convert("RGB")
    W, H = fond_size(src.size)
    img = src.resize((W, H), Image.LANCZOS)
    d = ImageDraw.Draw(img)
    for x in range(0, W, 100):
        d.line([(x, 0), (x, H)], fill=(255, 255, 0) if x % 500 == 0 else (255, 255, 255), width=1)
        if x % 200 == 0: d.text((x + 3, 3), str(x), fill=(255, 0, 0))
    for y in range(0, H, 100):
        d.line([(0, y), (W, y)], fill=(255, 255, 0) if y % 500 == 0 else (255, 255, 255), width=1)
        if y % 200 == 0: d.text((3, y + 3), str(y), fill=(255, 0, 0))
    img.resize((W * 3 // 5, H * 3 // 5)).save(f"/tmp/w/g_{lieu}.jpg", quality=85)


def main():
    lieu = sys.argv[1]
    if "--grille" in sys.argv:
        return grille(lieu)
    apercu = sys.argv[sys.argv.index("--apercu") + 1] if "--apercu" in sys.argv else None
    sp_path = os.path.join(ROOT, f"tools/art/lieux{LOT}", lieu + ".json")
    spec = json.load(open(sp_path)) if os.path.exists(sp_path) else {}
    story = load(f"data/lieux/{lieu}.json")
    trig = load(f"data/recit/declencheurs/{lieu}.json")
    src = Image.open(os.path.join(ROOT, spec.get("source", f"brut/ch{LOT}/{lieu}.png"))).convert("RGB")
    W, H = fond_size(src.size)
    img = src.resize((W, H), Image.LANCZOS)
    out_dir = os.path.join(ROOT, "assets/deux_d/lieux", lieu)
    os.makedirs(out_dir, exist_ok=True)
    for q in (84, 78, 72, 66, 60, 54, 48, 42, 36):
        img.save(os.path.join(out_dir, "fond.webp"), quality=q, method=6)
        if os.path.getsize(os.path.join(out_dir, "fond.webp")) <= 395_000:
            break
    mask = build_mask(img, spec)
    # murs : tout ce qui n'est pas marchable
    murs = murs_from_mask(mask)
    free = ~walls_mask(murs, W, H)
    free[:3, :] = False; free[-3:, :] = False; free[:, :3] = False; free[:, -3:] = False
    margin = int(spec.get("sol_min", 26))
    dist = ndi.distance_transform_edt(free)
    ok = dist >= margin
    if not ok.any():
        ok = dist >= 12
    idx = ndi.distance_transform_edt(~ok, return_indices=True)[1]
    ex = spec.get("echelle", [43, 27])
    ox, oy = spec.get("origine", [W / 2, H / 2])
    zoom = spec.get("zoom", 2.0)

    def to_px(m):
        return [ox + m[0] * ex[0], oy + m[1] * ex[1]]

    def snap(p):
        x = int(min(max(p[0], 0), W - 1)); y = int(min(max(p[1], 0), H - 1))
        if ok[y, x]:
            return [x, y]
        return [int(idx[1][y, x]), int(idx[0][y, x])]

    def mapped(m):
        return snap(to_px(m))

    spawn_m = story.get("spawn", {}).get("position", [0, 0, 0])
    depart = mapped([spawn_m[0], spawn_m[2]])
    doors = [t for t in trig["declencheurs"] if t.get("verbe") == "OUVRIR"]
    reach = 2.0  # sécurité : 1,6 m (portée) + rayon, voir test_arrivals_are_free_and_away_from_doors
    # arrivées : depuis chaque lieu qui voyage ici (scènes du récit)
    arrivees = {}
    for f in glob.glob(os.path.join(ROOT, "data/recit/scenes/*.json")):
        try:
            sc = json.load(open(f))
        except Exception:
            continue
        for et in sc.get("etapes", []):
            if et.get("lieu") == lieu and sc.get("lieu") and sc.get("lieu") != lieu and "position" in et:
                arrivees[sc["lieu"]] = et["position"]
    dpx = [snap(to_px(d["position"])) for d in doors]
    arr_out = {}
    for frm, pos in sorted(arrivees.items()):
        target = to_px(pos)
        # point libre le plus proche de la cible, loin de toute porte
        best = None
        ys, xs = np.nonzero(ok[::6, ::6])
        cand = np.stack([xs * 6, ys * 6], 1)
        far = np.ones(len(cand), bool)
        for d in dpx:
            far &= np.hypot(cand[:, 0] - d[0], cand[:, 1] - d[1]) > 2.0 * ex[1] + 60
        pool = cand[far] if far.any() else cand
        i = np.argmin(np.hypot(pool[:, 0] - target[0], pool[:, 1] - target[1]))
        arr_out[frm] = [int(pool[i][0]), int(pool[i][1])]
    # départ : loin des portes aussi
    out = {
        "_doc": f"{story.get('nom', lieu)} en 2D, d'après la peinture assets/deux_d/lieux/{lieu}/fond.webp (Codex, 0 crédit). "
                f"Carte {W} × {H} px ; murs reconnus à la couleur du sol par tools/art/nouveau_lieu.py (réglages "
                f"tools/art/lieux89/{lieu}.json) ; plan [D] {ex[0]} × {ex[1]} px/m, zoom {zoom}.",
        "id": lieu, "taille": [W, H],
        "plan": {"origine": [int(ox), int(oy)], "echelle": ex}, "zoom": zoom,
        "couches": [{"image": f"res://assets/deux_d/lieux/{lieu}/fond.webp", "z": -10}],
        "eclairages": {},
        "murs": murs,
        "depart": {"position": depart, "regard_deg": spec.get("regard_deg", 0)},
    }
    if arr_out:
        out["arrivees"] = arr_out
    out["declencheurs"] = {}
    ch12 = os.path.join(ROOT, f"data/recit/declencheurs/{lieu}.ch12.json")  # déclencheurs du chapitre 12 (retour dans ce lieu)
    ch12_data = json.load(open(ch12)) if os.path.exists(ch12) else {}
    extra_t = ch12_data.get("declencheurs", [])
    for t in trig["declencheurs"] + extra_t:
        if t.get("arrivee"):
            out["declencheurs"][t["id"]] = {"position": depart}
        else:
            out["declencheurs"][t["id"]] = {"position": mapped(t["position"])}
    acteurs = list(trig.get("acteurs", [])) + ch12_data.get("acteurs", [])
    if acteurs:
        out["acteurs"] = {a["id"]: {"position": mapped(a["position"])} for a in acteurs}
    pl_path = os.path.join(ROOT, f"data/battle/placements/{lieu}.json")
    if os.path.exists(pl_path):
        pl = json.load(open(pl_path))
        out["postes"] = {r["id"]: mapped(r["terrain"]["centre"]) for r in pl.get("rencontres", []) if "terrain" in r}
    for kind in ("trouvailles", "recolte"):
        if story.get(kind):
            out[kind] = {it["id"]: {"position": mapped([it["position"][0], it["position"][1]])} for it in story[kind]}
    for key, pos in spec.get("place", {}).items():  # replacement à la main : id -> [x, y]
        for sect in ("declencheurs", "acteurs", "trouvailles", "recolte"):
            if key in out.get(sect, {}):
                out[sect][key]["position"] = pos
        if key in out.get("postes", {}):
            out["postes"][key] = pos
    out.update(spec.get("extra", {}))
    path = os.path.join(ROOT, f"data/deux_d/lieux/{lieu}.json")
    json.dump(out, open(path, "w"), ensure_ascii=False, indent=1)
    kb = os.path.getsize(os.path.join(out_dir, "fond.webp")) // 1024
    print(f"{lieu}: fond {W}x{H} {kb} Ko, {len(murs)} murs, marche {free.mean():.0%}, arrivées {list(arr_out)}")
    if apercu:
        a = np.array(img).astype(float)
        a[~free] *= 0.3
        a[free] = a[free] * 0.85 + np.array([0, 255, 0]) * 0.15
        img2 = Image.fromarray(a.astype("uint8"))
        from PIL import ImageDraw
        d = ImageDraw.Draw(img2)
        for k, v in out["declencheurs"].items():
            x, y = v["position"]; d.ellipse([x - 9, y - 9, x + 9, y + 9], outline=(255, 255, 0), width=3); d.text((x + 10, y - 6), k, fill=(255, 255, 255))
        for k, v in out.get("acteurs", {}).items():
            x, y = v["position"]; d.rectangle([x - 8, y - 8, x + 8, y + 8], outline=(80, 200, 255), width=3)
        for k, v in out.get("postes", {}).items():
            x, y = v; d.ellipse([x - 14, y - 14, x + 14, y + 14], outline=(255, 60, 60), width=4); d.text((x + 16, y), k, fill=(255, 120, 120))
        for k, v in out.get("arrivees", {}).items():
            x, y = v; d.polygon([(x, y - 12), (x + 12, y + 8), (x - 12, y + 8)], outline=(255, 0, 255)); d.text((x + 14, y), "<" + k, fill=(255, 150, 255))
        x, y = depart; d.line([x - 15, y, x + 15, y], fill=(0, 255, 255), width=3); d.line([x, y - 15, x, y + 15], fill=(0, 255, 255), width=3)
        img2.resize((W // 2, H // 2)).save(apercu, quality=85)


if __name__ == "__main__":
    main()
