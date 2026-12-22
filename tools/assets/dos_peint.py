#!/usr/bin/env python3
"""Repeint le dos d'un personnage dont la texture n'a été générée que de face (l'arrière est noir).

    python3 tools/assets/dos_peint.py --mesure                 # clarté du dos ÷ clarté du devant, par personnage
    python3 tools/assets/dos_peint.py tidiane_adulte ela …     # repeint, dans le .glb

Chaque point de la texture qui regarde vers l'arrière prend la couleur du devant à la même place du corps
(même largeur, même hauteur) : un pagne vert reste vert derrière, un pantalon noir reste noir. Le grain
d'origine est gardé. Aucune génération : les couleurs viennent du personnage lui-même."""
import glob
import io
import json
import os
import struct
import sys

import numpy as np
from PIL import Image
from scipy.ndimage import binary_closing, distance_transform_edt, gaussian_filter
from scipy.spatial import cKDTree

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../..")
TYPES = {5121: "u1", 5123: "<u2", 5125: "<u4", 5126: "<f4"}
WIDTH = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}


def read(path):
    raw = open(path, "rb").read()
    size = struct.unpack("<I", raw[12:16])[0]
    return json.loads(raw[20:20 + size]), bytearray(raw[28 + size:])


def write(path, doc, blob):
    text = json.dumps(doc, separators=(",", ":"), ensure_ascii=False).encode()
    text += b" " * (-len(text) % 4)
    blob = bytes(blob) + b"\0" * (-len(blob) % 4)
    with open(path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, 28 + len(text) + len(blob)))
        f.write(struct.pack("<II", len(text), 0x4E4F534A) + text + struct.pack("<II", len(blob), 0x004E4942) + blob)


def accessor(doc, blob, index):
    a = doc["accessors"][index]
    v = doc["bufferViews"][a["bufferView"]]
    kind, n = np.dtype(TYPES[a["componentType"]]), WIDTH[a["type"]]
    start, pace = v.get("byteOffset", 0) + a.get("byteOffset", 0), v.get("byteStride", kind.itemsize * n)
    rows = np.frombuffer(bytes(blob[start:start + pace * (a["count"] - 1) + kind.itemsize * n]), "u1")
    index = np.arange(a["count"])[:, None] * pace + np.arange(kind.itemsize * n)
    return rows[index].copy().view(kind).reshape(a["count"], n)


def bodies(doc, blob):
    """(image, positions, normales, uv, triangles) de chaque surface texturée."""
    for mesh in doc["meshes"]:
        for prim in mesh["primitives"]:
            mat = doc["materials"][prim["material"]] if "material" in prim else {}
            tex = mat.get("pbrMetallicRoughness", {}).get("baseColorTexture")
            if tex is None or "TEXCOORD_0" not in prim["attributes"]:
                continue
            at = prim["attributes"]
            yield (doc["textures"][tex["index"]]["source"], mesh.get("name", ""), accessor(doc, blob, at["POSITION"]),
                   accessor(doc, blob, at["NORMAL"]), accessor(doc, blob, at["TEXCOORD_0"]),
                   accessor(doc, blob, prim["indices"]).reshape(-1, 3))


def raster(pos, nor, uv, tri, w, h):
    """Position et normale de chaque point de la texture."""
    P, N, hit = np.zeros((h, w, 3), "f4"), np.zeros((h, w, 3), "f4"), np.zeros((h, w), bool)
    for t in tri:
        q = (uv[t] % 1.0000001) * (w, h) - .5
        x0, y0 = np.maximum(np.floor(q.min(0)).astype(int) - 1, 0)
        x1, y1 = np.minimum(np.ceil(q.max(0)).astype(int) + 2, (w, h))
        if x1 <= x0 or y1 <= y0 or x1 - x0 > w // 2 or y1 - y0 > h // 2:
            continue
        gx, gy = np.meshgrid(np.arange(x0, x1), np.arange(y0, y1))
        (ax, ay), (bx, by), (cx, cy) = q
        d = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
        if abs(d) < 1e-9:
            continue
        a = ((by - cy) * (gx - cx) + (cx - bx) * (gy - cy)) / d
        b = ((cy - ay) * (gx - cx) + (ax - cx) * (gy - cy)) / d
        c = 1 - a - b
        m = (a > -.02) & (b > -.02) & (c > -.02)
        W = np.stack([a[m], b[m], c[m]], 1)
        P[gy[m], gx[m]], N[gy[m], gx[m]], hit[gy[m], gx[m]] = W @ pos[t], W @ nor[t], True
    n = np.linalg.norm(N, axis=2, keepdims=True)
    return P, N / np.maximum(n, 1e-6), hit


def light(c):
    return c @ np.array([.2126, .7152, .0722])


def balance(path):
    doc, blob = read(path)
    source, _, pos, nor, uv, tri = max(bodies(doc, blob), key=lambda b: len(b[2]) if "visage" not in b[1].lower() else 0)
    view = doc["bufferViews"][doc["images"][source]["bufferView"]]
    start = view.get("byteOffset", 0)
    im = np.asarray(Image.open(io.BytesIO(bytes(blob[start:start + view["byteLength"]]))).convert("RGB"), "f4") / 255
    h, w = im.shape[:2]
    at = np.clip((uv % 1.0000001 * (w, h)).astype(int), 0, (w - 1, h - 1))
    lum = light(im[at[:, 1], at[:, 0]])
    return float(np.median(lum[nor[:, 2] < -.5]) / max(1e-3, np.median(lum[nor[:, 2] > .5])))


def visible(P, step=.012, slack=.025):
    """Points vus de face : les plus avancés de leur case (largeur × hauteur) ; écarte les doublures."""
    cell = np.floor((P[:, :2] - P[:, :2].min(0)) / step).astype(int)
    key = cell[:, 0] * 100000 + cell[:, 1]
    _, inverse = np.unique(key, return_inverse=True)
    top = np.full(inverse.max() + 1, -np.inf)
    np.maximum.at(top, inverse, P[:, 2])
    return P[:, 2] > top[inverse] - slack


def repaint(path):
    doc, blob = read(path)
    parts = []
    for source, name, pos, nor, uv, tri in bodies(doc, blob):
        view = doc["bufferViews"][doc["images"][source]["bufferView"]]
        start = view.get("byteOffset", 0)
        im = np.asarray(Image.open(io.BytesIO(bytes(blob[start:start + view["byteLength"]]))).convert("RGB"), "f4") / 255
        parts.append((source, im, *raster(pos, nor, uv, tri, im.shape[1], im.shape[0])))
    # Réserve commune : tout ce qui se voit de face, corps et visage ensemble.
    P0 = np.concatenate([P[hit & (N[..., 2] > .3)] for _, _, P, N, hit in parts])
    C0 = np.concatenate([im[hit & (N[..., 2] > .3)] for _, im, P, N, hit in parts])
    seen = visible(P0)
    P0, C0 = P0[seen], C0[seen]
    tall = P0[:, 1].max()
    chin, crown = tall * .865, P0[:, 1] > tall * .965
    hair = np.median(C0[crown], axis=0) if crown.sum() > 20 else np.median(C0, axis=0)
    body = P0[:, 1] < chin
    pace = max(1, int(body.sum()) // 200000)
    P0, C0 = P0[body][::pace], C0[body][::pace]
    # Largeur et hauteur comptent, la profondeur presque pas.
    axes = np.array([1.0, 1.0, .1])
    tree = cKDTree(P0 * axes)
    new = {}
    for source, im, P, N, hit in parts:
        lum = light(im)
        # Deux couches peuvent partager la même place (nuque) : les trous entre points arrière comptent aussi.
        rear = binary_closing(np.pad(hit & (N[..., 2] < -.1), 16), iterations=12)[16:-16, 16:-16] & hit
        want = np.flatnonzero((hit & (rear | (N[..., 2] < .35))).ravel())
        spots = P.reshape(-1, 3)[want]
        _, near = tree.query(spots * axes, k=16)
        given = np.median(C0[near], axis=1)
        # Derrière la tête : la couleur du sommet du crâne (cheveux, foulard ou peau), jamais le visage.
        head = np.clip((spots[:, 1] - chin + .015) / .03, 0, 1)[:, None]
        given = given * (1 - head) + hair * head
        # Grain d'origine : ce que la texture varie autour de sa moyenne locale, là où elle est lisible.
        soft = gaussian_filter(lum, 5)
        grain = np.where(soft > .04, np.clip(lum / np.maximum(soft, .02), .8, 1.25), 1.0).ravel()
        fill = im.copy().reshape(-1, 3)
        fill[want] = np.clip(given * grain[want, None] * .92, 0, 1)
        fill = fill.reshape(im.shape)
        # Plein derrière, nul de face ; seulement là où la peinture d'origine est plus sombre.
        back = np.clip((.35 - N[..., 2]) / .45, 0, 1)
        back = np.maximum(back, rear)
        dark = np.clip((1.05 - soft / np.maximum(light(fill), .02)) * 3, 0, 1)
        mix = gaussian_filter(np.where(hit, back * dark, 0), 1.0)[..., None] * hit[..., None]
        out = im * (1 - mix) + fill * mix
        # Hors des pièces : la couleur du bord le plus proche, sinon le noir revient de loin (mipmaps).
        idx = distance_transform_edt(~hit, return_distances=False, return_indices=True)
        out = np.where(hit[..., None], out, out[idx[0], idx[1]])
        data = io.BytesIO()
        Image.fromarray((np.clip(out, 0, 1) * 255).round().astype("u1")).save(data, "JPEG", quality=93, subsampling=0)
        new[source] = data.getvalue()
        doc["images"][source]["mimeType"] = "image/jpeg"
    # Réécrit le bloc binaire, chaque vue à sa nouvelle place.
    swap = {doc["images"][s]["bufferView"]: b for s, b in new.items()}
    out = bytearray()
    for i, view in enumerate(doc["bufferViews"]):
        start = view.get("byteOffset", 0)
        part = swap.get(i, bytes(blob[start:start + view["byteLength"]]))
        out += b"\0" * (-len(out) % 4)
        view["byteOffset"], view["byteLength"] = len(out), len(part)
        out += part
    doc["buffers"][0]["byteLength"] = len(out)
    write(path, doc, out)


def files(name):
    return sorted(glob.glob(os.path.join(ROOT, "assets/personnages", name, "*.glb")))


if __name__ == "__main__":
    if sys.argv[1:] == ["--mesure"]:
        for folder in sorted(os.listdir(os.path.join(ROOT, "assets/personnages"))):
            for path in files(folder):
                try:
                    print(f"{balance(path):5.2f}  {os.path.relpath(path, ROOT)}")
                except (KeyError, ValueError, IndexError) as e:
                    print("  —   ", os.path.relpath(path, ROOT), repr(e)[:60])
    else:
        for name in sys.argv[1:]:
            for path in files(name):
                before = balance(path)
                repaint(path)
                print(f"{os.path.relpath(path, ROOT)} : dos ÷ devant {before:.2f} → {balance(path):.2f}")
