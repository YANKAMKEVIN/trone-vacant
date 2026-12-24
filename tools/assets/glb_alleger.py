#!/usr/bin/env python3
"""Allège un GLB de personnage riggé (sortie de mixamo_glb.gd) pour le jeu mobile.

- sommets soudés (le FBX de Mixamo arrive « un sommet par coin de triangle ») et normales
  lissées recalculées (Mixamo rend des normales par face, qui facettent le modèle) ;
- tangentes retirées (pas de carte de normales) ;
- influences d'os ramenées à 4 par sommet (les 4 plus fortes, renormalisées) ;
- textures PNG → JPEG qualité 88 (le dessin peint ne porte pas de transparence) ;
- mise à l'échelle cuite (maillage, os, matrices de liaison, translations animées) pour que le
  personnage mesure HAUTEUR mètres, pieds à y = 0 (Mixamo lit l'OBJ en centimètres).

Usage : tools/assets/glb_alleger.py ENTREE.glb SORTIE.glb HAUTEUR_M [TEXTURE_PX]
TEXTURE_PX : côté maximal des textures (budget de la classe, data/personnages/budget.json).
"""
from __future__ import annotations

import io
import json
import struct
import sys

import numpy as np
from PIL import Image

TYPES = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}
DTYPES = {5120: np.int8, 5122: np.int16, 5126: np.float32, 5125: np.uint32, 5123: np.uint16, 5121: np.uint8}


def read_glb(path: str) -> tuple[dict, bytes]:
    with open(path, "rb") as f:
        data = f.read()
    n = struct.unpack("<I", data[12:16])[0]
    gltf = json.loads(data[20:20 + n])
    m = struct.unpack("<I", data[20 + n:24 + n])[0]
    return gltf, data[28 + n:28 + n + m]


class Writer:
    """Reconstruit le tampon binaire : chaque vue est recopiée ou remplacée."""

    def __init__(self) -> None:
        self.blob = bytearray()
        self.views: list[dict] = []

    def add(self, raw: bytes, target: int | None = None) -> int:
        self.blob.extend(b"\0" * (-len(self.blob) % 4))
        view = {"buffer": 0, "byteOffset": len(self.blob), "byteLength": len(raw)}
        if target is not None:
            view["target"] = target
        self.blob.extend(raw)
        self.views.append(view)
        return len(self.views) - 1


def accessor_array(gltf: dict, blob: bytes, index: int) -> np.ndarray:
    """Les valeurs d'un accesseur ; les entiers normalisés (`quantifier_glb.py`) reviennent en réels."""
    acc = gltf["accessors"][index]
    arr = _raw_array(gltf, blob, acc)
    if acc.get("normalized") and arr.dtype.kind in "iu":
        return np.maximum(arr.astype(np.float32) / np.iinfo(arr.dtype).max, -1.0)
    return arr


def _raw_array(gltf: dict, blob: bytes, acc: dict) -> np.ndarray:
    view = gltf["bufferViews"][acc["bufferView"]]
    width = TYPES[acc["type"]]
    dtype = DTYPES[acc["componentType"]]
    start = view.get("byteOffset", 0) + acc.get("byteOffset", 0)
    item = np.dtype(dtype).itemsize * width
    stride = view.get("byteStride", item)
    if stride != item:  # sommets entrelacés (sortie de gltf-transform simplify) : une ligne par pas
        rows = np.frombuffer(blob, np.uint8, stride * (acc["count"] - 1) + item, start)
        rows = np.lib.stride_tricks.as_strided(rows, (acc["count"], item), (stride, 1))
        arr = np.ascontiguousarray(rows).view(dtype).reshape(acc["count"], width)
        return arr if width > 1 else arr[:, 0].copy()
    arr = np.frombuffer(blob, dtype, acc["count"] * width, start)
    return arr.reshape(acc["count"], width) if width > 1 else arr.copy()


def top4(joints: list[np.ndarray], weights: list[np.ndarray]) -> tuple[np.ndarray, np.ndarray]:
    j = np.concatenate(joints, axis=1)
    w = np.concatenate(weights, axis=1).astype(np.float32)
    order = np.argsort(-w, axis=1)[:, :4]
    j4 = np.take_along_axis(j, order, axis=1).astype(np.uint16)
    w4 = np.take_along_axis(w, order, axis=1)
    w4 /= np.maximum(w4.sum(axis=1, keepdims=True), 1e-8)
    return j4, w4.astype(np.float32)


def smooth_normals(pos: np.ndarray, tri: np.ndarray, old: np.ndarray) -> np.ndarray:
    """Normale par position (coutures de texture comprises), pondérée par l'aire des faces."""
    _, by_pos = np.unique(np.round(pos, 6), axis=0, return_inverse=True)
    by_pos = by_pos.reshape(-1)
    a, b, c = pos[tri[:, 0]], pos[tri[:, 1]], pos[tri[:, 2]]
    face = np.cross(b - a, c - a)
    # garde l'orientation des normales d'origine (sens d'enroulement inconnu)
    if np.sum(face * old[tri[:, 0]]) < 0:
        face = -face
    acc = np.zeros((by_pos.max() + 1, 3))
    for k in range(3):
        np.add.at(acc, by_pos[tri[:, k]], face)
    n = acc[by_pos]
    return (n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)).astype(np.float32)


def slim_primitive(gltf: dict, blob: bytes, prim: dict, out: Writer) -> None:
    attrs = prim["attributes"]
    pos = accessor_array(gltf, blob, attrs["POSITION"]).astype(np.float32)
    nor = accessor_array(gltf, blob, attrs["NORMAL"]).astype(np.float32)
    uv = accessor_array(gltf, blob, attrs["TEXCOORD_0"]).astype(np.float32)
    joints = [accessor_array(gltf, blob, attrs[k]) for k in ("JOINTS_0", "JOINTS_1") if k in attrs]
    weights = [accessor_array(gltf, blob, attrs[k]) for k in ("WEIGHTS_0", "WEIGHTS_1") if k in attrs]
    j4, w4 = top4(joints, weights)
    if "indices" in prim:
        tri = accessor_array(gltf, blob, prim["indices"]).astype(np.int64)
    else:
        tri = np.arange(len(pos))
    key = np.concatenate([np.round(pos, 6), np.round(uv, 5),
                          j4.astype(np.float32), np.round(w4, 4)], axis=1)
    _, first, inverse = np.unique(key, axis=0, return_index=True, return_inverse=True)
    remap = inverse.reshape(-1)
    nor = smooth_normals(pos, tri.reshape(-1, 3), nor)
    columns = {"POSITION": (pos[first], "VEC3", 5126), "NORMAL": (nor[first], "VEC3", 5126),
               "TEXCOORD_0": (uv[first], "VEC2", 5126), "JOINTS_0": (j4[first], "VEC4", 5123),
               "WEIGHTS_0": (w4[first], "VEC4", 5126)}
    prim["attributes"] = {}
    for name, (arr, kind, ctype) in columns.items():
        view = out.add(np.ascontiguousarray(arr).tobytes(), 34962)
        acc = {"bufferView": view, "componentType": ctype, "count": len(arr), "type": kind}
        if name == "POSITION":
            acc["min"] = arr.min(axis=0).tolist()
            acc["max"] = arr.max(axis=0).tolist()
        gltf["accessors"].append(acc)
        prim["attributes"][name] = len(gltf["accessors"]) - 1
    indices = remap[tri].astype(np.uint32)
    view = out.add(indices.tobytes(), 34963)
    gltf["accessors"].append({"bufferView": view, "componentType": 5125,
                              "count": len(indices), "type": "SCALAR"})
    prim["indices"] = len(gltf["accessors"]) - 1


def rescale(gltf: dict, blob: bytes, height: float) -> bytes:
    """Multiplie toutes les longueurs par le même facteur ; renvoie le tampon modifié."""
    data = bytearray(blob)
    prim = gltf["meshes"][0]["primitives"][0]
    acc = gltf["accessors"][prim["attributes"]["POSITION"]]
    factor = height / (acc["max"][1] - acc["min"][1])

    done: set[int] = set()

    def scale_accessor(index: int, columns: slice) -> None:
        if index in done:
            return
        done.add(index)
        arr = accessor_array(gltf, bytes(data), index).astype(np.float32).copy()
        arr[:, columns] *= factor
        a = gltf["accessors"][index]
        view = gltf["bufferViews"][a["bufferView"]]
        start = view.get("byteOffset", 0) + a.get("byteOffset", 0)
        data[start:start + arr.nbytes] = arr.tobytes()
        if "min" in a:
            a["min"] = arr.min(axis=0).tolist()
            a["max"] = arr.max(axis=0).tolist()

    for mesh in gltf["meshes"]:
        for p in mesh["primitives"]:
            scale_accessor(p["attributes"]["POSITION"], slice(0, 3))
    for node in gltf["nodes"]:
        if "translation" in node:
            node["translation"] = [v * factor for v in node["translation"]]
    for skin in gltf.get("skins", []):
        scale_accessor(skin["inverseBindMatrices"], slice(12, 15))
    for anim in gltf.get("animations", []):
        for ch in anim["channels"]:
            if ch["target"]["path"] == "translation":
                scale_accessor(anim["samplers"][ch["sampler"]]["output"], slice(0, 3))
    print(f"échelle x{factor:.4g}")
    return bytes(data)


def slim(source: str, dest: str, height: float, texture_px: int = 0) -> None:
    gltf, blob = read_glb(source)
    blob = rescale(gltf, blob, height)
    out = Writer()
    # vues existantes recopiées telles quelles (animations, os, matrices inverses)
    for view in gltf["bufferViews"]:
        start = view.get("byteOffset", 0)
        new = out.add(blob[start:start + view["byteLength"]], view.get("target"))
        if "byteStride" in view:
            out.views[new]["byteStride"] = view["byteStride"]
    for image in gltf.get("images", []):
        view = gltf["bufferViews"][image["bufferView"]]
        start = view.get("byteOffset", 0)
        picture = Image.open(io.BytesIO(blob[start:start + view["byteLength"]])).convert("RGB")
        if texture_px and max(picture.size) > texture_px:
            picture = picture.resize((texture_px, texture_px * picture.height // picture.width),
                                     Image.LANCZOS)
        buf = io.BytesIO()
        picture.save(buf, "JPEG", quality=88)
        image["bufferView"] = out.add(buf.getvalue())
        image["mimeType"] = "image/jpeg"
    gltf["bufferViews"] = out.views
    for mesh in gltf["meshes"]:
        for prim in mesh["primitives"]:
            slim_primitive(gltf, blob, prim, out)
    gltf["bufferViews"] = out.views
    compact(gltf, out)
    write_glb(gltf, out.blob, dest)


def compact(gltf: dict, out: Writer) -> None:
    """Retire les accesseurs et vues devenus inutiles (anciens attributs)."""
    used_acc: set[int] = set()
    for mesh in gltf["meshes"]:
        for prim in mesh["primitives"]:
            used_acc.update(prim["attributes"].values())
            used_acc.add(prim["indices"])
    for anim in gltf.get("animations", []):
        for s in anim["samplers"]:
            used_acc.update((s["input"], s["output"]))
    for skin in gltf.get("skins", []):
        if "inverseBindMatrices" in skin:
            used_acc.add(skin["inverseBindMatrices"])
    acc_map = {old: new for new, old in enumerate(sorted(used_acc))}
    gltf["accessors"] = [gltf["accessors"][i] for i in sorted(used_acc)]
    used_views = {a["bufferView"] for a in gltf["accessors"]} | \
        {i["bufferView"] for i in gltf.get("images", [])}
    view_map = {old: new for new, old in enumerate(sorted(used_views))}
    blob = bytearray()
    views = []
    for old in sorted(used_views):
        view = dict(out.views[old])
        start = view["byteOffset"]
        blob.extend(b"\0" * (-len(blob) % 4))
        raw = out.blob[start:start + view["byteLength"]]
        view["byteOffset"] = len(blob)
        blob.extend(raw)
        views.append(view)
    out.blob, out.views = blob, views
    gltf["bufferViews"] = views
    for a in gltf["accessors"]:
        a["bufferView"] = view_map[a["bufferView"]]
    for i in gltf.get("images", []):
        i["bufferView"] = view_map[i["bufferView"]]
    for mesh in gltf["meshes"]:
        for prim in mesh["primitives"]:
            prim["attributes"] = {k: acc_map[v] for k, v in prim["attributes"].items()}
            prim["indices"] = acc_map[prim["indices"]]
    for anim in gltf.get("animations", []):
        for s in anim["samplers"]:
            s["input"], s["output"] = acc_map[s["input"]], acc_map[s["output"]]
    for skin in gltf.get("skins", []):
        if "inverseBindMatrices" in skin:
            skin["inverseBindMatrices"] = acc_map[skin["inverseBindMatrices"]]


def write_glb(gltf: dict, blob: bytearray, dest: str) -> None:
    gltf["buffers"] = [{"byteLength": len(blob)}]
    text = json.dumps(gltf, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
    text += b" " * (-len(text) % 4)
    blob += b"\0" * (-len(blob) % 4)
    total = 12 + 8 + len(text) + 8 + len(blob)
    with open(dest, "wb") as f:
        f.write(struct.pack("<4sII", b"glTF", 2, total))
        f.write(struct.pack("<I4s", len(text), b"JSON") + text)
        f.write(struct.pack("<I4s", len(blob), b"BIN\0") + bytes(blob))
    print(f"{dest} : {total / 1e6:.1f} Mo")


if __name__ == "__main__":
    if len(sys.argv) not in (4, 5):
        raise SystemExit(__doc__)
    slim(sys.argv[1], sys.argv[2], float(sys.argv[3]), int(sys.argv[4]) if len(sys.argv) == 5 else 0)
