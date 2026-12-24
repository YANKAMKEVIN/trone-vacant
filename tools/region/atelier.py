"""Ce que toutes les régions continues ont en commun, après [foret.py] : chemins et paliers taillés dans le relief, semis, lampes,
parcours sans obstacle, fichiers écrits. Une région nouvelle n'apporte que ses formes, ses places et sa lumière."""
import base64
import json
import math
import os

import numpy as np
from scipy.ndimage import distance_transform_edt

from forme import N, X, Z, curve, near, step
from pieges import traps

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../..")
HERBE, CHEMIN, ROCHE, CHAMP, LIT = range(5)


def write(path, data, indent=None):
    os.makedirs(os.path.dirname(os.path.join(ROOT, path)), exist_ok=True)
    json.dump(data, open(os.path.join(ROOT, path), "w", encoding="utf-8"), ensure_ascii=False, indent=indent)


def piece(name, kind, x, z, size, yaw=0.0, y=0.0, **more):
    return {"id": name, "type": kind, "position": [round(x, 2), round(y, 2), round(z, 2)], "yaw_deg": round(yaw, 1), "taille": [round(size, 2)] * 2 + [1], **more}


def hidden(name, x, z, w, d, h, yaw=0.0, y=-.3, **more):
    """Collision seule. `absolu=True` : y est une hauteur du monde."""
    return {"id": name, "position": [round(x, 2), round(y, 2), round(z, 2)], "yaw_deg": round(yaw, 1), "taille": [round(w, 2), round(d, 2), round(h, 2)], "solide": True, "cache": True, **more}


def toward(x, z, tx, tz):
    """Lacet qui tourne la face (+z) vers (tx, tz)."""
    return math.degrees(math.atan2(tx - x, tz - z))


def ground(h, x, z):
    return float(h[int(round(z + 150)), int(round(x + 150))])


def carve(h, routes, paliers, spans=(), soft=4.5):
    """Taille chemins et paliers dans [param h] ; rend (hauteurs, matières, pente). `spans` : (nom de route, masque) sautés par un pont."""
    kind = np.full(X.shape, HERBE)
    for name, (width, pts) in routes.items():
        d, y = near(curve(pts))
        for who, mask in spans:
            if who == name:
                d = np.where(mask, 99, d)
        blend = 1 - step(width * .6, width * .6 + soft, d)
        h = h * (1 - blend) + y * blend
        kind = np.where(d < width * .55, CHEMIN, kind)
    for x, z, size, y in paliers.values():
        d = np.hypot(X - x, Z - z)
        blend = 1 - step(size, size + soft, d)
        h = h * (1 - blend) + y * blend
        kind = np.where(d < size * .92, CHEMIN, kind)
    return h, kind


def quays(kind_, routes, long=8.0, lift=.03):
    """Tronçons d'un quai le long de ses routes : le relief porte le héros, les planches le cachent."""
    out = []
    for name, (_, pts) in routes.items():
        c = curve(pts)
        far = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(c[:, :2], axis=0).T))])
        count = max(1, round(far[-1] / (long - .15)))
        for i in range(count):
            s = far[-1] * (i + .5) / count
            k = int(np.searchsorted(far, s))
            a, b = c[max(k - 7, 0)], c[min(k + 7, len(c) - 1)]
            out.append(piece(f"quai_{name}_{i}", kind_, c[k][0], c[k][1], long, math.degrees(math.atan2(-(b[1] - a[1]), b[0] - a[0])), c[k][2] + lift, absolu=True))
    return out


def slopes(h, kind, cliff=.75):
    gy, gx = np.gradient(h)
    slope = np.hypot(gx, gy)
    return np.where((slope > cliff) & (kind != CHEMIN), ROCHE, kind), slope


def write_map(name, h, kind, tool):
    deci = np.clip(np.round(h * 100), -32768, 32767).astype("<i2")
    pits = traps(h, kind == CHEMIN)
    write(f"data/regions/{name}.json", {
        "_doc": f"Écrit par tools/region/{tool}.py. Une case par mètre, coin (-150, -150), x puis z : hauteurs en centimètres (int16) et matières "
                "(uint8 : herbe, chemin, roche, champ, lit de rivière), en base64.", "id": name, "cote": N, "pas": 1.0,
        "hauteurs": base64.b64encode(deci.tobytes()).decode(), "matieres": base64.b64encode(kind.astype("u1").tobytes()).decode(),
        **({"pieges": base64.b64encode(np.packbits(pits).tobytes()).decode()} if pits.any() else {})})


def scatter(kinds, kind, slope, solid, seed=8, wet=True):
    """Semis (`semis_region`) et collisions : kinds = [dict(piece, nombre, mini, portee, taille, vue, …)].

    mini et portee : distance au chemin où la pièce commence, et sur laquelle elle se raréfie ; loin : distance de la version légère ;
    corps : (rayon, hauteur) d'une collision ; zone : masque des cases permises ; niveau : hauteur imposée (ce qui flotte) ; pente : pente maximale ; roche : aussi sur la roche ; grappe : autour des semis de ce nom."""
    away, bed = distance_transform_edt(kind != CHEMIN), distance_transform_edt(kind != LIT)
    rng, sows, blocs, spots = np.random.default_rng(seed), [], [], {}
    taken = []
    for k in kinds:
        points, body = [], k.get("corps")
        for _ in range(k["nombre"] * 60):
            if len(points) >= k["nombre"]:
                break
            if k.get("grappe"):
                q = spots[k["grappe"]][rng.integers(len(spots[k["grappe"]]))]
                x, z = q[0] + rng.normal(0, 4), q[1] + rng.normal(0, 4)
            else:
                x, z = rng.uniform(-145, 145, 2)
            if abs(x) > 146 or abs(z) > 146:
                continue
            j, i = int(round(z + 150)), int(round(x + 150))
            size = rng.uniform(*k["taille"])
            r = (body[0] if body else 0) * size
            d = away[j, i]
            if d < k["mini"] + r or rng.random() > math.exp(-(d - k["mini"]) / k["portee"]) or (wet and bed[j, i] < 1 + r) or slope[j, i] > k.get("pente", .55):
                continue
            if "zone" in k and not k["zone"][j, i]:
                continue
            if any((x - a) ** 2 + (z - b) ** 2 < (c + r) ** 2 for a, b, c in solid) or body and any((x - a) ** 2 + (z - b) ** 2 < (c + r + k.get("ecart", 0)) ** 2 for a, b, c in taken):
                continue
            yaw = rng.uniform(0, 360)
            points.append([round(x, 1), round(z, 1), round(yaw), round(size, 2)])
            if body:
                taken.append((x, z, r))
                blocs.append(hidden(f"{k['piece']}_{len(points)}", x, z, r * 1.7, r * 1.7, body[1] * size, yaw))
        spots[k["piece"]] = points
        sows.append({"piece": k["piece"], "portee": k["vue"], "points": points, **({} if k.get("ombre", True) else {"ombre": False}), **({"niveau": k["niveau"]} if "niveau" in k else {}),
                     **({"loin": k["loin"], "case": k.get("case", 24)} if "loin" in k else {})})
    return sows, blocs


def lamps(kind_, routes, names, free, gap=30, tall=.3, side=1.1):
    """Une lampe tous les quinze mètres, d'un côté puis de l'autre, la crosse (+x) penchée sur le chemin."""
    out = []
    for name in names:
        width, pts = routes[name]
        c = curve(pts)[:, :2]
        for n, i in enumerate(range(16, len(c) - 8, gap)):
            t = c[min(i + 2, len(c) - 1)] - c[i - 2]
            t = t / np.hypot(*t) * (1 if n % 2 else -1)
            x, z = c[i][0] - t[1] * (width * .5 + side), c[i][1] + t[0] * (width * .5 + side)
            if free(x, z):
                out.append(piece(f"lampe_{name}_{n}", kind_, x, z, tall, math.degrees(math.atan2(-(c[i][1] - z), c[i][0] - x))))
    return out


def finds(rows):
    return [{"id": k, "position": [x, z], **({"cauris": v} if isinstance(v, int) else {"objet": v, "modele": "res://assets/decor/prologue/jarre.glb", "hauteur": .6, "yaw_deg": 20})}
            for k, x, z, v in rows]


def blocked(steps, blocs, pieces, feet, rows=()):
    """Points du parcours trop près d'un volume solide ou d'un objet ramassable. feet : part de la taille qui est pleine, par type de pièce."""
    steps = [tuple(p["position"]) if isinstance(p, dict) else tuple(p) for p in steps]
    out, solid = set(), [(q["id"], *q["position"][::2], q["taille"][0] / 2, q["taille"][1] / 2, math.radians(q["yaw_deg"])) for q in blocs if not q.get("absolu")]
    solid += [(q["id"], *q["position"][::2], *[q["taille"][0] / 2 * feet[q["type"]]] * 2, 0) for q in pieces if q["type"] in feet]
    solid += [(f"trouvaille {k}", x, z, .4, .4, 0) for k, x, z, v in rows if not isinstance(v, int)]
    for (ax, az), (bx, bz) in zip(steps, steps[1:]):
        if abs(ax - bx) + abs(az - bz) > 60:
            continue
        for t in np.linspace(0, 1, 9):
            x, z = ax + (bx - ax) * t, az + (bz - az) * t
            for name, cx, cz, w, d, a in solid:
                u, v = (x - cx) * math.cos(a) - (z - cz) * math.sin(a), (x - cx) * math.sin(a) + (z - cz) * math.cos(a)
                if abs(u) < w + .5 and abs(v) < d + .5:
                    out.add(f"{name} en ({x:.0f}, {z:.0f})")
    return sorted(out)


def report(h, routes, pace=5.0):
    for name, (_, pts) in routes.items():
        c = curve(pts)
        run = np.hypot(*np.diff(c[:, :2], axis=0).T)
        y = h[np.round(c[:, 1] + 150).astype(int), np.round(c[:, 0] + 150).astype(int)]
        steep = np.max(np.abs(y[6:] - y[:-6]) / 3.0)
        print(f"{name:14s} {run.sum():5.0f} m  {run.sum() / pace:4.0f} s  pente max {steep:.2f}{'  TROP RAIDE' if steep > .78 else ''}")


def preview(path, h, kind, pieces, sows, tones, colors):
    """Carte vue du dessus, 4 points par mètre : contrôle à l'œil avant de lancer le jeu."""
    from PIL import Image, ImageDraw
    gy, gx = np.gradient(h)
    im = Image.fromarray(np.clip(np.array(tones)[kind] * np.clip(1 + .5 * gx - .5 * gy, .45, 1.5)[..., None], 0, 255).astype("u1")).resize((1204, 1204), Image.BILINEAR)
    d = ImageDraw.Draw(im)
    dot = lambda x, z, r, c: d.ellipse(((x + 150) * 4 - r, (z + 150) * 4 - r, (x + 150) * 4 + r, (z + 150) * 4 + r), fill=c)
    for s in sows:
        for x, z, _, k in s["points"]:
            dot(x, z, 3 * k, colors.get(s["piece"], "#555"))
    for q in pieces:
        dot(q["position"][0], q["position"][2], max(q["taille"][0] * 2, 3), colors.get(q["type"], "#8a6a4a"))
    im.save(path)
