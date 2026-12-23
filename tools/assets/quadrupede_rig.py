#!/usr/bin/env python3
"""Squelette et animations d'une bête à quatre pattes (loup, léopard…), sans Mixamo.

Mixamo ne rigue que des bipèdes. Ce script lit le GLB texturé de Meshy (bête debout, pattes
séparées, queue tendue : planche `MODELE_<BÊTE>` du dossier d'art), trouve sur le maillage les
pattes, le dos, le cou, la tête et la queue, pose un squelette de 25 os (`bete_*`), calcule les
poids de peau et écrit les animations procédurales de `quadrupede_anim.py` (repos, marche,
course, attaque). Sortie prête pour le jeu : échelle cuite (HAUTEUR mètres, pattes à y = 0,
museau vers +z comme les modèles Mixamo), texture JPEG, 4 os par sommet.

Usage : tools/assets/quadrupede_rig.py ENTREE.glb SORTIE.glb HAUTEUR_M [TEXTURE_PX] [--tete=+z|-z|+x|-x]
--tete : sens du museau dans le GLB d'entrée. À DONNER TOUJOURS : deviné (le bout le plus fourni), il s'est
trompé sur onze bêtes sur douze, squelette queue devant, jusqu'au 23 décembre 2026. Relire l'aperçu.
"""
from __future__ import annotations

import io
import json
import os
import struct
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from glb_alleger import Writer, accessor_array, read_glb  # noqa: E402
from quadrupede_anim import clips  # noqa: E402

LEGS = ("avg", "avd", "arg", "ard")  # avant/arrière, gauche/droite


def node_matrix(node: dict) -> np.ndarray:
    if "matrix" in node:
        return np.array(node["matrix"], dtype=np.float64).reshape(4, 4).T
    m = np.eye(4)
    if "scale" in node:
        m = np.diag(list(node["scale"]) + [1.0]) @ m
    if "rotation" in node:
        x, y, z, w = node["rotation"]
        r = np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                      [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                      [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])
        rm = np.eye(4)
        rm[:3, :3] = r
        m = rm @ m
    if "translation" in node:
        t = np.eye(4)
        t[:3, 3] = node["translation"]
        m = t @ m
    return m


def mesh_world(gltf: dict) -> tuple[int, np.ndarray]:
    parents = {c: i for i, n in enumerate(gltf["nodes"]) for c in n.get("children", [])}
    for i, node in enumerate(gltf["nodes"]):
        if "mesh" in node:
            m = node_matrix(node)
            p = parents.get(i)
            while p is not None:
                m = node_matrix(gltf["nodes"][p]) @ m
                p = parents.get(p)
            return node["mesh"], m
    raise ValueError("aucun maillage")


def load(path: str) -> dict:
    gltf, blob = read_glb(path)
    mesh_i, world = mesh_world(gltf)
    prim = gltf["meshes"][mesh_i]["primitives"][0]
    a = prim["attributes"]
    pos = accessor_array(gltf, blob, a["POSITION"]).astype(np.float64)
    pos = pos @ world[:3, :3].T + world[:3, 3]
    uv = accessor_array(gltf, blob, a["TEXCOORD_0"]).astype(np.float32)
    tri = accessor_array(gltf, blob, prim["indices"]).astype(np.int64).reshape(-1, 3)
    mat = gltf["materials"][prim.get("material", 0)]
    tex = mat["pbrMetallicRoughness"]["baseColorTexture"]["index"]
    img = gltf["images"][gltf["textures"][tex]["source"]]
    view = gltf["bufferViews"][img["bufferView"]]
    raw = blob[view.get("byteOffset", 0):view.get("byteOffset", 0) + view["byteLength"]]
    return {"pos": pos, "uv": uv, "tri": tri, "image": Image.open(io.BytesIO(raw)).convert("RGB"),
            "jpeg": bytes(raw) if bytes(raw[:2]) == b"\xff\xd8" else None}


def orient(pos: np.ndarray, tete: str | None) -> np.ndarray:
    """Tourne la bête pour que le museau regarde +z, y en haut."""
    ext = pos.max(axis=0) - pos.min(axis=0)
    axis = 0 if ext[0] > ext[2] else 2
    if tete is None:
        lo, hi = pos[:, axis].min(), pos[:, axis].max()
        span = hi - lo
        near_hi = np.sum(pos[:, axis] > hi - 0.15 * span)
        near_lo = np.sum(pos[:, axis] < lo + 0.15 * span)
        sign = 1 if near_hi >= near_lo else -1
    else:
        sign = 1 if tete[0] == "+" else -1
        axis = 0 if tete[1] == "x" else 2
    angle = {(2, 1): 0.0, (2, -1): np.pi, (0, 1): -np.pi / 2, (0, -1): np.pi / 2}[(axis, sign)]
    c, s = np.cos(angle), np.sin(angle)
    rot = np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])
    return pos @ rot.T


def normalise(pos: np.ndarray, height: float) -> np.ndarray:
    pos = pos - [0, pos[:, 1].min(), 0]
    pos *= height / pos[:, 1].max()
    centre = (pos.max(axis=0) + pos.min(axis=0)) / 2
    return pos - [centre[0], 0, centre[2]]


def feet_points(pos: np.ndarray, h: float) -> np.ndarray:
    """Sommets des pieds : bas du maillage, sans le bout de queue qui traîne au sol (groupe
    étroit en x à l'extrémité arrière)."""
    low = pos[pos[:, 1] < 0.1 * h]
    zs = np.sort(low[:, 2])
    span = pos[:, 2].max() - pos[:, 2].min()
    gaps = np.where(np.diff(zs) > 0.04 * span)[0]
    groups = np.split(zs, gaps + 1)
    width = np.ptp(low[:, 0])
    keep = np.ones(len(low), bool)
    for g in (groups[0], groups[-1]) if len(groups) > 2 else ():
        sel = (low[:, 2] >= g[0]) & (low[:, 2] <= g[-1])
        if np.ptp(low[sel, 0]) < 0.4 * width:
            keep &= ~sel
    return low[keep]


def landmarks(pos: np.ndarray) -> dict:
    """Pattes, ligne du dos, cou, tête et queue, lus sur la silhouette de la bête."""
    h = pos[:, 1].max()
    zmin, zmax = pos[:, 2].min(), pos[:, 2].max()
    low = feet_points(pos, h)
    zs = np.sort(low[:, 2])
    cut = np.argmax(np.diff(zs))  # le plus grand vide entre pattes avant et arrière
    zc = (zs[cut] + zs[cut + 1]) / 2
    front, back = low[low[:, 2] >= zc], low[low[:, 2] < zc]
    paws = {}
    for name, grp in (("av", front), ("ar", back)):
        for side, sel in (("g", grp[:, 0] >= 0), ("d", grp[:, 0] < 0)):
            pts = grp[sel] if np.any(sel) else grp
            paws[name + side] = np.median(pts, axis=0)
    z_front = (paws["avg"][2] + paws["avd"][2]) / 2
    z_back = (paws["arg"][2] + paws["ard"][2]) / 2
    mid = pos[(pos[:, 2] > z_back + 0.25 * (z_front - z_back)) & (pos[:, 2] < z_front - 0.25 * (z_front - z_back))]
    belly = np.percentile(mid[:, 1], 3)
    top = np.percentile(mid[:, 1], 99)

    def slice_centre(z: float, width: float) -> np.ndarray:
        s = pos[np.abs(pos[:, 2] - z) < width]
        s = s[s[:, 1] > belly] if np.any(s[:, 1] > belly) else s
        return np.array([0.0, (s[:, 1].min() + s[:, 1].max()) / 2, z])

    w = 0.04 * (zmax - zmin)
    lm = {"h": h, "belly": belly, "top": top, "zmin": zmin, "zmax": zmax, "paws": paws,
          "z_front": z_front, "z_back": z_back, "slice": slice_centre, "w": w}
    return lm


def skeleton(lm: dict) -> tuple[list[str], list[int], np.ndarray]:
    """Noms, parents et positions (repos, monde) des os."""
    names, parents, points = [], [], []

    def add(name: str, parent: str | None, p) -> None:
        names.append(name)
        parents.append(names.index(parent) if parent else -1)
        points.append(np.asarray(p, dtype=np.float64))

    sl, w = lm["slice"], lm["w"]
    zf, zb, zmax, zmin = lm["z_front"], lm["z_back"], lm["zmax"], lm["zmin"]
    hips = sl(zb, w)
    add("bete_racine", None, [0, 0, (zf + zb) / 2])
    add("bete_bassin", "bete_racine", hips)
    add("bete_dos1", "bete_bassin", sl(zb + (zf - zb) / 3, w))
    add("bete_dos2", "bete_dos1", sl(zb + 2 * (zf - zb) / 3, w))
    add("bete_poitrine", "bete_dos2", sl(zf, w))
    neck = sl(zf + 0.35 * (zmax - zf), w)
    head = sl(zf + 0.65 * (zmax - zf), w)
    neck[1] = max(neck[1], points[-1][1])
    add("bete_cou", "bete_poitrine", neck)
    add("bete_tete", "bete_cou", head)
    add("bete_museau", "bete_tete", [0, head[1] - 0.05 * lm["h"], zmax - 0.02 * (zmax - zmin)])
    tail_start = zb - 0.1 * (zb - zmin)
    prev = "bete_bassin"
    for i in range(4):
        z = tail_start - (tail_start - zmin) * i / 4.0
        add(f"bete_queue{i + 1}", prev, sl(z, w))
        prev = f"bete_queue{i + 1}"
    add("bete_queue_bout", prev, sl(zmin + 0.02 * (zmax - zmin), w))
    belly = lm["belly"]
    for leg in LEGS:
        paw = lm["paws"][leg]
        parent = "bete_poitrine" if leg.startswith("av") else "bete_bassin"
        top_y = (belly + points[names.index(parent)][1]) / 2
        x = paw[0] * 0.9
        add(f"bete_{leg}_haut", parent, [x, top_y, paw[2]])
        add(f"bete_{leg}_bas", f"bete_{leg}_haut", [x, belly * 0.5, paw[2]])
        add(f"bete_{leg}_pied", f"bete_{leg}_bas", [paw[0], 0.1 * belly, paw[2]])
    return names, parents, np.array(points)


def seg_dist(p: np.ndarray, a: np.ndarray, b: np.ndarray) -> np.ndarray:
    ab = b - a
    t = np.clip(((p - a) @ ab) / max(ab @ ab, 1e-12), 0, 1)
    return np.linalg.norm(p - (a + t[:, None] * ab), axis=1)


def hind_legs(pos: np.ndarray, tri: np.ndarray, lm: dict) -> np.ndarray:
    """Vrai pour les sommets des pattes arrière sous le ventre : morceaux de maillage qui descendent
    jusqu'à un pied. Un jarret dépasse loin derrière le pied ; pris pour la queue, il s'étirait."""
    _, key = np.unique(np.round(pos, 4), axis=0, return_inverse=True)
    key = key.reshape(-1)
    zc = (lm["z_front"] + lm["z_back"]) / 2
    # À hauteur de jarret, une queue qui pend est d'habitude encore séparée des pattes.
    inside = (pos[:, 1] < 0.8 * lm["belly"]) & (pos[:, 2] < zc)
    root = np.arange(key.max() + 1)
    edges = np.concatenate([tri[:, [0, 1]], tri[:, [1, 2]]])
    edges = edges[inside[edges].all(axis=1)]
    a, b = key[edges[:, 0]], key[edges[:, 1]]
    while True:  # étiquette la plus basse, propagée jusqu'à ce que rien ne change
        low = np.minimum(root[a], root[b])
        before = root.copy()
        np.minimum.at(root, a, low)
        np.minimum.at(root, b, low)
        if np.array_equal(root, before):
            break
    label = root[key]
    legs = np.zeros(len(pos), bool)
    reach = 0.12 * (lm["zmax"] - lm["zmin"])
    for leg in ("arg", "ard"):
        paw = lm["paws"][leg]
        sole = inside & (pos[:, 1] < 0.08 * lm["h"]) & (np.abs(pos[:, 2] - paw[2]) < reach) \
            & ((pos[:, 0] >= 0) == (paw[0] >= 0))
        legs |= inside & np.isin(label, np.unique(label[sole]))
    # Queue collée à une patte par le maillage : fine et au milieu, elle reste une queue.
    slim = np.abs(pos[:, 0]) < 0.3 * abs(lm["paws"]["arg"][0])
    return legs & ~(slim & (pos[:, 2] < lm["z_back"] - reach))


def skin(pos: np.ndarray, names: list[str], parents: list[int], pts: np.ndarray, lm: dict,
         tri: np.ndarray | None = None):
    """Poids de peau : distance à chaque os (segment vers son enfant), pattes cloisonnées."""
    hocks = hind_legs(pos, tri, lm) if tri is not None else np.zeros(len(pos), bool)
    children = {i: [c for c, p in enumerate(parents) if p == i] for i in range(len(names))}
    belly = lm["belly"]
    zc = (lm["z_front"] + lm["z_back"]) / 2
    d = np.zeros((len(pos), len(names)))
    for i, name in enumerate(names):
        if name == "bete_racine":
            d[:, i] = 1e9
            continue
        tip = pts[children[i][0]] if children[i] and not name.endswith(("_bassin", "_poitrine")) else pts[i]
        if name == "bete_poitrine":
            tip = pts[names.index("bete_cou")]
        if name == "bete_bassin":
            tip = pts[names.index("bete_dos1")]
        if name.endswith("_pied"):
            tip = pts[i] - [0, pts[i][1], -0.03 * lm["h"]]
        d[:, i] = seg_dist(pos, pts[i], tip)
        if name.startswith(("bete_av", "bete_ar")):
            leg = name.split("_")[1]
            front = leg.startswith("av")
            wrong = (pos[:, 0] >= 0) != leg.endswith("g")
            wrong |= (pos[:, 2] >= zc) != front
            wrong |= pos[:, 1] > belly + 0.5 * (pts[i][1] - belly) + 0.15 * lm["h"]
            span = lm["zmax"] - lm["zmin"]
            wrong |= (pos[:, 2] < lm["z_back"] - 0.08 * span) & ~hocks  # la queue, derrière les pattes
            wrong |= pos[:, 2] > lm["z_front"] + 0.08 * span  # le menton, devant les pattes
            d[wrong, i] += 10.0
        elif not name.startswith(("bete_queue", "bete_bassin")):
            d[pos[:, 1] < 0.6 * belly, i] += 10.0
        if name.startswith("bete_queue"):
            d[(pos[:, 2] > lm["z_back"]) | hocks, i] += 10.0
        if name == "bete_bassin":
            d[pos[:, 2] < pts[names.index("bete_queue2")][2], i] += 10.0
    w = 1.0 / np.maximum(d, 1e-4) ** 4
    order = np.argsort(-w, axis=1)[:, :4]
    j4 = order.astype(np.uint16)
    w4 = np.take_along_axis(w, order, axis=1)
    w4 /= w4.sum(axis=1, keepdims=True)
    w4[w4 < 0.02] = 0
    w4 /= w4.sum(axis=1, keepdims=True)
    return j4, w4.astype(np.float32)


def smooth_normals(pos: np.ndarray, tri: np.ndarray) -> np.ndarray:
    _, key = np.unique(np.round(pos, 5), axis=0, return_inverse=True)
    key = key.reshape(-1)
    a, b, c = pos[tri[:, 0]], pos[tri[:, 1]], pos[tri[:, 2]]
    face = np.cross(b - a, c - a)
    acc = np.zeros((key.max() + 1, 3))
    for k in range(3):
        np.add.at(acc, key[tri[:, k]], face)
    n = acc[key]
    n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
    # sens d'enroulement : les normales doivent sortir de la bête
    out = pos - pos.mean(axis=0)
    if np.sum(np.sum(n * out, axis=1)) < 0:
        n, tri[:, [1, 2]] = -n, tri[:, [2, 1]]
    return n.astype(np.float32)


def write(path: str, src: dict, pos, j4, w4, names, parents, pts, anims, tex_px: int) -> None:
    out = Writer()
    gltf = {"asset": {"version": "2.0", "generator": "quadrupede_rig.py"}, "accessors": [],
            "scene": 0, "nodes": [], "meshes": [], "skins": [], "animations": []}

    def acc(arr: np.ndarray, kind: str, ctype: int, target: int | None = 34962, minmax=False) -> int:
        view = out.add(np.ascontiguousarray(arr).tobytes(), target)
        a = {"bufferView": view, "componentType": ctype, "count": len(arr), "type": kind}
        if minmax:
            a["min"] = np.atleast_1d(arr.min(axis=0)).tolist()
            a["max"] = np.atleast_1d(arr.max(axis=0)).tolist()
        gltf["accessors"].append(a)
        return len(gltf["accessors"]) - 1

    tri = src["tri"].copy()
    nor = smooth_normals(pos, tri)
    attrs = {"POSITION": acc(pos.astype(np.float32), "VEC3", 5126, minmax=True),
             "NORMAL": acc(nor, "VEC3", 5126), "TEXCOORD_0": acc(src["uv"], "VEC2", 5126),
             "JOINTS_0": acc(j4, "VEC4", 5123), "WEIGHTS_0": acc(w4, "VEC4", 5126)}
    idx = acc(tri.reshape(-1).astype(np.uint32), "SCALAR", 5125, 34963)
    img = src["image"]
    packed = src.get("jpeg")
    if max(img.size) > tex_px or packed is None:
        if max(img.size) > tex_px:
            img = img.resize((tex_px, tex_px * img.height // img.width), Image.LANCZOS)
        buf = io.BytesIO()
        img.save(buf, "JPEG", quality=88)
        packed = buf.getvalue()  # sinon la peinture d'origine passe telle quelle (re-rigger ne l'abîme pas)
    gltf["images"] = [{"bufferView": out.add(packed), "mimeType": "image/jpeg"}]
    gltf["textures"] = [{"source": 0}]
    gltf["materials"] = [{"name": "bete", "pbrMetallicRoughness": {
        "baseColorTexture": {"index": 0}, "metallicFactor": 0.0, "roughnessFactor": 1.0}}]
    gltf["meshes"] = [{"name": "bete", "primitives": [
        {"attributes": attrs, "indices": idx, "material": 0}]}]
    first = 0
    for i, name in enumerate(names):
        local = pts[i] - (pts[parents[i]] if parents[i] >= 0 else 0)
        node = {"name": name, "translation": local.tolist()}
        kids = [first + c for c, p in enumerate(parents) if p == i]
        if kids:
            node["children"] = kids
        gltf["nodes"].append(node)
    ibm = np.tile(np.eye(4, dtype=np.float32), (len(names), 1, 1))
    ibm[:, 3, :3] = -pts  # colonne majeure : la translation est dans la dernière ligne stockée
    gltf["skins"] = [{"joints": list(range(len(names))), "skeleton": 0,
                      "inverseBindMatrices": acc(ibm.reshape(-1, 16), "MAT4", 5126, None)}]
    gltf["nodes"].append({"name": "bete", "mesh": 0, "skin": 0})
    gltf["nodes"].append({"name": "Armature", "children": [0, len(names)]})
    gltf["scenes"] = [{"nodes": [len(names) + 1]}]
    for clip_name, (times, tracks) in anims.items():
        samplers, channels = [], []
        t_acc = acc(times.astype(np.float32), "SCALAR", 5126, None, minmax=True)
        for (bone, path_kind), values in tracks.items():
            v = acc(values.astype(np.float32), "VEC4" if path_kind == "rotation" else "VEC3", 5126, None)
            samplers.append({"input": t_acc, "output": v, "interpolation": "LINEAR"})
            channels.append({"sampler": len(samplers) - 1,
                             "target": {"node": names.index(bone), "path": path_kind}})
        gltf["animations"].append({"name": clip_name, "samplers": samplers, "channels": channels})
    gltf["buffers"] = [{"byteLength": len(out.blob)}]
    gltf["bufferViews"] = out.views
    js = json.dumps(gltf, separators=(",", ":")).encode()
    js += b" " * (-len(js) % 4)
    out.blob.extend(b"\0" * (-len(out.blob) % 4))
    total = 12 + 8 + len(js) + 8 + len(out.blob)
    with open(path, "wb") as f:
        f.write(struct.pack("<4sII", b"glTF", 2, total))
        f.write(struct.pack("<I4s", len(js), b"JSON") + js)
        f.write(struct.pack("<I4s", len(out.blob), b"BIN\0") + bytes(out.blob))


def rig(src_path: str, height: float, tete: str | None = None):
    src = load(src_path)
    pos = normalise(orient(src["pos"], tete), height)
    lm = landmarks(pos)
    names, parents, pts = skeleton(lm)
    j4, w4 = skin(pos, names, parents, pts, lm, src["tri"])
    return src, pos, lm, names, parents, pts, j4, w4


def main(argv: list[str]) -> int:
    opts = [a for a in argv if a.startswith("--")]
    args = [a for a in argv if not a.startswith("--")]
    if len(args) < 3:
        print(__doc__)
        return 2
    tete = next((o.split("=", 1)[1] for o in opts if o.startswith("--tete=")), None)
    tex_px = int(args[3]) if len(args) > 3 else 1024
    src, pos, lm, names, parents, pts, j4, w4 = rig(args[0], float(args[2]), tete)
    local = {n: pts[i] - (pts[parents[i]] if parents[i] >= 0 else 0) for i, n in enumerate(names)}
    write(args[1], src, pos, j4, w4, names, parents, pts, clips(local, lm["h"]), tex_px)
    print(f"{args[1]} : {len(src['tri'])} triangles, {len(names)} os, "
          f"clips {', '.join(clips(local, lm['h']))}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
